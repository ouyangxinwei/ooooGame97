# 素材许可证审查

审查对象：MDS v3.7.0（`02dc749c1e4c12d92d2c8d401e7690fed3a422b4`）。审查日期：2026-12-26。

审查依据只有仓库里的许可证文件、README、生成脚本和代码。没有联系作者，也没有做图片反向搜索。本文件是整理记录，不是法律意见。

## 结论

- 需要处理的主要是 **Painted Parallax**：图片由 AI 生成，标记为 **NEEDS_REVIEW**，确认前不要用于正式商业发布。
- 仓库里没有找到 CC-BY、OFL、CC0 等其他许可证声明，也没有字体文件和独立音频文件。
- 其余素材按仓库声明是 MIT。MIT 允许商业使用、修改和再分发，但**必须保留版权声明和许可证全文**。

## 素材包

| | Mossgrove | Sunken Gardens | Painted Parallax |
|---|---|---|---|
| 目录 | `asset_packs/mossgrove` | `asset_packs/sunken_gardens` | `asset_packs/painted_parallax` |
| 来源 | 包内 `tools/` 的 Python 脚本生成；README 称是为本项目原创，没有描摹或复制任何游戏 | 包内 `tools/` 的 Python 脚本生成；README 称是为本项目原创 | README 称图片用 **Nano Banana（经 GravityWrite）** 生成，再抠图、缩小、转 WebP |
| 许可证 | MIT，包内有 LICENSE | MIT，包内有 LICENSE | README 称适用仓库的 MIT；**包内没有 LICENSE** |
| 商业使用 | 允许 | 允许 | **NEEDS_REVIEW** |
| 署名 | 须保留 MIT 声明 | 须保留 MIT 声明 | 按 MIT 须保留声明；生成服务有无额外要求未确认 |
| 修改和再分发 | 允许 | 允许 | **NEEDS_REVIEW** |
| 状态 | 声明清楚 | 声明清楚 | **NEEDS_REVIEW** |

游戏工程 `game/` 目前只使用 Mossgrove，没有带入 Painted Parallax。

### Painted Parallax 需要确认的事项

1. 作者生成图片时，GravityWrite 和底层模型的条款是否允许商业使用和再授权。
2. 作者能否以 MIT 授权这些图片。AI 生成内容能否受著作权保护，各地规定不同。
3. 画面是否与他人作品过于相似。
4. 发布平台对 AI 生成内容的披露要求。例如在 Steam 发布前，应查当时的规定。

建议：原型阶段可以用来搭关卡，但集中引用、方便替换；正式发布前换成自有或授权明确的美术。

## 素材包以外的资源

| 资源 | 位置 | 仓库内的授权依据 | 状态 |
|---|---|---|---|
| 插件图标和界面图片 | `addons/*/icons`、`addons/*/assets` | 仓库 MIT；没有逐个说明来源 | 按 MIT 使用 |
| 调色表和调色板 | `addons/MetroidvaniaDeveloperSystem/rendering/luts`、`palettes` | 仓库 MIT；`tools/srp/make_luts.py` 是相关生成脚本 | 按 MIT 使用 |
| 示例图块 | `examples/*/tiles` | 仓库 MIT；示例的构建脚本说明会生成它们 | 按 MIT 使用 |
| 测试视频 | `tests/cutscene_clip.ogv` | 仓库 MIT；**没有说明来源** | **NEEDS_REVIEW**，只用于测试，不要放进游戏 |
| 文档图片和 PDF | `docs/` | 仓库 MIT | 不放进游戏 |
| 渲染测试基准图 | `tests/gpu/golden` | 仓库 MIT；由测试渲染得到 | 不放进游戏 |
| 字体 | 无 | 不适用；界面文字用 Godot 默认字体和系统字体回退 | 正式发布若加入中文字体，要单独审查 |
| 音效、音乐 | 无独立音频文件 | 不适用 | 以后新增时单独审查 |

## 依赖和参考

| 名称 | 说明 | 事项 |
|---|---|---|
| Godot Engine | 运行所需，没有包含在仓库里 | 发布游戏时要附上 Godot 及其第三方组件的许可声明 |
| MetSys | 只有 MDS 的 MetSys 模式需要，没有包含在仓库里 | 我们用 Non-linear 模式，不需要；以后若安装要另查许可证 |
| numpy、scipy、Pillow | 只有重新生成素材时需要，没有包含在仓库里 | 不随游戏发布 |
| 《空洞骑士》《丝之歌》 | 官方文档说明部分特效参考了它们的场景 | 不要使用它们的名称、角色、美术或音乐；特效的外观在发布前最好再调整 |

## 正式发布前

- [ ] 替换 Painted Parallax，或取得书面确认
- [ ] 导出时排除 `tests/`、`docs/`、`examples/` 和没有使用的素材包
- [ ] 在游戏的致谢或许可页面附上 MDS 的 MIT 全文和 Godot 的许可声明
- [ ] 每加入一项新素材，就在本文件登记来源和许可证
