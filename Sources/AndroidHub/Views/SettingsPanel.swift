import AdbKit
import SwiftUI

/// Settings inspector: every control writes to the device immediately.
struct SettingsPanel: View {
    @StateObject private var model: SettingsModel
    @State private var latitude = "37.7749"
    @State private var longitude = "-122.4194"
    @State private var localePackage = ""
    @State private var localeTag = "en-US"
    @State private var fontScale = 1.0
    @State private var brightness = 128.0
    @State private var volume = 0.0
    @State private var batteryLevel = 100.0
    @State private var density = ""

    init(serial: String, client: AdbClient) {
        _model = StateObject(wrappedValue: SettingsModel(serial: serial, client: client))
    }

    private let places: [(String, Double, Double)] = [
        ("San Francisco", 37.7749, -122.4194), ("London", 51.5074, -0.1278), ("Tokyo", 35.6762, 139.6503), ("Sydney", -33.8688, 151.2093),
        ("Ho Chi Minh City", 10.7769, 106.7009), ("Hanoi", 21.0285, 105.8542), ("Da Nang", 16.0544, 108.2022),
    ]
    private let timeZones = ["America/Los_Angeles", "Europe/London", "Asia/Tokyo", "Australia/Sydney", "UTC", "Asia/Ho_Chi_Minh", "Asia/Singapore", "America/New_York"]

    private var orientationName: String {
        switch model.snapshot.rotation ?? .portrait {
        case .portrait: "Portrait"
        case .landscapeLeft: "Landscape Left"
        case .portraitUpsideDown: "Portrait Upside Down"
        case .landscapeRight: "Landscape Right"
        }
    }

    private var correctionName: String {
        switch model.snapshot.colorCorrection {
        case .none: "Off"
        case .monochromacy: "Monochromacy"
        case .protanomaly: "Red Color Blindness"
        case .deuteranomaly: "Green Color Blindness"
        case .tritanomaly: "Blue Color Blindness"
        }
    }

