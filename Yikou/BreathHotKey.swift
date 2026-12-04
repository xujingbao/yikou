import AppKit
import Carbon

enum HotKeyRejection: Equatable {
    case pingqi
    case settings
    case modifier
    case unusable
    case taken
}

/// 全局快捷键：立刻开始这一口。不占用屏憩的 ⌘L，也不依赖辅助功能权限。
/// 必须挂在事件分发器上。挂在应用目标上时，菜单栏应用在被点开之前收不到按键。
enum BreathHotKey {
    private static var hotKey: EventHotKeyRef?
    private static var handler: EventHandlerRef?
    private static let signature: OSType = 0x79696B6F
    private static let hotKeyID: UInt32 = 1
    private static var keyCode: UInt32 = UInt32(kVK_ANSI_Y)
    private static var modifiers: UInt32 = UInt32(cmdKey)
    private static var attempts = 0
    private static var allowRetry = true

    static let defaultKeyCode = UInt16(kVK_ANSI_Y)
    static let defaultModifiers = UInt32(cmdKey)

    @discardableResult
    static func use(keyCode: UInt16, modifiers: UInt32, retry: Bool) -> Bool {
        let previousCode = self.keyCode
        let previousModifiers = self.modifiers
        self.keyCode = UInt32(keyCode)
        self.modifiers = modifiers
        attempts = 0
        allowRetry = retry
        reinstall()
        guard hotKey == nil else { return true }
        guard !retry else { return false }
        self.keyCode = previousCode
        self.modifiers = previousModifiers
        allowRetry = false
        reinstall()
        return false
    }

    /// SwiftUI 菜单栏场景起来时可能丢掉第一次注册，启动后再挂一次。
    static func reinstall() {
        remove()
        register()
    }

    /// 录制时卸掉全局热键，按键才能进到设置窗口。保存时会再注册，失败后要再卸一次。
    static func suspend() {
        if let hotKey {
            UnregisterEventHotKey(hotKey)
            self.hotKey = nil
        }
    }

    static func resume() {
        register()
    }

    static func remove() {
        if let hotKey {
            UnregisterEventHotKey(hotKey)
            self.hotKey = nil
        }
        if let handler {
            RemoveEventHandler(handler)
            self.handler = nil
        }
    }

    static func accepts(keyCode: UInt16, modifiers: UInt32) -> Bool {
        rejection(keyCode: keyCode, modifiers: modifiers) == nil
    }

    static func rejection(keyCode: UInt16, modifiers: UInt32) -> HotKeyRejection? {
        if keyCode == UInt16(kVK_ANSI_L), modifiers == UInt32(cmdKey) {
            return .pingqi
        }
        if keyCode == UInt16(kVK_ANSI_Comma), modifiers == UInt32(cmdKey) {
            return .settings
        }
        if modifiers & UInt32(cmdKey | optionKey | controlKey) == 0 {
            return .modifier
        }
        if glyph(for: keyCode) == nil {
            return .unusable
        }
        return nil
    }

    static func label(keyCode: UInt16, modifiers: UInt32) -> String {
        var text = ""
        if modifiers & UInt32(controlKey) != 0 { text += "⌃" }
        if modifiers & UInt32(optionKey) != 0 { text += "⌥" }
        if modifiers & UInt32(shiftKey) != 0 { text += "⇧" }
        if modifiers & UInt32(cmdKey) != 0 { text += "⌘" }
        text += glyph(for: keyCode) ?? ""
        return text
    }

    static func isModifierKey(_ keyCode: UInt16) -> Bool {
        switch Int(keyCode) {
        case kVK_Command, kVK_RightCommand, kVK_Shift, kVK_RightShift,
             kVK_Option, kVK_RightOption, kVK_Control, kVK_RightControl,
             kVK_Function, kVK_CapsLock:
            return true
        default:
            return false
        }
    }

    static func carbonModifiers(_ flags: NSEvent.ModifierFlags) -> UInt32 {
        let device = flags.intersection(.deviceIndependentFlagsMask)
        var mods: UInt32 = 0
        if device.contains(.control) { mods |= UInt32(controlKey) }
        if device.contains(.option) { mods |= UInt32(optionKey) }
        if device.contains(.shift) { mods |= UInt32(shiftKey) }
        if device.contains(.command) { mods |= UInt32(cmdKey) }
        return mods
    }

