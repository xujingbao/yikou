import AppKit
import SwiftUI

@main
struct YikouApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = BreathModel.shared

    var body: some Scene {
        MenuBarExtra {
            MenuView(model: model)
        } label: {
            Text(model.step == .inhale ? model.s("吸气", "Inhale") : model.step == .exhale ? model.s("呼气", "Exhale") : model.s("一口", "Yikou"))
        }
        .menuBarExtraStyle(.window)

        Window(model.s("一口设置", "Yikou Settings"), id: "settings") {
            SettingsView(model: model)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 440, height: 640)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        BreathPanelController.shared.installEscape()
        Task { @MainActor in
            UpdateCenter.shared.check(reportFailure: false)
        }
        BreathHotKey.use(
            keyCode: BreathModel.shared.hotKeyCode,
            modifiers: BreathModel.shared.hotKeyModifiers,
            retry: true
        )
        DispatchQueue.main.async {
            BreathHotKey.reinstall()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        BreathHotKey.remove()
    }
}
