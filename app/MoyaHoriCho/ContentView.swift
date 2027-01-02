import SwiftData
import SwiftUI

/// 入口。「残す」「掘る」「地図」の 3 つのタブ（試作と同じ順）。開いたら「残す」から始まる。
struct ContentView: View {
    private enum Screen { case leave, dig, map }

    @State private var screen = Screen.leave

    /// 地が紫の画面か
    private var isUnderground: Bool { screen == .dig }

    var body: some View {
        TabView(selection: $screen) {
            LeaveView()
                .tabItem { Label("残す", systemImage: "square.and.pencil") }
                .tag(Screen.leave)
            DigView()
                .tabItem { Label("掘る", systemImage: "arrow.down.to.line") }
                .tag(Screen.dig)
            ValueMapView()
                .tabItem { Label("地図", systemImage: "map") }
                .tag(Screen.map)
        }
        .tint((isUnderground ? MoyaPalette.gemShine : MoyaPalette.accent).color)
        // 色は 1 組だけなので、端末の設定ではなく画面の地に合わせる。
        // 紫の「掘る」は暗い表示にして、時計の行・キーボード・下のタブを地面になじませる
        .preferredColorScheme(isUnderground ? .dark : .light)
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
