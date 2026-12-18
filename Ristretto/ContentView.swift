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

/// Ristretto is a menu bar (agent) app, so macOS doesn't treat it as a regular
/// app that can take focus: its windows can come to the front without becoming
/// key. While Settings is open, Ristretto becomes a regular app (with a Dock
/// icon, like most menu bar apps) so it can be activated properly, then goes
/// back to being menu-bar-only when the window closes.
@MainActor
enum SettingsWindow {
    private static let identifier = "com_apple_SwiftUI_Settings_window"
    private static var closeObserver: NSObjectProtocol?

    static func open(using openSettings: OpenSettingsAction) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
        openSettings()
        // Let the menu finish closing and the window get created, then focus it.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { bringToFront() }
    }

    static func bringToFront() {
        guard let window = NSApp.windows.first(where: { $0.identifier?.rawValue == identifier }) else { return }
        if NSApp.activationPolicy() != .regular {
            NSApp.setActivationPolicy(.regular)
        }
        observeClose(of: window)
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private static func observeClose(of window: NSWindow) {
        guard closeObserver == nil else { return }
        closeObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: window,
            queue: .main
        ) { _ in
            MainActor.assumeIsolated {
                if let closeObserver { NotificationCenter.default.removeObserver(closeObserver) }
                closeObserver = nil
                NSApp.setActivationPolicy(.accessory)
            }
        }
    }
}
