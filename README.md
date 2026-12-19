<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/icon/dark.png">
    <img src="docs/icon/light.png" width="200" alt="Ristretto app icon">
  </picture>
</p>

# Ristretto

A tiny macOS menu bar app that keeps your Mac awake, built on Apple's own `caffeinate`.

Click the cup in the menu bar to stop your Mac from sleeping, and optionally keep the display on too. Turn it off when you're done and your normal energy settings take over again.

## Features

- **Keep Mac Awake**: prevents idle, disk, and system sleep.
- **Keep Display Awake**: also stops the display from dimming and sleeping.
- **Global keyboard shortcuts** for both toggles, with an on-screen confirmation.
- **Launch at login.**
- Native macOS menu and settings window that follow the system look (Liquid Glass on macOS 26 and later).
- No Dock icon, no background services, no network access. When you quit Ristretto, everything it started stops with it.

## Requirements

macOS 26 Tahoe or later, on Apple silicon or Intel.

## Install

1. Download the latest `Ristretto-x.y.z.zip` from [Releases](../../releases/latest).
2. Unzip it and drag **Ristretto.app** into your **Applications** folder.
3. Open Ristretto. A cup icon appears in the menu bar.

Releases from 1.2.0 on are signed with a Developer ID and notarized by Apple, so they open like any other app.

> [!NOTE]
> Versions before 1.2.0 aren't notarized. If macOS says one "can't be opened", open **System Settings › Privacy & Security** and click **Open Anyway** next to the Ristretto message, or update to the latest release.

## Usage

| Menu item | What it does |
| --- | --- |
| Keep Mac Awake | Stops your Mac from going to sleep. The menu bar cup fills in while it's on. |
| Keep Display Awake | Keeps the screen on as well. Turning it on also turns on Keep Mac Awake. |
| Settings… | Launch at login and keyboard shortcuts. |
| Quit Ristretto | Quits, and your normal sleep settings take over again. |

Keyboard shortcuts are off until you set them in **Settings › Keyboard Shortcuts**. They work from any app.

## How it works

Ristretto runs `/usr/bin/caffeinate` while it's on:

| Mode | Command |
| --- | --- |
| Keep Mac Awake | `caffeinate -i -m -s` |
| Keep Display Awake | `caffeinate -i -m -s -d` |

`-s` (prevent system sleep) only applies while your Mac is on AC power, as described in `man caffeinate`. On battery, idle sleep is still prevented by `-i`.

Ristretto only stops `caffeinate` processes that it started. Any you run yourself in Terminal are left alone.

## Build from source

You need Xcode 26 or later.

```bash
git clone https://github.com/heyitsbarish/Ristretto.git
```

```bash
cd Ristretto && open Ristretto.xcodeproj
```

Then pick the **Ristretto** scheme and press ⌘R. Xcode fetches the one dependency, [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts), with Swift Package Manager.

To build a release from the command line without a signing team:

```bash
xcodebuild -project Ristretto.xcodeproj -scheme Ristretto -configuration Release -derivedDataPath build CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="-" DEVELOPMENT_TEAM="" build
```

The app ends up in `build/Build/Products/Release/Ristretto.app`.

### Releases

Pushing a tag like `v1.2.0` runs the [Build workflow](.github/workflows/build.yml). It builds a universal app, signs it with a Developer ID, has Apple notarize it, checks that Gatekeeper accepts it, and attaches the zip and its SHA-256 checksum to a new GitHub release. A tag build fails rather than publish an app that isn't notarized.

Other builds are notarized too when the secrets are available, and stay ad-hoc signed when they aren't, as in forks.

The workflow needs these repository secrets, under **Settings › Secrets and variables › Actions**:

| Secret | Value |
| --- | --- |
| `DEVELOPER_ID_P12` | Your Developer ID Application certificate and its private key, exported from Keychain Access as `.p12` and base64-encoded |
| `DEVELOPER_ID_P12_PASSWORD` | The password you gave that `.p12` |
| `APPLE_ID` | The Apple Account email of your developer account |
| `APPLE_TEAM_ID` | Your 10-character team ID, shown in the Membership section of your developer account |
| `APPLE_APP_PASSWORD` | An app-specific password for that Apple Account, created at [account.apple.com](https://account.apple.com) |

## Acknowledgements

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) by Sindre Sorhus, for the global shortcuts and the recorder in Settings.

## License

Ristretto is released under the [MIT License](LICENSE).
