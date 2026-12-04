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
            Text(model.step == .inhale ? "吸气" : model.step == .exhale ? "呼气" : "一口")
        }
        .menuBarExtraStyle(.window)

        Window("一口设置", id: "settings") {
            SettingsView(model: model)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 440, height: 500)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        BreathPanelController.shared.installEscape()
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
