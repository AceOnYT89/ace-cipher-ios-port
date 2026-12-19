import UIKit
import WebKit

final class ViewController: UIViewController, WKNavigationDelegate {

    private var webView: WKWebView!
    private let backgroundShade = UIColor(red: 10.0 / 255.0, green: 10.0 / 255.0, blue: 10.0 / 255.0, alpha: 1.0)

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }

    override func loadView() {
        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(AppSchemeHandler(), forURLScheme: "acecipher")

        let web = WKWebView(frame: .zero, configuration: configuration)
        web.navigationDelegate = self
        web.isOpaque = false
        web.backgroundColor = backgroundShade
        web.scrollView.backgroundColor = backgroundShade
        web.scrollView.contentInsetAdjustmentBehavior = .never

        webView = web
        view = web
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = backgroundShade
        if let url = URL(string: "acecipher://app/index.html") {
            webView.load(URLRequest(url: url))
        }
    }

    // Keep the app inside its own page; send any web links to Safari.
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }
        let scheme = (url.scheme ?? "").lowercased()
        if scheme == "acecipher" || scheme == "about" {
            decisionHandler(.allow)
            return
        }
        if scheme == "http" || scheme == "https" {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        decisionHandler(.cancel)
    }

    // If iOS frees the page's memory in the background, bring it back.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }
}
