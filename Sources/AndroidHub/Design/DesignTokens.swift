import AppKit
import SwiftUI

// Android Hub design tokens. Every view takes spacing, radii, type and surfaces from here, never literals.
// Rationale and usage rules: docs/design/.

/// 4-pt spacing scale.
enum Space {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

/// Corner radii (always `.continuous`).
enum Radius {
    /// Fields, small chips, thumbnails.
    static let control: CGFloat = 8
    /// Cards and grouped content.
    static let card: CGFloat = 12
    /// Large floating surfaces (device bezel plate, popovers).
    static let panel: CGFloat = 16
}

/// Adaptive sRGB pairs. Resolve at draw time so open windows track appearance changes.
enum Surface {
    private static func pair(_ light: Int, _ dark: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let rgb = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat(rgb >> 16) / 255,
                           green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        })
    }

    static let canvas = pair(0xF5F5F5, 0x101012)
    static let card = pair(0xFFFFFF, 0x1C1C1F)
    static let raised = pair(0xFFFFFF, 0x252529)
    static let well = pair(0xF0F0F1, 0x161618)
    static let interactive = pair(0xEDEDEF, 0x2B2B30)
    static let hover = pair(0xE5E5E7, 0x343438)
    static let pressed = pair(0xDADADC, 0x3C3C41)
    static let selected = pair(0xE8E8EA, 0x323237)
    static let ink = pair(0x18181B, 0xF4F4F5)
    static let muted = pair(0x52525B, 0xB4B4BC)
    static let inverse = pair(0xFFFFFF, 0x18181B)
    static let actionHover = pair(0x303035, 0xE4E4E7)
    static let actionPressed = pair(0x3F3F46, 0xD4D4D8)
    static let disabled = pair(0xE7E7E9, 0x2D2D32)
    static let success = pair(0x166534, 0x86EFAC)
    static let warning = pair(0x92400E, 0xFCD34D)
    static let error = pair(0xB91C1C, 0xFCA5A5)
    static let viewer = Color.black
}

/// Type roles. Built on system text styles so Dynamic Type-style user settings are honoured.
enum TypeRole {
    /// Page / empty-state title.
    static let title = Font.title2.weight(.semibold)
    /// Section titles inside panels.
    static let section = Font.title3.weight(.semibold)
    static let icon = Font.title3
    static let body = Font.body
    /// Supporting text under a title or in a row.
    static let secondary = Font.callout
    /// Captions, hints, counters.
    static let caption = Font.caption
    /// Logs, serials, paths, command output.
    static let mono = Font.callout.monospaced()
}

extension View {
    /// Grouped content on a card surface: padding, radius and surface from the tokens.
    func cardStyle(padding: CGFloat = Space.md) -> some View {
        self.padding(padding)
            .background(Surface.card, in: .rect(cornerRadius: Radius.card, style: .continuous))
    }

    /// Recessed monospaced output (logs, errors, command results).
    func wellStyle(padding: CGFloat = Space.sm) -> some View {
        self.padding(padding)
            .background(Surface.well, in: .rect(cornerRadius: Radius.control, style: .continuous))
    }

    /// A side panel that floats on the canvas: rounded, inset by the window layout, separated by a soft shadow.
    func floatingPanel() -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
        return background(Surface.card)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Surface.ink.opacity(0.07)).allowsHitTesting(false))
            .shadow(color: Surface.viewer.opacity(0.08), radius: Space.sm, y: Space.xs / 2)
    }

    /// Fills the detail area with the shared canvas surface.
    func canvasBackground() -> some View {
        background(Surface.canvas)
    }
}

/// Empty, error, loading and "not ready" states. One look everywhere: glyph, title, one sentence, optional actions.
struct StatusMessage<Actions: View>: View {
    let symbol: HubGlyph
    let title: String
    let message: String
    var tint: Color = Surface.muted
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        VStack(spacing: Space.md) {
            HubIcon(symbol, size: Space.xxl)
                .foregroundStyle(tint)
                .frame(width: Space.xxl * 2, height: Space.xxl * 2)
                .background(Surface.interactive, in: .rect(cornerRadius: Radius.panel))
                .accessibilityHidden(true)
            Text(title).font(TypeRole.title).foregroundStyle(Surface.ink).multilineTextAlignment(.center)
            Text(message)
                .font(TypeRole.secondary).foregroundStyle(Surface.muted)
                .multilineTextAlignment(.center).frame(maxWidth: 380)
            actions().padding(.top, Space.xs)
        }
        .padding(Space.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension StatusMessage where Actions == EmptyView {
    init(symbol: HubGlyph, title: String, message: String, tint: Color = Surface.muted) {
        self.init(symbol: symbol, title: title, message: message, tint: tint, actions: { EmptyView() })
    }
}

/// A small status capsule ("Live", "Recording", "Offline").
struct StatusPill: View {
    let text: String
    var tint: Color = Surface.muted

    var body: some View {
        Text(text)
            .font(TypeRole.caption.weight(.medium)).foregroundStyle(tint)
            .padding(.horizontal, Space.sm).padding(.vertical, Space.xs / 2 + 1)
            .background(tint.opacity(0.14), in: Capsule())
    }
}
