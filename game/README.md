# ooooGame97 游戏工程

这里是我们自己的游戏。平时用 **Godot 4.8 标准版** 打开这个目录里的 `project.godot`，按 **F5** 运行。

现在是一个 6 个房间的小流程：

```
Canopy_01（长椅）──── Canopy_02（Boss，奖励冲刺）
    │ 需要二段跳
Threshold_01 ── Threshold_02 ── Threshold_03 ── Threshold_04
 （长椅）        （竖井）         （尖刺坑）       （二段跳）
```

1. 往右走，经过 Threshold_02 时会看到一口爬不上去的竖井。
2. 跳过尖刺坑，在 Threshold_04 拿到二段跳。
3. 回到竖井，用二段跳爬上去，在长椅休息存档。
4. 打败 Boss（Mosskeeper），拿到冲刺。流程到此结束，冲刺暂时没有用处。

角色、敌人和 Boss 的外形都是 MDS 自带的占位图形。

| 按键 | 动作 |
|---|---|
| 方向键或 A / D | 移动 |
| Z 或空格 | 跳跃 |
| X | 攻击 |
| 上或 W | 互动（坐长椅、读石碑） |
| C | 冲刺（打败 Boss 后） |
| Tab / Esc | 地图 / 暂停 |

## 目录

| 位置 | 内容 |
|---|---|
| `game.tscn` | 游戏主场景（玩家、镜头、界面） |
| `world/main.mdsworld.json` | 世界地图，在编辑器顶部的 **MetDevSys** 标签页里编辑 |
| `rooms/` | 每个房间一个场景 |
| `tests/` | 自动测试 |
| `tools/build_world.gd` | 生成这 6 个房间的脚本 |
| `addons/MetroidvaniaDeveloperSystem/` | MDS 核心插件副本，不要直接修改 |
| `asset_packs/mossgrove/` | Mossgrove 素材包副本（MIT） |

以后新增的内容放在 `actors/`、`data/`、`ui/`、`art/`、`audio/`，用到时再建。

## 测试

在仓库根目录运行，把 `godot` 换成本机 Godot 可执行文件的路径：

```bash
godot --headless --path game --import
godot --headless --path game res://tests/test_main_route.tscn
```

测试会模拟按键打通整个流程，约 20 秒到 1 分钟，退出码 0 表示通过。它检查没有二段跳就爬不上竖井、尖刺坑不会让人掉出世界、能打败 Boss、读档后回到长椅。和玩家一样，爬竖井和打 Boss 各有最多 3 次机会。

> `build_world.gd` 发现世界文件已存在时会拒绝运行。加上 `-- --force` 会重新生成，并**丢失对这些房间、世界地图和 `game.tscn` 的修改**。

## 已知现象

运行时会出现 `Navigation region synchronization had … edge error(s)` 警告，来自敌人寻路用的导航网格，目前没有发现它影响敌人行动。

用 4.8 打开编辑器或执行 `--headless --import` 时，输出里会有约 41 条 `Attempting to parent and popup a dialog that already has a parent`。它在编辑器自动打开 `game.tscn` 时出现，关闭 MDS 插件也一样。目前没有发现它影响编辑器启动、导入或游戏运行，根本原因还没有查明。
