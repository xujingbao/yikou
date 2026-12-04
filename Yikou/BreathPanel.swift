import AppKit
import SwiftUI

@MainActor
final class BreathPanelController: NSObject, NSWindowDelegate {
    static let shared = BreathPanelController()

    private var panel: NSPanel?

    func show() {
        present(height: 360)
    }

    func present(height: CGFloat) {
        let panel = ensurePanel()
        panel.title = Language.s("一口", "Yikou")
        panel.setContentSize(NSSize(width: 320, height: height))
        if !panel.isVisible {
            panel.center()
        }
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        panel?.orderOut(nil)
    }

    func windowWillClose(_ notification: Notification) {
        BreathModel.shared.halt()
    }

    private func ensurePanel() -> NSPanel {
        if let panel { return panel }
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 360),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        panel.title = Language.s("一口", "Yikou")
        panel.appearance = BreathModel.shared.theme.nsAppearance
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: BreathView(model: .shared))
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        self.panel = panel
        return panel
    }
}

extension BreathPanelController {
    func installEscape() {
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard event.keyCode == 53, self.panel?.isKeyWindow == true else { return event }
            BreathModel.shared.stop()
            return nil
        }
    }
}
