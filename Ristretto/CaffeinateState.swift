import AppKit
import Combine
import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let toggleSystem = Self("toggleSystem")
    static let toggleDisplay = Self("toggleDisplay")
}

@MainActor
final class CaffeinateState: ObservableObject {
    @Published var isActive = false
    @Published var displaySleepPrevented = false

    private var process: Process?
    private let hud = HUDController()

    init() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.terminateAll()
            }
        }

        KeyboardShortcuts.onKeyUp(for: .toggleSystem) { [weak self] in
            guard let self else { return }
            self.toggleSystem()
            self.hud.show(
                icon: self.isActive ? "cup.and.saucer.fill" : "cup.and.saucer",
                label: self.isActive ? "Caffeinated" : "Decaffeinated"
            )
        }
        KeyboardShortcuts.onKeyUp(for: .toggleDisplay) { [weak self] in
            guard let self else { return }
            self.toggleDisplay()
            self.hud.show(
                icon: self.displaySleepPrevented ? "sun.max.fill" : "sun.horizon",
                label: self.displaySleepPrevented ? "Keeping Display Awake" : "Display Timeout Restored"
            )
        }
    }

    func toggleSystem() {
        if isActive {
            stop()
        } else {
            start(displaySleep: displaySleepPrevented)
        }
    }

    func toggleDisplay() {
        let newDisplayState = !displaySleepPrevented
        if isActive {
            stop()
            start(displaySleep: newDisplayState)
        } else {
            start(displaySleep: true)
        }
    }

    func start(displaySleep: Bool) {
        var args = ["-i", "-m", "-s"]
        if displaySleep { args.append("-d") }

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        p.arguments = args
        p.terminationHandler = { [weak self] terminated in
            DispatchQueue.main.async {
                guard let self, self.process === terminated else { return }
                self.isActive = false
                self.displaySleepPrevented = false
                self.process = nil
            }
        }

        do {
            try p.run()
            process = p
            isActive = true
            self.displaySleepPrevented = displaySleep
        } catch {
            isActive = false
        }
    }

    func stop() {
        process?.terminationHandler = nil
        process?.terminate()
        process = nil
        isActive = false
        displaySleepPrevented = false
    }

    private func terminateAll() {
        stop()

        // Kill any caffeinate processes whose parent is this app (orphans from glitches).
        // pgrep -P <pid> only matches direct children, so independent caffeinate
        // instances started elsewhere are never touched.
        let myPID = ProcessInfo.processInfo.processIdentifier
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        task.arguments = ["-P", "\(myPID)", "caffeinate"]
        let pipe = Pipe()
        task.standardOutput = pipe
        try? task.run()
        task.waitUntilExit()

        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        for line in output.components(separatedBy: .newlines) {
            if let pid = pid_t(line.trimmingCharacters(in: .whitespaces)) {
                kill(pid, SIGTERM)
            }
        }
    }
}
