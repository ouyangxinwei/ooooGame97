# ooooGame97

一款独立 2D 类银河战士恶魔城（Metroidvania）游戏，使用 Godot 4 开发。探索、能力解锁、回溯和 Boss 战的设计参考了《空洞骑士》，但不使用它的角色、美术、音乐和文本。

## 目前进度

开发早期。现在有一个 6 个房间、可以从头玩到尾的小流程：拿到二段跳，回头爬上之前上不去的竖井，在长椅存档，最后打败 Boss。角色、敌人和 Boss 暂时使用占位图形。

## 运行游戏

1. 安装 **Godot 4.8 标准版**。
2. 用 `git clone` 获取仓库。不要用 Download ZIP，压缩包会缺少部分文件。
3. 在 Godot 中导入 `game/project.godot`，按 **F5** 运行。

操作按键和流程说明见 [game/README.md](../game/README.md)。

## 仓库里有什么

| 位置 | 内容 |
|---|---|
| [game/](../game/) | **我们的游戏**，独立的 Godot 工程 |
| 根目录的其他大部分内容 | Metroidvania Developer System（MDS）插件及其示例，保持官方原样 |
| [PROJECT_README.md](../PROJECT_README.md) | 项目详细说明和开发方向 |
| [MDS_VERSION.md](../MDS_VERSION.md) | MDS 的版本、修改原则和升级方法 |

## 关于 MDS

[MDS](https://github.com/arunsrajan/MetroidvaniaDeveloperSystem) 是 Arun Soundararajan 开发的 Godot 4 编辑器插件，本项目用它制作地图、房间和战斗等内容。它不是本项目的作品，以 [MIT 许可证](../LICENSE)发布。插件的官方说明见根目录的 [README.md](../README.md)，素材授权见[素材授权记录](../THIRD_PARTY_LICENSES/ASSET_LICENSE_AUDIT.md)。
