<p align="center">
  <img src="Ristretto/AppIcon.icon/Assets/rosetta.png" alt="Ristretto logo" width="200" height="200">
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

> [!NOTE]
> If macOS says Ristretto "can't be opened" or is "from an unidentified developer", the build you downloaded isn't notarized by Apple. Open **System Settings › Privacy & Security**, scroll down, and click **Open Anyway** next to the Ristretto message. You only have to do this once.
>
> If you prefer the Terminal, this does the same thing:
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/Ristretto.app
> ```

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

Pushing a tag like `v1.0.0` runs the [Build workflow](.github/workflows/build.yml), which builds a universal app and attaches the zip and its SHA-256 checksum to a new GitHub release.

By default the app is ad-hoc signed. To ship a signed and notarized build, add these repository secrets and the workflow uses them automatically:

| Secret | Value |
| --- | --- |
| `DEVELOPER_ID_P12` | Your Developer ID Application certificate and key, exported as `.p12` and base64-encoded |
| `DEVELOPER_ID_P12_PASSWORD` | The password of that `.p12` |
| `APPLE_ID` | The Apple ID of your developer account |
| `APPLE_TEAM_ID` | Your team ID |
| `APPLE_APP_PASSWORD` | An app-specific password for that Apple ID |

## Acknowledgements

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) by Sindre Sorhus, for the global shortcuts and the recorder in Settings.

## License

Ristretto is released under the [MIT License](LICENSE).
