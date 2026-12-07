import SwiftUI

@main
struct HuamaniGuitarsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject private var model = WebViewModel()
    @AppStorage("hideStatusBar") private var hideStatusBar = false

    private let brandGold = Color(red: 212 / 255, green: 154 / 255, blue: 84 / 255)
    private let obsidian = Color(red: 14 / 255, green: 13 / 255, blue: 12 / 255)

    var body: some View {
        ZStack {
            obsidian.ignoresSafeArea()

            WebView(model: model)
                .ignoresSafeArea(edges: .bottom)

            if model.isLoading {
                VStack(spacing: 0) {
                    ProgressView(value: max(model.progress, 0.05))
                        .progressViewStyle(.linear)
                        .tint(brandGold)
                    Spacer()
                }
            }

            if model.canGoBack {
                VStack {
                    Spacer()
                    HStack {
                        Button {
                            model.goBack()
                        } label: {
                            Label("Atrás", systemImage: "chevron.left")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial, in: Capsule())
                                .foregroundStyle(.white)
                        }
                        .accessibilityIdentifier("huamaniBackButton")
                        Spacer()
                    }
                    .padding(.leading, 16)
                    .padding(.bottom, 16)
                }
            }

            if let error = model.loadErrorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.largeTitle)
                        .foregroundStyle(brandGold)
                    Text("No se pudo cargar")
                        .font(.headline)
                        .accessibilityIdentifier("huamaniErrorTitle")
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    Button("Reintentar") {
                        model.reload()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(brandGold)
                    .accessibilityIdentifier("huamaniRetryButton")
                }
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding()
                .accessibilityIdentifier("huamaniErrorView")
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(hideStatusBar)
    }
}
