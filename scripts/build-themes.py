# /// script
# requires-python = ">=3.9"
# dependencies = []
# ///
"""Generate SnowBoard themes for the combined Theos package."""

import json
import shutil
from collections import deque
from hashlib import sha256
from pathlib import Path

PROJECT = Path(__file__).resolve().parent.parent
ASSETS = PROJECT / "Vendor/smartisan-icons"
DATA = PROJECT / "Resources/Icons"


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def add(index, key, value):
    index.setdefault(key, {})[value] = None


def reachable(seeds, graph):
    result = list(dict.fromkeys(seeds))
    seen = set(result)
    for key in result:
        for neighbor in graph.get(key, {}):
            if neighbor not in seen:
                seen.add(neighbor)
                result.append(neighbor)
    return result


def load_relations():
    groups = read_json(DATA / "matches.json")
    edges = read_json(DATA / "associations.json")
    matches, associations, ios_associations = {}, {}, {}
    for group in groups:
        for ios in (app for app in group if app["platform"] == "ios"):
            for android in (app for app in group if app["platform"] == "android"):
                add(matches, ios["id"], android["id"])
    for edge in edges:
        a, b = edge["a"], edge["b"]
        if a["platform"] == b["platform"] == "android":
            add(associations, a["id"], b["id"])
            add(associations, b["id"], a["id"])
        elif a["platform"] == b["platform"] == "ios":
            add(ios_associations, a["id"], b["id"])
            add(ios_associations, b["id"], a["id"])
    return {
        "iosApps": read_json(DATA / "ios.json"),
        "groups": groups,
        "edges": edges,
        "matches": matches,
        "associations": associations,
        "iosAssociations": ios_associations,
    }


def merge_sources(queues):
    # Compare only queue heads; ties retain source order and each source's manual order.
    while queues:
        index = max(range(len(queues)), key=lambda i: queues[i][0]["time"])
        yield queues[index].popleft()
        if not queues[index]:
            queues.pop(index)


def candidates(app_id, relations, catalog):
    matches = relations["matches"]
    donors = [app_id] if app_id in matches else [
        donor for donor in reachable([app_id], relations["iosAssociations"])
        if donor in matches
    ]
    direct = dict.fromkeys(source for donor in donors for source in matches[donor])
    related = dict.fromkeys(
        source for donor in donors
        for source in reachable(matches[donor], relations["associations"])
        if source not in direct
    )

    direct_queues, related_queues = [], []
    for source in [*direct, *related]:
        queue = deque()
        for icon in catalog.get(source, {}).get("icons", []):
            if icon.get("duplicated"):
                continue
            origin = {
                "file": icon["filename"], "source": source,
                "direct": source in direct, "time": icon["last_update_time"].strip(),
            }
            queue.append(origin)
        if queue:
            (direct_queues if source in direct else related_queues).append(queue)

    files = {}
    for entry in [*merge_sources(direct_queues), *merge_sources(related_queues)]:
        origin = entry.copy()
        file = origin.pop("file")
        icon = files.setdefault(file, {"file": file, "origins": []})
        if not any(item["source"] == origin["source"] for item in icon["origins"]):
            icon["origins"].append(origin)
    return list(files.values())


def without_name(record):
    return {key: value for key, value in record.items() if key != "name"}


def make_snapshot(app_id, icons, relations, catalog):
    # Traverse in the same order as the relation graph, including snapshot source order.
    ios_order = reachable([app_id], relations["iosAssociations"])
    ios = set(ios_order)
    seeds = dict.fromkeys(source for app in ios_order for source in relations["matches"].get(app, {}))
    android = reachable(seeds, relations["associations"])
    scope = {"ios": ios, "android": set(android)}
    android_icons = {}
    for source in android:
        record = catalog.get(source)
        android_icons[source] = {
            "record": without_name(record) if record is not None else None,
            "sha256": {
                icon["filename"]: sha256((ASSETS / icon["filename"]).read_bytes()).hexdigest()
                for icon in record["icons"]
            } if record is not None else {},
        }
    return {
        "iosApps": [without_name(app) for app in relations["iosApps"] if app["id"] in ios],
        "matches": [
            group for group in relations["groups"]
            if any(app["platform"] == "ios" and app["id"] in ios for app in group)
            and any(app["platform"] == "android" for app in group)
        ],
        "associations": [
            edge for edge in relations["edges"]
            if any(edge[end]["id"] in scope[edge[end]["platform"]] for end in ("a", "b"))
        ],
        "androidIcons": android_icons,
        "baseCandidates": icons,
    }


def apply_patches(rows, relations, catalog):
    by_id = {row["id"]: row for row in rows}
    for file in sorted((DATA / "patches").glob("*.json")):
        patch = read_json(file)
        row = by_id[patch["iosId"]]
        reviewed = read_json(DATA / "patches" / patch["snapshot"])
        if make_snapshot(row["id"], row["icons"], relations, catalog) != reviewed:
            raise ValueError(f"{file.name}: icon sources changed; review the ordering patch")
        icons = {icon["file"]: icon for icon in row["icons"]}
        order = patch["orderedFiles"]
        row["icons"] = [icons[name] for name in order]


def compile_third_party():
    relations = load_relations()
    catalog = read_json(ASSETS / "icons.json")
    rows = [
        {"id": app["id"], "icons": candidates(app["id"], relations, catalog)}
        for app in relations["iosApps"] if not app["id"].startswith("com.apple.")
    ]
    apply_patches(rows, relations, catalog)
    return rows, catalog


def build_themes():
    rows, catalog = compile_third_party()
    systems = read_json(ASSETS / "os_icons.json")
    output = PROJECT / ".build/themes"
    if output.exists():
        shutil.rmtree(output)
    output.mkdir(parents=True)
    shutil.copytree(PROJECT / "Resources/Themes/Templates/SmartisanVariant1.theme", output / "SmartisanVariant1.theme")
    directories = {}

    def copy_icon(file, app_id, variant=1):
        if variant not in directories:
            theme = output / f"SmartisanVariant{variant}.theme"
            theme.mkdir(exist_ok=True)
            if variant != 1:
                shutil.copyfile(PROJECT / "Resources/Themes/Templates/VariantInfo.plist", theme / "Info.plist")
            directory = theme / "IconBundles"
            directory.mkdir(exist_ok=True)
            directories[variant] = directory
        with (ASSETS / file).open("rb") as source:
            with (directories[variant] / f"{app_id}-large.png").open("xb") as destination:
                shutil.copyfileobj(source, destination)

    for app in read_json(DATA / "system-apps.json"):
        if "file" in app:
            copy_icon(app["file"], app["apple"])
        else:
            for index, icon in enumerate(systems[app["smartisan"]]["icons"], 1):
                copy_icon("os_icons/" + icon["filename"], app["apple"], index)

    used_sources = set()
    for app in rows:
        for index, icon in enumerate(app["icons"], 1):
            copy_icon(icon["file"], app["id"], index)
            used_sources.update(origin["source"] for origin in icon["origins"])

    # Unused Android sources remain available for manual selection in the first theme.
    manual = 0
    for app_id, record in catalog.items():
        if app_id in used_sources:
            continue
        icons = (icon for icon in record["icons"] if not icon.get("duplicated"))
        for index, icon in enumerate(icons, 1):
            copy_icon(icon["filename"], app_id if index == 1 else f"{app_id}_{index}")
            manual += 1
    print(f"{sum(bool(app['icons']) for app in rows)} third-party apps, {manual} manual icons")


if __name__ == "__main__":
    build_themes()
