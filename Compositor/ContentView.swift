import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    /// The Layers panel's width, remembered across launches.
    @AppStorage("layersPanelWidth") private var layersPanelWidth = 261.0
    @AppStorage("navigator.visible") private var showsNavigator = false
    @Bindable var session: EditorSession
    var applicationDelegate: CompositorApplicationDelegate? = nil
    @Environment(\.openWindow) private var openWindow
    @State private var canvasFrame: CGRect = .zero
    @State private var levelsPanel = FloatingPanelController(name: "levelsPanel", sharing: "editPanel")
    @State private var adjustmentPanel = FloatingPanelController(name: "adjustmentPanel", sharing: "editPanel")
    @State private var selectionAmountPanel = FloatingPanelController(name: "selectionAmountPanel", sharing: "editPanel")
    @State private var colorRangePanel = FloatingPanelController(name: "colorRangePanel", sharing: "editPanel")
    @State private var filterPanel = FloatingPanelController(name: "filterPanel", sharing: "editPanel")
    @State private var effectsPanel = FloatingPanelController(name: "effectsPanel", sharing: "editPanel")
    @State private var isDropTargeted = false
    /// The window's width, so the tab strip can use the toolbar's free space.
    @State private var windowWidth: CGFloat = 1180
    /// A layer dragged from this canvas's own tab has nowhere to go, so the canvas doesn't light up for it.
    private var acceptsDrop: Bool {
        guard let workspace = applicationDelegate?.workspace else { return true }
        return workspace.canReceiveDrag(into: workspace.current.id)
    }
    // Extracted from `body`: as one expression the type checker times out (Xcode 26.1).
    @ViewBuilder private var toolHeaders: some View {
        Group {
            if session.tool == .move {
                TransformInspector(session: session).id(session.activeLayerID)
                Divider()
            }
            if session.tool.isBrushTool {
                BrushControls(session: session)
                Divider()
            }
            if session.tool.isSelectionTool {
                LassoControls(session: session)
                Divider()
            }
            if session.tool == .gradient {
                GradientControls(session: session)
                Divider()
            }
            if session.tool == .type {
                TypeControls(session: session)
                Divider()
            }
            if session.tool == .shape {
                ShapeControls(session: session)
                Divider()
            }
            if session.tool == .eyedropper {
                HStack(spacing: 16) {
                    Text("吸管").font(ToolHeaderStyle.titleFont)
                    Toggle("取样环", isOn: $session.showsSampleRing).toggleStyle(.checkbox)
                    Spacer()
                }.padding(.horizontal, 18).toolHeaderBar()
                Divider()
            }
            if session.tool == .hand || session.tool == .zoom {
                NavigationToolHeader(session: session)
                Divider()
            }
            if session.tool == .crop {
                CropControls(session: session)
                Divider()
            }
            // No tool (A) keeps the header, so the canvas doesn't jump.
            if session.tool == .idle {
                HStack(spacing: 16) {
                    Text("请选择工具").font(ToolHeaderStyle.titleFont)
                    Spacer()
                }.padding(.horizontal, 18).toolHeaderBar()
                Divider()
            }
        }
    }

    @ViewBuilder private var editorStack: some View {
        VStack(spacing: 0) {
            if !session.canvasOnly { toolHeaders }
            HStack(spacing: 0) {
                if !session.canvasOnly {
                    ToolRail(session: session)
                    Divider()
                }
                VStack(spacing: 0) {
                    if session.showsRulers, session.document != nil, !session.canvasOnly {
                        HStack(spacing: 0) {
                            CanvasRulerCorner()
                            CanvasRulerView(session: session, axis: .horizontal)
                                .frame(height: CanvasRuler.thickness)
                        }
                    }
                    HStack(spacing: 0) {
                        if session.showsRulers, session.document != nil, !session.canvasOnly {
                            CanvasRulerView(session: session, axis: .vertical)
                                .frame(width: CanvasRuler.thickness)
                        }
                        ZStack {
                            EditorCanvas(session: session)
                            if session.document == nil { welcome }
                            if session.maskAloneLayer != nil || ((session.proofsColors || session.showsGamutWarning) && session.document != nil) {
                                // At the foot of the canvas, clear of the transform box's rotation handle.
                                VStack(spacing: 8) {
                                    if session.proofsColors { ProofBadge(session: session).fixedSize() }
                                    if session.showsGamutWarning { ProofBadge(session: session, gamut: true).fixedSize() }
                                    if let layer = session.maskAloneLayer { MaskAloneBadge(session: session, layer: layer).fixedSize() }
                                }
                                .padding(.bottom, 14)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                            }
                            if showsNavigator, !session.canvasOnly, session.viewport.zoom >= NavigatorMinimap.zoomShown {
                                NavigatorMinimap(session: session)
                                    .padding(12)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            }
                        }
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("editor")) } action: { canvasFrame = $0 }
                    }
                    if !session.canvasOnly, let layer = session.activeLayer, let movie = layer.movie {
                        Divider()
                        MovieTimeline(session: session, layer: layer, link: movie).id(layer.id)
                    }
                    if !session.canvasOnly,
                       let gifLayerID = session.gifTimelineLayerID,
                       session.activeLayerID == gifLayerID,
                       session.document?.layers.contains(where: { $0.id == gifLayerID }) == true,
                       !session.gifTimelineFrames.isEmpty {
                        Divider()
                        GIFTimeline(frames: session.gifTimelineFrames,
                                    selectedFrameIndex: session.gifTimelineSelectedFrameIndex,
                                    isPlaying: session.gifTimelineIsPlaying,
                                    canPlay: session.gifTimelineCanPlay,
                                    timing: session.gifTimelineTiming,
                                    canEditFrames: session.gifTimelineCanEditFrames,
                                    canEditTiming: session.gifTimelineCanEditTiming,
                                    onSelectFrame: { index in
                                        guard session.activeLayerID == gifLayerID else { return }
                                        await session.selectGIFTimelineFrame(index)
                                    },
                                    onTogglePlayback: { session.toggleGIFPlayback(for: gifLayerID) },
                                    onStopPlayback: { session.stopGIFPlayback(for: gifLayerID) },
                                    onChangeTiming: { session.setGIFFrameTiming($0, for: gifLayerID) },
                                    onDuplicateFrame: { await session.duplicateGIFFrame(at: $0, for: gifLayerID) },
                                    onDeleteFrame: { await session.deleteGIFFrames(at: [$0], for: gifLayerID) })
                            .id(gifLayerID)
                            .releasesFocusOnCommit(session)
                    }
                }
                if !session.canvasOnly {
                    PanelResizeEdge(width: $layersPanelWidth, range: LayersPanel.widths)
                    // Clamped: a width saved when the panel could go narrower is brought into range.
                    LayersPanel(session: session, width: min(LayersPanel.widths.upperBound, max(LayersPanel.widths.lowerBound, layersPanelWidth)))
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { session.layersPanelFrame = $0 }
                }
            }
            if !session.canvasOnly {
                Divider()
                // Keeps its own height however short the window gets; the tools scroll instead.
                statusBar.fixedSize(horizontal: false, vertical: true)
                    .modifier(WidthReader(width: $windowWidth))
            }
        }
    }

    // Split again for 1.1: the chain outgrew the type checker once more.
    @ViewBuilder private var editorChrome: some View {
        editorStack
        .background(CompositorAppearance.editorBackground)
        .background {
            if let applicationDelegate, applicationDelegate.projects.workspace == nil {
                ProjectWindowBridge(controller: applicationDelegate.projects).frame(width: 0, height: 0)
            }
        }
        .frame(minWidth: 800, minHeight: 520)
        .coordinateSpace(name: "editor")
        .onDrop(of: [UTType.fileURL.identifier, UTType.image.identifier, ProjectWorkspace.layerType],
                delegate: EditorDropDelegate(session: session, targeted: $isDropTargeted) { providers, location in
            guard session.levels == nil, !session.isProjectBusy, !session.showsNewDocument, !session.showsImporter, session.renamingLayerID == nil else { return false }
            let point: CGPoint?
            if let document = session.document, canvasFrame.contains(location) {
                point = session.viewport.documentPoint(
                    from: CGPoint(x: location.x - canvasFrame.minX, y: location.y - canvasFrame.minY),
                    documentSize: document.size)
            } else { point = nil }
            if let workspace = applicationDelegate?.workspace {
                let destination = workspace.current.id
                guard workspace.canSwitch, workspace.canReceiveDrag(into: destination) else { return false }
                Task { await workspace.receiveProviders(providers, into: destination, at: point) }
            } else {
                Task { await ImageFileDrop.importProviders(providers, into: session, at: point) }
            }
            return true
        })
        .overlay {
            if isDropTargeted, acceptsDrop {
                RoundedRectangle(cornerRadius: 8).strokeBorder(Color.accentColor, lineWidth: 3)
                    .frame(width: max(0, canvasFrame.width - 6), height: max(0, canvasFrame.height - 6))
                    .position(x: canvasFrame.midX, y: canvasFrame.midY)
                    .allowsHitTesting(false)
            }
        }
        .onAppear { applicationDelegate?.showEditor = { openWindow(id: "editor") } }
        // Canvas Only (F): the canvas runs up under where the title bar was, so no gray strip is left across the top.
        // The toolbar itself is hidden and shown by the window (see `toggleCanvasOnly`), which lays its buttons out
        // again properly; hidden here instead, it came back with the tabs over the window buttons.
        .ignoresSafeArea(.container, edges: session.canvasOnly ? .top : [])
        .navigationTitle(session.projectURL?.deletingPathExtension().lastPathComponent ?? "未命名")
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button { requestNewCanvas() } label: {
                    Image(systemName: "plus")
                }
                    .buttonStyle(EditorToolbarPillStyle(circular: true))
                    .accessibilityLabel("新建画布")
                    .help("新建画布 (⌘N)").accessibilityIdentifier("newCanvasToolbar")
                    .disabled(session.isImporting || session.showsBusy || session.levels != nil)
                    .modifier(NewProjectDropTarget(workspace: applicationDelegate?.workspace))
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarSpacer(.fixed, placement: .navigation)
            if let workspace = applicationDelegate?.workspace {
                ToolbarItem(placement: .navigation) {
                    ProjectTabStrip(workspace: workspace)
                        // As wide as the toolbar allows: the window less the traffic lights and New button before it
                        // and the zoom controls after it. Bounded, so adding tabs never pushes those aside; the
                        // strip scrolls instead.
                        .frame(width: max(200, windowWidth - 352), height: 34, alignment: .center)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            // Absorb all remaining navigation-toolbar width before the zoom controls.
            // Without this spacer, the growing tab strip pushes the primary actions left.
            ToolbarSpacer(.flexible, placement: .navigation)
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 6) {
                    Button("适应") { session.fit() }
                        .help("使画布适应窗口 (⌘0)").accessibilityIdentifier("fitCanvas")
                    Button { session.zoom(to: 1) } label: {
                        Text("100%").padding(.horizontal, 8)
                    }
                        .help("实际像素 (⌘1)").accessibilityIdentifier("actualPixels")
                    Button { session.zoomKeyboard(by: 1) } label: {
                        Image(systemName: "plus.magnifyingglass")
                    }
                    .help("放大 (⌘+)").accessibilityLabel("放大")
                    Button { session.zoomKeyboard(by: -1) } label: {
                        Image(systemName: "minus.magnifyingglass")
                    }
                    .help("缩小 (⌘−)").accessibilityLabel("缩小")
                }
                .buttonStyle(EditorToolbarPillStyle())
                .disabled(session.document == nil)
            }
            .sharedBackgroundVisibility(.hidden)
        }
    }

    var body: some View {
        editorChrome
        .onChange(of: session.levels == nil) { _, closed in
            if closed { levelsPanel.close() }
            else {
                levelsPanel.onClose = { session.cancelLevels() }
                levelsPanel.show(title: "色阶", content: LevelsSheet(session: session))
            }
        }
        .onChange(of: session.colorRange == nil) { _, closed in
            if closed { colorRangePanel.close() }
            else {
                colorRangePanel.onClose = { session.cancelColorRange() }
                colorRangePanel.show(title: "色彩范围", content: ColorRangeSheet(session: session))
            }
        }
        .onChange(of: session.hueSaturation == nil) { _, closed in
            if closed { adjustmentPanel.close() }
            else {
                adjustmentPanel.onClose = { session.cancelHueSaturation() }
                adjustmentPanel.show(title: "色相/饱和度", content: HueSaturationSheet(session: session))
            }
        }
        .onChange(of: session.effectsEditing) { _, selection in
            if let selection {
                effectsPanel.onClose = { session.finishEffectsEditing(commit: false) }
                effectsPanel.show(title: selection.kind.displayName, content: EffectsSheet(session: session, kind: selection.kind))
            } else { effectsPanel.close() }
        }
        .onChange(of: session.document?.layers) { _, layers in
            if let editing = session.effectsEditing,
               layers?.first(where: { $0.id == editing.layerID })?.effects?.contains(editing.kind) != true {
                if let picker = session.colorPicker, case .effect = picker.target { session.closeColorPicker(commit: false) }
                session.effectsEditing = nil
                session.effectsEditingOriginal = nil
            }
        }
        .onChange(of: session.selectionAmountOperation) { _, operation in
            if let operation {
                selectionAmountPanel.onClose = { session.selectionAmountOperation = nil }
                selectionAmountPanel.show(title: operation.displayName + "选区",
                    content: SelectionAmountSheet(session: session, operation: operation))
            } else { selectionAmountPanel.close() }
        }
        // Last Filter applies without the panel.
        .onChange(of: session.filterEdit == nil || session.filterEdit?.repeating == true) { _, closed in
            if closed { filterPanel.close() }
            else {
                filterPanel.onClose = { session.cancelFilter() }
                let placement: FloatingPanelPlacement = session.filterEdit?.kind == .cameraRaw ? .dockedToMainWindowRight : .automatic
                filterPanel.show(title: session.filterEdit?.kind.displayName ?? "滤镜", content: FilterSheet(session: session),
                                 placement: placement)
            }
        }
        .onChange(of: session.document == nil) { _, empty in
            if !empty { session.canvasFocusRequest += 1 }
        }
        // A folder brings in the images directly inside it.
        .fileImporter(isPresented: $session.showsImporter,
                      allowedContentTypes: UTType.importableImages + [.quickTimeMovie, .mpeg4Movie, .folder], allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): Task { await session.importImages(urls) }
            case .failure(let error):
                if (error as NSError).code != NSUserCancelledError { session.importError = error.localizedDescription }
            }
        }
        .alert("导入未能完成", isPresented: Binding(
            get: { session.importError != nil }, set: { if !$0 { session.importError = nil } })) {
                // No buttons: SwiftUI's own single OK, which clears the error through the binding. A button of ours got a
                // second OK beside it.
            } message: { Text(session.importError ?? "") }
        .alert("无法绘画", isPresented: Binding(get: { session.brushError != nil },
            set: { if !$0 { session.brushError = nil } })) {
            } message: { Text(session.brushError ?? "") }
        .alert("无法裁剪", isPresented: Binding(get: { session.cropError != nil },
            set: { if !$0 { session.cropError = nil } })) {
            } message: { Text(session.cropError ?? "") }
    }
    private func requestNewCanvas() {
        if let applicationDelegate { Task { await applicationDelegate.projects.newCanvas() } }
        else { session.clearProject() }
    }
    private var welcome: some View {
        NewCanvasSheet(session: session,
            onOpen: { Task { await applicationDelegate?.projects.open() } })
    }
    private var statusBar: some View {
        HStack(spacing: 16) {
            if let document = session.document {
                Text(session.viewport.zoom, format: .percent.precision(.fractionLength(0...1)))
                    .frame(width: 62, alignment: .leading).accessibilityIdentifier("zoomStatus")
                Text("\(document.width) × \(document.height) px").accessibilityIdentifier("canvasDimensions")
                if let draft = session.shapeDraft, let size = session.dragOutSize {
                    Text("\(draft.kind == .line ? "线条" : "形状") \(size.text)").accessibilityIdentifier("shapeDimensions")
                } else if let size = session.selectionSize {
                    Text("选区 \(size.width) × \(size.height) px" + (session.selectionFeather.map { " · 羽化 \($0) px" } ?? ""))
                        .accessibilityIdentifier("selectionDimensions")
                }
                Text("sRGB · 透明")
            } else { Text("就绪") }
            Spacer()
            if session.showsBusy {
                ProgressView().controlSize(.mini)
                Text("正在处理…")
            } else if session.isImporting {
                ProgressView().controlSize(.mini)
                Text("正在导入图像…")
            } else {
                Text(session.tool == .marquee ? (session.marqueeKind == .ellipse ? "拖出椭圆选区 · Shift 添加 · Option 减去 · 拖动中再按 Shift 为正圆 · 在选区内拖动可移动 · Delete 清除 · ⌘D 取消选择" : "拖出矩形选区 · Shift 添加 · Option 减去 · 拖动中再按 Shift 为正方形 · 在选区内拖动可移动 · ⌘拖动移动像素 · Delete 清除 · ⌘D 取消选择") : session.tool == .wand ? (session.wandMode == .object ? "单击对象以选中其轮廓 · Tab 切换魔棒 · Shift 添加 · Option 减去 · 在选区内拖动可移动 · ⌘拖动移动像素 · Delete 清除 · ⌘D 取消选择" : "单击以选中相近颜色 · Tab 切换对象选择 · Shift 添加 · Option 减去 · 在选区内拖动可移动 · ⌘拖动移动像素 · Delete 清除 · ⌘D 取消选择") : session.tool == .lasso ? (session.lassoKind == .freehand ? "拖动以创建选区 · 在选区内拖动可移动 · Shift 添加 · Option 减去 · Delete 清除 · ⌥⌫/⌘⌫ 填充 · ⌘D 取消选择" : "单击放置顶点 · 单击起点、双击或按 Enter 闭合 · Delete 删除顶点 · Escape 取消") : session.tool == .brush ? (session.brushMode == .erase ? "拖动以擦除" : "拖动以绘画") + " · [ ] 调整大小 · Shift-[ ] 调整硬度 · 1–0 不透明度 · Escape 取消 · 空格键平移" : session.tool == .blur ? (session.blurMode == .blur ? "拖动以柔化" : session.blurMode == .smudge ? "拖动以涂抹" : "拖动以推移像素") + " · [ ] 调整大小 · Shift-[ ] 调整硬度 · 1–0 强度 · 空格键平移" : session.tool == .cloneStamp ? "Option-单击设置取样源 · 拖动以仿制 · [ ] 调整大小 · Shift-[ ] 调整硬度 · 1–0 不透明度 · 空格键平移" : session.tool == .spotHealing ? "在瑕疵上拖动以修复 · [ ] 调整大小 · Shift-[ ] 调整硬度 · Escape 取消 · 空格键平移" : session.tool == .type ? "拖出文本框 · 单击文字进行编辑 · 拖动文本框手柄调整大小 · ⌘Return 完成 · Escape 取消" : session.tool == .shape ? "拖动以在新图层上绘制形状 · Shift \(session.shapeKind == .line ? "45°" : session.shapeKind == .rectangle ? "正方形" : "正圆") · Option 从中心绘制 · Shift-U 或 Tab 切换下一个形状 · Escape 取消 · 空格键平移" : session.tool == .gradient ? "拖动以绘制 · 拖动端点调整 · Shift 45° · 1–0 不透明度 · Enter 应用 · Escape 取消" : session.tool == .crop ? "拖动以裁剪 · Enter 应用 · Escape 取消 · 空格键平移" : session.tool == .move ? "拖动以移动 · 拖动手柄调整大小 · 拖动圆环旋转 · 1–0 图层不透明度 · 空格键平移" : session.tool == .hand ? "拖动以平移 · 双指捏合缩放" : session.tool == .idle ? "未选择工具 · 按工具对应的按键选择工具 · 空格键平移" : "单击放大 · Option-单击缩小 · 左右拖动平滑缩放 · 空格键平移")
            }
        }
        .font(.system(size: 11).monospacedDigit()).foregroundStyle(.secondary)
        .padding(.horizontal, 18).frame(height: 30)
        .accessibilityElement(children: .contain)
    }
}

