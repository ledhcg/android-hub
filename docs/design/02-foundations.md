# Foundations

All values are defined in `Sources/AndroidHub/Design/DesignTokens.swift`.

## Colour

Graphite uses adaptive sRGB pairs for surfaces and actions. Native controls retain the system accent.

| Role | Token / API | Use |
|---|---|---|
| Canvas | `Surface.canvas` | Window and detail background. Toolbar and content share it: no visible seam |
| Card | `Surface.card` | Floating panels and grouped content sitting on the canvas |
| Well | `Surface.well` | Recessed output: logs, errors, command results |
| Text | `Surface.ink`, `Surface.muted` (or `.primary`, `.secondary`, `.tertiary`) | Muted or secondary for supporting text, tertiary for hints |
| Interactive | system accent (`.tint`) | Native controls, links and list selection. **Never override the accent.** |
| Warning / error / success | `Surface.warning`, `Surface.error`, `Surface.success` | State only (chips, banners, indicators), always paired with text or an icon |
| Viewer | `Surface.viewer` | Black device bezel around the unchanged stream |
| Primary action | `Surface.ink` and `Surface.inverse` | Charcoal in light mode, near-white in dark mode |
| Controls | `Surface.interactive`, `Surface.selected`, `Surface.hover`, `Surface.pressed` | Tiles, tabs and buttons |

Rules: never encode meaning in colour alone; never put body text on a tinted background below 4.5:1 contrast; do not hard-code
hex values in views.

## Typography

System font (SF) through text styles, via `TypeRole`:

| Role | Token | Use |
|---|---|---|
| Title | `TypeRole.title` | Empty-state and page titles |
| Section | `TypeRole.section` | Sheet and popover section titles, the selected item's name. Panel groups use `GraphiteGroup` |
| Body | `TypeRole.body` | Primary content, row titles |
| Secondary | `TypeRole.secondary` | One-line explanations, row subtitles |
| Caption | `TypeRole.caption` | Hints, counters, row metadata |
| Mono | `TypeRole.mono` | Logs, serials, paths, command output |

Rules: no fixed point sizes except icon glyphs; at most two weights per screen (regular + semibold); sentence case for
descriptions, Title Case for buttons, menu items and window titles.

## Spacing

4-pt scale: `Space.xs 4 · sm 8 · md 12 · lg 16 · xl 24 · xxl 32`.
Inside a group use `sm`/`md`; between groups `lg`/`xl`; around a screen's content `lg`; empty states `xl`. No other values.

## Radius

`Radius.control 8` (fields, chips, wells) · `Radius.card 12` (cards, grouped content) · `Radius.panel 16` (sidebar,
inspector). Always `.continuous` corners. Capsules for floating bars, pills and toasts.

## Elevation and material

- Flat by default. Separation comes from surface contrast and whitespace, not borders and shadows.
- Transient overlays (input composition, toasts) use **Liquid Glass** via `glassSurface(in:)`, which falls back to a
  material before macOS 26. Use glass for controls that float over content only, never for panels or rows.
- No dividers, row separators or ruled headers. The sidebar and inspector float (`floatingPanel()`); only they and the control
  bar have a shadow.

## Iconography

Use `HubIcon` and a typed `HubGlyph` from `Design/HubIcon.swift`. Draw original paths on a 24 pt grid with round
caps and joins. The standard stroke is 1.75 pt at design size and 2.15 pt for selected tabs. Use 18 pt in toolbars
and 32 pt in status tiles. Set an accessibility label and help on every icon-only button.

## Motion

Short (≤ 0.25 s), purposeful (state change, appearance of a toast), using system springs/ease. No decorative animation. All
non-essential motion is disabled under Reduce Motion.
