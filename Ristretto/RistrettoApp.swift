import AppKit
import KeyboardShortcuts
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}

@main
struct RistrettoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var state = CaffeinateState()

    var body: some Scene {
        MenuBarExtra("Ristretto", systemImage: state.isActive ? "cup.and.saucer.fill" : "cup.and.saucer") {
            ContentView()
                .environmentObject(state)
        }
        .menuBarExtraStyle(.window)

        Settings {
            Form {
                KeyboardShortcuts.Recorder("Toggle system sleep:", name: .toggleSystem)
                KeyboardShortcuts.Recorder("Toggle display sleep:", name: .toggleDisplay)
            }
            .padding()
            .frame(width: 300)
        }
    }
}