/// A panel's divider that resizes the panel to its right: drag left to widen, right to narrow, within `range`.
private struct PanelResizeEdge: View {
    @Binding var width: Double
    let range: ClosedRange<Double>
    @State private var startWidth: Double?

    var body: some View {
        Divider().overlay {
            Color.clear.frame(width: 8).contentShape(Rectangle())
                .pointerStyle(.columnResize)
                .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { value in
                        let start = startWidth ?? width
                        startWidth = start
                        width = min(range.upperBound, max(range.lowerBound, (start - value.translation.width).rounded()))
                    }
                    .onEnded { _ in startWidth = nil })
                .help("拖动以调整面板宽度")
        }
    }
}

extension View {
    /// Bordered buttons and pop-up menus drawn as capsules throughout the app. Borderless and plain buttons (the tool
    /// rail, the Layers panel footer) have no border to shape, so they're unaffected.
    func roundedControls() -> some View { buttonBorderShape(.capsule) }
}

extension View {
    /// Return or Escape in a property field gives up its focus and hands it back to the canvas, so a tool's key
    /// works straight away instead of typing into the field.
    func releasesFocusOnCommit(_ session: EditorSession) -> some View {
        onSubmit { session.canvasFocusRequest += 1 }
            .onExitCommand { session.canvasFocusRequest += 1 }
    }
}

