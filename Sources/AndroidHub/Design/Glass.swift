import SwiftUI

// Liquid Glass (macOS 26+) with a material fallback for macOS 15–25.
// The `compiler` guard keeps the package building with SDKs that predate the glass APIs.

extension View {
    /// A floating glass surface in the given shape; a regular material before macOS 26.
    @ViewBuilder func glassSurface<S: Shape>(in shape: S) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26, *) {
            glassEffect(.regular, in: shape)
        } else {
            background(.regularMaterial, in: shape)
        }
        #else
        background(.regularMaterial, in: shape)
        #endif
    }

    func prominentActionStyle() -> some View {
        buttonStyle(GraphiteButtonStyle(kind: .primary))
    }
}

/// Preserve native Button focus, shortcuts and accessibility without changing the system accent.
struct GraphiteButtonStyle: ButtonStyle {
    enum Kind: Equatable { case primary, secondary, icon, tab(Bool) }
    var kind: Kind = .secondary
    /// Off for `Menu` buttons: the menu swallows mouse-up and mouse-exited, so the button would stay highlighted.
    var tracksPointer = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(GraphiteButtonAppearance(kind: kind, pressed: tracksPointer && configuration.isPressed, tracksPointer: tracksPointer))
    }
}

private struct GraphiteButtonAppearance: ViewModifier {
    let kind: GraphiteButtonStyle.Kind
    let pressed: Bool
    let tracksPointer: Bool
    @Environment(\.isEnabled) private var enabled
    @State private var hovering = false

    private var fill: Color {
        // A filled disabled icon or tab would read as selected.
        if !enabled { return kind == .primary || kind == .secondary ? Surface.disabled : .clear }
        if kind == .primary {
            return pressed ? Surface.actionPressed : (hovering ? Surface.actionHover : Surface.ink)
        }
        if pressed { return Surface.pressed }
        if hovering { return Surface.hover }
        switch kind {
        case .tab(true): return Surface.selected
        case .secondary: return Surface.interactive
        default: return .clear
        }
    }

    func body(content: Content) -> some View {
        let icon = kind != .primary && kind != .secondary
        let primary = kind == .primary
        content
            .font(icon ? TypeRole.body : TypeRole.body.weight(.semibold))
            .lineLimit(1)
            .foregroundStyle(enabled ? (primary ? Surface.inverse : Surface.ink) : Surface.muted)
            .opacity(icon && !enabled ? 0.5 : 1)
            .padding(.horizontal, icon ? 0 : Space.md)
            .frame(minWidth: icon ? Space.xl : nil, minHeight: kind == .icon ? Space.xl : Space.xxl)
            .contentShape(Rectangle())
            .background(fill,
                        in: .rect(cornerRadius: Radius.control, style: .continuous))
            .onHover { hovering = tracksPointer && $0 }
    }
}
