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
        if webView?.url == nil {
            webView?.load(URLRequest(url: Self.homeURL))
        } else {
            webView?.reload()
        }
    }

    func goHome() {
        loadErrorMessage = nil
        webView?.load(URLRequest(url: Self.homeURL))
    }
}
