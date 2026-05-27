import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: CaffeinateState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Prevent system sleep", isOn: Binding(
                get: { state.isActive },
                set: { _ in state.toggleSystem() }
            ))

            Toggle("Prevent display sleep", isOn: Binding(
                get: { state.displaySleepPrevented },
                set: { _ in state.toggleDisplay() }
            ))
            .disabled(!state.isActive)

            Divider()

            SettingsLink {
                Text("Settings…")
            }

            Button("Quit") { NSApp.terminate(nil) }
        }
        .padding()
        .frame(width: 220)
    }
}
