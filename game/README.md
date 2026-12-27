# ooooGame97 游戏工程

这里是我们自己的游戏。平时用 **Godot 4.8 标准版** 打开这个目录里的 `project.godot`，按 **F5** 运行。

现在只有一个起始场景：两个相连的房间，可以移动、跳跃、在长椅存档和切换房间。

| 按键 | 动作 |
|---|---|
| 方向键或 A / D | 移动 |
| Z 或空格 | 跳跃 |
| X | 攻击 |
| 上或 W | 互动 |
| Tab / Esc | 地图 / 暂停 |

## 目录

| 位置 | 内容 |
|---|---|
| `game.tscn` | 游戏主场景（玩家、镜头、界面） |
| `world/main.mdsworld.json` | 世界地图，在编辑器顶部的 **MetDevSys** 标签页里编辑 |
| `rooms/` | 每个房间一个场景 |
| `tests/` | 自动测试 |
| `tools/build_start_rooms.gd` | 生成最初两个房间的脚本，只用一次 |
| `addons/MetroidvaniaDeveloperSystem/` | MDS 核心插件副本，不要直接修改 |
| `asset_packs/mossgrove/` | Mossgrove 素材包副本（MIT） |

以后新增的内容放在 `actors/`、`data/`、`ui/`、`art/`、`audio/`，用到时再建。

## 测试

在仓库根目录运行，把 `godot` 换成本机 Godot 可执行文件的路径：

```bash
godot --headless --path game --import
godot --headless --path game res://tests/test_start_rooms.tscn
```

测试会模拟按键走完两个房间再返回，退出码 0 表示通过。

> `build_start_rooms.gd` 发现世界文件已存在时会拒绝运行。加上 `-- --force` 会重新生成，并**丢失对这两个房间、世界地图和 `game.tscn` 的修改**。

## 已知现象

用 4.8 打开编辑器或执行 `--headless --import` 时，输出里会有约 41 条 `Attempting to parent and popup a dialog that already has a parent`。它在编辑器自动打开 `game.tscn` 时出现，关闭 MDS 插件也一样。目前没有发现它影响编辑器启动、导入或游戏运行，根本原因还没有查明。
