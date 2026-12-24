#!/bin/bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"
XCODE_VERSION=16.1
XCODE_BUILD=16B40
IOS_SDK_VERSION=18.1
FONTTOOLS_VERSION=4.60.1
THEOS_REPOSITORY=theos/theos
THEOS_COMMIT=9e0a0d17f83e0cc49dfa15d11d14c74b25f31614
ARGUMENT_PARSER_VERSION=1.8.2
ARGUMENT_PARSER_REVISION=6a52f3251125d74daf04fcbd5e6f08a75d074382
THEOS_SDKS_COMMIT=0222fd5413cf4b9af096f37b4621afa2688572f7
PREFERENCES_SHA256=9daceaff6cf94346594a12f9ef9c2ea23de15475b516f9e33c20871a018c098b

final_package=0
resource_mode=build
package_scheme=rootless
toolchain_info=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --prepare-resources) resource_mode=prepare; shift ;;
        --reuse-resources) resource_mode=reuse; shift ;;
        --final) final_package=1; shift ;;
        --scheme)
            [[ $# -ge 2 ]] || { printf 'Missing package scheme.\n' >&2; exit 2; }
            package_scheme="$2"; shift 2 ;;
        --theos-commit) toolchain_info=commit; shift ;;
        --theos-repository) toolchain_info=repository; shift ;;
        *) printf 'Usage: %s [--prepare-resources | --reuse-resources] [--scheme rootful|rootless|roothide] [--final] [--theos-commit | --theos-repository]\n' "$0" >&2; exit 2 ;;
    esac
done
case "$package_scheme" in
    rootful) theos_scheme=""; IOS_DEPLOYMENT_TARGET=14.0 ;;
    rootless) theos_scheme=rootless; IOS_DEPLOYMENT_TARGET=15.0 ;;
    roothide)
        theos_scheme=roothide
        IOS_DEPLOYMENT_TARGET=15.0
        THEOS_REPOSITORY=roothide/theos
        THEOS_COMMIT=958fea4f779943505b15b93c88bb4db8d97b346d
        ARGUMENT_PARSER_VERSION=1.6.2
        ARGUMENT_PARSER_REVISION=cdd0ef3755280949551dc26dee5de9ddeda89f54
        ;;
    *) printf 'Unsupported package scheme: %s\n' "$package_scheme" >&2; exit 2 ;;
esac
case "$toolchain_info" in
    commit) printf '%s\n' "$THEOS_COMMIT"; exit 0 ;;
    repository) printf '%s\n' "$THEOS_REPOSITORY"; exit 0 ;;
esac
package_dir="$project_dir/packages/$package_scheme"

prepare_resources() {
    python3 -m venv .build/fonttools
    .build/fonttools/bin/python -m pip install --disable-pip-version-check "fonttools==$FONTTOOLS_VERSION"
    .build/fonttools/bin/python scripts/subset-fonts.py
    rm -rf .build/resources/Images
    cp -R Resources/Images .build/resources/
    uv run scripts/build-themes.py
}

if [[ "$resource_mode" == prepare ]]; then
    prepare_resources
    exit 0
fi

export DEVELOPER_DIR="${DEVELOPER_DIR:-$(xcode-select --print-path)}"
export PATH="$(dirname "$(xcrun --find swift)"):$PATH"
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
: "${THEOS:?Set THEOS to your existing Theos checkout.}"

fail() { printf 'Build setup: %s\n' "$*" >&2; exit 1; }
[[ "$(xcodebuild -version)" == "$(printf 'Xcode %s\nBuild version %s' "$XCODE_VERSION" "$XCODE_BUILD")" ]] ||
    fail "Select Xcode $XCODE_VERSION ($XCODE_BUILD) with DEVELOPER_DIR."
[[ "$(xcrun --sdk iphoneos --show-sdk-version)" == "$IOS_SDK_VERSION" ]] ||
    fail "Expected Xcode's iOS $IOS_SDK_VERSION SDK."
[[ "$(git -C "$THEOS" rev-parse HEAD)" == "$THEOS_COMMIT" ]] ||
    fail "Expected $THEOS_REPOSITORY commit $THEOS_COMMIT; no checkout was changed."
if git -C "$THEOS" submodule status --recursive | grep -Eq '^[+U-]'; then
    fail "Theos submodules do not match its pinned commit; initialize them first."
fi
[[ -z "$(git -C "$THEOS" status --porcelain --untracked-files=no)" ]] ||
    fail "Theos has tracked changes; use an unmodified checkout."

framework_dir="$project_dir/.build/private-frameworks/Preferences.framework"
mkdir -p "$framework_dir"
stub="$framework_dir/Preferences.tbd"
checksum() { shasum -a 256 "$1" | awk '{print $1}'; }
if [[ -f "$stub" ]]; then
    [[ "$(checksum "$stub")" == "$PREFERENCES_SHA256" ]] || fail "Preferences.tbd checksum mismatch."