/// What a field's key monitor reads. The monitor outlives the view value that installed it, so reading the value
/// and applying the step go through here, refreshed on every redraw.
@MainActor final class ArrowStepper {
    var editing = false
    var value: () -> Double = { 0 }
    var change: (Double) -> Void = { _ in }
    private var monitor: Any?

    /// Takes Up and Down while the field holds focus: one step, or ten with Shift.
    func listen(step: Double) {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // Only while a field really is being edited: a field left behind (its tool bar swapped out, say) must not
            // keep taking Up and Down from the canvas, where they nudge the layer.
            guard let self, self.editing, event.keyCode == 126 || event.keyCode == 125,
                  NSApp.keyWindow?.firstResponder is NSTextView else { return event }
            let amount = step * (event.modifierFlags.contains(.shift) ? 10 : 1)
            self.change(self.value() + (event.keyCode == 126 ? amount : -amount))
            return nil
        }
    }
    func stopListening() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        editing = false
    }
    deinit {
        if let monitor { NSEvent.removeMonitor(monitor) }
    }
}

/// Up and Down nudge the value in a focused property field, Shift by ten times as much — a text field takes the
/// arrow keys for its insertion point, so they are caught while it holds focus.
private struct ArrowStepping: ViewModifier {
    let step: Double
    let value: () -> Double
    let change: (Double) -> Void
    @FocusState private var focused: Bool
    @State private var stepper = ArrowStepper()
    func body(content: Content) -> some View {
        content
            .focused($focused)
            .onChange(of: focused) { _, editing in
                stepper.editing = editing
                editing ? stepper.listen(step: step) : stepper.stopListening()
            }
            .onDisappear { stepper.stopListening() }
            .onAppear { refresh() }
            .onChange(of: value()) { _, _ in refresh() }
    }
    private func refresh() {
        stepper.value = value
        stepper.change = change
    }
}

