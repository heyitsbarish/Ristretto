import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: CaffeinateState

    var body: some View {
        VStack(spacing: 6) {
            ToggleButton(
                label: "System Sleep",
                icon: state.isActive ? "moon.zzz.fill" : "moon.zzz",
                isOn: state.isActive,
                action: { state.toggleSystem() }
            )

            ToggleButton(
                label: "Display Sleep",
                icon: state.displaySleepPrevented ? "sun.max.fill" : "sun.horizon",
                isOn: state.displaySleepPrevented,
                disabled: !state.isActive,
                action: { state.toggleDisplay() }
            )

            Divider().padding(.vertical, 2)

            SettingsLink { Text("Settings…") }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)

            Button("Quit") { NSApp.terminate(nil) }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)
        }
        .padding(10)
        .frame(width: 220)
    }
}

private struct ToggleButton: View {
    let label: String
    let icon: String
    let isOn: Bool
    var disabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .frame(width: 22)
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isOn
                        ? AnyShapeStyle(Color.accentColor.opacity(0.22))
                        : AnyShapeStyle(Material.regularMaterial))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.accentColor.opacity(isOn ? 0.38 : 0.08), lineWidth: 0.5)
            }
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.45 : 1)
        .animation(.easeInOut(duration: 0.15), value: isOn)
    }
}
