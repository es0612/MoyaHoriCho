import XCTest

/// ストア用の 4 枚を、本物の画面を人と同じ順に押して撮る。見本は `ShotsApp` が入れる。
final class StoreScreenshots: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testLeave() {
        launch()
        write("提案が通らず、理由も聞けなかった", into: "何に引っかかった？")
        tapButton("label == '仕事'")
        shoot("1-leave")
    }

    @MainActor
    func testDig() {
        launch()
        closeKeyboard()
        openTab("掘る")
        write("余白", into: "大事だったこと（1 語）")
        shoot("2-dig")
    }

    @MainActor
    func testMap() {
        launch()
        closeKeyboard()
        openTab("地図")
        expectText("label == '納得感、4 回'")
        shoot("3-map")
        tapButton("label == '納得感、4 回'")
        shoot("4-map-open")
    }

    /// 開いてすぐ出るキーボードが下のタブを隠すので、先に閉じる
    @MainActor
    private func closeKeyboard() {
        let close = app.buttons["キーボードを閉じる"].firstMatch
        if close.waitForExistence(timeout: 30) { close.tap() }
    }


    @MainActor
    private func launch(_ extra: [String] = []) {
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"] + extra
        app.launch()
    }

    /// 下のタブ（iPad では上に出る）を押す
    @MainActor
    private func openTab(_ title: String) {
        let inBar = app.tabBars.buttons[title].firstMatch
        if inBar.waitForExistence(timeout: 60) { inBar.tap() } else { tapButton("label == '\(title)'") }
    }

    @MainActor
    private func tapButton(_ predicate: String) {
        let button = app.buttons.matching(NSPredicate(format: predicate)).firstMatch
        guard button.waitForExistence(timeout: 10) else { return fail("ボタンが無い: \(predicate)") }
        button.tap()
    }

    /// 欄に書く。`label` は欄の読み上げ名か、薄い字の例
    @MainActor
    private func write(_ text: String, into label: String) {
        let match = NSPredicate(format: "label == %@ OR placeholderValue == %@", label, label)
        let field = app.descendants(matching: .any)
            .matching(NSCompoundPredicate(andPredicateWithSubpredicates: [match, NSPredicate(format: "elementType IN {49, 52}")])).firstMatch
        guard field.waitForExistence(timeout: 10) else { return fail("欄が無い: \(label)") }
        // 前の欄のキーボードが閉じるのと重なると字が入らないことがあるので、入ったかを見て、空なら書き直す
        for _ in 1...3 {
            field.tap()
            field.typeText(text)
            if field.value as? String == text { return }
            if field.value as? String != label, let value = field.value as? String, !value.hasPrefix("例: ") { break }
        }
        fail("書けない: \(label) / 欄: \(String(describing: field.value))")
    }

    @MainActor
    private func shoot(_ name: String) {
        // キーボードが閉じて、画面の切り替わりが終わるのを待つ
        for _ in 0..<15 where app.keyboards.count > 0 { Thread.sleep(forTimeInterval: 1) }
        Thread.sleep(forTimeInterval: 2)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// 止まったときの画面と、出ている部品の名前を残す
    @MainActor
    private func fail(_ message: String) {
        shoot("failure")
        let labels = (app.buttons.allElementsBoundByIndex + app.staticTexts.allElementsBoundByIndex).map(\.label)
        XCTFail("\(message) / 画面: \(labels)")
    }

    @MainActor
    private func expectText(_ predicate: String) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: predicate)).firstMatch
        if !text.waitForExistence(timeout: 10) { fail("文字が無い: \(predicate)") }
    }
}
