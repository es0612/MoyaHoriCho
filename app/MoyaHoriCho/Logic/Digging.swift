import Foundation

/// 掘る対象。テストで SwiftData を使わずに済むよう、プロトコルにしている。
protocol Diggable: Identifiable {
    var createdAt: Date { get }
    var word: String { get }
    var dugAt: Date? { get }
}

extension Diggable {
    /// 1 語が入っていれば、もう掘ってある
    var isDug: Bool { !word.isEmpty }
}

/// まだ掘っていないモヤモヤから 1 件を選ぶ。
enum DigPicker {
    /// まだ掘っていないものを新しい順に並べる
    static func candidates<Item: Diggable>(in items: [Item]) -> [Item] {
        items.filter { !$0.isDug }.sorted { $0.createdAt > $1.createdAt }
    }

    /// いま出す 1 件。選んでいるものがまだ掘られていなければそれ、無ければ新しい順の先頭。全部掘ってあれば nil
    static func current<Item: Diggable>(in items: [Item], selectedID: Item.ID?) -> Item? {
        let rest = candidates(in: items)
        return rest.first { $0.id == selectedID } ?? rest.first
    }

    /// 選んでいた 1 件が、消されるなどしてもう候補に無いか。選んでいなければ false
    static func isSelectionGone<Item: Diggable>(in items: [Item], selectedID: Item.ID?) -> Bool {
        guard let selectedID else { return false }
        return !candidates(in: items).contains { $0.id == selectedID }
    }

    /// 「別のにする」で出す 1 件。最後まで行ったら先頭に戻る
    static func next<Item: Diggable>(in items: [Item], selectedID: Item.ID?) -> Item? {
        let rest = candidates(in: items)
        guard let shown = current(in: items, selectedID: selectedID),
              let index = rest.firstIndex(where: { $0.id == shown.id })
        else { return nil }
        return rest[(index + 1) % rest.count]
    }

    /// 掘るものが無いときに出す文。1 件も残していなければ「残す」へ案内する。まだ掘っていないものがあれば nil
    static func emptyMessage<Item: Diggable>(in items: [Item]) -> String? {
        if items.isEmpty { return "モヤっとしたら『残す』から 1 行どうぞ" }
        return candidates(in: items).isEmpty ? "まだ掘っていないモヤモヤはありません" : nil
    }
}

/// 掘って出てきた 1 語の整え方と数え方。
/// 書いた人の言葉のまま扱い、似た言葉（「納得感」と「納得」）をまとめたり、言葉を足したりしない。
enum DigWords {
    /// 前後の空白を除いた 1 語。空なら nil（保存できない）
    static func cleaned(_ input: String) -> String? {
        let word = input.trimmingCharacters(in: .whitespacesAndNewlines)
        return word.isEmpty ? nil : word
    }

    /// 数えるときに同じ言葉とみなす形。大文字小文字と全角半角の違いだけを揃える。
    /// NFKC で揃えてから小文字にする（「①」のような記号も数字に揃う）
    static func key(_ word: String) -> String {
        word.precomposedStringWithCompatibilityMapping.lowercased()
    }

    /// その 1 語で掘った回数
    static func count<Item: Diggable>(of word: String, in items: [Item]) -> Int {
        items.filter { $0.isDug && key($0.word) == key(word) }.count
    }

    /// 前に使った言葉。並びは地図と同じ（回数の多い順、同じ回数なら最後に使ったのが新しい順）
    static func used<Item: Diggable>(in items: [Item]) -> [String] {
        ValueMap.rows(in: items).map(\.word)
    }

    /// 掘った後に出す一言
    static func doneMessage(word: String, count: Int) -> String {
        "『\(word)』が \(count) 回目"
    }
}
