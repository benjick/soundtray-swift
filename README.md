# SoundTray

A macOS menu bar app for switching audio devices via profiles. Create profiles with prioritized device lists, and SoundTray automatically switches to the best available device when things connect/disconnect.

![Tray Menu](.github/tray.png)

![Profile Creator](.github/profile-creator.png)

## Features

- **Profiles** — Save device configurations (e.g., "Work", "Gaming", "Podcast")
- **Priority lists** — First connected device in your list wins
- **Auto-switch** — Automatically switches when devices connect/disconnect
- **Manual override** — Pick a device outside your profile and auto-switch pauses

## Install

```bash
npm run install
```

## Development

Requires macOS 14+ and Swift 5.9+.

```bash
npm run dev      # run debug build
npm run build    # compile (debug)
npm run install  # build + install to /Applications
npm run clean    # remove build artifacts
```

## License

MIT
