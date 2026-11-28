// Uni Task Schedule: a small native Mac app around the planner page.
// Runs fully offline. All data is saved to
//   ~/Library/Application Support/Uni Task Schedule/data.json
// with one backup per day in the "Backups" folder next to it (the last 30 are kept).

import Cocoa
import WebKit

final class AppDelegate: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    let fm = FileManager.default

    var dataDir: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Uni Task Schedule", isDirectory: true)
    }
    var dataFile: URL { dataDir.appendingPathComponent("data.json") }
    var backupDir: URL { dataDir.appendingPathComponent("Backups", isDirectory: true) }

    func applicationDidFinishLaunching(_ notification: Notification) {
        try? fm.createDirectory(at: backupDir, withIntermediateDirectories: true)
        buildMenu()

        // Hand the saved data to the page before its own script runs.
        let stored = (try? Data(contentsOf: dataFile)) ?? Data("null".utf8)
        let b64 = stored.base64EncodedString()
        let bootScript = """
        window.__UTS_LOCAL__ = true;
        try {
          const b = atob('\(b64)'); const u = new Uint8Array(b.length);
          for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i);
          window.__UTS_DATA__ = JSON.parse(new TextDecoder().decode(u));
        } catch (e) { window.__UTS_DATA__ = null; }
        """
        let content = WKUserContentController()
        content.addUserScript(WKUserScript(source: bootScript, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        content.add(self, name: "store")   // page -> save data file
        content.add(self, name: "clip")    // page -> copy text to the clipboard
        content.add(self, name: "reveal")  // page -> show the data file in Finder

        let config = WKWebViewConfiguration()
        config.userContentController = content
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        if #available(macOS 13.3, *) { webView.isInspectable = true }

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1440, height: 940),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        window.title = "Uni Task Schedule"
        window.minSize = NSSize(width: 900, height: 600)
        window.contentView = webView
        window.center()
        window.setFrameAutosaveName("UniTaskScheduleMain")
        window.makeKeyAndOrderFront(nil)

        if let page = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: messages from the page

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        switch message.name {
        case "store":
            if let text = message.body as? String { save(text) }
        case "clip":
            if let text = message.body as? String {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(text, forType: .string)
            }
        case "reveal":
            showData()
        default:
            break
        }
    }

    func save(_ text: String) {
        // Once a day, keep a copy of the previous state before overwriting it.
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        let backup = backupDir.appendingPathComponent("data-\(day.string(from: Date())).json")
        if !fm.fileExists(atPath: backup.path) && fm.fileExists(atPath: dataFile.path) {
            try? fm.copyItem(at: dataFile, to: backup)
            pruneBackups()
        }
        do {
            try Data(text.utf8).write(to: dataFile, options: .atomic)
        } catch {
            webView.evaluateJavaScript("window.__utsSaveFailed && window.__utsSaveFailed()", completionHandler: nil)
        }
    }

    func pruneBackups() {
        guard let items = try? fm.contentsOfDirectory(at: backupDir, includingPropertiesForKeys: nil) else { return }
        let files = items.filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
        for old in files.dropFirst(30) { try? fm.removeItem(at: old) }
    }

    @objc func showData() {
        if fm.fileExists(atPath: dataFile.path) {
            NSWorkspace.shared.activateFileViewerSelecting([dataFile])
        } else {
            NSWorkspace.shared.open(dataDir)
        }
    }

    // Links to websites open in the normal browser, not inside the app.
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, let scheme = url.scheme?.lowercased(),
           ["http", "https", "mailto"].contains(scheme) {
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }

    // MARK: menu bar

    func buildMenu() {
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "About Uni Task Schedule",
                        action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        let show = appMenu.addItem(withTitle: "Show Data in Finder", action: #selector(showData), keyEquivalent: "")
        show.target = self
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Hide Uni Task Schedule", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(withTitle: "Quit Uni Task Schedule", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu

        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit

        let windowItem = NSMenuItem()
        mainMenu.addItem(windowItem)
        let windowMenu = NSMenu(title: "Window")
        windowMenu.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windowMenu.addItem(withTitle: "Zoom", action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        windowMenu.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        windowItem.submenu = windowMenu

        NSApp.mainMenu = mainMenu
        NSApp.windowsMenu = windowMenu
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
