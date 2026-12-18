import AppKit
import SwiftUI

/// The contents of the menu bar menu. Uses only standard menu controls so the
/// system draws everything natively.
struct MenuContent: View {
    @EnvironmentObject var state: CaffeinateState
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Toggle(isOn: Binding(
            get: { state.isActive },
            set: { _ in state.toggleSystem() }
        )) {
            Label("Keep Mac Awake", systemImage: "cup.and.saucer")
        }

        Toggle(isOn: Binding(
            get: { state.displaySleepPrevented },
            set: { _ in state.toggleDisplay() }
        )) {
            Label("Keep Display Awake", systemImage: "display")
        }

        Divider()

        Button {
            SettingsWindow.open(using: openSettings)
        } label: {
            Label("Settings…", systemImage: "gearshape")
        }
        .keyboardShortcut(",")

        Button {
            NSApp.terminate(nil)
        } label: {
            Label("Quit Ristretto", systemImage: "power")
        }
        .keyboardShortcut("q")
    }
}

/// Ristretto is a menu bar (agent) app, so it is never the active app on its own.
/// Opening Settings without activating leaves the window buried behind whatever
/// app was frontmost; this brings it to the front and gives it focus.
@MainActor
enum SettingsWindow {
    static func open(using openSettings: OpenSettingsAction) {
        NSApp.activate()
        openSettings()
        // The window is created asynchronously; raise it once it exists.
        DispatchQueue.main.async { bringToFront() }
    }

    static func bringToFront() {
        guard let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "com_apple_SwiftUI_Settings_window" })
            ?? NSApp.windows.first(where: { $0.isVisible && $0.canBecomeKey && !$0.className.contains("StatusBar") })
        else { return }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }
}
