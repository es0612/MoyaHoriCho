import Foundation
import SwiftData
import Testing
@testable import MoyaHoriCho

/// 3 画面を通しで使ったときのデータの流れ（残す → 掘る → 地図）
@MainActor
struct FirstVersionFlowTests {
    @Test func 残したものがすぐ掘る候補に入り_掘るとすぐ地図の回数が増える() throws {
        let container = try ModelContainer(for: Moya.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let start = Date(timeIntervalSince1970: 1_798_000_000)
        context.insert(Moya(text: "前に掘ったもの", scene: .work, createdAt: start, word: "納得感", dugAt: start))
        try context.save()

        // 残す
        let text = try #require(Leaving.cleaned("理由の説明が無いまま決まった"))
        context.insert(Moya(text: text, scene: .work, createdAt: start.addingTimeInterval(60)))
        try context.save()

        // 掘る
        let afterLeaving = try context.fetch(FetchDescriptor<Moya>())
        #expect(ValueMap.rows(in: afterLeaving).map(\.accessibilityLabel) == ["納得感、1 回"])
        let picked = try #require(DigPicker.current(in: afterLeaving, selectedID: nil))
        #expect(picked.text == "理由の説明が無いまま決まった")
        picked.word = try #require(DigWords.cleaned("納得感 "))
        picked.dugAt = start.addingTimeInterval(120)
        try context.save()

        // 地図
        let afterDigging = try context.fetch(FetchDescriptor<Moya>())
        #expect(ValueMap.rows(in: afterDigging).map(\.accessibilityLabel) == ["納得感、2 回"])
        #expect(DigPicker.current(in: afterDigging, selectedID: nil) == nil)
    }
}
