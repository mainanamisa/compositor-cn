import SwiftUI

/// A RAW file holds more range than a layer can, so the choice of what to keep is made here rather
/// than assumed. The preview develops at screen size while the sliders move; the import then
/// develops the full frame once.
struct RawDevelopSheet: View {
    let session: EditorSession
    let url: URL
    @State private var settings: RawDevelopSettings
    @State private var preview: CGImage?
    @State private var working = true
    @State private var revision = 0

    init(session: EditorSession, url: URL, settings: RawDevelopSettings) {
        self.session = session
        self.url = url
        _settings = State(initialValue: settings)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("处理 “\(url.lastPathComponent)”")
                .font(.title2.bold())
                .modifier(PanelTitleColor())
                .lineLimit(1)
                .frame(width: 560, alignment: .leading)
                .help(url.lastPathComponent)
            ZStack {
                RoundedRectangle(cornerRadius: 6).fill(Color.black.opacity(0.35))
                if let preview {
                    Image(decorative: preview, scale: 1)
                        .resizable().aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                if session.rawImporting {
                    // Import pressed: the full frame takes a second or more to develop.
                    VStack(spacing: 8) {
                        ProgressView().controlSize(.regular)
                        Text("正在导入…").foregroundStyle(.secondary)
                    }
                    .padding(16).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                } else if working { ProgressView().controlSize(.small) }
            }
            .frame(width: 560, height: 340)

            Group {
                slider("曝光", value: $settings.exposure, range: -3...3, unit: " EV", precision: 2)
                slider("色温", value: $settings.temperature, range: 2000...12000, unit: " K", precision: 0)
                slider("色调", value: $settings.tint, range: -150...150, unit: "", precision: 0)
                slider("增强", value: $settings.boost, range: 0...1, unit: "", precision: 2)
                slider("降噪", value: $settings.noiseReduction, range: 0...1, unit: "", precision: 2)
                    .disabled(!settings.supportsNoiseReduction)
                    .help(settings.supportsNoiseReduction ? "平滑噪点，但会损失一些细节"
                                                          : "此相机不支持")
                HStack(spacing: 20) {
                    Toggle("镜头校正", isOn: $settings.lensCorrection)
                        .disabled(!settings.supportsLensCorrection)
                        .help(settings.supportsLensCorrection ? "消除镜头的畸变和暗角"
                                                              : "此文件没有镜头配置文件")
                    Toggle("高光恢复", isOn: $settings.highlightRecovery)
                        .disabled(!settings.supportsHighlightRecovery)
                        .help(settings.supportsHighlightRecovery ? "找回相机部分过曝区域的亮部细节"
                                                                 : "此相机不支持")
                }
                .padding(.leading, 120)

                HStack {
                    Button("重置") { settings.reset() }.disabled(settings.isAsShot)
                    Spacer()
                    Button("取消") { session.finishRawDevelop(nil) }.keyboardShortcut(.cancelAction)
                    // Imports, then opens the Camera Raw Filter on the new layer, as Photoshop opens a RAW in Camera Raw.
                    Button("Camera Raw…") { session.finishRawDevelop(settings, openingCameraRaw: true) }
                        .help("导入，然后打开 Camera Raw 滤镜")
                    Button("导入") { session.finishRawDevelop(settings) }.keyboardShortcut(.defaultAction)
                }
                .roundedControls()
            }
            .disabled(session.rawImporting)
        }
        .padding(24).fixedSize()
        .panelSurface()
        .toggleStyle(.checkbox)
        .interactiveDismissDisabled(session.rawImporting)
        .task(id: revision) { await refreshPreview() }
        .onChange(of: settings) { _, _ in revision += 1 }
    }

    /// Develops a screen-sized copy. `task(id:)` cancels the previous one, so dragging a slider
    /// doesn't queue up a frame per pixel moved.
    private func refreshPreview() async {
        // Just enough to coalesce a burst of slider changes; the render itself is nearly free once
        // the file's filter is warm (see RawImporter.Queue).
        if revision > 0 { try? await Task.sleep(for: .milliseconds(60)) }
        guard !Task.isCancelled else { return }
        working = true
        defer { working = false }
        let current = settings
        let file = url
        let image = await RawImporter.Queue.shared.develop(file, settings: current, limit: 800)
        guard !Task.isCancelled else { return }
        if let image { preview = image }
    }

    private func slider(_ title: String, value: Binding<Float>, range: ClosedRange<Float>,
                        unit: String, precision: Int) -> some View {
        HStack(spacing: 10) {
            Text(title).frame(width: 110, alignment: .leading)
            AppSlider(value: value, in: range).frame(width: 300)
            Text(String(format: "%.\(precision)f%@", value.wrappedValue, unit))
                .monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 80, alignment: .trailing)
        }
    }
}

extension View {
    func rawDevelopSheet(_ session: EditorSession) -> some View {
        sheet(isPresented: Binding(
            get: { session.showsRawDevelop },
            set: { if !$0 { session.finishRawDevelop(nil) } }
        )) {
            if let develop = session.rawDevelop {
                RawDevelopSheet(session: session, url: develop.url, settings: develop.settings)
            }
        }
    }
}