    private static func register() {
        guard hotKey == nil else { return }
        if handler == nil {
            var spec = EventTypeSpec(
                eventClass: OSType(kEventClassKeyboard),
                eventKind: UInt32(kEventHotKeyPressed)
            )
            InstallEventHandler(GetEventDispatcherTarget(), hotKeyPressed, 1, &spec, nil, &handler)
        }
        let id = EventHotKeyID(signature: signature, id: hotKeyID)
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            id,
            GetEventDispatcherTarget(),
            0,
            &hotKey
        )
        guard status == noErr else {
            hotKey = nil
            guard allowRetry, status != eventHotKeyExistsErr else { return }
            attempts += 1
            guard attempts < 8 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                register()
            }
            return
        }
    }

    /// 物理键码。当前输入法是拼音时没有 Unicode 布局，按键名会空掉，只剩 ⌘。
    private static let keyGlyphs: [UInt16: String] = [
        0x00: "A", 0x01: "S", 0x02: "D", 0x03: "F", 0x04: "H",
        0x05: "G", 0x06: "Z", 0x07: "X", 0x08: "C", 0x09: "V",
        0x0B: "B", 0x0C: "Q", 0x0D: "W", 0x0E: "E", 0x0F: "R",
        0x10: "Y", 0x11: "T", 0x1F: "O", 0x20: "U", 0x22: "I",
        0x23: "P", 0x25: "L", 0x26: "J", 0x28: "K", 0x2D: "N", 0x2E: "M",
        0x12: "1", 0x13: "2", 0x14: "3", 0x15: "4", 0x17: "5",
        0x16: "6", 0x1A: "7", 0x1C: "8", 0x19: "9", 0x1D: "0",
        0x18: "=", 0x1B: "-", 0x1E: "]", 0x21: "[", 0x27: "'",
        0x29: ";", 0x2A: "\\", 0x2B: ",", 0x2C: "/", 0x2F: ".",
        0x32: "`", 0x31: " ", 0x24: "↩", 0x30: "⇥", 0x33: "⌫", 0x75: "⌦",
        0x7B: "←", 0x7C: "→", 0x7D: "↓", 0x7E: "↑",
        0x7A: "F1", 0x78: "F2", 0x63: "F3", 0x76: "F4", 0x60: "F5", 0x61: "F6",
        0x62: "F7", 0x64: "F8", 0x65: "F9", 0x6D: "F10", 0x67: "F11", 0x6F: "F12",
    ]

    private static func glyph(for keyCode: UInt16) -> String? {
        if let text = keyGlyphs[keyCode] {
            if keyCode == 0x31 || text == " " { return Language.s("空格", "Space") }
            return text
        }
        guard let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return nil }
        let data = unsafeBitCast(property, to: CFData.self)
        guard let bytes = CFDataGetBytePtr(data) else { return nil }
        let layout = UnsafePointer<UCKeyboardLayout>(OpaquePointer(bytes))
        var deadKeyState: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        let status = UCKeyTranslate(
            layout,
            keyCode,
            UInt16(kUCKeyActionDisplay),
            0,
            UInt32(LMGetKbdType()),
            OptionBits(kUCKeyTranslateNoDeadKeysBit),
            &deadKeyState,
            chars.count,
            &length,
            &chars
        )
        guard status == noErr, length > 0 else { return nil }
        let text = String(utf16CodeUnits: chars, count: length)
        if text == " " { return Language.s("空格", "Space") }
        guard text.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) }) else { return nil }
        if text.count == 1, let character = text.first, character.isLetter {
            return String(character).uppercased()
        }
        return text
    }
}

private func hotKeyPressed(
    _ next: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let event else { return OSStatus(eventNotHandledErr) }
    var pressed = EventHotKeyID()
    let status = GetEventParameter(
        event,
        EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID),
        nil,
        MemoryLayout<EventHotKeyID>.size,
        nil,
        &pressed
    )
    guard status == noErr, pressed.signature == 0x79696B6F, pressed.id == 1 else {
        return OSStatus(eventNotHandledErr)
    }
    DispatchQueue.main.async {
        BreathModel.shared.beginQuick()
    }
    return noErr
}
