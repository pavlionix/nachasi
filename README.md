# Nachasi — На часи

A minimal macOS menu bar app that shows how much of the year has passed — as a circular arc in your menu bar.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue) ![Swift](https://img.shields.io/badge/Swift-5.9-orange)

## Features

- Circular arc icon that fills as the year progresses
- Popover with exact percentage, days elapsed, and days remaining
- Adjustable line thickness, arc opacity, and color
- Launch at login support
- No dock icon — lives entirely in the menu bar

## Requirements

- macOS 13 Ventura or later
- Xcode Command Line Tools (`xcode-select --install`)

## Install

### Option A — Download

Download `Nachasi.zip` from the [latest release](https://github.com/pavlionix/nachasi/releases/latest), unzip, and move `Nachasi.app` to `/Applications`.

Because the app is not notarized, macOS will block it on first launch. To allow it, run:

```bash
xattr -cr /Applications/Nachasi.app
```

Then open the app normally.

### Option B — Build from source

```bash
git clone https://github.com/pavlionix/nachasi.git
cd nachasi
make install   # builds and copies Nachasi.app to /Applications
```

Then open `/Applications/Nachasi.app`.

## Usage

Click the arc icon in the menu bar to open the popover. Expand **Settings** to adjust appearance or enable launch at login.

## Build commands

| Command | Description |
|---|---|
| `make debug` | Debug build, launches immediately |
| `make run` | Release build, launches immediately |
| `make install` | Release build, copies to `/Applications` |
| `make test` | Run unit tests |
| `make clean` | Remove build artifacts |

## License

MIT
