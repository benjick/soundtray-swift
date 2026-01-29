# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SoundTray is a macOS menu bar application for switching audio input/output devices via user-defined profiles. Core philosophy: "Frictionless Switching" - 2 clicks max to change audio context.

**Tech Stack:** Swift 5.9+, SwiftUI (Profile Creator window), AppKit (menu bar), CoreAudio (device management), macOS 14+ (Sonoma)

## Build Commands

```bash
swift build              # Build project
swift build -c release   # Release build
swift run                # Build and run
```

Or open with Xcode: `open SoundTray.xcodeproj` then Cmd+R to run.

## Architecture

```
SoundTray/
├── App/                 # App entry point, AppDelegate for menu bar
├── Models/              # AudioDevice, Profile, Config, AppState
├── Services/            # AudioDeviceManager (CoreAudio), ConfigManager, AutoSwitchService
├── Views/               # SwiftUI Profile Creator window and components
└── MenuBar/             # NSStatusItem management, menu construction
```

**Key architectural decisions:**
- **LSUIElement app**: Runs as menu bar only (no dock icon by default)
- **Device UID persistence**: Use stable UIDs (strings), not AudioObjectIDs (integers that change on reconnect)
- **Observable pattern**: `AppState` uses Swift 5.9 `@Observable` macro
- **Config location**: `~/Library/Application Support/SoundTray/config.json`

## Core Concepts

**Profiles**: Named configurations with ordered input/output device priority lists. First connected device in list becomes active.

**Auto-switch triggers**: Device connect/disconnect, profile activation, 2-second polling

**User override**: When user manually selects a device outside active profile's list, auto-switching pauses until a profile is explicitly activated.

## Commit Style

Conventional commits: `type(scope): description`

Types: `feat`, `fix`, `refactor`, `docs`, `chore`, `test`, `style`

## Working Guidelines

- Do not run the app - user will test manually
- Run `swift build` to verify code compiles
- Prefer editing existing files over creating new ones
