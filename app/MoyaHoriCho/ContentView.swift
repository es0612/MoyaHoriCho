import SwiftData
import SwiftUI

/// 入口。「残す」「掘る」「地図」の 3 つのタブ（試作と同じ順）。開いたら「残す」から始まる。
struct ContentView: View {
    var body: some View {
        TabView {
            LeaveView()
                .tabItem { Label("残す", systemImage: "square.and.pencil") }
            DigView()
                .tabItem { Label("掘る", systemImage: "arrow.down.to.line") }
            ValueMapView()
                .tabItem { Label("地図", systemImage: "map") }
        }
        .tint(MoyaPalette.accent.color)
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
