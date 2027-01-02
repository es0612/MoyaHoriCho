import Foundation
import SwiftData
import Testing
@testable import MoyaHoriCho

private struct StubMoya: Diggable, SceneTagged {
    let id: String
    var createdAt: Date
    var scene: MoyaScene = .work
    var word = ""
    var dugAt: Date? = nil
}

/// 2026-12-31 を 0 とした日数。年をまたぐ並びも確かめる
private func day(_ offset: Int) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 21))!
    return calendar.date(byAdding: .day, value: offset, to: base)!
}

private func dug(_ id: String, _ word: String, on offset: Int, scene: MoyaScene = .work) -> StubMoya {
    StubMoya(id: id, createdAt: day(offset - 1), scene: scene, word: word, dugAt: day(offset))
}

struct ValueMapRowsTests {
    @Test func 回数の多い順に並べ_同数なら最後に掘ったのが新しい順() {
        let rows = ValueMap.rows(in: [
            dug("1", "言葉にする", on: -5),
            dug("2", "納得感", on: -9),
            dug("3", "納得感", on: -8),
            dug("4", "余白", on: 1),
            StubMoya(id: "まだ", createdAt: day(2)),
        ])
        #expect(rows.map(\.word) == ["納得感", "余白", "言葉にする"])
        #expect(rows.map(\.count) == [2, 1, 1])
    }

    @Test func 棒はいちばん多い語を1とした長さになる() {
        let rows = ValueMap.rows(in: [
            dug("1", "納得感", on: -4), dug("2", "納得感", on: -3), dug("3", "納得感", on: -2), dug("4", "納得感", on: -1),
            dug("5", "余白", on: 0),
        ])
        #expect(rows.map(\.fraction) == [1, 0.25])
    }

    @Test func 大文字小文字と全角半角だけは揃えて数え_最後に掘った書き方で出す() {
        let rows = ValueMap.rows(in: [
            dug("1", "ＯＫ", on: -3), dug("2", "ok", on: -1), dug("3", "OK", on: -2),
            dug("4", "ﾕﾄﾘ", on: -8), dug("5", "ユトリ", on: -7),
        ])
        #expect(rows.map(\.word) == ["ok", "ユトリ"])
        #expect(rows.map(\.count) == [3, 2])
    }

    @Test func 似た言葉や_ひらがなとカタカナはまとめない() {
        let rows = ValueMap.rows(in: [
            dug("1", "納得感", on: -4), dug("2", "納得", on: -3), dug("3", "ゆとり", on: -2), dug("4", "ユトリ", on: -1),
        ])
        #expect(rows.count == 4)
    }

    @Test func 元のモヤモヤは残した日が新しい順() {
        let rows = ValueMap.rows(in: [dug("古い", "余白", on: -3), dug("年明け", "余白", on: 2), dug("大みそか", "余白", on: 0)])
        #expect(rows.first?.items.map(\.id) == ["年明け", "大みそか", "古い"])
    }

    @Test func 掘ったものが無ければ空() {
        #expect(ValueMap.rows(in: [StubMoya(id: "まだ", createdAt: day(0))]).isEmpty)
        #expect(ValueMap.rows(in: [StubMoya]()).isEmpty)
        #expect(ValueMap.emptyMessage == "まだ地図はありません。1 件掘ってみよう")
    }

    @Test func 読み上げは語と回数() {
        let rows = ValueMap.rows(in: [dug("1", "納得感", on: -1), dug("2", "納得感", on: 0)])
        #expect(rows.first?.accessibilityLabel == "納得感、2 回")
    }

    @Test func 掘ったときの回数も_地図と同じ数え方になる() {
        let moyas = [dug("1", "OK", on: -2), dug("2", "ｏｋ", on: -1)]
        #expect(DigWords.count(of: "ok", in: moyas) == 2)
        #expect(DigWords.used(in: moyas) == ["ｏｋ"])
    }
}

struct ValueMapLayersTests {
    private func layers(_ counts: [String: Int]) -> [[String]] {
        let moyas = counts.sorted { $0.key < $1.key }.enumerated().flatMap { order, entry in
            (0 ..< entry.value).map { dug("\(entry.key)\($0)", entry.key, on: -order) }
        }
        return ValueMap.layers(of: ValueMap.rows(in: moyas)).map { $0.map(\.word) }
    }

    @Test func 同じ回数の言葉は同じ層に入り_多いほど浅い() {
        #expect(layers(["納得感": 4, "言葉": 2, "余白": 2]) == [["納得感"], ["余白", "言葉"]])
    }

    @Test func 層は3枚までで_残りはいちばん深い層にまとめる() {
        #expect(layers(["a": 5, "b": 4, "c": 3, "d": 2, "e": 1]) == [["a"], ["b"], ["c", "d", "e"]])
    }

    @Test func 全部1回なら1枚_掘ったものが無ければ0枚() {
        #expect(layers(["a": 1, "b": 1]).count == 1)
        #expect(layers([:]).isEmpty)
    }
}

struct ValueMapInsightTests {
    private func insight(_ moyas: [StubMoya]) -> String? {
        ValueMap.insight(for: ValueMap.rows(in: moyas))
    }

    @Test func いちばん多い語と場面を1文で出す() {
        let moyas = (0 ..< 4).map { dug("\($0)", "納得感", on: -$0) } + [dug("家", "一緒にやる", on: 1, scene: .family)]
        #expect(insight(moyas) == "いちばん多いのは『納得感』。仕事の場面で 4 回。")
    }

    @Test func 場面が分かれていたら_多い順に並べる() {
        let moyas = [
            dug("1", "余白", on: -3, scene: .work),
            dug("2", "余白", on: -2, scene: .myself),
            dug("3", "余白", on: -1, scene: .myself),
        ]
        #expect(insight(moyas) == "いちばん多いのは『余白』。自分・仕事の場面で 3 回。")
    }

    @Test func 場面の回数が同じなら_仕事_家族_自分の順() {
        let moyas = [dug("1", "余白", on: -2, scene: .myself), dug("2", "余白", on: -1, scene: .family)]
        #expect(insight(moyas) == "いちばん多いのは『余白』。家族・自分の場面で 2 回。")
    }

    @Test func 掘ったものが無ければ出さない() {
        #expect(insight([]) == nil)
    }
}

@MainActor
struct ValueMapWithSwiftDataTests {
    @Test func 掘った直後に地図の回数が増える() throws {
        let container = try ModelContainer(for: Moya.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(Moya(text: "説明が無かった", scene: .work, createdAt: day(-3), word: "納得感", dugAt: day(-2)))
        let next = Moya(text: "前の進め方に戻った", scene: .work, createdAt: day(-1))
        context.insert(next)
        try context.save()

        let before = ValueMap.rows(in: try context.fetch(FetchDescriptor<Moya>()))
        #expect(before.map(\.count) == [1])

        next.word = "納得感"
        next.dugAt = day(1)
        try context.save()

        let after = ValueMap.rows(in: try context.fetch(FetchDescriptor<Moya>()))
        #expect(after.map(\.count) == [2])
        #expect(ValueMap.insight(for: after) == "いちばん多いのは『納得感』。仕事の場面で 2 回。")
    }
}