enum ArrowStep {
    /// What Up and Down add in a field over `range`: 1, unless that would cross a narrow range in a few presses
    /// (Gamma, an offset), then a tenth or a hundredth.
    static func step(in range: ClosedRange<Double>) -> Double {
        let span = range.upperBound - range.lowerBound
        return span >= 10 ? 1 : span > 1 ? 0.1 : 0.01
    }
}

extension View {
    /// Up and Down step this field's value; each field's own binding keeps it in range.
    func arrowSteps(_ step: Double = 1, value: @escaping () -> Double, change: @escaping (Double) -> Void) -> some View {
        modifier(ArrowStepping(step: step, value: value, change: change))
    }
    /// The same, for a field that already owns its focus: it says when it is being edited.
    func arrowSteps(_ step: Double = 1, editing: Bool, stepper: ArrowStepper,
                    value: @escaping () -> Double, change: @escaping (Double) -> Void) -> some View {
        onAppear { stepper.value = value; stepper.change = change }
            .onChange(of: value()) { _, _ in stepper.value = value; stepper.change = change }
            .onChange(of: editing) { _, active in
                stepper.editing = active
                stepper.value = value
                stepper.change = change
                active ? stepper.listen(step: step) : stepper.stopListening()
            }
            .onDisappear { stepper.stopListening() }
    }
}

