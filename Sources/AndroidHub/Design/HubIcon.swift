import SwiftUI

/// Original 24-point outlines. Each path is parsed once, independent of theme and display scale.
enum HubGlyph: Int, CaseIterable {
    case hub
    case phone
    case emulator
    case wireless
    case cable
    case add
    case filter
    case search
    case close
    case compact
    case sidebar
    case inspector
    case settings
    case info
    case apps
    case folder
    case logs
    case diagnostics
    case back
    case home
    case recents
    case capture
    case record
    case endRecord
    case rotate
    case alerts
    case quick
    case zoomOut
    case zoomIn
    case fit
    case scale
    case resize
    case bezelOff
    case stop
    case play
    case pause
    case reload
    case up
    case upload
    case download
    case newFolder
    case file
    case copy
    case trash
    case warning
    case success
    case offline
    case locked
    case denied
    case unknown
    case more

    private var outline: String {
        switch self {
        case .hub: "10 17 m 7 17 l 3 17 3 13 q 3 7 l 3 3 7 3 q 12 3 l 16 3 16 7 q 16 12 l 14 7 m 17 7 l 21 7 21 11 q 21 17 l 21 21 17 21 q 12 21 l 8 21 8 17 q 8 12 l"
        case .phone: "9.3 2.5 m 14.7 2.5 l 18.5 2.5 18.5 6.3 q 18.5 17.7 l 18.5 21.5 14.7 21.5 q 9.3 21.5 l 5.5 21.5 5.5 17.7 q 5.5 6.3 l 5.5 2.5 9.3 2.5 q h 10.5 18 m 13.5 18 l"
        case .emulator: "6.5 3.5 m 17.5 3.5 l 21.5 3.5 21.5 7.5 q 21.5 13 l 21.5 17 17.5 17 q 6.5 17 l 2.5 17 2.5 13 q 2.5 7.5 l 2.5 3.5 6.5 3.5 q h 12 17 m 12 20.5 l 8.5 20.5 m 15.5 20.5 l 10 13.5 m 14 13.5 l"
        case .wireless: "2.5 8 m 12 .4 21.5 8 q 6 12 m 12 7 18 12 q 9 16 m 12 13.3 15 16 q 12 19.5 m 12 19.6 l"
        case .cable: "8 3 m 8 7 l 16 3 m 16 7 l 5 7 m 19 7 l 19 10 l 19 15 14 15 q 10 15 l 5 15 5 10 q h 12 15 m 12 21 l"
        case .add: "4 12 m 20 12 l 12 4 m 12 20 l"
        case .filter: "3 6 m 21 6 l 6 12 m 18 12 l 10 18 m 14 18 l"
        case .search: "10 3 m 13.870000000000001 3 17 6.13 17 10 c 17 13.870000000000001 13.870000000000001 17 10 17 c 6.13 17 3 13.870000000000001 3 10 c 3 6.13 6.13 3 10 3 c h 15 15 m 21 21 l"
        case .close: "6 6 m 18 18 l 6 18 m 18 6 l"
        case .compact: "7 16 m 3 16 3 12 q 3 7 l 3 3 7 3 q 14 3 l 18 3 18 6 q 12.5 9 m 17.5 9 l 21 9 21 12.5 q 21 17.5 l 21 21 17.5 21 q 12.5 21 l 9 21 9 17.5 q 9 12.5 l 9 9 12.5 9 q h"
        case .sidebar: "7 4 m 17 4 l 21 4 21 8 q 21 16 l 21 20 17 20 q 7 20 l 3 20 3 16 q 3 8 l 3 4 7 4 q h 9 4 m 9 20 l"
        case .inspector: "7 4 m 17 4 l 21 4 21 8 q 21 16 l 21 20 17 20 q 7 20 l 3 20 3 16 q 3 8 l 3 4 7 4 q h 15 4 m 15 20 l"
        case .settings: "3 7.5 m 6 7.5 l 12 7.5 m 21 7.5 l 3 16.5 m 12 16.5 l 18 16.5 m 21 16.5 l 9 4.5 m 10.66 4.5 12 5.84 12 7.5 c 12 9.16 10.66 10.5 9 10.5 c 7.34 10.5 6 9.16 6 7.5 c 6 5.84 7.34 4.5 9 4.5 c h 15 13.5 m 16.66 13.5 18 14.84 18 16.5 c 18 18.16 16.66 19.5 15 19.5 c 13.34 19.5 12 18.16 12 16.5 c 12 14.84 13.34 13.5 15 13.5 c h"
        case .info: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 10.5 11 m 12 11 l 12 16 l 13.5 16 l 12 7.5 m 12 7.6 l"
        case .apps: "5.7 3 m 7.3 3 l 10 3 10 5.7 q 10 7.3 l 10 10 7.3 10 q 5.7 10 l 3 10 3 7.3 q 3 5.7 l 3 3 5.7 3 q h 5.7 14 m 7.3 14 l 10 14 10 16.7 q 10 18.3 l 10 21 7.3 21 q 5.7 21 l 3 21 3 18.3 q 3 16.7 l 3 14 5.7 14 q h 16.7 14 m 18.3 14 l 21 14 21 16.7 q 21 18.3 l 21 21 18.3 21 q 16.7 21 l 14 21 14 18.3 q 14 16.7 l 14 14 16.7 14 q h 17.5 3 m 19.43 3 21 4.57 21 6.5 c 21 8.43 19.43 10 17.5 10 c 15.57 10 14 8.43 14 6.5 c 14 4.57 15.57 3 17.5 3 c h"
        case .folder: "21 10 m 21 16 l 21 20 17 20 q 7 20 l 3 20 3 16 q 3 8 l 3 4 7 4 q 8 4 l 9.5 4 10.5 5.5 q 11.5 7 13 7 q 18 7 l 20.5 7 21 8 q"
        case .logs: "4 4 m 4 20 l 8.5 5 m 20 5 l 8.5 10 m 16 10 l 8.5 15 m 20 15 l 8.5 20 m 13.5 20 l"
        case .diagnostics: "3 9 m 3 8 l 3 3 8 3 q 16 3 l 21 3 21 8 q 21 9 l 3 16 m 3 21 8 21 q 16 21 l 21 21 21 16 q 2 13 m 7 13 l 10 8 l 13.5 16 l 16 12 l 22 12 l"
        case .back: "15.5 4.5 m 8.8 11 l 7.8 12 8.8 13 q 15.5 19.5 l"
        case .home: "12 3.5 m 16.69 3.5 20.5 7.31 20.5 12 c 20.5 16.69 16.69 20.5 12 20.5 c 7.31 20.5 3.5 16.69 3.5 12 c 3.5 7.31 7.31 3.5 12 3.5 c h"
        case .recents: "7.6 7 m 12.4 7 l 16 7 16 10.6 q 16 17.4 l 16 21 12.4 21 q 7.6 21 l 4 21 4 17.4 q 4 10.6 l 4 7 7.6 7 q h 9 3 m 16 3 l 20 3 20 7 q 20 15 l"
        case .capture: "21 13 m 21 16 l 21 20 17 20 q 7 20 l 3 20 3 16 q 3 10 l 3 7 6 7 q 7 7 8 5 q 8.5 4 10 4 q 14 4 l 15.5 4 16 5 q 17 7 18 7 q 21 7 21 10.5 q 12 9.5 m 13.93 9.5 15.5 11.07 15.5 13 c 15.5 14.93 13.93 16.5 12 16.5 c 10.07 16.5 8.5 14.93 8.5 13 c 8.5 11.07 10.07 9.5 12 9.5 c h"
        case .record: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 12 8.5 m 13.93 8.5 15.5 10.07 15.5 12 c 15.5 13.93 13.93 15.5 12 15.5 c 10.07 15.5 8.5 13.93 8.5 12 c 8.5 10.07 10.07 8.5 12 8.5 c h"
        case .endRecord: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 10.7 9 m 13.3 9 l 15 9 15 10.7 q 15 13.3 l 15 15 13.3 15 q 10.7 15 l 9 15 9 13.3 q 9 10.7 l 9 9 10.7 9 q h"
        case .rotate: "8 7 m 3 7 l 3 2.5 l 3 7 m 7 2 13 3 q 20 4 21 11 q 16 17 m 21 17 l 21 21.5 l 21 17 m 17 22 11 21 q 4 20 3 13 q"
        case .alerts: "5 10 m 5 4 12 4 q 19 4 19 10 q 19 13 20.5 15 q 22 17 18 17 q 6 17 l 2 17 3.5 15 q 5 13 5 10 q h 10 20 m 12 22 14 20 q 12 3 m 12 4 l"
        case .quick: "6.5 3 m 17.5 3 l 21 3 21 6.5 q 21 6.5 l 21 10 17.5 10 q 6.5 10 l 3 10 3 6.5 q 3 6.5 l 3 3 6.5 3 q h 6.5 14 m 17.5 14 l 21 14 21 17.5 q 21 17.5 l 21 21 17.5 21 q 6.5 21 l 3 21 3 17.5 q 3 17.5 l 3 14 6.5 14 q h 7 6.5 m 8 6.5 l 16 17.5 m 17 17.5 l"
        case .zoomOut: "10 3 m 13.870000000000001 3 17 6.13 17 10 c 17 13.870000000000001 13.870000000000001 17 10 17 c 6.13 17 3 13.870000000000001 3 10 c 3 6.13 6.13 3 10 3 c h 15 15 m 21 21 l 7 10 m 13 10 l"
        case .zoomIn: "10 3 m 13.870000000000001 3 17 6.13 17 10 c 17 13.870000000000001 13.870000000000001 17 10 17 c 6.13 17 3 13.870000000000001 3 10 c 3 6.13 6.13 3 10 3 c h 15 15 m 21 21 l 7 10 m 13 10 l 10 7 m 10 13 l"
        case .fit: "3 9 m 3 6 l 3 3 6 3 q 9 3 l 15 3 m 18 3 l 21 3 21 6 q 21 9 l 3 15 m 3 18 l 3 21 6 21 q 9 21 l 15 21 m 18 21 l 21 21 21 18 q 21 15 l 10 9 m 14 9 l 16 9 16 11 q 16 13 l 16 15 14 15 q 10 15 l 8 15 8 13 q 8 11 l 8 9 10 9 q h"
        case .scale: "5.5 6.5 m 18.5 6.5 l 21.5 6.5 21.5 9.5 q 21.5 14.5 l 21.5 17.5 18.5 17.5 q 5.5 17.5 l 2.5 17.5 2.5 14.5 q 2.5 9.5 l 2.5 6.5 5.5 6.5 q h 7 7 m 7 11 l 12 7 m 12 13 l 17 7 m 17 11 l"
        case .resize: "4 10 m 4 6 l 4 4 6 4 q 10 4 l 14 20 m 18 20 l 20 20 20 18 q 20 14 l 4 20 m 20 4 l 14 4 m 20 4 l 20 10 l 4 14 m 4 20 l 10 20 l"
        case .bezelOff: "6 9 m 6 18 l 6 21 9 21 q 15 21 l 8 3 m 15 3 l 18 3 18 6 q 18 15 l 3 3 m 21 21 l"
        case .stop: "8.5 4 m 15.5 4 l 20 4 20 8.5 q 20 15.5 l 20 20 15.5 20 q 8.5 20 l 4 20 4 15.5 q 4 8.5 l 4 4 8.5 4 q h"
        case .play: "6 6 m 6 2 9.5 4 q 19 10 l 22 12 19 14 q 9.5 20 l 6 22 6 18 q h"
        case .pause: "7 4 m 7 4 l 9 4 9 6 q 9 18 l 9 20 7 20 q 7 20 l 5 20 5 18 q 5 6 l 5 4 7 4 q h 17 4 m 17 4 l 19 4 19 6 q 19 18 l 19 20 17 20 q 17 20 l 15 20 15 18 q 15 6 l 15 4 17 4 q h"
        case .reload: "20 9 m 18 2 9 1 5 7 c 0 14 6 22 13 21 c 19 20 21 14 q 20 3.5 m 20 9 l 14.5 9 l"
        case .up: "4.5 15.5 m 11 9 l 12 8 13 9 q 19.5 15.5 l"
        case .upload: "3 14 m 3 17 l 3 21 7 21 q 17 21 l 21 21 21 17 q 21 14 l 12 15 m 12 3 l 7.5 7.5 m 12 3 l 16.5 7.5 l"
        case .download: "3 14 m 3 17 l 3 21 7 21 q 17 21 l 21 21 21 17 q 21 14 l 12 3 m 12 15 l 7.5 10.5 m 12 15 l 16.5 10.5 l"
        case .newFolder: "21 10 m 21 16 l 21 20 17 20 q 7 20 l 3 20 3 16 q 3 8 l 3 4 7 4 q 8 4 l 9.5 4 10.5 5.5 q 11.5 7 13 7 q 18 7 l 20.5 7 21 8 q 9 13.5 m 15 13.5 l 12 10.5 m 12 16.5 l"
        case .file: "5 7 m 5 3 9 3 q 13 3 l 19 9 l 19 17 l 19 21 15 21 q 9 21 l 5 21 5 17 q h 13 3 m 13 7 l 13 9 15 9 q 19 9 l 9 15 m 15 15 l"
        case .copy: "11.5 7 m 16.5 7 l 20 7 20 10.5 q 20 17.5 l 20 21 16.5 21 q 11.5 21 l 8 21 8 17.5 q 8 10.5 l 8 7 11.5 7 q h 4 16 m 4 7 l 4 3 8 3 q 15 3 l"
        case .trash: "3.5 6 m 20.5 6 l 9 6 m 9 2.5 12 2.5 q 15 2.5 15 6 q 5.5 9 m 6 17 l 6.3 21 10 21 q 14 21 l 17.7 21 18 17 q 18.5 9 l 10 11 m 10 16 l 14 11 m 14 16 l"
        case .warning: "9.4 5 m 12 .4 14.6 5 q 21 16.5 l 23 20.5 18 20.5 q 6 20.5 l 1 20.5 3 16.5 q h 12 9 m 12 13 l 12 16.5 m 12 16.6 l"
        case .success: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 8 12 m 11 15 l 16 9 l"
        case .offline: "3 4 m 21 20 l 10 4 m 17 2 21 8 q 3 8 m 5 6.5 l 6 12 m 9 9 11 11 q 9 16 m 12 13.3 15 16 q 12 19.5 m 12 19.6 l"
        case .locked: "7.5 10 m 16.5 10 l 20 10 20 13.5 q 20 17.5 l 20 21 16.5 21 q 7.5 21 l 4 21 4 17.5 q 4 13.5 l 4 10 7.5 10 q h 7.5 10 m 7.5 7 l 7.5 2.5 12 2.5 q 16.5 2.5 16.5 7 q 16.5 10 l 12 14 m 12 17 l"
        case .denied: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 6 6 m 18 18 l"
        case .unknown: "20.9 10.5 m 19.7 3.4 11 .5 5.7 5.5 c .1 10.8 3.5 20.9 11.8 21 c 16.6 21 20.2 17.7 20.9 13 c 9 9 m 9 5 16 5.5 15 9.5 c 15 10.5 13 11.5 q 12 12 12 13.5 q 12 17 m 12 17.1 l"
        case .more: "4.5 11.5 m 5.5 11.5 l 5.5 12.5 l 4.5 12.5 l h 11.5 11.5 m 12.5 11.5 l 12.5 12.5 l 11.5 12.5 l h 18.5 11.5 m 19.5 11.5 l 19.5 12.5 l 18.5 12.5 l h"
        }
    }

