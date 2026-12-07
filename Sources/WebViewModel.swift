import Combine
import Foundation
import SwiftUI
import WebKit

@MainActor
final class WebViewModel: ObservableObject {
    static let homeURL = URL(string: "https://www.huamaniguitars.com/")!

    weak var webView: WKWebView?

    @Published var isLoading = false
    @Published var progress: Double = 0
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var currentURL: URL? = homeURL
    @Published var pageTitle = "HuamaniGuitars"
    @Published var loadErrorMessage: String?

    func goBack() { webView?.goBack() }
    func goForward() { webView?.goForward() }

    func reload() {
        loadErrorMessage = nil
        let targetURL = webView?.url ?? Self.homeURL
        let request = URLRequest(
            url: targetURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        )
        webView?.load(request)
    }

    func goHome() {
        loadErrorMessage = nil
        let request = URLRequest(
            url: Self.homeURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        )
        webView?.load(request)
    }
}
