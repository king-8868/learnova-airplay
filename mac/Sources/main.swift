import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var model: AppModel!
    private var window: NSWindow!
    private var activity: NSObjectProtocol?

    func applicationDidFinishLaunching(_ n: Notification) {
        Log.start()
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Learnova AirPlay Receiver")
        model = AppModel()
        window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 1280, height: 800),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = "Learnova AirPlay — 多设备无线投屏接收端 (WNWK)"
        window.contentMinSize = CGSize(width: 960, height: 620)
        window.collectionBehavior = .fullScreenPrimary
        window.isReleasedWhenClosed = false
        window.delegate = self
        let host = NSHostingView(rootView: RootView(m: model))
        host.sizingOptions = []
        window.contentView = host
        window.center()
        window.setFrameAutosaveName("Main")
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(nil)
        model.window = window
        NSApp.activate(ignoringOtherApps: true)
        model.start()

        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self, e.window === self.window else { return e }
            let mods = e.modifierFlags.intersection([.command, .control, .option, .shift])
            if e.keyCode == 103 { self.model.toggleFullscreen(); return nil }  // F11
            if e.keyCode == 53, self.model.fullscreen { self.model.toggleFullscreen(); return nil }  // Esc
            let editing = self.window.firstResponder is NSTextView
            if !editing, e.charactersIgnoringModifiers == "z", mods == .command || mods == .control { self.model.canvas.undo(); return nil }
            return e
        }
    }

    func windowWillEnterFullScreen(_ n: Notification) { model.fullscreen = true; window.backgroundColor = .black }
    func windowDidFailToEnterFullScreen(_ w: NSWindow) { model.fullscreen = false }
    func windowWillExitFullScreen(_ n: Notification) { model.fullscreen = false; window.backgroundColor = .windowBackgroundColor }

    func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ a: NSApplication) -> NSApplication.TerminateReply {
        guard model?.recording == true else { return .terminateNow }
        Task { @MainActor in
            await model.stopRecording(notify: false)
            a.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func applicationWillTerminate(_ n: Notification) { model?.shutdown() }
}

private func mainMenu() -> NSMenu {
    func sub(_ title: String, _ items: [(String, Selector?, String, NSEvent.ModifierFlags)]) -> NSMenuItem {
        let menu = NSMenu(title: title)
        for (t, sel, key, mods) in items {
            if t.isEmpty { menu.addItem(.separator()); continue }
            let i = NSMenuItem(title: t, action: sel, keyEquivalent: key)
            i.keyEquivalentModifierMask = mods
            menu.addItem(i)
        }
        let item = NSMenuItem()
        item.submenu = menu
        return item
    }
    let m = NSMenu()
    m.addItem(sub("Learnova AirPlay", [
        ("关于 Learnova AirPlay", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), "", []),
        ("", nil, "", []),
        ("隐藏 Learnova AirPlay", #selector(NSApplication.hide(_:)), "h", .command),
        ("", nil, "", []),
        ("退出 Learnova AirPlay", #selector(NSApplication.terminate(_:)), "q", .command)]))
    m.addItem(sub("编辑", [
        ("撤销", Selector(("undo:")), "z", .command),
        ("", nil, "", []),
        ("剪切", #selector(NSText.cut(_:)), "x", .command),
        ("拷贝", #selector(NSText.copy(_:)), "c", .command),
        ("粘贴", #selector(NSText.paste(_:)), "v", .command),
        ("全选", #selector(NSText.selectAll(_:)), "a", .command)]))
    m.addItem(sub("窗口", [
        ("最小化", #selector(NSWindow.performMiniaturize(_:)), "m", .command),
        ("关闭", #selector(NSWindow.performClose(_:)), "w", .command),
        ("切换全屏", #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control])]))
    return m
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.mainMenu = mainMenu()
app.setActivationPolicy(.regular)
app.run()
