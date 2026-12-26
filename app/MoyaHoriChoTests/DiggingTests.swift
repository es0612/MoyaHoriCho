import Foundation
import SwiftData
import Testing
@testable import MoyaHoriCho

private struct StubMoya: Diggable {
    let id: String
    var createdAt: Date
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

struct DigPickerTests {
    private let moyas = [
        StubMoya(id: "古い", createdAt: day(-3)),
        StubMoya(id: "年明け", createdAt: day(1)),
        StubMoya(id: "掘った", createdAt: day(2), word: "余白", dugAt: day(3)),
        StubMoya(id: "大みそか", createdAt: day(0)),
    ]

    @Test func まだ掘っていないものだけを新しい順に並べる() {
        #expect(DigPicker.candidates(in: moyas).map(\.id) == ["年明け", "大みそか", "古い"])
    }

    @Test func 選んでいなければ新しい順の先頭を出す() {
        #expect(DigPicker.current(in: moyas, selectedID: nil)?.id == "年明け")
    }

    @Test func 選んだものを出し_掘り終わったら先頭に戻る() {
        #expect(DigPicker.current(in: moyas, selectedID: "古い")?.id == "古い")
        #expect(DigPicker.current(in: moyas, selectedID: "掘った")?.id == "年明け")
    }

    @Test func 別のにするで次へ進み_最後の次は先頭に戻る() {
        #expect(DigPicker.next(in: moyas, selectedID: nil)?.id == "大みそか")
        #expect(DigPicker.next(in: moyas, selectedID: "大みそか")?.id == "古い")
        #expect(DigPicker.next(in: moyas, selectedID: "古い")?.id == "年明け")
    }

    @Test func 残り1件なら別のにするでも同じものを出す() {
        let one = [StubMoya(id: "これだけ", createdAt: day(0))]
        #expect(DigPicker.next(in: one, selectedID: nil)?.id == "これだけ")
    }

    @Test func 全部掘ってあれば何も出さない() {
        let dug = [StubMoya(id: "掘った", createdAt: day(0), word: "余白", dugAt: day(1))]
        #expect(DigPicker.current(in: dug, selectedID: nil) == nil)
        #expect(DigPicker.next(in: dug, selectedID: nil) == nil)
        #expect(DigPicker.current(in: [StubMoya](), selectedID: nil) == nil)
    }

    @Test func まだ1件も残していなければ残すへ案内する() {
        #expect(DigPicker.emptyMessage(in: [StubMoya]()) == "モヤっとしたら『残す』から 1 行どうぞ")
    }

    @Test func 全部掘ってあれば掘るものが無いと伝える() {
        let dug = [StubMoya(id: "掘った", createdAt: day(0), word: "余白", dugAt: day(1))]
        #expect(DigPicker.emptyMessage(in: dug) == "まだ掘っていないモヤモヤはありません")
    }

    @Test func まだ掘っていないものがあれば空の文は出さない() {
        #expect(DigPicker.emptyMessage(in: moyas) == nil)
    }
}

struct DigWordsTests {
    @Test func 前後の空白を除き_空なら保存できない() {
        #expect(DigWords.cleaned(" \u{3000}納得感\n") == "納得感")
        #expect(DigWords.cleaned("") == nil)
        #expect(DigWords.cleaned(" \u{3000}\n") == nil)
    }

    @Test func 前に使った言葉は回数の多い順_同じ回数なら最後に使ったのが新しい順() {
        let moyas = [
            StubMoya(id: "1", createdAt: day(-9), word: "言葉にする", dugAt: day(-8)),
            StubMoya(id: "2", createdAt: day(-7), word: "納得感", dugAt: day(-6)),
            StubMoya(id: "3", createdAt: day(-5), word: "納得感", dugAt: day(-4)),
            StubMoya(id: "4", createdAt: day(-20), word: "余白", dugAt: day(1)),
            StubMoya(id: "5", createdAt: day(0)),
        ]
        #expect(DigWords.used(in: moyas) == ["納得感", "余白", "言葉にする"])
    }

    @Test func 似た言葉はまとめずに数える() {
        let moyas = [
            StubMoya(id: "1", createdAt: day(-3), word: "納得感", dugAt: day(-2)),
            StubMoya(id: "2", createdAt: day(-2), word: "納得", dugAt: day(-1)),
            StubMoya(id: "3", createdAt: day(-1), word: "納得感", dugAt: day(0)),
        ]
        #expect(DigWords.count(of: "納得感", in: moyas) == 2)
        #expect(DigWords.count(of: "納得", in: moyas) == 1)
        #expect(DigWords.count(of: "余白", in: moyas) == 0)
    }

    @Test func 掘った後の一言() {
        #expect(DigWords.doneMessage(word: "納得感", count: 3) == "『納得感』が 3 回目")
    }
}

@MainActor
struct MoyaWithSwiftDataTests {
    @Test func 保存したモヤモヤを掘ると候補から外れて1語が数えられる() throws {
        let container = try ModelContainer(for: Moya.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(Moya(text: "読み聞かせを切り上げた", scene: .family, createdAt: day(0)))
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Moya>())
        let moya = try #require(DigPicker.current(in: stored, selectedID: nil))
        #expect(moya.scene == .family)
        #expect(!moya.isDug)

        moya.word = "一緒にやる"
        moya.dugAt = day(1)
        try context.save()

        let saved = try context.fetch(FetchDescriptor<Moya>())
        #expect(DigPicker.current(in: saved, selectedID: nil) == nil)
        #expect(DigWords.used(in: saved) == ["一緒にやる"])
        #expect(DigWords.count(of: "一緒にやる", in: saved) == 1)
    }
}
