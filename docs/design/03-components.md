# Components

Use these instead of rebuilding them. Add a new component here when a pattern appears a second time.

| Component | Where | Rules |
|---|---|---|
| `StatusMessage` | Any empty, loading, error or not-ready state | Symbol (32 pt, outlined, neutral tile) + title + one sentence + optional actions. At most one prominent action. Tint only for warning/error |
| `StatusPill` | Inline state ("Live", "Recording", "Offline") | Short text (one or two words), tint = state colour, never the only signal |
| `cardStyle()` | Grouped content on the canvas | Padding `Space.md`, radius `Radius.card`, surface `Surface.card` |
| `wellStyle()` | Logs, error text, command output | Monospaced, selectable, recessed fill |
| `glassSurface(in:)` | Toast, input composition bubble | Floating over content only |
| `prominentActionStyle()` | The one primary action of a screen | One per screen/sheet. Inverse text on a solid neutral fill |
| `GraphiteButtonStyle` | Primary and secondary actions, viewer icons and inspector tabs | Use native buttons with hover and press feedback. Label icons and expose selected tabs to VoiceOver |
| `HubIcon` | All app glyphs | Render one cached outline per concept. The parent supplies its accessible name |
| `GraphiteSwitch` | Boolean settings | Thumb position and contrast show state. Respect Reduce Motion |
| `GraphiteField` | Entry and filter controls | Recessed fill and explicit focus outline |
| `GraphiteChoice` | Menu-backed settings | Show the current value with a chevron and keep long values available in help |
| `LabeledSlider` | Numeric device settings | Commit on release, support keyboard and accessibility adjustments |
| `AddDeviceMenu` | Device sidebar and empty state | Pair or create an emulator |
| `AddressField` | Pairing addresses and code | Persistent label above monospaced input |
| `floatingPanel()` | Sidebar and inspector | Rounded panel inset on the canvas with a soft shadow. Nothing inside it draws a full-width line |
| `ControlRow` | One label with a trailing value or control | Use instead of `LabeledContent`, which does not align to the trailing edge outside a `Form` |
| `GraphiteGroup` | Every titled group in the sidebar, inspector and sheets | Semibold title above plain rows. Separate groups with `Space.xl`, never with rules or boxes |
| `LabeledContent` | Read-only label/value pairs and label + control rows | Label left, value right; never wrap the label |
| `ScrollView` + `GraphiteGroup` | Device list | Rows: icon, title (1 line, truncating), caption subtitle; context menu for secondary actions |
| `.confirmationDialog` | Destructive actions | Title names the target, message states the consequence, destructive button labelled with the verb |
| `.alert` | Errors that need acknowledgement | Title says what failed; message says why and what to do; single "OK" |
| Toolbar `Menu`/`Button` | Window-level actions | `Label` with title (icon-only presentation), `.help` text |
| Sheet | Multi-step or form tasks (pair device, new emulator) | Title, grouped content, **one** default action bottom-trailing, Cancel with Esc |