    private static let paths = allCases.map { glyph -> Path in
        guard let path = Path(glyph.outline) else {
            assertionFailure("Invalid icon path for \(glyph)")
            return Path()
        }
        return path
    }

    var path: Path { Self.paths[rawValue] }

    /// Solid shapes, so an action such as Stop does not read as an empty checkbox.
    var isFilled: Bool { self == .stop }

    @MainActor private static var images: [HubGlyph: NSImage] = [:]

    /// Template image for `Menu` labels: AppKit drops SwiftUI shapes from a menu button's label.
    @MainActor var menuImage: Image {
        let points: CGFloat = 18
        let image = Self.images[self] ?? {
            let outline = path.cgPath
            let drawn = NSImage(size: NSSize(width: points, height: points), flipped: true) { _ in
                guard let context = NSGraphicsContext.current?.cgContext else { return false }
                context.scaleBy(x: points / 24, y: points / 24)
                context.setLineWidth(1.75)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                context.addPath(outline)
                context.strokePath()
                return true
            }
            drawn.isTemplate = true
            Self.images[self] = drawn
            return drawn
        }()
        return Image(nsImage: image).renderingMode(.template)
    }
}

struct HubIcon: View {
    let glyph: HubGlyph
    var size: CGFloat
    var emphasized: Bool

    init(_ glyph: HubGlyph, size: CGFloat = 18, emphasized: Bool = false) {
        self.glyph = glyph
        self.size = size
        self.emphasized = emphasized
    }

    var body: some View {
        let scale = size / 24
        let outline = glyph.path.applying(CGAffineTransform(scaleX: scale, y: scale))
        outline
            .stroke(style: StrokeStyle(lineWidth: (emphasized ? 2.15 : 1.75) * scale, lineCap: .round, lineJoin: .round))
            .background { if glyph.isFilled { outline } }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

