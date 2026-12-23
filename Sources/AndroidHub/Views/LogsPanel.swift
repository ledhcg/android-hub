import AdbKit
import SwiftUI

struct LogsPanel: View {
    @StateObject private var model: LogsModel
    @State private var autoScroll = true

    init(serial: String, client: AdbClient) {
        _model = StateObject(wrappedValue: LogsModel(serial: serial, client: client))
    }

    var body: some View {
        VStack(spacing: 0) {
            ErrorBanner(message: model.error)
            HStack {
                TextField("Search log", text: $model.filter.text).textFieldStyle(GraphiteField()).accessibilityLabel("Search log")
                GraphiteChoice("Level", display: String(model.filter.minimumLevel.rawValue), selection: $model.filter.minimumLevel) {
                    ForEach(LogLevel.allCases.filter { $0 != .silent }, id: \.self) { Text(String($0.rawValue)).tag($0) }
                }.fixedSize().help("Minimum log level")
            }
            .buttonStyle(GraphiteButtonStyle(kind: .icon))
            .padding(.horizontal, Space.md).padding(.vertical, Space.sm)
            HStack(spacing: Space.sm) {
                TextField("Tag", text: $model.filter.tag).textFieldStyle(GraphiteField()).frame(maxWidth: 110).accessibilityLabel("Tag filter")
                Button { model.togglePause() } label: { HubIcon(model.isPaused ? .play : .pause).frame(minWidth: 24, minHeight: 24) }.help(model.isPaused ? "Resume" : "Pause").accessibilityLabel(model.isPaused ? "Resume log" : "Pause log")
                Button { model.clear() } label: { HubIcon(.trash).frame(minWidth: 24, minHeight: 24) }.help("Clear Log").accessibilityLabel("Clear log")
                Button { save() } label: { HubIcon(.download).frame(minWidth: 24, minHeight: 24) }.help("Save displayed log").accessibilityLabel("Save displayed log")
                Toggle("Auto-Scroll", isOn: $autoScroll).toggleStyle(GraphiteSwitch()).fixedSize()
                Spacer()
                Text("\(model.visible.count)").font(TypeRole.caption.monospacedDigit()).foregroundStyle(.secondary)
            }
            .buttonStyle(GraphiteButtonStyle(kind: .icon))
            .padding(.horizontal, Space.md).padding(.bottom, Space.sm).controlSize(.small)
            ScrollViewReader { proxy in
                List(model.visible.suffix(1500)) { entry in
                    Text(attributed(entry)).font(TypeRole.mono).textSelection(.enabled).id(entry.id)
                        .listRowSeparator(.hidden).listRowInsets(EdgeInsets(top: Space.xs, leading: Space.md, bottom: Space.xs, trailing: Space.md))
                }
                .listStyle(.plain).scrollContentBackground(.hidden)
                .overlay {
                    if model.visible.isEmpty {
                        StatusMessage(symbol: .logs, title: "No Log Entries", message: model.isPaused ? "Logging is paused. Resume to see new entries." : "Waiting for log output, or no entries match the current filters.")
                    }
                }
                .onChange(of: model.visible.last?.id) { _, id in
                    if autoScroll, let id { proxy.scrollTo(id, anchor: .bottom) }
                }
            }
        }
        .toggleStyle(GraphiteSwitch())
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }

    private func attributed(_ entry: LogEntry) -> AttributedString {
        var text = AttributedString("\(entry.timestamp.suffix(12)) \(entry.level.rawValue) \(entry.tag): \(entry.message)")
        switch entry.level {
        case .error, .fatal: text.foregroundColor = Surface.error
        case .warning: text.foregroundColor = Surface.warning
        case .debug, .verbose: text.foregroundColor = Surface.muted
        default: break
        }
        return text
    }

    private func save() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "logcat-\(model.serial).txt"
        if panel.runModal() == .OK, let url = panel.url {
            try? model.text(for: model.visible).write(to: url, atomically: true, encoding: .utf8)
        }
    }
}

struct DiagnosticsPanel: View {
    @StateObject private var model: DiagnosticsModel
    @State private var includeBugReport = false

    init(serial: String, client: AdbClient) {
        _model = StateObject(wrappedValue: DiagnosticsModel(serial: serial, client: client))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                ErrorBanner(message: model.error)
                GraphiteGroup("Collect Diagnostic Files") {
                    Text("getprop, logcat, dumpsys, recent crashes/ANRs, and a screenshot.").font(TypeRole.caption).foregroundStyle(.secondary)
                    Toggle("Include full bugreport (takes a few minutes)", isOn: $includeBugReport)
                    Button("Collect…") { choose { model.collect(to: $0, includeBugReport: includeBugReport) } }.prominentActionStyle().disabled(model.progress != nil)
                    if let progress = model.progress { ProgressView(progress) }
                    if let message = model.message { Label { Text(message) } icon: { HubIcon(.success) }.font(TypeRole.caption).foregroundStyle(Surface.success) }
                }
                GraphiteGroup("Recent Crashes & ANRs") {
                    HStack {
                        GraphiteChoice("Type", display: dropBoxName, showsTitle: false, selection: $model.dropBoxTag) {
                            Text("App crash").tag(DropBoxTag.appCrash)
                            Text("App ANR").tag(DropBoxTag.appANR)
                            Text("Native crash").tag(DropBoxTag.appNativeCrash)
                            Text("System app crash").tag(DropBoxTag.systemAppCrash)
                            Text("System server crash").tag(DropBoxTag.systemServerCrash)
                            Text("StrictMode").tag(DropBoxTag.strictMode)
                        }
                        Button("Load") { model.loadDropBox() }
                    }
                    textBox(model.dropBoxText, placeholder: "Click Load to view.")
                }
                GraphiteGroup("System Services") {
                    HStack {
                        GraphiteChoice("Service", display: model.selectedService.isEmpty ? "All Services" : model.selectedService, showsTitle: false, selection: $model.selectedService) {
                            Text("All Services").tag("")
                            ForEach(model.services, id: \.self) { Text($0).tag($0) }
                        }
                        Button("Run") { model.dump(model.selectedService) }
                    }
                    textBox(model.dumpText, placeholder: "Choose a service, then click Run.")
                }
            }
            .padding(Space.lg)
        }
        .buttonStyle(GraphiteButtonStyle())
        .toggleStyle(GraphiteSwitch())
        .task { model.loadServices(); model.loadDropBox() }
    }

    private var dropBoxName: String {
        switch model.dropBoxTag {
        case .appCrash: "App crash"
        case .appANR: "App ANR"
        case .appNativeCrash: "Native crash"
        case .systemAppCrash: "System app crash"
        case .systemServerCrash: "System server crash"
        case .strictMode: "StrictMode"
        }
    }

    private func textBox(_ text: String, placeholder: String) -> some View {
        ScrollView {
            Text(text.isEmpty ? placeholder : String(text.prefix(60_000))).font(TypeRole.mono)
                .foregroundStyle(text.isEmpty ? .secondary : .primary).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 160).wellStyle()
    }

    private func choose(_ completion: (URL) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "Save Here"
        if panel.runModal() == .OK, let url = panel.url { completion(url) }
    }
}
