import SwiftData
import SwiftUI

/// 入口。最初のタブは「残す」（#3）。「地図」のタブは #4 で足す（それまでは「掘る」の右上から開く）。
struct ContentView: View {
    var body: some View {
        TabView {
            LeaveView()
                .tabItem { Label("残す", systemImage: "square.and.pencil") }
            DigView()
                .tabItem { Label("掘る", systemImage: "arrow.down.to.line") }
        }
        .tint(MoyaPalette.accent)
        // 色は明るい表示の 1 組だけなので、ダークモードの端末でも明るく出す
        .preferredColorScheme(.light)
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
