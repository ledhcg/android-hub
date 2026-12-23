# Changelog

All notable changes are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- Refreshed the device sidebar, viewer, inspector panels and setup dialogs with adaptive Graphite surfaces.
  Viewer controls that do not fit move into a More menu, and Stop always stays visible.
- The sidebar and inspector are floating, resizable panels, and dividing lines are gone throughout the app.
- New app icon.
- Added 51 original vector glyphs. Device search, switches, sliders and theme controls now share the same neutral
  styling.

### Fixed

- A compact window could stay black next to a live main window: a new canvas now asks for a frame once it is on screen,
  and asks again if none arrives.
- The device bezel has the same thickness on every side.

### Security

- Cap the size of video packets announced by the device (32 MiB) and of clipboard messages (1 MiB) so a corrupt or hostile
  stream cannot force huge allocations.
- Only apply a device clipboard to the Mac clipboard within 5 seconds of an explicit Cmd+C / Cmd+X; unsolicited clipboard
  messages are ignored.

### Fixed

- Commit lint no longer rejects squash-merge subjects because of the ` (#123)` suffix GitHub appends.

## [0.1.0] - First public release

- `AndroidHub.app`: sidebar, live canvas with input, inspector (Settings, Info, Apps, Files, Logs, Diagnostics).
- `adbctl`: ~45 commands with versioned `--json-output`.
- `AdbKit`, `ScrcpyKit`, `EmulatorKit` libraries.
