import SwiftUI
import UIKit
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
        let obsidian = UIColor(red: 14 / 255, green: 13 / 255, blue: 12 / 255, alpha: 1)
        webView.backgroundColor = obsidian
        webView.scrollView.backgroundColor = obsidian
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.accessibilityIdentifier = "huamaniWebView"

        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = UIColor(red: 212 / 255, green: 154 / 255, blue: 84 / 255, alpha: 1)
        refreshControl.addTarget(
            context.coordinator,
            action: #selector(Coordinator.handleRefresh(_:)),
            for: .valueChanged
        )
        webView.scrollView.refreshControl = refreshControl

        context.coordinator.bind(webView: webView, model: model)

        DispatchQueue.main.async {
            model.webView = webView
        }

        // Purge stale HTTP/disk/ServiceWorker caches from previous site deployments before loading.
        let cacheTypes: Set<String> = [
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache,
            WKWebsiteDataTypeOfflineWebApplicationCache,
            WKWebsiteDataTypeServiceWorkerRegistrations
        ]
        WKWebsiteDataStore.default().removeData(ofTypes: cacheTypes, modifiedSince: .distantPast) {
            let request = URLRequest(
                url: WebViewModel.homeURL,
                cachePolicy: .reloadIgnoringLocalCacheData,
                timeoutInterval: 30
            )
            webView.load(request)
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private var observations: [NSKeyValueObservation] = []
        private weak var webView: WKWebView?
        private var model: WebViewModel?

        func bind(webView: WKWebView, model: WebViewModel) {
            self.webView = webView
            self.model = model
            observations = [
                webView.observe(\.isLoading) { view, _ in
                    Task { @MainActor in
                        model.isLoading = view.isLoading
                        if !view.isLoading {
                            view.scrollView.refreshControl?.endRefreshing()
                        }
                    }
                },
                webView.observe(\.estimatedProgress) { view, _ in
                    Task { @MainActor in model.progress = view.estimatedProgress }
                },
                webView.observe(\.canGoBack) { view, _ in
                    Task { @MainActor in model.canGoBack = view.canGoBack }
                },
                webView.observe(\.canGoForward) { view, _ in
                    Task { @MainActor in model.canGoForward = view.canGoForward }
                },
                webView.observe(\.url) { view, _ in
                    Task { @MainActor in model.currentURL = view.url }
                },
                webView.observe(\.title) { view, _ in
                    Task { @MainActor in
                        model.pageTitle = view.title ?? "HuamaniGuitars"
                    }
                }
            ]
        }

        @objc func handleRefresh(_ sender: UIRefreshControl) {
            Task { @MainActor in
                model?.reload()
            }
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor in
                model?.loadErrorMessage = nil
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                model?.loadErrorMessage = nil
                webView.scrollView.refreshControl?.endRefreshing()
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            handleLoadError(error, in: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            handleLoadError(error, in: webView)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            let request = URLRequest(
                url: webView.url ?? WebViewModel.homeURL,
                cachePolicy: .reloadIgnoringLocalCacheData,
                timeoutInterval: 30
            )
            webView.load(request)
        }

        private func handleLoadError(_ error: Error, in webView: WKWebView) {
            let nsError = error as NSError
            if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
                return
            }
            if nsError.domain == "WebKitErrorDomain" && nsError.code == 102 {
                return
            }
            Task { @MainActor in
                webView.scrollView.refreshControl?.endRefreshing()
                model?.loadErrorMessage = error.localizedDescription
            }
        }

        private func isOwnDomain(_ url: URL) -> Bool {
            guard let host = url.host?.lowercased() else { return false }
            return host == "huamaniguitars.com" || host.hasSuffix(".huamaniguitars.com")
        }

        private func shouldOpenExternally(_ url: URL) -> Bool {
            guard let scheme = url.scheme?.lowercased() else { return false }
            if scheme != "http" && scheme != "https" {
                return true
            }
            return !isOwnDomain(url)
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let isMainFrame = navigationAction.targetFrame?.isMainFrame ?? true
            if isMainFrame && shouldOpenExternally(url) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            guard let url = navigationAction.request.url else { return nil }
            if shouldOpenExternally(url) {
                UIApplication.shared.open(url)
            } else {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
    }
}
