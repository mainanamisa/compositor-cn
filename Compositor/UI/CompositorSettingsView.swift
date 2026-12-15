import SwiftUI

struct CompositorSettingsView: View {
    private enum Page: String, CaseIterable {
        case general = "通用", shortcuts = "快捷键"

        var symbol: String {
            switch self {
            case .general: "gearshape"
            case .shortcuts: "keyboard"
            }
        }
    }

    @State private var page = Page.general

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(Page.allCases, id: \.self) { tab in
                    Button {
                        page = tab
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.symbol).font(.system(size: 20)).frame(height: 24)
                            Text(tab.rawValue)
                        }
                        .frame(width: 78, height: 52)
                        .foregroundStyle(page == tab ? .primary : .secondary)
                        .background(page == tab ? CompositorAppearance.ink.opacity(0.09) : .clear,
                                    in: .rect(cornerRadius: 8))
                        .contentShape(.rect(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.rawValue)
                    .accessibilityAddTraits(page == tab ? .isSelected : [])
                }
            }
            .padding(.vertical, 6)
            Divider()
            ZStack {
                GeneralSettings().opacity(page == .general ? 1 : 0).allowsHitTesting(page == .general)
                    .accessibilityHidden(page != .general)
                KeyboardShortcutsSettings(settings: .shared).opacity(page == .shortcuts ? 1 : 0)
                    .disabled(page != .shortcuts).allowsHitTesting(page == .shortcuts).accessibilityHidden(page != .shortcuts)
            }
        }
        .frame(width: 560, height: 580)
        .panelSurface()
        .panelTitle("设置")
        .toolbar(removing: .title)
        // The toolbar's glass blurred the header drawn under it.
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        .background(SettingsWindowMarker())
    }
}

struct SettingsWindowMarker: NSViewRepresentable {
    static let identifier = NSUserInterfaceItemIdentifier("compositorSettings")

    func makeNSView(context: Context) -> MarkerView { MarkerView() }
    func updateNSView(_ view: MarkerView, context: Context) {}

    final class MarkerView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.identifier = SettingsWindowMarker.identifier
            DispatchQueue.main.async { [weak self] in
                guard let window = self?.window else { return }
                PanelTitleBar.install(in: window, title: "设置", showsCloseButton: true)
            }
        }
    }
}

private struct GeneralSettings: View {
    @AppStorage(CompositorAppearance.defaultsKey) private var appearance = CompositorAppearance.dark
    @AppStorage(MCPAccess.defaultsKey) private var access = MCPAccess.undecided
    @AppStorage("historyRetainedMB") private var historyRetainedMB = 1024
    private let mcpDescription = "允许 AI 应用查看和编辑你打开的项目。"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("通用").font(.title2.weight(.semibold))
                SettingsCard {
                    HStack {
                        Text("外观").font(SettingsText.title)
                        Spacer()
                        CompositorSegmentedPicker("外观", selection: Binding(get: { appearance }, set: { option in
                            appearance = option
                            option.apply()
                        }), options: CompositorAppearance.allCases) { Text($0.rawValue) }
                        .fixedSize()
                    }
                }
                SettingsCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("撤销历史内存上限").font(SettingsText.title)
                            Spacer()
                            Picker("撤销历史内存上限", selection: $historyRetainedMB) {
                                Text("256 MB").tag(256)
                                Text("512 MB").tag(512)
                                Text("1 GB（推荐）").tag(1024)
                                Text("2 GB").tag(2048)
                                Text("4 GB").tag(4096)
                            }
                            .labelsHidden().fixedSize()
                        }
                        Text("撤销历史最多记录 100 步；历史占用的内存超过上限时，最旧的记录会被丢弃。图像越大，每步占的内存越多。修改即时生效。")
                            .font(SettingsText.note).foregroundStyle(.secondary)
                    }
                }
                SettingsCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("允许 MCP 控制").font(SettingsText.title)
                            Text(mcpDescription).font(SettingsText.note).foregroundStyle(.secondary)
                        }
                        .accessibilityHidden(true)
                        Spacer()
                        Toggle("允许 MCP 控制", isOn: Binding(get: { access == .allowed }, set: {
                            access = $0 ? .allowed : .denied
                        }))
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .labelsHidden()
                        .accessibilityHint(mcpDescription)
                    }
                    Divider()
                    Text("把 Compositor 添加到你的 AI 应用").font(SettingsText.note).foregroundStyle(.secondary)
                    // With MCP control off, no AI app can use Compositor: the rows are dimmed and show no connection,
                    // though what's connected is kept for when it's turned on again.
                    ForEach(MCPClient.allCases, id: \.self) { MCPClientRow(client: $0, allowed: access == .allowed) }
                        .disabled(access != .allowed)
                    if access != .allowed {
                        Text("打开「允许 MCP 控制」才能连接 AI 应用。").font(SettingsText.note).foregroundStyle(.secondary)
                    }
                    if let problem = MCPConnect.shared.problem {
                        Text(problem).font(SettingsText.note).foregroundStyle(.red)
                    }
                }
            }
            .padding(24)
        }
    }
}

