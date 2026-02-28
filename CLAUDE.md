# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
make debug    # Build debug .app bundle and launch (no terminal blocking)
make run      # Build release .app bundle and launch
make install  # Build release and copy to /Applications
make clean    # Remove build artifacts and .app bundle
```

Raw Swift build (for compilation checks only — bare binary blocks terminal):
```bash
swift build
```

## Architecture

A minimal macOS menu bar app (SwiftUI, macOS 13+) using `MenuBarExtra` with `.window` style.

**Data flow:** `YearCalculator` (pure static computations) → `YearProgressState` (ObservableObject, 60s timer) + `SettingsStore` (UserDefaults-backed) → `AppDelegate` (NSStatusItem + NSPopover) → `PopoverView`.

- `YearCalculator` — all date math, no state
- `YearProgressState` — bridges calculator to SwiftUI reactivity via 60s timer
- `SettingsStore` — lineWidth, arcOpacity, colorKey persisted in UserDefaults
- `AppDelegate` — NSStatusItem with circular arc icon, NSPopover with hover show/hide, observes both state and settings via Combine
- `PopoverView` — popover UI with collapsible settings section (thickness, opacity, color, launch at login via SMAppService)
- `Info.plist` — CFBundleIdentifier required for SMAppService; LSUIElement hides dock icon
- `Makefile` — assembles proper `.app` bundle with ad-hoc codesign (required for hover + SMAppService)
