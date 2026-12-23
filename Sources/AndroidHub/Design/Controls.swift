import SwiftUI

struct GraphiteSwitch: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack(spacing: Space.sm) {
                configuration.label
                Spacer(minLength: 0)
                Capsule()
                    .fill(configuration.isOn ? Surface.ink : Surface.pressed)
                    .frame(width: Space.xxl, height: Space.lg + Space.xs)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Surface.inverse : Surface.card)
                            .frame(width: Space.lg, height: Space.lg)
                            .padding(Space.xs / 2)
                    }
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: configuration.isOn)
            }
            .frame(minHeight: Space.xl)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.55)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.automatic)
        }
    }
}

struct GraphiteField: TextFieldStyle {
    @FocusState private var focused: Bool

    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration.textFieldStyle(.plain)
            .focused($focused)
            .padding(.horizontal, Space.sm)
            .frame(minHeight: Space.xxl)
            .background(Surface.well, in: .rect(cornerRadius: Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.control)
                    .strokeBorder(focused ? Surface.muted : .clear)
                    .allowsHitTesting(false)
            }
    }
}

/// A titled group. Whitespace and the title separate groups; there are no rules or boxes.
struct GraphiteGroup<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            Text(title).font(TypeRole.body.weight(.semibold))
                .foregroundStyle(Surface.ink).accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

/// Title on the leading edge, value or control on the trailing edge.
struct ControlRow<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        HStack(spacing: Space.sm) {
            Text(title).fixedSize()
            Spacer(minLength: Space.sm)
            content()
        }
        .frame(minHeight: Space.xl)
    }
}

/// The menu keeps keyboard selection and checkmarks while the closed control uses our own surface.
struct GraphiteChoice<Value: Hashable, Options: View>: View {
    let title: String
    let selection: Binding<Value>
    let options: Options
    let display: String
    /// Off when the surrounding text already names the choice; the control then fills the width.
    let showsTitle: Bool

    init(_ title: String, display: String? = nil, showsTitle: Bool = true, selection: Binding<Value>, @ViewBuilder options: () -> Options) {
        self.title = title
        self.showsTitle = showsTitle
        self.selection = selection
        self.options = options()
        let current = display ?? String(describing: selection.wrappedValue)
        self.display = current.isEmpty ? "Choose…" : current
    }

    var body: some View {
        HStack(spacing: Space.sm) {
            if showsTitle {
                Text(title).fixedSize()
                Spacer(minLength: 0)
            }
            Menu {
                Picker(title, selection: selection) { options }.pickerStyle(.inline)
            } label: {
                HStack(spacing: Space.xs) {
                    Text(display).lineLimit(1).truncationMode(.middle).font(TypeRole.body)
                    if !showsTitle { Spacer(minLength: 0) }
                    HubIcon(.up, size: Space.lg).rotationEffect(.degrees(180))
                }
                .padding(.horizontal, Space.sm)
            }
            .menuStyle(.button).menuIndicator(.hidden)
            .buttonStyle(GraphiteButtonStyle(kind: .tab(false), tracksPointer: false))
            .background(Surface.interactive, in: .rect(cornerRadius: Radius.control))
            .accessibilityLabel(title).accessibilityValue(display).help(display)
        }
    }
}
