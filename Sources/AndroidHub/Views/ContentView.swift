import AdbKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: DeviceStore
    @Environment(\.openWindow) private var openWindow
    @AppStorage("showInspector") private var showInspector = true
    @AppStorage("showSidebar") private var showSidebar = true
    @AppStorage("sidebarWidth") private var sidebarWidth = 260.0
    @AppStorage("inspectorWidth") private var inspectorWidth = 360.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showPair = false
    @State private var showNewEmulator = false

    var body: some View {
        GeometryReader { geometry in
            let top = geometry.safeAreaInsets.top
            let widths = panelWidths(in: geometry.size.width)
            HStack(spacing: 0) {
                if showSidebar {
                    SidebarView(showPair: $showPair, showNewEmulator: $showNewEmulator)
                        .padding(.top, max(top - Space.sm, Space.md))
                        .frame(width: widths.sidebar)
                        .floatingPanel()
                        .padding(.leading, Space.sm).padding(.vertical, Space.sm)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                    PanelResizer(label: "Resize Sidebar", width: $sidebarWidth, current: widths.sidebar, range: Self.sidebarRange, direction: 1)
                }
                detail
                    .padding(.top, top)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if inspectorVisible, let device = store.selectedDevice {
                    PanelResizer(label: "Resize Inspector", width: $inspectorWidth, current: widths.inspector, range: Self.inspectorRange, direction: -1)
                    InspectorView(device: device)
                        .padding(.top, max(top - Space.sm, Space.md))
                        .frame(width: widths.inspector)
                        .floatingPanel()
                        .padding(.trailing, Space.sm).padding(.vertical, Space.sm)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Surface.canvas.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: showSidebar)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: inspectorVisible)
        .navigationTitle(title)
        // The panels run up to the window edge under a transparent title bar.
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        .toolbar {
            ToolbarItem(placement: .navigation) { sidebarToggle }
            // The title sits over the canvas: at its usual leading position it would overlap the sidebar panel.
            ToolbarItem(placement: .principal) {
                Text(title).font(TypeRole.body.weight(.semibold)).foregroundStyle(Surface.ink).lineLimit(1)
            }
            ToolbarItemGroup(placement: .primaryAction) {
                if !showSidebar { addDeviceMenu.labelStyle(.iconOnly).help("Add Device") }
                if let device = store.selectedDevice, device.isReady {
                    Button { openWindow(value: device.serial) } label: { Label { Text("Open Compact Window") } icon: { HubIcon(.compact) } }
                        .help("Open Compact Window")
                }
                Button { showInspector.toggle() } label: { Label { Text("Inspector") } icon: { HubIcon(.inspector) } }
                    .help("Show/Hide Inspector").disabled(store.selectedDevice == nil)
            }
        }
        .sheet(isPresented: $showPair) { PairDeviceSheet().environmentObject(store) }
        .sheet(isPresented: $showNewEmulator) { NewEmulatorSheet().environmentObject(store) }
        .alert(
            store.alert?.title ?? "", isPresented: Binding(get: { store.alert != nil }, set: { if !$0 { store.alert = nil } }),
            presenting: store.alert
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { Text($0.message) }
        .frame(minWidth: 820, minHeight: 560)
        .focusedSceneValue(\.activeSerial, store.selectedDevice?.serial)
    }

    private static let sidebarRange = 220.0...360.0
    private static let inspectorRange = 300.0...560.0

    private var inspectorVisible: Bool { showInspector && store.selectedDevice != nil }

    /// The stored widths, reduced when the window is too narrow to leave room for the device.
    private func panelWidths(in total: CGFloat) -> (sidebar: CGFloat, inspector: CGFloat) {
        let available = total - 240 - 4 * Space.sm
        let reserved = inspectorVisible ? Self.inspectorRange.lowerBound : 0
        let sidebar = min(sidebarWidth, max(Self.sidebarRange.lowerBound, available - reserved))
        let inspector = min(inspectorWidth, max(Self.inspectorRange.lowerBound, available - (showSidebar ? sidebar : 0)))
        return (sidebar, inspector)
    }

    private var sidebarToggle: some View {
        Button { showSidebar.toggle() } label: { HubIcon(.sidebar) }
            .help("Show/Hide Sidebar").accessibilityLabel("Show/Hide Sidebar")
    }

    private var addDeviceMenu: some View {
        AddDeviceMenu(showPair: $showPair, showNewEmulator: $showNewEmulator)
    }

    private var title: String {
        if let device = store.selectedDevice { return store.name(of: .device(device)) }
        if let avd = store.selectedAVD { return avd.displayName }
        return "Android Hub"
    }

    @ViewBuilder private var detail: some View {
        if let device = store.selectedDevice {
            DeviceCanvasView(device: device, controller: store.controller(for: device.serial))
        } else if let avd = store.selectedAVD {
            AVDDetailView(avd: avd)
        } else {
            StatusMessage(symbol: .phone, title: "Select a Device",
                          message: "Choose a device in the sidebar, pair over Wi-Fi, or create an emulator.") {
                addDeviceMenu
                    .menuStyle(.button).buttonStyle(GraphiteButtonStyle(kind: .primary, tracksPointer: false))
            }
        }
    }
}

/// The gap beside a floating panel; drag it to resize the panel.
private struct PanelResizer: View {
    let label: String
    @Binding var width: Double
    let current: CGFloat
    let range: ClosedRange<Double>
    /// 1 when dragging right widens the panel, -1 when it narrows it.
    let direction: Double
    @State private var startWidth: Double?

    var body: some View {
        Color.clear
            .frame(width: Space.sm)
            .contentShape(Rectangle())
            .pointerStyle(.columnResize)
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { drag in
                    let start = startWidth ?? Double(current)
                    startWidth = start
                    set(start + drag.translation.width * direction)
                }
                .onEnded { _ in startWidth = nil })
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue("\(Int(current)) points")
            .accessibilityAdjustableAction { set(Double(current) + ($0 == .increment ? 20 : -20)) }
    }

    private func set(_ value: Double) { width = min(range.upperBound, max(range.lowerBound, value)) }
}

/// The small standalone window opened for a running device.
struct CompactDeviceWindow: View {
    let serial: String
    @EnvironmentObject var store: DeviceStore

    var body: some View {
        if let device = store.devices.first(where: { $0.serial == serial }) {
            DeviceCanvasView(device: device, controller: store.controller(for: serial), isCompact: true)
                .navigationTitle(store.name(of: .device(device)))
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
                .focusedSceneValue(\.activeSerial, serial)
                .task { if device.isReady, !store.controller(for: serial).isRunning { store.controller(for: serial).start() } }
        } else {
            StatusMessage(symbol: .offline, title: "Device Disconnected", message: serial).canvasBackground()
        }
    }
}

struct AddDeviceMenu: View {
    @Binding var showPair: Bool
    @Binding var showNewEmulator: Bool

    var body: some View {
        Menu {
            Button("Pair Device over Wi-Fi…") { showPair = true }
            Button("New Emulator…") { showNewEmulator = true }
        } label: {
            Label { Text("Add Device") } icon: { HubGlyph.add.menuImage }
        }
        .menuIndicator(.hidden)
        .menuStyle(.button)
    }
}