/// The AI apps an MCP connection is set up in. ChatGPT and Claude connect from here (see MCPConnect); Claude Code takes
/// a line pasted into Terminal, which the sandboxed app can't run itself.
private enum MCPClient: String, CaseIterable {
    case chatGPT = "ChatGPT", claude = "Claude", claudeCode = "Claude Code"
}

private struct MCPClientRow: View {
    let client: MCPClient
    /// MCP control is on: off, a connected app shows no dot.
    var allowed = true
    @State private var connect = MCPConnect.shared
    @State private var copied = false

    private var claudeCodeSetup: String {
        "claude mcp add --scope user compositor -- '\(MCPConnect.helper.replacingOccurrences(of: "'", with: "'\\''"))'"
    }

    private var note: String {
        if !allowed {
            switch client {
            case .chatGPT: return "把 Compositor 添加到 ChatGPT。"
            case .claude: return "把 Compositor 作为扩展添加到 Claude。"
            case .claudeCode: return "粘贴到终端中运行。"
            }
        }
        switch client {
        case .chatGPT:
            if MCPConnect.installed(MCPConnect.chatGPTBundleIDs) == nil { return "这台 Mac 上没有安装 ChatGPT。" }
            if !connect.chatGPTConnected { return "把 Compositor 添加到 ChatGPT。" }
            return connect.chatGPTNeedsRestart ? "已连接。重启 ChatGPT 后开始使用。" : "已连接。在 ChatGPT 新对话中直接提出需求即可。"
        case .claude:
            if MCPConnect.installed([MCPConnect.claudeBundleID]) == nil { return "这台 Mac 上没有安装 Claude。" }
            if connect.claudeConnected { return "已连接。在 Claude 新对话中直接提出需求即可。" }
            if connect.claudeInstalled { return "已断开。要一并从 Claude 中移除，请用 Claude 的 设置 › 插件。" }
            return connect.claudeWaiting ? "在 Claude 中点击 Install 完成安装。" : "把 Compositor 作为扩展添加到 Claude。"
        case .claudeCode:
            return "粘贴到终端中运行。"
        }
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(client.rawValue).font(SettingsText.name)
                    if allowed, client == .chatGPT ? connect.chatGPTConnected : client == .claude && connect.claudeConnected {
                        Circle().fill(.green).frame(width: 6, height: 6).accessibilityLabel("已连接")
                    }
                }
                Text(note).font(SettingsText.note).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Group {
            switch client {
            case .chatGPT:
                if connect.chatGPTConnected {
                    Button("断开连接") { connect.disconnectChatGPT() }
                } else {
                    Button("连接") { connect.connectChatGPT() }
                        .disabled(MCPConnect.installed(MCPConnect.chatGPTBundleIDs) == nil)
                }
            case .claude:
                if connect.claudeConnected {
                    Button("断开连接") { connect.disconnectClaude() }
                } else {
                    Button(connect.claudeWaiting ? "再次打开" : "连接") { connect.connectClaude() }
                        .disabled(MCPConnect.installed([MCPConnect.claudeBundleID]) == nil)
                }
            case .claudeCode:
                Button(copied ? "已复制" : "复制配置") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(claudeCodeSetup, forType: .string)
                    copied = true
                    Task { try? await Task.sleep(for: .seconds(1.5)); copied = false }
                }
                .help(claudeCodeSetup)
            }
            }
            .controlSize(.small)
        }
        .onAppear { connect.refresh() }
        // Back from Claude or ChatGPT: see what changed there.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in connect.refresh() }
    }
}

/// The General page's three kinds of text: a card's title, an app's name under it, and every note in gray.
private enum SettingsText {
    static let title = Font.system(size: 13, weight: .semibold)
    static let name = Font.system(size: 13)
    static let note = Font.system(size: 11)
}

private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CompositorAppearance.ink.opacity(0.04),
                    in: RoundedRectangle(cornerRadius: 12))
    }
}
