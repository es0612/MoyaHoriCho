import Foundation

/// 「残す」画面の判断と数え方。残すときに求めるのは 1 行と場面だけ（10 秒で残すのが芯）。
enum Leaving {
    /// 最近のものとして出す件数
    static let recentLimit = 4

    /// 残す本文。前後の空白を除き、改行は空白にして 1 行にする。空なら nil（残せない）
    static func cleaned(_ input: String) -> String? {
        let text = input
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        return text.isEmpty ? nil : text
    }

    /// はじめから選んでおく場面。最後に残したものと同じにする。まだ 1 件も無ければ仕事
    static func defaultScene<Item: Diggable & SceneTagged>(in items: [Item]) -> MoyaScene {
        items.max { $0.createdAt < $1.createdAt }?.scene ?? .work
    }

    /// 最近の 4 件（新しい順）。掘ったものも含める
    static func recent<Item: Diggable>(in items: [Item]) -> [Item] {
        Array(items.sorted { $0.createdAt > $1.createdAt }.prefix(recentLimit))
    }

    /// 件数の見出し（例「残した 8 件・まだ掘っていない 2 件」）
    static func countText<Item: Diggable>(in items: [Item]) -> String {
        "残した \(items.count) 件・まだ掘っていない \(DigPicker.candidates(in: items).count) 件"
    }
}