    private var themeControl: some View {
        let selection = model.binding(\.appearance, default: .auto) { .appearance($0) }
        return HStack(spacing: Space.sm) {
            Text("Theme")
            Spacer()
            HStack(spacing: Space.xs) {
                ForEach([AppearanceMode.light, .dark, .auto], id: \.self) { mode in
                    let selected = selection.wrappedValue == mode
                    Button { selection.wrappedValue = mode } label: {
                        Text(mode == .auto ? "Auto" : (mode == .light ? "Light" : "Dark"))
                            .frame(minWidth: Space.xxl + Space.lg)
                    }
                    .buttonStyle(GraphiteButtonStyle(kind: .tab(selected)))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(Space.xs)
            .background(Surface.well, in: .rect(cornerRadius: Radius.card))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ErrorBanner(message: model.error)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    GraphiteGroup("Appearance") {
                        themeControl
                        LabeledSlider(title: "Font Size", value: $fontScale, range: 0.85...2.0, format: "%.2f×", step: 0.01) { model.apply(.fontScale($0)) }
                        Toggle("Slow Animations (10×)", isOn: Binding(
                            get: { (model.snapshot.animationScale ?? 1) >= 5 },
                            set: { on in model.apply(.animationScale(on ? 10 : 1)) { $0.animationScale = on ? 10 : 1 } }))
                        Toggle("High Contrast Text", isOn: model.binding(\.highContrastText, default: false) { .highContrastText($0) })
                        Toggle("Color Inversion", isOn: model.binding(\.colorInversion, default: false) { .colorInversion($0) })
                        GraphiteChoice("Color Correction", display: correctionName, selection: Binding(
                            get: { model.snapshot.colorCorrection },
                            set: { value in model.apply(.colorCorrection(value)) { $0.colorCorrection = value } })) {
                            Text("Off").tag(ColorCorrection?.none)
                            Text("Monochromacy").tag(ColorCorrection?.some(.monochromacy))
                            Text("Red Color Blindness (protan)").tag(ColorCorrection?.some(.protanomaly))
                            Text("Green Color Blindness (deutan)").tag(ColorCorrection?.some(.deuteranomaly))
                            Text("Blue Color Blindness (tritan)").tag(ColorCorrection?.some(.tritanomaly))
                        }
                    }

                    GraphiteGroup("Display & Orientation") {
                        Toggle("Auto-Rotate", isOn: model.binding(\.autoRotate, default: true) { .autoRotate($0) })
                        GraphiteChoice("Orientation", display: orientationName, selection: Binding(
                            get: { model.snapshot.rotation ?? .portrait },
                            set: { value in model.apply(.rotation(value)) { $0.rotation = value; $0.autoRotate = false } })) {
                            Text("Portrait").tag(DeviceRotation.portrait)
                            Text("Landscape Left").tag(DeviceRotation.landscapeLeft)
                            Text("Portrait Upside Down").tag(DeviceRotation.portraitUpsideDown)
                            Text("Landscape Right").tag(DeviceRotation.landscapeRight)
                        }
                        if let info = model.info {
                            ControlRow("Size") {
                                Text(verbatim: "\(info.overrideSize?.width ?? info.physicalSize?.width ?? 0)×\(info.overrideSize?.height ?? info.physicalSize?.height ?? 0)")
                                    .monospacedDigit().foregroundStyle(.secondary)
                            }
                            ControlRow("Density") {
                                HStack {
                                    TextField("dpi", text: $density).labelsHidden().accessibilityLabel("Density in dpi").multilineTextAlignment(.trailing).frame(width: 56)
                                    Button("Apply") { if let dpi = Int(density) { model.apply(.displayDensity(dpi)) } }.disabled(Int(density) == nil)
                                    Button("Reset") { model.apply(.resetDisplayDensity) }
                                }
                            }
                            .onAppear { density = "\(info.overrideDensity ?? info.physicalDensity ?? 0)" }
                        }
                        LabeledSlider(title: "Brightness", value: $brightness, range: 0...255, format: "%.0f", step: 1) { model.apply(.brightness(Int($0))) }
                        Toggle("Auto-Brightness", isOn: model.binding(\.autoBrightness, default: false) { .autoBrightness($0) })
                        Toggle("Stay Awake While Charging", isOn: model.binding(\.stayAwake, default: false) { .stayAwake($0) })
                    }

                    GraphiteGroup("Sound") {
                        if let max = model.snapshot.mediaVolumeMax {
                            LabeledSlider(title: "Volume", value: $volume, range: 0...Double(max), format: "%.0f", step: 1) { model.apply(.mediaVolume(Int($0))) }
                        } else {
                            Text("The device doesn't report a volume level").font(TypeRole.secondary).foregroundStyle(.secondary)
                        }
                    }

                    GraphiteGroup("Network") {
                        Toggle("Wi-Fi", isOn: model.binding(\.wifi, default: true) { .wifi($0) })
                        Toggle("Mobile Data", isOn: model.binding(\.mobileData, default: true) { .mobileData($0) })
                        Toggle("Airplane Mode", isOn: model.binding(\.airplaneMode, default: false) { .airplaneMode($0) })
                        Toggle("Bluetooth", isOn: model.binding(\.bluetooth, default: false) { .bluetooth($0) })
                        if model.isEmulator {
                            GraphiteChoice("Network Speed", selection: Binding(get: { "full" }, set: { model.apply(.emulatorNetworkSpeed($0)) })) {
                                ForEach(["full", "lte", "hsdpa", "umts", "edge", "gprs", "gsm"], id: \.self) { Text($0).tag($0) }
                            }
                            GraphiteChoice("Network Latency", selection: Binding(get: { "none" }, set: { model.apply(.emulatorNetworkDelay($0)) })) {
                                ForEach(["none", "umts", "edge", "gprs"], id: \.self) { Text($0).tag($0) }
                            }
                        }
                    }

                    GraphiteGroup("Location & Language") {
                        GraphiteChoice("Sample Location", selection: Binding(get: { "" }, set: { name in
                            if let place = places.first(where: { $0.0 == name }) {
                                latitude = "\(place.1)"; longitude = "\(place.2)"
                                model.apply(.location(latitude: place.1, longitude: place.2))
                            }
                        })) {
                            Text("Choose…").tag("")
                            ForEach(places, id: \.0) { Text($0.0).tag($0.0) }
                        }
                        HStack {
                            TextField("Latitude", text: $latitude).frame(width: 90)
                            TextField("Longitude", text: $longitude).frame(width: 90)
                            Button("Set") { if let lat = Double(latitude), let lon = Double(longitude) { model.apply(.location(latitude: lat, longitude: lon)) } }
                        }
                        if !model.isEmulator { Text("On physical devices this uses the shell's mock location, which some ROMs block.").font(TypeRole.caption).foregroundStyle(.secondary) }
                        GraphiteChoice("Time Zone", selection: Binding(get: { model.snapshot.timeZone ?? "" }, set: { zone in model.apply(.timeZone(zone)) { $0.timeZone = zone } })) {
                            if let zone = model.snapshot.timeZone, !timeZones.contains(zone) { Text(zone).tag(zone) }
                            ForEach(timeZones, id: \.self) { Text($0).tag($0) }
                        }
                        Button("Open System Language Settings") { model.apply(.openLocaleSettings) }
                        HStack {
                            TextField("package", text: $localePackage).accessibilityLabel("App package")
                            TextField("en-US", text: $localeTag).frame(width: 70).accessibilityLabel("Language tag")
                            Button("Set") { model.apply(.appLocale(package: localePackage, languageTag: localeTag)) }.disabled(localePackage.isEmpty)
                        }
                        Text("Per-app language (Android 13+).").font(TypeRole.caption).foregroundStyle(.secondary)
                    }

                    GraphiteGroup("Battery (Simulated)") {
                        LabeledSlider(title: "Battery Level", value: $batteryLevel, range: 0...100, format: "%.0f%%", step: 1) { model.apply(.batteryLevel(Int($0))) }
                        GraphiteChoice("Status", display: "Set Status", selection: Binding(get: { BatteryStatus.discharging }, set: { model.apply(.batteryStatus($0)) })) {
                            Text("Charging").tag(BatteryStatus.charging)
                            Text("Discharging").tag(BatteryStatus.discharging)
                            Text("Not Charging").tag(BatteryStatus.notCharging)
                            Text("Full").tag(BatteryStatus.full)
                        }
                        HStack {
                            Button("Unplug") { model.apply(.batteryPower(ac: false, usb: false, wireless: false)) }
                            Button("Plug In") { model.apply(.batteryPower(ac: true, usb: false, wireless: false)) }
                            Button("Restore") { model.apply(.resetBattery); model.load() }
                        }
                    }

                    GraphiteGroup("Developer") {
                        Toggle("Show Touches", isOn: model.binding(\.showTouches, default: false) { .showTouches($0) })
                        Toggle("Pointer Location", isOn: model.binding(\.pointerLocation, default: false) { .pointerLocation($0) })
                        Toggle("Don't Keep Activities", isOn: model.binding(\.doNotKeepActivities, default: false) { .doNotKeepActivities($0) })
                    }
                }
                .padding(Space.lg)
                .toggleStyle(GraphiteSwitch())
                .textFieldStyle(GraphiteField())
                .buttonStyle(GraphiteButtonStyle())
            }
        }
        .task {
            model.load()
        }
        .onChange(of: model.snapshot) { _, snap in
            fontScale = snap.fontScale ?? fontScale
            brightness = Double(snap.brightness ?? Int(brightness))
            volume = Double(snap.mediaVolume ?? Int(volume))
        }
    }
}

