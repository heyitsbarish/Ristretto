import KeyboardShortcuts
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginItemError: String?

    var body: some View {
        Form {
            Section {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, newValue in
                        setLaunchAtLogin(newValue)
                    }
            } footer: {
                if let loginItemError {
                    Text(loginItemError)
                        .foregroundStyle(.red)
                        .font(.callout)
                }
            }

            Section {
                LabeledContent("Keep Mac awake") {
                    KeyboardShortcuts.Recorder(for: .toggleSystem)
                }
                LabeledContent("Keep display awake") {
                    KeyboardShortcuts.Recorder(for: .toggleDisplay)
                }
            } header: {
                Text("Keyboard Shortcuts")
            } footer: {
                Text("Global shortcuts work from any app.")
                    .foregroundStyle(.secondary)
                    .font(.callout)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            SettingsWindow.bringToFront()
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        let service = SMAppService.mainApp
        let isEnabled = service.status == .enabled
        guard enabled != isEnabled else { return }
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
            launchAtLogin = service.status == .enabled
        }
    }
}
