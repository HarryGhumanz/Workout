import SwiftUI
import WebKit

/// The live site in a full-screen WKWebView.
///
/// The page is told it runs inside the shell through `window.HealthShell`
/// (added before any page script runs), and talks back through the
/// `health` message handler. Every push to GitHub updates the app with
/// no rebuild, and the page's own service worker keeps it working offline.
struct ShellWebView: UIViewRepresentable {
    let bridge: HealthBridge

    /// The live GitHub Pages site. A test build can point elsewhere by
    /// launching with the WORKOUT_URL environment variable, for example
    /// a local server at http://localhost:8765/.
    static var startURL: URL {
        if let override = ProcessInfo.processInfo.environment["WORKOUT_URL"],
           let url = URL(string: override) {
            return url
        }
        return URL(string: "https://harryghumanz.github.io/Workout/")!
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.websiteDataStore = .default()

        let controller = WKUserContentController()
        let marker = """
        window.HealthShell = {
          available: true,
          platform: "ios",
          send: function (msg) {
            try { window.webkit.messageHandlers.health.postMessage(msg); } catch (e) {}
          }
        };
        """
        controller.addUserScript(WKUserScript(source: marker, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        controller.add(WeakMessageHandler(bridge), name: "health")
        config.userContentController = controller

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 5 / 255, green: 11 / 255, blue: 22 / 255, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        // The page handles the notch and home indicator itself
        // (viewport-fit=cover and safe-area padding).
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = false
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        #endif
        webView.navigationDelegate = context.coordinator

        bridge.webView = webView
        webView.load(URLRequest(url: Self.startURL))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(bridge: bridge) }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let bridge: HealthBridge
        var pendingDownloads: [ObjectIdentifier: URL] = [:]
        init(bridge: HealthBridge) { self.bridge = bridge }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            bridge.pageDidLoad()
        }

        /// Links that leave the app's own site open in Safari, so the
        /// shell never turns into a general browser.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // "Back up my logs" saves through a download link: hand it to
            // the download handler below instead of navigating.
            if action.shouldPerformDownload { return decisionHandler(.download) }
            guard let url = action.request.url else { return decisionHandler(.allow) }
            let home = ShellWebView.startURL
            let sameSite = url.host == home.host && url.port == home.port
            if action.navigationType == .linkActivated && !sameSite && url.scheme != "blob" && url.scheme != "data" {
                UIApplication.shared.open(url)
                return decisionHandler(.cancel)
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            decisionHandler(response.canShowMIMEType ? .allow : .download)
        }

        func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
            download.delegate = self
        }

        func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
            download.delegate = self
        }
    }
}

/// Backup files: saved to a temporary folder, then offered through the
/// share sheet so they can go to Files, iCloud Drive, AirDrop or Mail.
extension ShellWebView.Coordinator: WKDownloadDelegate {
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse,
                  suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let dest = dir.appendingPathComponent(suggestedFilename.isEmpty ? "workout_backup.json" : suggestedFilename)
        pendingDownloads[ObjectIdentifier(download)] = dest
        completionHandler(dest)
    }

    func downloadDidFinish(_ download: WKDownload) {
        guard let url = pendingDownloads.removeValue(forKey: ObjectIdentifier(download)) else { return }
        DispatchQueue.main.async {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let root = scene.keyWindow?.rootViewController else { return }
            var top = root
            while let presented = top.presentedViewController { top = presented }
            let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            sheet.popoverPresentationController?.sourceView = top.view
            top.present(sheet, animated: true)
        }
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        pendingDownloads.removeValue(forKey: ObjectIdentifier(download))
    }
}

/// WKUserContentController keeps a strong reference to its handlers;
/// this wrapper avoids a retain cycle with the bridge.
final class WeakMessageHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(controller, didReceive: message)
    }
}
