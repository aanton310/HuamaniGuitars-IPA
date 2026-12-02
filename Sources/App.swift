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

    private let brandGold = Color(red: 201/255, green: 162/255, blue: 39/255)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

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

            if let error = model.loadErrorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.largeTitle)
                        .foregroundStyle(brandGold)
                    Text("No se pudo cargar")
                        .font(.headline)
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    Button("Reintentar") {
                        model.reload()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(brandGold)
                }
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding()
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(hideStatusBar)
    }
}
