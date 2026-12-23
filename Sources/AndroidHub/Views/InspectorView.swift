import AdbKit
import SwiftUI

enum InspectorTab: String, CaseIterable, Identifiable {
    case settings = "Settings"
    case info = "Info"
    case apps = "Apps"
    case files = "Files"
    case logs = "Logs"
    case diagnostics = "Diagnostics"
    var id: String { rawValue }

    var symbol: HubGlyph {
        switch self {
        case .settings: .settings
        case .info: .info
        case .apps: .apps
        case .files: .folder
        case .logs: .logs
        case .diagnostics: .diagnostics
        }
    }
}

/// The inspector: one icon bar, one panel at a time, always for the selected device.
struct InspectorView: View {
    let device: Device
    @EnvironmentObject var store: DeviceStore
    @AppStorage("inspectorTab") private var tabName = InspectorTab.settings.rawValue

    private var tab: InspectorTab { InspectorTab(rawValue: tabName) ?? .settings }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.xs) {
                    ForEach(InspectorTab.allCases) { candidate in
                        let selected = tab == candidate
                        Button { tabName = candidate.rawValue } label: {
                            HubIcon(candidate.symbol, emphasized: selected)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GraphiteButtonStyle(kind: .tab(selected)))
                        .help(candidate.rawValue).accessibilityLabel(candidate.rawValue)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .accessibilityElement(children: .contain).accessibilityLabel("Inspector panels")
                Text(tab.rawValue).font(TypeRole.title).foregroundStyle(Surface.ink)
                    .accessibilityAddTraits(.isHeader).padding(.horizontal, Space.xs)
            }
            .padding(.horizontal, Space.md).padding(.bottom, Space.xs)
            if device.isReady {
                panel.id("\(device.serial)-\(tab.rawValue)")
            } else {
                StatusMessage(symbol: .bezelOff, title: "Device Not Ready", message: "The inspector works when the device is in the “device” state.")
            }
        }
    }

    @ViewBuilder private var panel: some View {
        switch tab {
        case .settings: SettingsPanel(serial: device.serial, client: store.client)
        case .info: InfoPanel(device: device, client: store.client)
        case .apps: AppsPanel(serial: device.serial, client: store.client)
        case .files: FilesPanel(serial: device.serial, client: store.client)
        case .logs: LogsPanel(serial: device.serial, client: store.client)
        case .diagnostics: DiagnosticsPanel(serial: device.serial, client: store.client)
        }
    }
}

struct ErrorBanner: View {
    let message: String?
    var body: some View {
        if let message {
            Label {
                Text(message).font(TypeRole.caption).foregroundStyle(.primary).textSelection(.enabled)
            } icon: {
                HubIcon(.warning).foregroundStyle(.orange)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .wellStyle()
            .padding(.horizontal, Space.md).padding(.top, Space.sm)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Error: \(message)")
        }
    }
}

// MARK: - Info

struct InfoPanel: View {
    let device: Device
    @StateObject private var model: InfoModel
    @State private var propertyFilter = ""

    init(device: Device, client: AdbClient) {
        self.device = device
        _model = StateObject(wrappedValue: InfoModel(serial: device.serial, client: client))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                ErrorBanner(message: model.error)
                if let info = model.info {
                    GraphiteGroup("Device") {
                        row("Name", device.displayName)
                        row("Manufacturer", info.manufacturer)
                        row("Model", info.model)
                        row("Marketing Name", info.marketName)
                        row("Codename", info.codename)
                        row("Type", info.isEmulator ? "Emulator" : "Physical Device")
                    }
                    GraphiteGroup("Operating System") {
                        row("Android", info.androidVersion.map { "\($0) (SDK \(info.sdkInt.map(String.init) ?? "?"))" })
                        row("Security Patch", info.securityPatch)
                        row("Build", info.buildId)
                        row("ABI", info.primaryABI)
                    }
                    GraphiteGroup("Identifiers") {
                        row("Serial / ID", info.serial, copyable: true)
                        row("Connection", device.connection.rawValue.uppercased())
                        row("Transport ID", device.transportId.map(String.init))
                        row("USB Path", device.usbPath)
                    }
                    GraphiteGroup("Display") {
                        row("Size", size(info.physicalSize))
                        row("Size (override)", size(info.overrideSize))
                        row("Density", info.physicalDensity.map { "\($0) dpi" })
                        row("Density (override)", info.overrideDensity.map { "\($0) dpi" })
                    }
                    if let battery = info.battery {
                        GraphiteGroup("Battery") {
                            row("Battery Level", battery.level.map { "\($0)%" })
                            row("Charging", battery.isCharging.map { $0 ? "Yes" : "No" })
                            row("Power Source", battery.poweredBy.isEmpty ? nil : battery.poweredBy.joined(separator: ", "))
                            row("Temperature", battery.temperatureCelsius.map { String(format: "%.1f °C", $0) })
                        }
                    }
                } else if model.isLoading {
                    HStack(spacing: Space.sm) {
                        ProgressView().controlSize(.small)
                        Text("Loading device info…").font(TypeRole.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity).padding(Space.lg)
                } else if model.error != nil {
                    StatusMessage(symbol: .warning, title: "Couldn’t Load Device Info", message: "Check that the device is connected and authorized, then reopen this panel.", tint: .orange)
                        .frame(height: 220)
                }
                DisclosureGroup("All System Properties (getprop)", isExpanded: $model.showsProperties) {
                    TextField("Filter", text: $propertyFilter).textFieldStyle(GraphiteField())
                        .accessibilityLabel("Filter properties")
                    let keys = model.properties.keys.sorted().filter { propertyFilter.isEmpty || $0.localizedCaseInsensitiveContains(propertyFilter) || (model.properties[$0] ?? "").localizedCaseInsensitiveContains(propertyFilter) }
                    ForEach(keys, id: \.self) { key in
                        HStack(alignment: .top) {
                            Text(key).font(TypeRole.mono).foregroundStyle(.secondary)
                            Spacer()
                            Text(model.properties[key] ?? "").font(TypeRole.mono).multilineTextAlignment(.trailing).textSelection(.enabled)
                        }
                    }
                }
                .onChange(of: model.showsProperties) { _, shown in if shown && model.properties.isEmpty { model.loadProperties() } }
            }
            .padding(Space.lg)
        }
        .task { model.load() }
        .toolbar { }
    }

    private func size(_ s: DeviceInfoDetails.Size?) -> String? { s.map { "\($0.width) × \($0.height)" } }

    @ViewBuilder private func row(_ label: String, _ value: String?, copyable: Bool = false) -> some View {
        if let value, !value.isEmpty {
            HStack(alignment: .top) {
                Text(label).foregroundStyle(Surface.muted)
                Spacer()
                Text(value).font(copyable ? TypeRole.mono : TypeRole.secondary).multilineTextAlignment(.trailing).textSelection(.enabled)
                if copyable {
                    Button { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(value, forType: .string) } label: { HubIcon(.copy) }
                        .buttonStyle(.borderless).frame(minWidth: 24, minHeight: 24).help("Copy").accessibilityLabel("Copy \(label)")
                }
            }
            .font(TypeRole.secondary)
        }
    }
}
