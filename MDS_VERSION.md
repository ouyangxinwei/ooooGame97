# MDS 上游版本记录

| 项目 | 值 |
|---|---|
| 上游项目 | Metroidvania Developer System（MDS） |
| 上游地址 | https://github.com/arunsrajan/MetroidvaniaDeveloperSystem |
| 导入版本 | 3.7.0 |
| Tag | `v3.7.0` |
| Commit | `02dc749c1e4c12d92d2c8d401e7690fed3a422b4` |
| Git tree | `7d12978828ce7b456685917a7747a783e70ea9a7` |
| 官方 Release | https://github.com/arunsrajan/MetroidvaniaDeveloperSystem/releases/tag/v3.7.0 |
| 导入日期 | 2026-12-26 |
| 上游许可证 | MIT，Copyright (c) 2026 Arun Soundararajan（见 [LICENSE](LICENSE)） |
| 引擎要求 | Godot 4.6 或更新；上游在 4.6.1 和 4.7.2 上测试 |

素材的授权情况另见 [ASSET_LICENSE_AUDIT.md](THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md)。

## 导入方式

用 Git 获取固定 Tag，把上游的文件树原样放在仓库根目录。没有带入上游的提交历史。

本项目在导入时新增的文件只有这四个，上游都没有同名文件：

- `MDS_VERSION.md`
- `PROJECT_README.md`
- `IMPORT_REPORT.md`
- `THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md`

## 游戏工程里的副本

`game/` 是独立的 Godot 工程，里面放了两份副本，来自同一版本：

| 官方原件 | 副本 |
|---|---|
| `addons/MetroidvaniaDeveloperSystem/` | `game/addons/MetroidvaniaDeveloperSystem/` |
| `asset_packs/mossgrove/` | `game/asset_packs/mossgrove/` |

副本和原件的差别只有 Godot 4.8 导入时改写的 `.import` 文件，共 229 个。

## 修改原则

1. 不直接修改 `game/` 里的插件和素材副本，以及根目录的 `addons/`、`asset_packs/`、`examples/`、`tests/`、`docs/`、`tools/` 里的官方文件。
2. 自己的功能优先用 MDS 的导出参数、资源文件、场景继承和脚本扩展实现，放在自己的目录里。
3. 确实要改官方代码时，单独提交，并在下面的表里登记，升级时才知道要保留什么。
4. 不修改、不删除上游的许可证文件。

| 日期 | 文件 | 原因 | 提交 |
|---|---|---|---|
| （暂无） | | | |

## 升级方式

升级前先读上游 [CHANGELOG.md](CHANGELOG.md) 和 README 的升级说明，并在新分支上操作。以升级到 `vX.Y.Z` 为例：

```bash
git switch -c chore/mds-vX.Y.Z
git remote add upstream https://github.com/arunsrajan/MetroidvaniaDeveloperSystem.git
git fetch --no-tags upstream tag v3.7.0 tag vX.Y.Z
git diff --binary --output=../mds-upgrade.patch v3.7.0 vX.Y.Z
git apply --3way --index ../mds-upgrade.patch
```

这样只应用两个官方版本之间的差异，自己新增的文件不受影响；和本地修改冲突的地方会标出来。接着同步 `game/` 里的副本：先确认副本没有登记过的本地修改，再删除旧副本，从根目录重新复制。最后用 Godot 4.8 重新导入 `game/`、运行测试、更新本文件，再合并。
