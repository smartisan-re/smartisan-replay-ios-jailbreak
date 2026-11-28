# Smartisan Replay for Jailbroken iOS

[English](README.md) | [简体中文](.readme/README.zh-CN.md)

## Development

### Building

Requires macOS, Xcode, Theos, GNU Make, ldid, Python 3.9+, and uv. Toolchain versions and dependencies are defined and checked in `scripts/build.sh`. Set `THEOS` to an existing Theos checkout. Use `DEVELOPER_DIR` to select an installed Xcode version.

Rootful and Rootless use `theos/theos`; RootHide uses `roothide/theos`. Before building, check out the Theos commit specified in the script. The RootHide command below assumes its checkout is located at `.build/theos-roothide`.

```sh
git submodule update --init --recursive

# Rootful
./scripts/build.sh --scheme rootful --final

# Rootless
./scripts/build.sh --scheme rootless --final

# RootHide
THEOS="$PWD/.build/theos-roothide" ./scripts/build.sh --scheme roothide --final
```
