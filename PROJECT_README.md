# ooooGame97

一款独立 2D Metroidvania 游戏的项目仓库，准备长期开发。目前完成了框架导入，并在 [game/](game/) 建立了游戏工程，里面有一个 6 个房间的可玩小流程。

设计上参考《空洞骑士》的探索、地图、能力解锁、回溯和 Boss 战，但不使用它的角色、美术、音乐和文本。

## MDS 是什么

[Metroidvania Developer System](https://github.com/arunsrajan/MetroidvaniaDeveloperSystem)（MDS）是 Godot 4 的编辑器插件，提供世界地图、房间编辑、能力门、存档点、战斗和 Boss 招式、小地图、过场等现成系统。本项目以复用它为主，不重复开发已有功能。

当前导入的是 **v3.7.0**，官方文件保持原样。来源、修改原则和升级方法见 [MDS_VERSION.md](MDS_VERSION.md)。

## 从哪里看起

| 内容 | 位置 |
|---|---|
| 官方说明 | [README.md](README.md) |
| 全部对象的参考手册 | [docs/MDS_Objects_Guide.md](docs/MDS_Objects_Guide.md) |
| 更新记录 | [CHANGELOG.md](CHANGELOG.md) |
| 示例 | [examples/](examples/) |
| 测试 | [tests/](tests/) |
| 导入和测试结果 | [IMPORT_REPORT.md](IMPORT_REPORT.md) |
| 素材授权 | [THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md](THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md) |

## 打开示例

需要 Godot 4.6 或更新版本。所有示例都在根目录的 `project.godot` 里，它是**上游的演示工程**，不是我们的游戏。

1. 用 `git clone` 获取仓库。不要用 GitHub 的 Download ZIP：上游的 `.gitattributes` 会让压缩包缺少 `project.godot`、测试和本项目的说明文件。
2. 在 Godot 项目管理器中选择 **导入**，打开根目录的 `project.godot`，等待首次导入完成。
3. 打开下面任意一个场景，按 **F6** 运行。

| 示例 | 场景 | 内容 |
|---|---|---|
| Gameplay Demo（先看这个） | `examples/gameplay_demo/game.tscn` | 12 个房间、两个区域，包含能力解锁、钥匙、机关和 Boss |
| Open World Demo（其次） | `examples/open_world_demo/game.tscn` | 房间流式加载的开放区域 |
| Boss 招式 | `examples/boss_moves_demo/game.tscn` | Boss 招式 |
| 战斗风格 | `examples/combat_styles_demo/game.tscn` | 各种战斗风格 |
| 战斗特效 | `examples/combat_fx_demo/game.tscn` | 打击特效 |
| MDS 2.5D | `examples/mds25d_demo/game.tscn` | 暂不采用 |
| MDS-SRP 渲染 | `examples/srp/srp_demo.tscn` | 暂不采用 |

> **注意：** 用比 4.6 新的 Godot 打开时，编辑器会改写 `project.godot` 和许多 `.import` 文件。在 4.8 上实测改动了 1 个 `project.godot` 和 314 个 `.import` 文件。提交时不要把这些改动混进去。

## 运行测试

把 `godot` 换成本机 Godot 可执行文件的路径：

```bash
godot --headless --path . --import
godot --headless --path . res://tests/run_all.tscn
```

只运行名称匹配的测试，在后面加过滤词：`res://tests/run_all.tscn -- gameplay_demo`。

上游自带的 `.github/workflows/tests.yml` 会在每次推送 `main` 时，用 Godot 4.6.1 和 4.7.2 运行测试。

## 让 Claude Code 使用 MDS（MCP）

MDS 自带 MCP 服务器，由 GDScript 编写，不用另外安装，官方说明有 110 个工具，覆盖地图、房间、节点、资源、战斗、检查和导出。**本仓库没有配置，也没有启用它。** 工具清单见 [docs/mcp_coverage.md](docs/mcp_coverage.md)。

| 权限 | 能做什么 | 建议 |
|---|---|---|
| `read` | 只读 | 第一次接入用这个 |
| `author` | 读写 `res://` 内的内容；**不指定时默认是它** | 熟悉后再用 |
| `full` | 另外可以修改 `project.godot`、启动游戏 | 默认不用 |

接入步骤：

1. 先运行一次上面的 `--import` 命令。
2. 用绝对路径添加，并明确指定只读：

   ```bash
   claude mcp add --transport stdio mds -- <GODOT> --headless --no-header --path <PROJECT> --script res://addons/MetroidvaniaDeveloperSystem/mcp/mds_mcp_main.gd -- --tier=read
   ```

3. 需要写入时，把最后的 `read` 改成 `author`。写入前先提交 Git，便于回退。

官方说明的保护措施：

- 只能访问 `res://` 内的文件，不能写入 `addons/`、`.godot/`、`.git/` 和 `.github/`。
- 删除需要 `confirm: true`，最近 50 步可以用 `mds_undo` 撤销。
- 编辑器打开时，默认拒绝写入，除非在 MDS 面板的 MCP 区打开 **Let AI tools connect**。
- 面板里 **Direct to this editor** 的配置含有令牌，不要提交到仓库。

## 开发方向

- 纯 2D，使用 MDS 的 Non-linear 模式，不需要安装 MetSys
- 暂不启用 MDS 2.5D 和 MDS-SRP
- 先研究 Gameplay Demo 和 Open World Demo
- 先做出能从头玩到尾的主流程，再丰富美术和关卡

## 我们的游戏工程

正式游戏在 [game/](game/)，是一个独立的 Godot 工程，使用 **Godot 4.8**。运行、测试和目录说明见 [game/README.md](game/README.md)。

- 平时只打开 `game/project.godot`。根目录的工程只用来看上游示例，Godot 会自动忽略其中的 `game/`。
- `game/` 里放了 MDS 核心插件和 Mossgrove 的副本，因为 Godot 工程读不到自己目录以外的文件。
- 官方原件留在根目录。升级时先更新原件，再同步副本，见 [MDS_VERSION.md](MDS_VERSION.md)。