/// Reports the width it is laid out at. Kept out of the editor's body, whose type-checking is already near its limit.
private struct WidthReader: ViewModifier {
    @Binding var width: CGFloat
    func body(content: Content) -> some View {
        content.onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

/// Files, images and layers dropped on the editor. A layer drag over the Layers panel's list or its blend and opacity
/// controls is the list's own: those take it themselves, and in any sliver between them the editor leaves it alone,
/// rather than flashing the "+" of a copy into this document for a frame.
private struct EditorDropDelegate: DropDelegate {
    let session: EditorSession
    @Binding var targeted: Bool
    let perform: ([NSItemProvider], CGPoint) -> Bool
    private func isListDrag(_ info: DropInfo) -> Bool {
        guard info.hasItemsConforming(to: [ProjectWorkspace.layerType]), !session.layersPanelFrame.isEmpty,
              let window = NSApp.windows.first(where: { $0.isVisible && $0.frame.contains(NSEvent.mouseLocation) }),
              let content = window.contentView else { return false }
        let inWindow = window.convertPoint(fromScreen: NSEvent.mouseLocation)
        let point = CGPoint(x: inWindow.x, y: content.bounds.height - inWindow.y)
        // Within the panel, from the controls' top edge down; above them a drag is free to copy elsewhere.
        let top = session.layerControlsFrame.isEmpty ? session.layersPanelFrame.minY : session.layerControlsFrame.minY
        return session.layersPanelFrame.contains(point) && point.y >= top
    }
    func validateDrop(info: DropInfo) -> Bool { !isListDrag(info) }
    func dropEntered(info: DropInfo) { targeted = !isListDrag(info) }
    func dropExited(info: DropInfo) { targeted = false }
    func dropUpdated(info: DropInfo) -> DropProposal? {
        targeted = !isListDrag(info)
        return isListDrag(info) ? DropProposal(operation: .cancel) : nil
    }
    func performDrop(info: DropInfo) -> Bool {
        targeted = false
        guard !isListDrag(info) else { return false }
        return perform(info.itemProviders(for: [UTType.fileURL.identifier, UTType.image.identifier, ProjectWorkspace.layerType]), info.location)
    }
}
