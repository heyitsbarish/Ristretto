import KeyboardShortcuts
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Toggle("Launch at Login", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin, perform: { newValue in
                    do {
                        if newValue {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                    } catch {
                        launchAtLogin = SMAppService.mainApp.status == .enabled
                    }
                })

            KeyboardShortcuts.Recorder("Toggle system sleep:", name: .toggleSystem)
            KeyboardShortcuts.Recorder("Toggle display sleep:", name: .toggleDisplay)
        }
        .padding()
        .frame(width: 300)
    }
}
