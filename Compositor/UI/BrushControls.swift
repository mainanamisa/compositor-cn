import SwiftUI

struct BrushControls: View {
    @Bindable var session: EditorSession
    var body: some View {
        HStack(spacing: 12) {
            Text(session.tool == .remove ? "移除" : session.tool == .spotHealing ? "污点修复" : session.tool == .cloneStamp ? "仿制图章" : session.tool == .blur ? "涂抹" : session.brushMode == .erase ? "橡皮擦" : "画笔").font(ToolHeaderStyle.titleFont)
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    if session.tool == .brush {
                        CompositorSegmentedPicker("模式", selection: $session.brushMode,
                                                 options: BrushToolMode.allCases) {
                            Text($0.rawValue)
                        }.fixedSize()
                        .help("用前景色绘制 (B)，或擦除像素 (E)")
                        // After Paint and Erase, which Tab switches: the tip serves both.
                        Picker("画笔", selection: $session.brushKind) {
                            ForEach(BrushKind.allCases, id: \.self) { kind in
                                Label(kind.displayName, systemImage: kind.symbol).tag(kind)
                            }
                        }
                        .labelsHidden().pickerStyle(.menu).fixedSize()
                        .help("喷枪柔软，可用硬度调实；钢笔线条顺滑、两端收尖；铅笔像石墨一样在纸纹上叠色")
                    }
                    if session.tool == .blur {
                        CompositorSegmentedPicker("模式", selection: $session.blurMode,
                                                 options: BlurToolMode.allCases) {
                            Text($0.rawValue)
                        }.fixedSize()
                        .help("液化推移像素 · 模糊柔化 · 涂抹沿方向拖动颜色")
                    }
                    if session.tool == .spotHealing {
                        CompositorSegmentedPicker("类型", selection: $session.spotHealingMode,
                                                 options: SpotHealingMode.allCases) {
                            Text($0.rawValue)
                        }.fixedSize()
                        .accessibilityIdentifier("spotHealingType")
                    }
                    if session.tool == .cloneStamp {
                        Toggle("对齐", isOn: $session.cloneSettings.aligned)
                            .help("让取样源在笔画之间随画笔移动；关闭时每一笔都从取样点开始")
                        CompositorSegmentedPicker("取样", selection: $session.cloneSettings.sampleAllLayers,
                                                 options: [false, true]) {
                            $0 ? Text("所有图层") : Text("当前图层")
                        }.fixedSize()
                        .help("仅从当前图层拷贝，或按显示效果从所有可见图层拷贝")
                    }
                HStack(spacing: 6) {
                    Text("大小").scrubbable(sensitivity: 1.0, value: $session.brushSettings.diameter, range: 1...2000)
                    TextField("大小", value: Binding<Double>(get: { Double(session.brushSettings.diameter) },
                        set: { session.brushSettings.diameter = $0.isFinite ? CGFloat(min(2000, max(1, $0))) : 40 }),
                        format: .number.precision(.fractionLength(0)))
                    .frame(width: 48).textFieldStyle(.roundedBorder)
                    .arrowSteps(value: { Double(session.brushSettings.diameter) },
                                change: { session.brushSettings.diameter = CGFloat(min(2000, max(1, $0))) })
                    .onChange(of: session.brushSettings.diameter) { _, value in
                        session.brushSettings.diameter = value.isFinite ? min(2000, max(1, value)) : 40
                    }
                }
                // A pen's pressure, as Photoshop's buttons beside Size and Opacity: only once a tablet pen has
                // been used since the app opened.
                    if session.tool == .brush, session.brushKind == .airbrush, PenInput.shared.seen {
                        Toggle(isOn: $session.brushSettings.pressureSize) { Image(systemName: "pencil.tip.crop.circle") }
                            .toggleStyle(PenPressureToggleStyle())
                            .help("画笔压力控制大小：轻触画出更细的线条")
                            .accessibilityLabel("压力控制大小")
                    }
                    // A pencil is always hard, so Hardness has nothing to do with Anti-alias off. The Pen and Pencil
                    // have edges of their own.
                    if session.tool != .brush || session.brushKind == .airbrush {
                        Group {
                            Text("硬度").scrubbable(sensitivity: 0.01, value: $session.brushSettings.hardness, range: 0...1)
                            AppSlider(value: $session.brushSettings.hardness, in: 0...1).frame(width: 100)
                            TextField("硬度", value: Binding<Double>(get: { Double(session.brushSettings.hardness * 100) },
                                                                         set: { session.brushSettings.hardness = $0.isFinite ? CGFloat(min(1, max(0, $0 / 100))) : 1 }),
                                      format: .number.precision(.fractionLength(0)))
                            .frame(width: 42).textFieldStyle(.roundedBorder)
                            .arrowSteps(value: { Double(session.brushSettings.hardness * 100) },
                                        change: { session.brushSettings.hardness = CGFloat(min(1, max(0, $0 / 100))) })
                            .unitSuffix("%")
                        }
                        .disabled(session.tool == .brush && !session.brushSettings.antialiased)
                    }
                    Text(session.tool == .blur ? "强度" : "不透明度")
                        .scrubbable(sensitivity: 0.01, value: $session.brushSettings.opacity, range: 0.01...1)
                    AppSlider(value: $session.brushSettings.opacity, in: 0.01...1).frame(width: 100)
                    TextField("不透明度", value: Binding<Double>(get: { Double(session.brushSettings.opacity * 100) },
                                                                set: { session.brushSettings.opacity = $0.isFinite ? CGFloat(min(100, max(1, $0)) / 100) : 1 }),
                              format: .number.precision(.fractionLength(0)))
                    .frame(width: 42).textFieldStyle(.roundedBorder)
                    .arrowSteps(value: { Double(session.brushSettings.opacity * 100) },
                                change: { session.brushSettings.opacity = CGFloat(min(100, max(1, $0)) / 100) })
                    .help("按 1–9 设置 10–90%，按 0 设置 100%")
                    .unitSuffix("%")
                    if session.tool == .brush, session.brushKind == .airbrush, PenInput.shared.seen {
                        Toggle(isOn: $session.brushSettings.pressureOpacity) { Image(systemName: "pencil.tip.crop.circle") }
                            .toggleStyle(PenPressureToggleStyle())
                            .help("画笔压力控制不透明度：轻触画得更淡，最高为画笔的不透明度")
                            .accessibilityLabel("压力控制不透明度")
                    }
                    // Blur softens by a radius of its own, apart from how strongly it lays the softening down.
                    if session.tool == .blur, session.blurMode == .blur {
                        Text("半径").scrubbable(sensitivity: 0.1, value: $session.brushSettings.blurRadius, range: 0.5...50)
                        // The slider covers everyday radii; typing or scrubbing reaches up to 50.
                        AppSlider(value: Binding(get: { min(20, session.brushSettings.blurRadius) },
                                              set: { session.brushSettings.blurRadius = $0 }), in: 0.5...20).frame(width: 100)
                        TextField("半径", value: Binding<Double>(get: { Double(session.brushSettings.blurRadius) },
                                                                   set: { session.brushSettings.blurRadius = $0.isFinite ? CGFloat(min(50, max(0.5, $0))) : 5 }),
                                  format: .number.precision(.fractionLength(0...1)))
                        .frame(width: 42).textFieldStyle(.roundedBorder)
                        .arrowSteps(value: { Double(session.brushSettings.blurRadius) },
                                    change: { session.brushSettings.blurRadius = CGFloat(min(50, max(0.5, $0))) })
                        .help("模糊柔化的范围，以像素为单位")
                }
                // Paint and Erase only: healing, cloning and smearing have their own feel.
                if session.tool == .brush {
                    Text("平滑")
                        .scrubbable(sensitivity: 1, value: $session.brushSettings.smoothing, range: 0...100)
                    AppSlider(value: $session.brushSettings.smoothing, in: 0...100).frame(width: 100)
                    TextField("平滑", value: Binding<Double>(get: { Double(session.brushSettings.smoothing) },
                        set: { session.brushSettings.smoothing = $0.isFinite ? CGFloat(min(100, max(0, $0))) : 0 }),
                        format: .number.precision(.fractionLength(0)))
                        .frame(width: 42).textFieldStyle(.roundedBorder)
                        .arrowSteps(value: { Double(session.brushSettings.smoothing) },
                                    change: { session.brushSettings.smoothing = CGFloat(min(100, max(0, $0))) })
                        .help("画笔像被这样长的绳子牵着跟随指针，手抖也能画出平滑的线条")
                    }
                    if session.tool == .brush, session.brushKind == .airbrush {
                        Toggle("抗锯齿", isOn: $session.brushSettings.antialiased)
                            .help("边缘平滑；关闭后画出铅笔般的硬像素边缘")
                    }
                    if session.isMaskSelected {
                        Picker("绘制", selection: $session.maskPaintWhite) {
                            Text("黑色 · 隐藏").tag(false)
                            Text("白色 · 显示").tag(true)
                        }.frame(width: 180)
                    }
                    Spacer(minLength: 0)
                    if session.tool == .cloneStamp, session.cloneSource == nil {
                        Text("按住 Option 点按以设置取样源").foregroundStyle(.secondary)
                    }
                    if session.isMaskSelected { Text("蒙版").foregroundStyle(.secondary) }
                }
            }
            .scrollIndicators(.never)
        }
        .padding(.horizontal, 18).toolHeaderBar().releasesFocusOnCommit(session)
        .disabled(session.showsBusy)
    }
}

