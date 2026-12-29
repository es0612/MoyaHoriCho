import SwiftData
import SwiftUI

/// ストア用の画像を撮るときだけ使う入口（`app/screenshots.yml`）。配信するアプリには入らない。
/// 画面は本物の `ContentView` で、見本をメモリの中だけに入れる。
@main
struct ShotsApp: App {
    private let container: ModelContainer
    private let keyboard = KeyboardCloser()

    init() {
        do {
            container = try ModelContainer(
                for: Moya.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            if !ProcessInfo.processInfo.arguments.contains("-NoSample") {
                try ShotsSample.insert(into: container.mainContext, now: .now)
            }
        } catch {
            fatalError("見本を入れられない: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}

/// 打ち終わって 8 秒たったらキーボードを閉じる（画面の下半分が隠れたまま写らないように）
@MainActor
private final class KeyboardCloser {
    private var pending: Task<Void, Never>?

    init() {
        for name in [UITextField.textDidChangeNotification, UITextView.textDidChangeNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.schedule() }
            }
        }
    }

    private func schedule() {
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .seconds(8))
            guard !Task.isCancelled else { return }
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

/// 見本（中身は架空）
@MainActor
private enum ShotsSample {
    static func insert(into context: ModelContext, now: Date) throws {
        let samples: [(text: String, scene: MoyaScene, daysAgo: Double, word: String)] = [
            ("決まった後に、理由を誰も説明しなかった", .work, 26, "納得感"),
            ("いいと思った理由を、うまく言えなかった", .work, 23, "言葉にする"),
            ("休みの日に、予定を詰めすぎた", .myself, 20, "余白"),
            ("前と同じやり方に、なんとなく戻った", .work, 17, "納得感"),
            ("「いい感じです」だけ返ってきた", .work, 13, "納得感"),
            ("読み聞かせを、途中で切り上げた", .family, 9, "一緒の時間"),
            ("会議で、思ったことを言えずに終わった", .work, 6, "言葉にする"),
            ("行き先が、いつのまにか決まっていた", .family, 4, "納得感"),
            ("頼まれごとを、つい引き受けた", .work, 2, ""),
            ("片づけの話で、強く言いすぎた", .family, 1, ""),
        ]
        for sample in samples {
            let createdAt = now.addingTimeInterval(-sample.daysAgo * 86_400)
            context.insert(Moya(
                text: sample.text, scene: sample.scene, createdAt: createdAt, word: sample.word,
                dugAt: sample.word.isEmpty ? nil : createdAt.addingTimeInterval(86_400)
            ))
        }
        try context.save()
    }
}
