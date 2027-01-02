import Foundation

/// 場面の付いたモヤモヤ。地図の一言に使う。
protocol SceneTagged {
    var scene: MoyaScene { get }
}

/// 地図の 1 行: 掘った 1 語と、その語で掘ったモヤモヤ
struct ValueMapRow<Item: Diggable>: Identifiable {
    /// 数えるときに同じとみなす形（`DigWords.key`）
    let id: String
    /// 画面に出す言葉。書き方が分かれていたら、最後に掘ったときの書き方
    let word: String
    /// 元のモヤモヤ（残した日が新しい順）
    let items: [Item]
    /// 最後にこの語で掘った日時
    let lastDugAt: Date
    /// 棒の長さ（いちばん多い語を 1 とする）
    let fraction: Double

    var count: Int { items.count }

    /// VoiceOver の読み上げ（例「納得感、4 回」）
    var accessibilityLabel: String { "\(word)、\(count) 回" }
}

/// 掘った 1 語を数えて並べる「地図」。アプリの側で言葉を足したり、価値観を判定したりしない。
enum ValueMap {
    static let emptyMessage = "まだ地図はありません。1 件掘ってみよう"

    /// 掘った 1 語ごとに、回数の多い順（同数なら最後に掘ったのが新しい順）に並べる
    static func rows<Item: Diggable>(in items: [Item]) -> [ValueMapRow<Item>] {
        let groups = Dictionary(grouping: items.filter { $0.isDug }, by: { DigWords.key($0.word) })
        let largest = groups.values.map(\.count).max() ?? 0
        return groups
            .map { key, group -> ValueMapRow<Item> in
                // 同じ日時に掘ったものがあっても毎回同じ書き方になるよう、言葉の順でも比べる
                let latest = group.max { left, right in
                    let leftDate = left.dugAt ?? .distantPast
                    let rightDate = right.dugAt ?? .distantPast
                    return leftDate == rightDate ? left.word > right.word : leftDate < rightDate
                }
                return ValueMapRow(
                    id: key,
                    word: latest?.word ?? key,
                    items: group.sorted { $0.createdAt > $1.createdAt },
                    lastDugAt: latest?.dugAt ?? .distantPast,
                    fraction: Double(group.count) / Double(largest)
                )
            }
            .sorted { left, right in
                if left.count != right.count { return left.count > right.count }
                if left.lastDugAt != right.lastDugAt { return left.lastDugAt > right.lastDugAt }
                return left.word < right.word
            }
    }

    /// 地図の層。同じ回数の言葉を 1 つの層にまとめ、多いほど浅いところに置く。
    /// 層は `limit` 枚までで、それより少ない回数の言葉は、いちばん深い層にまとめる
    static func layers<Item: Diggable>(of rows: [ValueMapRow<Item>], limit: Int = 3) -> [[ValueMapRow<Item>]] {
        var layers: [[ValueMapRow<Item>]] = []
        for row in rows {
            if let last = layers.last, last[0].count == row.count || layers.count == limit {
                layers[layers.count - 1].append(row)
            } else {
                layers.append([row])
            }
        }
        return layers
    }

    /// いちばん多い語と、その場面の 1 文（例「いちばん多いのは『納得感』。仕事の場面で 4 回。」）。掘ったものが無ければ nil。
    /// 場面が 2 つ以上なら、多い順に「・」でつなぐ。
    static func insight<Item: Diggable & SceneTagged>(for rows: [ValueMapRow<Item>]) -> String? {
        guard let top = rows.first else { return nil }
        let counts = MoyaScene.allCases.enumerated().map { order, scene in
            (order: order, scene: scene, count: top.items.filter { $0.scene == scene }.count)
        }
        let scenes = counts
            .filter { $0.count > 0 }
            .sorted { left, right in
                left.count == right.count ? left.order < right.order : left.count > right.count
            }
            .map { $0.scene.label }
            .joined(separator: "・")
        return "いちばん多いのは『\(top.word)』。\(scenes)の場面で \(top.count) 回。"
    }
}