/// A pressure button: square, the height of the field beside it, which it sits close to.
private struct PenPressureToggleStyle: ToggleStyle {

    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
            configuration.label
                .foregroundStyle(configuration.isOn ? .white : .primary)
                .frame(width: 22, height: 22)
                .background(configuration.isOn ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.quaternary), in: shape)
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .padding(.leading, -6)
        .accessibilityAddTraits(configuration.isOn ? .isSelected : [])
    }
}

/// A rubber stamp for the tool rail (SF Symbols has none): round handle, neck, body, and pad.
struct CloneStampToolIcon: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            var stamp = Path()
            stamp.addEllipse(in: CGRect(x: w * 0.33, y: h * 0.02, width: w * 0.34, height: h * 0.30))
            stamp.addRect(CGRect(x: w * 0.43, y: h * 0.28, width: w * 0.14, height: h * 0.28))
            stamp.addRoundedRect(in: CGRect(x: w * 0.12, y: h * 0.54, width: w * 0.76, height: h * 0.22),
                                 cornerSize: CGSize(width: w * 0.08, height: w * 0.08))
            stamp.addRect(CGRect(x: w * 0.06, y: h * 0.82, width: w * 0.88, height: h * 0.12))
            context.fill(stamp, with: .foreground)
        }
        .accessibilityHidden(true)
    }
}
