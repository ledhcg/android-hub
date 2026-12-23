import AdbKit
import EmulatorKit
import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var store: DeviceStore
    @Environment(\.openWindow) private var openWindow
    @Binding var showPair: Bool
    @Binding var showNewEmulator: Bool
    @FocusState private var focusedDevice: String?
    @State private var pending: PendingAction?

    /// Destructive actions always ask first.
    private enum PendingAction: Identifiable {
        case wipe(AVD)
        case delete(AVD)
        var id: String {
            switch self {
            case .wipe(let avd): "wipe-\(avd.name)"
            case .delete(let avd): "delete-\(avd.name)"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let error = store.adbError {
                Label { Text(error) } icon: { HubIcon(.warning) }.font(TypeRole.caption).foregroundStyle(.orange).padding(Space.sm)
            }
            HStack {
                HubIcon(.hub, size: Space.xl)
                Text("Devices").font(TypeRole.title)
                Text(store.items().count, format: .number)
                    .font(TypeRole.secondary.monospacedDigit()).foregroundStyle(Surface.muted)
                    .accessibilityLabel("Visible devices")
                    .accessibilityValue(Text(store.items().count, format: .number))
                Spacer()
                filterMenu
            }
            .padding(.horizontal, Space.md).padding(.bottom, Space.md)
            HStack(spacing: Space.sm) {
                HubIcon(.search).foregroundStyle(Surface.muted)
                TextField("Search Devices", text: $store.searchText)
                    .textFieldStyle(.plain).accessibilityLabel("Search devices")
                if !store.searchText.isEmpty {
                    Button { store.searchText = "" } label: { HubIcon(.close) }
                        .buttonStyle(GraphiteButtonStyle(kind: .icon))
                        .help("Clear Search").accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, Space.sm).frame(height: Space.xxl)
            .background(Surface.well, in: .rect(cornerRadius: Radius.control))
            .padding(.horizontal, Space.md)
            ScrollView {
                let items = store.items()
                let physical = items.filter { if case .device(let d) = $0 { d.connection != .emulator } else { false } }
                let emulators = items.filter {
                    switch $0 {
                    case .device(let d): d.connection == .emulator
                    case .avd: true
                    }
                }
                VStack(alignment: .leading, spacing: Space.xl) {
                    deviceGroup("Physical Devices", physical)
                    deviceGroup("Emulators", emulators)
                    if items.isEmpty {
                        StatusMessage(symbol: .cable, title: "No Devices",
                                      message: store.searchText.isEmpty ? "Connect over USB or choose Add Device." : "Try another name or clear the search.")
                    }
                }
                .padding(.horizontal, Space.md).padding(.vertical, Space.lg)
                .onKeyPress(keys: [.upArrow, .downArrow]) { press in
                    let ids = (physical + emulators).map(\.id)
                    guard let id = focusedDevice, let i = ids.firstIndex(of: id) else { return .ignored }
                    let next = i + (press.key == .upArrow ? -1 : 1)
                    if ids.indices.contains(next) {
                        store.selection = ids[next]
                        focusedDevice = ids[next]
                    }
                    return .handled
                }
            }
            AddDeviceMenu(showPair: $showPair, showNewEmulator: $showNewEmulator)
                .buttonStyle(GraphiteButtonStyle(tracksPointer: false))
                .padding(Space.lg)
        }
        .confirmationDialog(
            pendingTitle, isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }), titleVisibility: .visible
        ) {
            switch pending {
            case .wipe(let avd): Button("Wipe Data", role: .destructive) { store.wipe(avd: avd) }
            case .delete(let avd): Button("Delete AVD", role: .destructive) { store.delete(avd: avd) }
            case nil: EmptyView()
            }
        } message: {
            Text(pendingMessage)
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Show", selection: $store.filter) { ForEach(SidebarFilter.allCases) { Text($0.rawValue).tag($0) } }
                .pickerStyle(.inline)
            Picker("Sort By", selection: $store.sort) { ForEach(SidebarSort.allCases) { Text($0.rawValue).tag($0) } }
                .pickerStyle(.inline)
        } label: {
            HubGlyph.filter.menuImage.frame(width: Space.xl, height: Space.xl)
        }
        .menuStyle(.button).menuIndicator(.hidden)
        .buttonStyle(GraphiteButtonStyle(kind: .icon, tracksPointer: false))
        .help("Filter and Sort Devices").accessibilityLabel("Filter and Sort Devices")
    }

    @ViewBuilder private func deviceGroup(_ title: String, _ items: [SidebarItem]) -> some View {
        if !items.isEmpty {
            GraphiteGroup(title) {
                ForEach(items) { item in
                    let selected = store.selection == item.id
                    Button {
                        store.selection = item.id
                        focusedDevice = item.id
                    } label: {
                        row(item).padding(.horizontal, Space.sm).padding(.vertical, Space.xs)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(GraphiteButtonStyle(kind: .tab(selected)))
                    .focused($focusedDevice, equals: item.id)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder private func row(_ item: SidebarItem) -> some View {
        switch item {
        case .device(let device):
            HStack(spacing: Space.sm) {
                rowIcon(icon(for: device), dimmed: !device.isReady)
                rowText(store.name(of: item), subtitle(for: device))
                Spacer()
                LiveIndicator(controller: store.controller(for: device.serial))
            }
            .contextMenu {
                Button("Open Compact Window") { openWindow(value: device.serial) }.disabled(!device.isReady)
                if device.connection == .emulator {
                    Button("Stop Emulator") { store.stopEmulator(serial: device.serial) }
                }
                if device.connection == .network {
                    Button("Disconnect") { store.disconnect(device: device) }
                }
                Button("Copy Serial") { copy(device.serial) }
            }
        case .avd(let avd):
            HStack(spacing: Space.sm) {
                rowIcon(.emulator, dimmed: true)
                rowText(avd.displayName, store.startingAVDs.contains(avd.name) ? "Starting…" : "AVD • \(avd.apiTarget ?? "")")
                Spacer()
                if store.startingAVDs.contains(avd.name) { ProgressView().controlSize(.small) }
            }
            .contextMenu {
                Button("Start") { store.start(avd: avd) }
                Button("Start (Cold Boot)") { store.start(avd: avd, options: EmulatorLaunchOptions(coldBoot: true)) }
                Button("Start Without Window") { store.start(avd: avd, options: EmulatorLaunchOptions(headless: true)) }
                Divider()
                Button("Wipe Data…") { pending = .wipe(avd) }
                Button("Delete AVD…", role: .destructive) { pending = .delete(avd) }
            }
        }
    }

    private func rowIcon(_ symbol: HubGlyph, dimmed: Bool) -> some View {
        HubIcon(symbol)
            .foregroundStyle(dimmed ? .secondary : .primary)
            .font(TypeRole.icon)
            .frame(width: Space.xxl, height: Space.xxl)
            .background(.primary.opacity(0.08), in: .rect(cornerRadius: Radius.control))
            .accessibilityHidden(true)
    }

    private func rowText(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(title).font(TypeRole.body.weight(.semibold)).lineLimit(1)
            Text(subtitle).font(TypeRole.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
        }
        .padding(.vertical, Space.sm)
        .help(title + " • " + subtitle)
    }

    private var pendingTitle: String {
        switch pending {
        case .wipe(let avd): "Wipe data for \(avd.displayName)?"
        case .delete(let avd): "Delete \(avd.displayName)?"
        case nil: ""
        }
    }

    private var pendingMessage: String {
        switch pending {
        case .wipe: "All apps and user data on this AVD will be lost. Stop the emulator first."
        case .delete: "The AVD will be deleted from disk and can't be recovered."
        case nil: ""
        }
    }

    private func icon(for device: Device) -> HubGlyph {
        switch device.connection {
        case .usb: .phone
        case .network: .wireless
        case .emulator: .emulator
        }
    }

    private func subtitle(for device: Device) -> String {
        let state: String
        switch device.state {
        case .device:
            if device.connection == .emulator { return device.serial }
            state = device.connection == .network ? "Wi-Fi" : "USB"
        case .unauthorized: state = "Unauthorized"
        case .offline: state = "Offline"
        default: state = device.state.rawValue
        }
        return "\(state) • \(device.serial)"
    }

    private func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}

private struct LiveIndicator: View {
    @ObservedObject var controller: MirrorController

    var body: some View {
        if controller.state == .running {
            StatusPill(text: "Live", tint: Surface.success).help("Viewing screen")
                .background(Surface.card, in: Capsule())
        } else if controller.state == .starting {
            ProgressView().controlSize(.small).accessibilityLabel("Starting screen")
        }
    }
}
