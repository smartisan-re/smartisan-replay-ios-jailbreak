# Smartisan Replay for Jailbroken iOS

[English](../README.md) | [简体中文](README.zh-CN.md)

## 开发

### 构建

需要 macOS、Xcode、Theos、GNU Make、ldid、Python 3.9+ 和 uv。工具链版本及依赖在 `scripts/build.sh` 中定义并校验；`THEOS` 环境变量指向已有 Theos checkout，`DEVELOPER_DIR` 可选择已安装的 Xcode 版本。

Rootful 和 Rootless 使用 `theos/theos`；RootHide 使用 `roothide/theos`。构建前需准备好脚本指定提交的 Theos。下面的 RootHide 命令假定它位于 `.build/theos-roothide`。

```sh
git submodule update --init --recursive

# Rootful
./scripts/build.sh --scheme rootful --final

# Rootless
./scripts/build.sh --scheme rootless --final

# RootHide
THEOS="$PWD/.build/theos-roothide" ./scripts/build.sh --scheme roothide --final
```
