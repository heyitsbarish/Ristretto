import AppKit
import SwiftUI

@MainActor
final class HUDController {
    private var panel: NSPanel?
    private var dismissTask: Task<Void, Never>?

    func show(icon: String, label: String) {
        dismissTask?.cancel()
        panel?.orderOut(nil)

        let hosting = NSHostingView(rootView: HUDView(icon: icon, label: label))
        let size = hosting.intrinsicContentSize

        let newPanel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        newPanel.level = .statusBar
        newPanel.backgroundColor = .clear
        newPanel.isOpaque = false
        newPanel.hasShadow = false
        newPanel.contentView = hosting
        newPanel.setFrameOrigin(origin(for: size))
        newPanel.alphaValue = 0
        newPanel.orderFrontRegardless()

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.15
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            newPanel.animator().alphaValue = 1
        }

        panel = newPanel

        dismissTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            fadeOut()
        }
    }

    private func fadeOut() {
        guard let p = panel else { return }
        panel = nil
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.25
            p.animator().alphaValue = 0
        }, completionHandler: {
            p.orderOut(nil)
        })
    }

    private func origin(for size: CGSize) -> NSPoint {
        let statusWindow = NSApp.windows.first {
            NSStringFromClass(type(of: $0)).contains("StatusBar")
        }
        let screen = NSScreen.main?.frame ?? .zero
        let padding: CGFloat = 8

        let x = statusWindow.map { $0.frame.midX - size.width / 2 }
                 ?? (screen.maxX - size.width - 20)
        let y = screen.maxY - NSStatusBar.system.thickness - size.height - padding

        return NSPoint(x: max(x, 8), y: y)
    }
}

private struct HUDView: View {
    let icon: String
    let label: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .symbolRenderingMode(.hierarchical)
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .fixedSize()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .frame(minWidth: 190)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 10, y: 3)
        .padding(2)
    }
}