/// A slider that only touches the device when released, so dragging does not flood adb.
struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: String
    var step: Double? = nil
    let commit: (Double) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, value)).monospacedDigit().foregroundStyle(.secondary)
            }
            GeometryReader { geometry in
                let width = max(1, geometry.size.width - Space.lg)
                let offset = width * min(1, max(0, (value - range.lowerBound) / span))
                ZStack(alignment: .leading) {
                    Capsule().fill(Surface.pressed).frame(height: Space.xs)
                    Capsule().fill(Surface.muted).frame(width: offset + Space.sm, height: Space.xs)
                    Circle().fill(Surface.raised).overlay(Circle().strokeBorder(Surface.muted))
                        .frame(width: Space.lg, height: Space.lg).offset(x: offset)
                }
                .frame(height: Space.xl)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let next = range.lowerBound + (drag.location.x - Space.sm) / width * span
                        value = bounded(next)
                    }
                    .onEnded { _ in commit(value) })
            }
            .frame(height: Space.xl)
            .focusable()
            .onKeyPress(.leftArrow) { adjust(-1); return .handled }
            .onKeyPress(.rightArrow) { adjust(1); return .handled }
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityValue(String(format: format, value))
            .accessibilityAdjustableAction { direction in
                adjust(direction == .increment ? 1 : -1)
            }
        }
    }

    private var span: Double { max(range.upperBound - range.lowerBound, .ulpOfOne) }

    private func bounded(_ next: Double) -> Double {
        let snapped = step.map { range.lowerBound + ((next - range.lowerBound) / $0).rounded() * $0 } ?? next
        return min(range.upperBound, max(range.lowerBound, snapped))
    }

    private func adjust(_ direction: Double) {
        value = bounded(value + direction * (step ?? span / 100))
        commit(value)
    }
}
