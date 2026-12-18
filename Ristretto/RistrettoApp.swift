import AppKit
import SwiftUI

@main
struct RistrettoApp: App {
    @StateObject private var state = CaffeinateState()

    var body: some Scene {
        MenuBarExtra {
            MenuContent()
                .environmentObject(state)
        } label: {
            Image(systemName: state.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                .accessibilityLabel(state.isActive ? "Ristretto: Awake" : "Ristretto")
        }
        // The native menu style is rendered by the system, so it always matches
        // the current macOS design language (Liquid Glass on macOS 26+).
        .menuBarExtraStyle(.menu)

        Settings {
            SettingsView()
        }
        .windowResizability(.contentSize)
    }
}
