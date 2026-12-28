import Foundation
import SwiftData
import Testing
@testable import MoyaHoriCho

/// 2026-12-31 を 0 とした日数
private func day(_ offset: Int) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 21))!
    return calendar.date(byAdding: .day, value: offset, to: base)!
}

/// 「納得感」1 回・打ちまちがえた「納得間」1 回・「余白」1 回・まだ掘っていない 1 件で確かめる
@MainActor
struct MoyaEditingTests {
    @MainActor
    private struct Fixture {
        let container: ModelContainer
        let right: Moya
        let typo: Moya
        let margin: Moya
        let undug: Moya
        var context: ModelContext { container.mainContext }

        func all() throws -> [Moya] { try context.fetch(FetchDescriptor<Moya>()) }
    }

    private func makeFixture() throws -> Fixture {
        let container = try ModelContainer(for: Moya.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let fixture = Fixture(
            container: container,
            right: Moya(text: "提案が通らなかった", scene: .work, createdAt: day(-5), word: "納得感", dugAt: day(-4)),
            typo: Moya(text: "理由の説明が無かった", scene: .work, createdAt: day(-3), word: "納得間", dugAt: day(-2)),
            margin: Moya(text: "予定を詰めすぎた", scene: .myself, createdAt: day(-1), word: "余白", dugAt: day(0)),
            undug: Moya(text: "読み聞かせを切り上げた", scene: .family, createdAt: day(1))
        )
        for moya in [fixture.right, fixture.typo, fixture.margin, fixture.undug] {
            fixture.context.insert(moya)
        }
        try fixture.context.save()
        return fixture
    }

    @Test func 一語を直すと地図の回数が移り_掘った日時は変わらない() throws {
        let fixture = try makeFixture()
        #expect(try ValueMap.rows(in: fixture.all()).map(\.word) == ["余白", "納得間", "納得感"])

        #expect(MoyaEditing.correctWord(of: fixture.typo, to: " 納得感 "))
        try fixture.context.save()

        let rows = try ValueMap.rows(in: fixture.all())
        #expect(rows.map(\.word) == ["納得感", "余白"])
        #expect(rows.map(\.count) == [2, 1])
        #expect(fixture.typo.dugAt == day(-2))
        #expect(rows.first?.lastDugAt == day(-2))
    }

    @Test func 空の一語では直せず_まだ掘っていないものに一語は入らない() throws {
        let fixture = try makeFixture()
        #expect(!MoyaEditing.correctWord(of: fixture.typo, to: " \u{3000}"))
        #expect(fixture.typo.word == "納得間")
        #expect(!MoyaEditing.correctWord(of: fixture.undug, to: "余白"))
        #expect(!fixture.undug.isDug)
    }

    @Test func 掘る前に戻すと_地図から消えて掘る候補に戻る() throws {
        let fixture = try makeFixture()
        MoyaEditing.undig(fixture.typo)
        try fixture.context.save()

        let all = try fixture.all()
        #expect(fixture.typo.dugAt == nil)
        #expect(fixture.typo.text == "理由の説明が無かった")
        #expect(fixture.typo.createdAt == day(-3))
        #expect(DigPicker.candidates(in: all).map(\.text) == ["読み聞かせを切り上げた", "理由の説明が無かった"])
        #expect(ValueMap.rows(in: all).map(\.word) == ["余白", "納得感"])
    }

    @Test func 本文を直せるのは_まだ掘っていないものだけ() throws {
        let fixture = try makeFixture()
        #expect(MoyaEditing.correctText(of: fixture.undug, to: "読み聞かせを\n途中で切り上げた "))
        #expect(fixture.undug.text == "読み聞かせを 途中で切り上げた")
        #expect(!MoyaEditing.correctText(of: fixture.undug, to: " \n"))
        #expect(fixture.undug.text == "読み聞かせを 途中で切り上げた")
        #expect(!MoyaEditing.correctText(of: fixture.right, to: "書き換え"))
        #expect(fixture.right.text == "提案が通らなかった")
    }

    @Test func 消すと_地図と件数の両方から減る() throws {
        let fixture = try makeFixture()
        #expect(try Leaving.countText(in: fixture.all()) == "残した 4 件・まだ掘っていない 1 件")

        fixture.context.delete(fixture.typo)
        fixture.context.delete(fixture.undug)
        try fixture.context.save()

        let all = try fixture.all()
        #expect(Leaving.countText(in: all) == "残した 2 件・まだ掘っていない 0 件")
        #expect(ValueMap.rows(in: all).map(\.word) == ["余白", "納得感"])
    }

    @Test func 書きかけの1件が消えたら_選び直しが要ると分かる() throws {
        let fixture = try makeFixture()
        let id = fixture.undug.id
        #expect(try !DigPicker.isSelectionGone(in: fixture.all(), selectedID: nil))
        #expect(try !DigPicker.isSelectionGone(in: fixture.all(), selectedID: id))

        fixture.context.delete(fixture.undug)
        try fixture.context.save()
        #expect(try DigPicker.isSelectionGone(in: fixture.all(), selectedID: id))
    }

    @Test func 開いた1件の写しは_場面と一語を持つ() {
        let detail = MoyaDetail(Moya(text: "予定を詰めすぎた", scene: .myself, createdAt: day(0), word: "余白", dugAt: day(1)))
        #expect(detail.sceneLabel == "自分")
        #expect(detail.word == "余白")
        #expect(detail.isDug)
    }
}
