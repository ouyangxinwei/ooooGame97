# MDS v3.7.0 导入报告

导入日期：2026-12-26

## 1. 来源和版本

| 项目 | 值 | 核对 |
|---|---|---|
| 上游 | https://github.com/arunsrajan/MetroidvaniaDeveloperSystem | |
| Tag | `v3.7.0` | 一致 |
| Commit | `02dc749c1e4c12d92d2c8d401e7690fed3a422b4` | 与预期一致 |
| 获取方式 | Git 克隆固定 Tag，没有用 Release 压缩包 | 克隆成功 |

## 2. 文件核对

| 项目 | 上游 | 导入 | 差异 |
|---|---:|---:|---:|
| 文件 | 2697 | 2697 | 0 |
| 目录 | 116 | 116 | 0 |
| Git tree 条目 | 2813 | 2813 | 0 |

导入后的 Git tree 是 `7d12978828ce7b456685917a7747a783e70ea9a7`，与上游该 Commit 的 tree 完全相同，说明所有路径、内容和文件模式都一致。之后只新增了本项目的 4 个说明文件，提交后共 2701 个文件。

### 主要目录

| 位置 | 文件数 | 内容 |
|---|---:|---|
| `addons/` | 1667 | MDS 核心插件和可选的 MDS 2.5D |
| `tests/` | 601 | headless 测试和 GPU 测试 |
| `asset_packs/` | 276 | Mossgrove、Sunken Gardens、Painted Parallax |
| `examples/` | 89 | 7 个示例目录 |
| `docs/` | 41 | 参考手册、图片、MCP 工具说明 |
| `tools/` | 15 | 翻译和渲染辅助工具 |
| `.github/` | 1 | 上游的测试工作流 |
| 根目录 | 7 | README、CHANGELOG、LICENSE、`project.godot`、`default_bus_layout.tres`、`.gitignore`、`.gitattributes` |

## 3. 检查结果

| 检查 | 状态 | 说明 |
|---|---|---|
| 官方文件完整，目录结构保留 | PASS | tree 哈希一致 |
| LICENSE 保留 | PASS | 4 份 LICENSE 都在 |
| 文件名冲突 | PASS | 没有只差大小写的路径；新增文件与上游没有重名 |
| GitHub 单文件大小限制 | PASS | 最大文件 `docs/MDS_Objects_Guide.pdf`，约 5.6 MB |
| 资源文件损坏（静态检查） | PASS | 182 个 PNG 的结构和 CRC 正常，JSON 都能解析；其他格式没有逐个做静态检查。两个空文件都是 `.gdignore`，本来就是空的 |

以上是静态检查，不代表游戏能正常运行。

## 4. Godot 测试

环境：Windows 11，Godot `4.8.stable.official.6b1d9928d`。测试在仓库外的临时副本中进行，没有改动仓库文件。

| 测试 | 状态 | 说明 |
|---|---|---|
| 识别并导入工程（`--headless --import`） | PASS | 退出码 0；退出时有少量资源泄漏警告 |
| 官方 headless 测试，6 个副本并行 | **FAIL** | 162 个场景运行完，161 个通过，1 个失败：`test_enemy_paths` |
| `test_enemy_paths` 单独重跑 | PASS | 连续 2 次通过，13 项检查 0 失败 |
| 官方 `run_all.tscn` 一次性串行运行 | NOT TESTED | 本次是逐个场景运行 |
| GPU 渲染测试（本机） | NOT TESTED | 官方基准图由 Linux 软件渲染生成，没有在本机运行 |
| 人工试玩示例 | NOT TESTED | |
| Godot 4.6.1、4.7.2 和 GPU 测试（GitHub Actions） | PASS | 推送导入提交后运行，[三项任务全部通过](https://github.com/ouyangxinwei/ooooGame97/actions/runs/51958413166) |

`test_enemy_paths` 失败的检查是 “a path from one side of the wall to the other goes through the gap under it”。它只在并行运行时失败过一次，可能与当时的负载和时序有关，但没有查明根本原因，也没有为此修改 MDS 代码。

## 5. 许可证

- MDS 主体、Mossgrove、Sunken Gardens：MIT，须保留版权声明。
- **Painted Parallax：NEEDS_REVIEW。** 图片由 AI 生成（README 写明是 Nano Banana，经 GravityWrite），而且包内没有单独的 LICENSE。
- `tests/cutscene_clip.ogv`：NEEDS_REVIEW，没有说明来源，只用于测试。

**需要人工处理：** 正式商业发布前，替换 Painted Parallax 或确认它的授权。详见 [ASSET_LICENSE_AUDIT.md](THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md)。

## 6. 尚未解决的问题

1. **引擎版本已定为 4.8（2026-12-27）。** 上游只在 4.6.1 和 4.7.2 上测试，遇到疑似引擎问题时用 4.7.2 对照。用 4.8 打开根目录工程会改写 `project.godot` 和 314 个 `.import` 文件。
2. **游戏工程已建在 [game/](game/)（2026-12-27）。** 根目录的 `project.godot` 是上游的演示工程，不是我们的正式游戏。
3. **`test_enemy_paths` 偶发失败**，原因未查明。
4. **GitHub 的 Download ZIP 不完整。** 上游的 `.gitattributes` 会排除 `project.godot`、测试和本项目的说明文件，请用 `git clone`。
5. **MCP 只整理了说明**，没有配置，也没有启用。

## 7. Git 提交

- 分支：`main`
- 提交信息：`chore: import MetroidvaniaDeveloperSystem v3.7.0`
- 推送方式：普通推送到空的远程仓库，没有使用 force
- 提交 SHA：报告无法包含它自己所在提交的 SHA，可以用 `git log -1 -- IMPORT_REPORT.md` 查看
