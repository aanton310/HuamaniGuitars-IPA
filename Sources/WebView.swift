import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    @ObservedObject var model: WebViewModel

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.isElementFullscreenEnabled = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.applicationNameForUserAgent = "Version/18.0 Mobile/15E148 Safari/604.1"

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator

        context.coordinator.bind(webView: webView, model: model)

        DispatchQueue.main.async {
            model.webView = webView
        }

        webView.load(URLRequest(url: WebViewModel.homeURL))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private var observations: [NSKeyValueObservation] = []
        private var model: WebViewModel?

        func bind(webView: WKWebView, model: WebViewModel) {
            self.model = model
            observations = [
                webView.observe(\ .isLoading) { view, _ in
                    Task { @MainActor in model.isLoading = view.isLoading }
                },
                webView.observe(\ .estimatedProgress) { view, _ in
                    Task { @MainActor in model.progress = view.estimatedProgress }
                },
                webView.observe(\ .canGoBack) { view, _ in
                    Task { @MainActor in model.canGoBack = view.canGoBack }
                },
                webView.observe(\ .canGoForward) { view, _ in
                    Task { @MainActor in model.canGoForward = view.canGoForward }
                },
                webView.observe(\ .url) { view, _ in
                    Task { @MainActor in model.currentURL = view.url }
                },
                webView.observe(\ .title) { view, _ in
                    Task { @MainActor in
                        model.pageTitle = view.title ?? "HuamaniGuitars"
                    }
                }
            ]
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            Task { @MainActor in
                model?.loadErrorMessage = error.localizedDescription
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            Task { @MainActor in
                model?.loadErrorMessage = error.localizedDescription
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
    }
}
