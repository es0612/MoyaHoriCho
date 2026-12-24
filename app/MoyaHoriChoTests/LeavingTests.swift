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

struct LeavingTests {
    @Test func 前後の空白を除き_空なら残せない() {
        #expect(Leaving.cleaned(" \u{3000}定例で決まった\n") == "定例で決まった")
        #expect(Leaving.cleaned("") == nil)
        #expect(Leaving.cleaned(" \u{3000}\n\n") == nil)
    }

    @Test func 改行は空白にして1行にする() {
        #expect(Leaving.cleaned("定例で\n\n とりあえず決まった") == "定例で とりあえず決まった")
    }

    @Test func 場面の既定は最後に残したものと同じ() {
        let moyas = [
            StubMoya(id: "年明け", createdAt: day(1), scene: .family),
            StubMoya(id: "大みそか", createdAt: day(0), scene: .myself),
        ]
        #expect(Leaving.defaultScene(in: moyas) == .family)
        #expect(Leaving.defaultScene(in: [StubMoya]()) == .work)
    }

    @Test func 最近の4件を新しい順に出し_掘ったものも含める() {
        let moyas = [
            StubMoya(id: "3日前", createdAt: day(-3)),
            StubMoya(id: "年明け", createdAt: day(1)),
            StubMoya(id: "4日前", createdAt: day(-4)),
            StubMoya(id: "大みそか", createdAt: day(0), word: "余白", dugAt: day(1)),
            StubMoya(id: "きのう", createdAt: day(-1)),
        ]
        #expect(Leaving.recent(in: moyas).map(\.id) == ["年明け", "大みそか", "きのう", "3日前"])
        #expect(Leaving.recent(in: [StubMoya]()).isEmpty)
    }

    @Test func 残した件数とまだ掘っていない件数を出す() {
        let moyas = [
            StubMoya(id: "1", createdAt: day(-2), word: "納得感", dugAt: day(-1)),
            StubMoya(id: "2", createdAt: day(-1)),
            StubMoya(id: "3", createdAt: day(0)),
        ]
        #expect(Leaving.countText(in: moyas) == "残した 3 件・まだ掘っていない 2 件")
        #expect(Leaving.countText(in: [StubMoya]()) == "残した 0 件・まだ掘っていない 0 件")
    }
}

@MainActor
struct LeavingWithSwiftDataTests {
    @Test func 残したモヤモヤは掘る候補の先頭になり_場面が次の既定になる() throws {
        let container = try ModelContainer(for: Moya.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(Moya(text: "前からあるもの", scene: .work, createdAt: day(0)))
        let text = try #require(Leaving.cleaned(" 読み聞かせを切り上げた "))
        context.insert(Moya(text: text, scene: .family, createdAt: day(1)))
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Moya>())
        #expect(DigPicker.current(in: stored, selectedID: nil)?.text == "読み聞かせを切り上げた")
        #expect(Leaving.defaultScene(in: stored) == .family)
        #expect(Leaving.countText(in: stored) == "残した 2 件・まだ掘っていない 2 件")

        // 掘りかけの 1 件を選んでいれば、新しく残しても入れ替わらない
        let digging = try #require(stored.first { $0.text == "前からあるもの" })
        #expect(DigPicker.current(in: stored, selectedID: digging.id)?.text == "前からあるもの")
    }
}