else
    download="$(mktemp "$framework_dir/.Preferences.XXXXXX")"
    trap 'rm -f "$download"' EXIT
    curl --fail --location --proto '=https' \
        "https://raw.githubusercontent.com/theos/sdks/$THEOS_SDKS_COMMIT/iPhoneOS16.5.sdk/System/Library/PrivateFrameworks/Preferences.framework/Preferences.tbd" \
        --output "$download"
    [[ "$(checksum "$download")" == "$PREFERENCES_SHA256" ]] || fail "Preferences.tbd checksum mismatch."
    mv "$download" "$stub"
    trap - EXIT
fi
# Pin the host-side Orion preprocessor's transitive Swift packages as well.
mkdir -p .build/orion
cat > .build/orion/Package.resolved <<JSON
{
  "pins": [
    {
      "identity": "swift-argument-parser",
      "kind": "remoteSourceControl",
      "location": "https://github.com/apple/swift-argument-parser",
      "state": {
        "revision": "$ARGUMENT_PARSER_REVISION",
        "version": "$ARGUMENT_PARSER_VERSION"
      }
    },
    {
      "identity": "swift-syntax",
      "kind": "remoteSourceControl",
      "location": "https://github.com/apple/swift-syntax",
      "state": {
        "revision": "2c49d66d34dfd6f8130afdba889de77504b58ec0",
        "version": "508.0.1"
      }
    }
  ],
  "version": 2
}
JSON
cp .build/orion/Package.resolved "$THEOS/vendor/orion/Package.resolved"
printf 'Build environment ready: Xcode %s, SDK %s, Theos %s\n' \
    "$XCODE_VERSION" "$IOS_SDK_VERSION" "$THEOS_COMMIT"

for plist in SmartisanReplay.plist Preferences/Resources/Info.plist \
    Preferences/Resources/Root.plist Preferences/Resources/Lockscreen.plist scripts/layout/Library/PreferenceLoader/Preferences/SmartisanReplay.plist; do
    plutil -lint "$plist"
done

sdk_path="$(xcrun --sdk iphoneos --show-sdk-path)"
make_args=(
    "TARGET=iphone:clang:$IOS_SDK_VERSION:$IOS_DEPLOYMENT_TARGET"
    "THEOS_PLATFORM_SDK_ROOT=$DEVELOPER_DIR"
    "SYSROOT=$sdk_path" "ISYSROOT=$sdk_path"
    "THEOS_PACKAGE_SCHEME=$theos_scheme" "FINALPACKAGE=$final_package"
    "THEOS_PACKAGE_DIR=$package_dir"
)
# Keep cleanup and compilation sequential, including when MAKEFLAGS enables jobs.
gmake clean "${make_args[@]}"
if [[ "$resource_mode" != reuse ]]; then
    prepare_resources
fi
gmake package "${make_args[@]}"
cmp .build/orion/Package.resolved "$THEOS/vendor/orion/Package.resolved"

mkdir -p "$package_dir"
{
    printf 'Source commit: %s\n' "$(git rev-parse HEAD 2>/dev/null || printf 'unversioned')"
    printf 'CI run: %s\n' "${GITHUB_RUN_ID:-local}"
    printf 'Package scheme: %s\nFinal package: %s\n' "$package_scheme" "$final_package"
    xcodebuild -version
    xcrun swift --version 2>&1
    uv --version
    printf 'Icon assets: %s\n' "$(git -C Vendor/smartisan-icons rev-parse HEAD)"
    printf 'fontTools: %s\n' "$FONTTOOLS_VERSION"
    printf 'iOS SDK: %s\nDeployment target: %s\n' "$IOS_SDK_VERSION" "$IOS_DEPLOYMENT_TARGET"
    sw_vers
    uname -m
    printf 'Theos repository: %s\n' "$THEOS_REPOSITORY"
    printf 'Theos: %s\n' "$(git -C "$THEOS" rev-parse HEAD)"
    git -C "$THEOS" submodule status --recursive
    printf 'Private framework declarations: theos/sdks %s\n' "$THEOS_SDKS_COMMIT"
    shasum -a 256 .build/private-frameworks/Preferences.framework/Preferences.tbd .build/orion/Package.resolved
    gmake --version | head -n 1
    printf 'ldid SHA-256: '
    shasum -a 256 "$(command -v ldid)"
} > "$package_dir/build-info.txt"
(cd "$package_dir" && shasum -a 256 ./*.deb > SHA256SUMS)
printf 'Build complete. Packages and build information: %s\n' "$package_dir"
