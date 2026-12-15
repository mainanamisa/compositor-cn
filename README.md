# Compositor 中文版（汉化版）

> **免责声明 / Disclaimer**：本项目为非官方汉化版，与上游作者无关。汉化版的问题请提到[本仓库的 Issues](../../issues)，不要去打扰上游。
>
> This is an **unofficial** Simplified Chinese localization of [robbietilton/Compositor](https://github.com/robbietilton/Compositor), not affiliated with the upstream author. The upstream project is developed by Robbie Tilton and licensed under MIT (see LICENSE).
>
> **下载安装**：见 [Releases](../../releases) 页面的 DMG，提供两个版本：
>
> | 版本 | 文件 | 说明 |
> | --- | --- | --- |
> | 纯汉化版 | `Compositor-1.9.3-CN-L10n.dmg` | 只翻译界面，功能与上游 v1.9.3 完全一致，适合想要「原版体验 + 中文」的用户 |
> | 个人修改版 | `Compositor-1.9.3-CN-Mod.dmg` | 汉化 + 下方「本分支新增功能」的全部内容（印刷尺寸、多格式导出、移除工具等） |
>
> 因为安装包没有 Apple 开发者签名/公证，首次打开需在「系统设置 › 隐私与安全性」里选择「仍要打开」。
>
> 本分支的差异：
> - 全部界面文字汉化（菜单、面板、弹窗、撤销动作名、PSD 导入报告等，术语对齐 Photoshop 中文版）
> - 项目文件（.comp）与 PSD 的存储格式保持英文不变，与上游完全互通
> - 移除了 Sparkle 自动更新（避免更新回英文版），改为启动页轻量更新提醒（每天最多一次只读查询本仓库 Releases，有新中文版时提示，不自动下载）
>
> 已同步上游 **v1.8.0 – v1.9.3**（2026-12）：设置改为分页窗口（通用/快捷键），通用页可选浅色外观、一键把 Compositor 接入 ChatGPT/Claude（MCP，默认询问、可关闭）；导入 16 位 PSD（位深保留）；「导出为」的 WebP 改用内置 libwebp 编码器（不再依赖系统编码器，100% 质量时无损；个人修改版此前的 WebP 导出已由上游实现取代）；画笔新增「钢笔」「铅笔」笔尖（画笔菜单选择，钢笔线条两端收尖、铅笔有纸纹叠色）；图层「填充」（Fill）作为图层效果并可从 PSD 读入图层效果；滤镜与色相/饱和度面板有独立撤销（⌘Z 逐步回退设置，与文档历史分开）；滤镜/调整面板数字字段支持方向键步进；污点修复与液化大幅提速；效果图层的面板操作合并为一步撤销；曲线 RGB 通道「复位全部」。
>
> <details><summary>v1.7.2 – v1.7.4 同步内容</summary>
>
> 影片图层——导入 MOV/MP4 后画布下方出现时间轴，可播放/拖动/静音，「抓取帧」把当前帧定格为图层，链接丢失可重新链接；画笔低硬度时边缘更柔和；影片播放保持色彩不失真、应用变形时自动栅格化、HDR 影片预览与暂停帧颜色一致。
>
> </details>
>
> <details><summary>v1.7.1 同步内容</summary>
>
> 已同步上游 **v1.7.1**（2026-11）：修复——在错位放置的蒙版上拖渐变时，画布上即时显示渐变效果，不再等回车提交才出现。
>
> </details>
>
> <details><summary>v1.6.15 – v1.7.0 同步内容</summary>
>
> 已同步上游 **v1.6.15 – v1.7.0**（2026-11）：隐藏剪贴组的基层会连同其上剪贴的图层一起隐藏/恢复显示（画布与导出一致）；点被剪贴图层的眼睛且基层隐藏时显示整组（同 Photoshop）；复制带剪贴图层的基层（菜单复制或 Option 拖动）会生成第二组剪贴关系；图层面板 Option 拖动必为复制、F 键切换全屏；变换/文字大小等数字字段回车即应用并交还键盘焦点；调整与滤镜面板的数字字段可用上下方向键按末位步进（Shift 为十倍）。
>
> </details>
>
> <details><summary>v1.6.14 同步内容</summary>
>
> 已同步上游 **v1.6.14**（2026-11）：修复——蒙版与图层错位放置时，涂抹蒙版不再在笔画上出现条纹（图块合成一张图一次进入预览，而不是逐块软边叠加）。
>
> </details>
>
> <details><summary>v1.6.13 同步内容</summary>
>
> 已同步上游 **v1.6.13**（2026-11）：「导出为」新增 PSD 导出（图层名、位置、不透明度、可见性、混合模式、编组、蒙版与剪贴全部保留，附拼合副本；文本与效果栅格化为像素，调整图层不导出并在面板中说明；16 位图层导出 16 位）、形状工具改进（新形状使用前景色或形状栏最近所选填充，不再沿用选中形状的填充；选中文件夹时新形状/文本/通过拷贝的图层直接进入文件夹顶部并在拖动时即时预览；隐藏图层或文件夹激活时拖动形状也会在实际落点预览）。
>
> </details>
>
> <details><summary>v1.6.8 – v1.6.12 同步内容</summary>
>
> 形状工具大升级（已画好的矩形/椭圆可直接改填充、内侧描边和圆角，直线可改颜色/线宽/虚线/端点，拖动实时显示描边）、移动工具 Option+方向键复制并微移图层（Shift 为 10 像素）、变换改为四角外拖动旋转并实时显示角度、拾色器字段回车即确认且输入即时改色、新建画布记住上次尺寸、图层面板拖动大改（拖动行半透明、落点指示线按深度缩进、文件夹尾部与剪贴组顶部的落点按高度区分）、剪贴组中间新建/粘贴的图层自动进组、选中文件夹粘贴放在文件夹上方、复制图层光标换成双箭头，另有多项修复。
>
> </details>
>
> <details><summary>v1.6.7 同步内容</summary>
>
> 画笔新增「抗锯齿」开关（关闭后画出铅笔般的硬像素边缘，硬度锁定 100%，橡皮同样生效）、画笔与污点修复工具栏去掉前景色色块、修复关闭「自然滚动」时 Option/Command + 滚轮缩放方向相反的问题。
>
> </details>
>
> <details><summary>v1.6.5 – v1.6.6 同步内容</summary>
>
> 描边效果各方向均匀（圆形描边不再对角变细）、缩放图层上超界绘制按显示尺寸绘制、GPU 笔画失败自动转 CPU、全新细滑块（按住变 Liquid Glass）、拾色器重做（新色叠旧色可点回、细色相条、取消/确定页脚与其他面板一致）、工具栏胶囊按钮禁用时变淡、图片作为文档打开后标签页名/导出/存储默认沿用原文件名位置格式、「导出为」记住上次格式（跨启动）且快捷键改为 ⌥⇧⌘S（⌥⇧⌘W 同样可用）取代「导出 JPEG」。
>
> </details>
>
> <details><summary>v1.6.4 同步内容</summary>
>
> 选区扩展/收缩/羽化改为共用一个像素数的图标按钮（羽化可累加，扩展/收缩保持尖角）、状态栏显示选区羽化值、工具栏按钮成组（翻转、选区修改各用一个胶囊组）、颜色色板统一为圆角方块细描边且重置/交换按钮移到色板下方、工具栏去掉 px 后缀改为中文标签、图层效果面板布局对齐其他面板。
>
> </details>
>
> <details><summary>v1.6.2 – v1.6.3 同步内容</summary>
>
> 新滤镜「减少杂色」（非局部均值算法、GPU 加速，含强度/保留细节/颜色噪点，也可作调整图层）、视图 › 显示 ›「距离」（拖放图层时显示到画布边缘和相邻图层的像素间距）、拖出选区/形状/线条时指针旁实时显示尺寸、图层面板底部的调整图层与滤镜图层分成两个菜单、调整图层面板移除「预览」勾选（改用图层眼睛图标）、色阶「重置」移到顶部、镜头效果图层平移缩放不再重算、体积光取色、修复魔棒重复点击后 ⌘D 失效等问题。
>
> </details>
>
> <details><summary>v1.6.0 – v1.6.1 同步内容</summary>
>
> 新滤镜「体积光」（雾气随距离变浓，基于深度模型，可提取深度为图层；模型约需首次使用时下载一次）、16-bit/HDR 图层经过 8-bit 编辑后仍保留位深、隐藏/显示·剪贴蒙版·数字键不透明度·位深转换支持多选图层批量操作、右键图层导出为裁剪后的 PNG、画选框时按空格移动选框、⌘H 隐藏选区蚂蚁线与参考线、状态栏显示选区尺寸、编辑面板停在画布旁上次的位置、绘制更快。
>
> </details>
>
> <details><summary>v1.5.11 – v1.5.12 同步内容</summary>
>
> 新滤镜「轮廓光」（最多 3 个彩色光源置于主体背后，各有角度/强度/宽度/收缩，辉光让光晕染包裹主体，发丝透光而杂乱背景不受影响）、棱镜新增「色散」滑块（设为 0 时重影清晰）、在镜头效果图层蒙版上涂抹不再使效果偏移变软、修复拾色器偶发卡住无法关闭、按住空格平移时抓手光标不再闪烁、抓手工具换用张开手掌图标。
>
> </details>
>
> <details><summary>v1.5.4 – v1.5.10 同步内容</summary>
>
> 画笔数位板压感、PDF 导入（每页一个图层，个人修改版此前自带的 PDF 导入已改用上游官方实现）、虚线/点线、字体列表可搜索、新滤镜「RGB 分离」「镜头效果」（变形光斑/星芒/薄雾/棱镜/焦外光斑）「锐化」、暗角/色调对比度/渐进模糊/泛光等可作调整图层且大幅提速、动图 GIF（导入后画布下方有帧时间轴，可播放/编辑/调速/导出动画 GIF）、「导出为」新增通道打包（RGBA 通道贴图）、图层面板可按名称搜索和按类型过滤、图层对齐与分布、裁剪支持自定义比例和 2.39:1、PSD 画板各自开标签页、非拉丁键盘布局快捷键可用、窗口太矮时工具栏变双列、图像/画布大小保持缩放。
>
> </details>
>
> <details><summary>v1.5.3 同步内容</summary>
>
> Camera Raw 预览 GPU 加速（拖滑块保持全分辨率）、直方图/示波器更快、矩形新增「平滑圆角」（60% squircle，与 Figma 的 iOS 设置一致）、形状控件精简（填充色板移到最前）、图层面板中键拖动滚动、缩放光标方向即时更新。
>
> </details>
>
> <details><summary>v1.5.2 同步内容</summary>
>
> Camera Raw「阴影」对齐 Photoshop 的暗部提亮、RAW 导入可直接进入 Camera Raw 滤镜、Camera Raw 每个分区可单独重置、键盘快捷键可清空/可为 CMYK 校样与色域警告设键/Delete 键可改/自定义快捷键更新后保留。
>
> </details>
>
> <details><summary>v1.5.1 / v1.5 同步内容</summary>
>
> 16 位图层（16-bit PNG/TIFF/HEIF/RAW 保留全部精度，右键菜单可在 8/16 位间转换）、HDR（可打开 EXR/.hdr 并保留高光）、CMYK 支持（显示 › CMYK 校样颜色与色域警告、JPEG/TIFF/PDF 可按 CMYK 导出、可打开 CMYK 的 PSD/JPEG/TIFF）、新滤镜「渐进模糊」（在画布上拖两个点）、导出 EXR 和 16 位 PNG、新建画布页可直接粘贴图片建画布、图片拖到标签栏任意位置即可开新项目、拖入的图层自动决定新项目的画布尺寸、新图标。
>
> </details>
>
> <details><summary>v1.4.10 / v1.4.9 同步内容</summary>
>
> 污点修复画笔和内容识别填充重写（多尺度 PatchMatch，边缘和纹理自然延续）、支持把整个文件夹拖入导入为图层、高斯模糊新增「保留透明」、RAW 显影新增降噪/镜头校正/高光恢复、支持佳能/索尼/富士相机的 HEIF 照片（.hif/.heif）、支持导入 WebP 图像、Camera Raw 滤镜全面重写对齐 Photoshop（白平衡/混色器/曲线/分级等）且预览提速最多 20 倍、图层效果和实时文字在调整画布/图像大小后保留、⌘ 或 ⌃ 加中键拖动缩放、新图标。
>
> </details>
>
> <details><summary>v1.4.8 同步内容</summary>
>
> 新增「文件 › 导出为…」（⇧⌥⌘W，PNG/JPEG/PDF，尺寸可调、实时预览，个人修改版在此基础上扩展了更多格式）、扫描线独立成滤镜（位移/平滑度/阈值/色彩分离/黑场等新参数）、导航器小地图（显示 › 导航器，300% 及以上缩放时出现）、在画布上选中的图层会在图层面板中自动显示、Camera Raw 的阴影/高光保持色调顺序。
>
> </details>
>
> <details><summary>v1.4.7 同步内容</summary>
>
> 「滤镜 › 上次滤镜」快捷键改为 ⌃⌘F（与 Photoshop 一致，⌘F 留给命令面板）、仅画布模式 F 键在菜单中显示且 Esc 可退出、窗口太窄时顶部工具条可横向滚动、抓手工具整段平移手型保持握住、图层面板底部按钮样式与重命名输入框改进、未保存对话框的「Don't Save」标记为红色破坏性按钮。
>
> </details>
>
> <details><summary>v1.4.6 同步内容</summary>
>
> 命令面板（⌘F，搜索全部菜单命令和工具）、仅画布模式（F，全屏黑底只看画布）、新建画布支持像素/英寸/厘米/毫米单位与 72/300 DPI、透明/白/黑背景一键切换、图像菜单新增「旋转画布 90°」、RAW 导入提速并加入防抖带噪点、内阴影/内发光/颜色叠加对半透明像素的表现对齐 Photoshop。
>
> </details>

## 本分支新增功能

- **印刷尺寸预设**：新建画布的预设菜单新增 A3 / A4 / A5 / A6 / B4 / B5 / 名片，按 300 DPI 印刷标准换算像素
- **多格式导出扩展**：在上游「文件 › 导出为…」（⇧⌥⌘W，带实时预览、尺寸缩放、文件大小预估）的基础上，格式从上游的 PNG/JPEG/WebP/TIFF/PDF/EXR 再增加 HEIC / GIF / BMP；质量滑块支持 JPEG/HEIC/WebP，PNG/HEIC/WebP/TIFF/PDF 保留透明
- **移除工具（K）**：对标 Photoshop 的移除工具——在不想要的内容上涂抹，松手后由本地 AI 模型（LaMa，Core ML 加速）按周围背景智能补全，结果写回图层、可 ⌘Z 撤销。模型约 200 MB，首次使用时从本仓库的 Releases 下载一次（带进度、断点续传和 SHA-256 校验），全程离线运行、不上传图像
- **撤销历史内存可调**：撤销记录保存在内存里，上限越高、能撤回的步骤越多（原版固定 256 MB，修大图时撤销几步就到头）。调整方法：打开「设置」（⌘,）→「撤销历史内存上限」，256 MB – 4 GB 可选，默认 1 GB；修大图觉得撤回不够用就调大
- **最近项目**：启动时的「新建画布」页下方显示最近做过的项目缩略图（来自项目自带的预览图），单击直接打开继续编辑，最多显示 6 个；右键可「在 Finder 中显示」。与菜单「文件 › 打开最近项目」共用同一份记录
- **工具栏分组**：左侧工具栏的同类工具合并为一格（16 格 → 13 格），如矩形/椭圆选框、自由/多边形套索、魔棒/对象选择、画笔/橡皮擦、污点修复/移除/仿制图章、液化/模糊/涂抹、抓手/缩放。**长按左键或右键点按**格子即可弹出同类工具列表切换工具；带分组的格子右下角有小三角标记，并记住每组上次使用的工具。快捷键保持不变

## 界面截图


![新建画布](docs/screenshots/01-新建画布.jpg) 

## 致谢与许可

- [Compositor](https://github.com/robbietilton/Compositor)（MIT）——上游项目，Robbie Tilton
- [swift-inpaint](https://github.com/arraypress/swift-inpaint)（MIT）——移除工具的 Core ML 推理代码（vendored，文件头保留原作者声明）
- [LaMa](https://github.com/advimman/lama)（Apache-2.0）——移除工具的图像修复模型；Release 中的 `LaMa.mlpackage.zip` 为其 Core ML 转换版（源自 [jerhoads/lama-coreml](https://huggingface.co/jerhoads/lama-coreml)）的再分发，Apache-2.0 许可证全文见 [LICENSE-APACHE](LICENSE-APACHE)
>
> 以下为上游原版 README。

---

# Compositor

Adobe Photoshop costs too much and tools like GIMP don’t feel familiar enough for me to stay in flow. That’s why I built Compositor.

The goal was to create a full-featured image editor that is completely free and open source. I used to use Photoshop for compositing and post-processing, so Compositor is built around that workflow - with the tools needed to create a pixel-perfect final image.

Because it’s open source, you can download the Xcode project and add, remove, or modify any feature to fit your workflow.

## Installation

### Download
Get Compositor from [robbietilton.com/compositor](https://robbietilton.com/compositor), or download the latest release directly from [GitHub Releases](https://github.com/robbietilton/Compositor/releases/latest).

### Homebrew

```sh
brew install --cask robbietilton-compositor
```

## Automation

AI apps that speak MCP, such as ChatGPT, Claude and Claude Code, can work in Compositor: turn on **Allow MCP control** in Settings and connect your app from there. See [docs/mcp.md](docs/mcp.md).

## Features

### Layers
- Layers and folders, with opacity and Photoshop's full set of blend modes in its order — a folder's opacity dims everything inside it
- Layer masks: paint, fill, invert, blur and feather them anywhere on the canvas, past the layer's own pixels; link or unlink them to transform a mask on its own
- Clipping masks and folder masks
- Adjustment layers: Hue/Saturation, Levels, Curves, Exposure, Gradient Map, Grain, Black & White, Color Balance, Invert, and filter layers: Gaussian Blur, Motion Blur, Progressive Blur, Sharpen, Reduce Noise, Noise, Vignette, Bloom / Glow, RGB Split, Lens Effects and Tonal Contrast
- Layer effects: Stroke, Drop Shadow, Color Overlay, Inner Shadow, Outer Glow, Inner Glow and Fill (fades the layer's pixels and keeps its effects, so a layer can be just its stroke), rendered on the GPU and editable at any time
- Merge Down, Merge Layers and Merge Group (⌘E)
- Duplicate, rename inline, reorder and nest by drag and drop; Option-drag to duplicate; a right-click menu in the Layers panel
- Copy and paste whole layers and folders (⌘C/⌘V with no selection), within a project or between projects, or drag them between projects

### Transform
- Non-destructive move, scale, rotate and flip — images keep their full resolution however small you make them
- Free distort (⌘-drag a handle), with Shift to lock to an axis
- Transform several layers, or a whole folder, together
- Snapping to canvas and layer edges and centers, with guides
- Distances (View › Show › Distances): pixel gaps to the canvas edges and nearby layers while moving a layer, and to the layer under the pointer with ⌘ held
- Exact values for position, size, scale and angle, stepped with the arrow keys
- Flip Layer and Flip Canvas, horizontal and vertical
- Align and Distribute layers to each other, the selection or the canvas, from the Move tool's bar or the Layer menu

### Selections
- Rectangle and Ellipse Marquee, Freehand and Polygonal Lasso, and the Magic tool — Wand selects by color, Object traces whatever you click (Tab switches)
- Select Subject, and Expand, Contract and Feather on any selection
- Add to and subtract from selections, move the outline, or move and duplicate the pixels inside
- Load a layer's pixels or a mask as a selection
- Content-Aware Fill, which can also extend an image past its edges

### Painting and retouching
- Brush with size, hardness, opacity and smoothing, in Paint or Erase mode (B and E), and Shift for straight lines
- Three brushes: Airbrush (soft, with hardness), Pen (smooth ink that tapers at its ends) and Pencil (graphite on the paper's grain, building up as you go over it)
- Pen pressure for the Brush's size and opacity, on a graphics tablet; the Pen and Pencil follow it on their own
- Spot Healing Brush (content-aware)
- Clone Stamp, aligned or not, sampling one layer or all of them
- Blur tool, on pixels or masks
- Gradient tool and Shape tool (rectangles, rounded rectangles, ellipses and lines), which stay editable rather than being rasterized
- Type tool (T): inline multiline editing in draggable, resizable paragraph boxes; font, size, color, alignment and spacing in the tool header; transform text and use it as a clipping mask
- Eyedropper and a full color picker

### Adjustments and filters
- Camera Raw filter: light, color, curves, color mixer, color grading, detail, optics and geometry, in a panel beside the canvas; each section resets to its defaults from its header
- Levels (with Auto), Curves, Hue/Saturation, Exposure, Gradient Map, Grain, Black & White, Color Balance and Invert
- Gaussian Blur and Motion Blur that spread past a layer's edges
- Sharpen, Reduce Noise, Add Noise, Vignette, Bloom / Glow, Dither, Scanlines, RGB Split, Lens Effects (anamorphic flare, starburst, mist, prism and bokeh in round, hexagon, oval or cat's-eye shapes), Tonal Contrast, Volumetric Light (fog that thickens with distance around the subject, lit by a light you place, with the photo's own lights glowing into it and optional beams), Rim Light (up to three colored lights behind the subject, with glow that wraps it into the light), Lens Correction and Remove Background
- Live previews, limited to the selection when there is one
- Undo and redo inside a filter's or Hue/Saturation's panel, for its settings, apart from the document's history
- Last Filter (⌃⌘F) runs the last filter again with the same settings

### Canvas and files
- Multiple projects in tabs
- Search Commands (⌘F): find every menu command and tool by name, as in Raycast or Obsidian, and run it with Return
- Toggle Fullscreen (F): the canvas alone on black over the whole screen, with every panel put away; F or Esc brings them back
- Rulers (⌘R), guides dragged from them, a layout grid with adjustable spacing and subdivisions, and Snap To for guides, grid, layers and document bounds
- Crop with snapping, ratios including 3:4 and 9:16, and Option for symmetric cropping; with a selection, the crop starts at it
- Canvas Size, Image Size and Trim
- The tool bar moves into two columns when the window is too short for one
- A Navigator minimap in the canvas's corner from 300% zoom: the whole document in small with a box around the view; click or drag to move there (View › Navigator)
- Sharp high-quality downsampling when zoomed out, and a pixel grid when zoomed in
- Import JPEG, PNG, HEIC, TIFF, WebP, SVG, PDF (every page its own layer, at 300 DPI or fitted to the canvas), animated GIF (one layer whose frames show in a strip under the canvas, to play, paint on, duplicate, delete and retime), camera RAW (with a develop step first) and Photoshop PSD and PSB (8-bit RGB; not CMYK). Each Photoshop artboard opens in a tab of its own; folders, masks, blend modes, layer effects (stroke, shadows, glows, color overlay and Fill), fill rectangles/ellipses, and simple horizontal text stay editable; other vectors and vertical text become pixels. A conversion report is shown before anything is applied.
- Large documents: the memory budget scales with your Mac, and a Photoshop file too big to open has its layers cropped to the canvas instead
- Export PNG (⇧⌘E) and Export As (⇧⌥⌘S, or ⇧⌥⌘W) for PNG, JPEG, WebP (lossy, or lossless at 100% quality), a one-page PDF at the print size or, with a GIF layer, an animated GIF, scaled if you like, with a live preview, JPEG quality and file size; Channel Pack in Export As packs layers into a PNG's red, green, blue and alpha for game textures, and RGB Split's Split to Layers turns a layer back into those four; right-click layers in the Layers panel to export each as its own PNG, trimmed to its pixels; Copy Merged
- Keep working while a project saves
- Photoshop-style keyboard shortcuts throughout, remappable in Edit > Keyboard Shortcuts
- Drag a number's label to scrub its value, as in Photoshop
- Automatic updates, signed and notarized

### Works with AI agents
- AI agents and scripts can build and edit projects directly: a `.comp` is a folder of PNG layers and a manifest, and an open project updates live as it's written. See [Writing Compositor projects](docs/writing-comp-files.md)

## Requirements

- macOS 26.0 or later on a Mac with Apple silicon
- Xcode 26 or later (to build from source)

## Translations

Compositor is English only for now, and translation pull requests aren't being accepted. It's maintained by one person, every new string would need translating from then on, and translations in languages I don't read can't be reviewed. I'll revisit this once the app settles; until then, please don't open localization PRs.

## Other platforms

Compositor is macOS only. These unofficial ports are made by others, not reviewed or supported by me, so please report issues to them:

- [CompositorWindows](https://github.com/Cengokill/CompositorWindows) by [@Cengokill](https://github.com/Cengokill): Windows
- [Composa](https://github.com/dvdstelt/Composa) by [@dvdstelt](https://github.com/dvdstelt): Windows and Linux
- [CompositorLX](https://github.com/ClaudiuJitea/compositorLX) by [@ClaudiuJitea](https://github.com/ClaudiuJitea): Linux

More are listed in [#23 (Windows)](https://github.com/robbietilton/Compositor/issues/23) and [#19 (Linux)](https://github.com/robbietilton/Compositor/issues/19).

## Building

Open `Compositor.xcodeproj` and run the **Compositor** scheme.

## Releasing

`scripts/release.sh` builds a Release version, signs it with Developer ID, notarizes and staples it, and packages it into `dist/Compositor-<version>.dmg`.

It needs, all kept outside this repository:

- a **Developer ID Application** certificate in the login keychain
- notarization credentials saved with `xcrun notarytool store-credentials "compositor-notary" …`
- [`create-dmg`](https://github.com/create-dmg/create-dmg) (`brew install create-dmg`)

## License

MIT — see [LICENSE](LICENSE).

Volumetric Light's depth model, DepthMini, is distilled from [Depth Anything V2 Small](https://github.com/DepthAnything/Depth-Anything-V2)
(Apache-2.0) and starts from torchvision's ImageNet-trained MobileNetV3 weights (BSD-3-Clause). It isn't in the app:
it's downloaded the first time Volumetric Light opens.
