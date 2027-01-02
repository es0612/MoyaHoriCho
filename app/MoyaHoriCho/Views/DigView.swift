import SwiftData
import SwiftUI

/// 「掘る」画面（#1）: まだ掘っていないモヤモヤを 1 件出し、「本当は、何が大事だった？」に自分の 1 語で答えて残す。
/// どれを出すか・1 語の整え方・数え方は `DigPicker` と `DigWords`（View の外の純粋な型）が決める。
struct DigView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moyas: [Moya]

    @State private var selectedID: Moya.ID? = nil
    @State private var input = ""
    /// いま掘り出した 1 語の知らせ（例「『納得感』が 4 回目」）
    @State private var found: String? = nil
    @State private var errorMessage: String? = nil
    /// 掘った回数（手ざわりを返すきっかけ）
    @State private var dugCount = 0
    @FocusState private var isInputFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 画面の高さ。問いの札を、下のタブの後ろまで続ける
    @State private var viewportHeight: CGFloat = 0
    /// SE のような背の低い画面か。キーボードが出ても変わらない
    @State private var isShortScreen = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// 「掘った」が下のタブに隠れないように、雲を低くするか
    private var usesLowCloud: Bool { isShortScreen || found != nil }

    private static let topID = "top"

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroller in
                ScrollView {
                    VStack(spacing: 0) {
                        VStack(spacing: 12) {
                            if let found { foundCard(found) }
                            if let moya = DigPicker.current(in: moyas, selectedID: selectedID) {
                                picked(moya)
                            } else if let emptyMessage = DigPicker.emptyMessage(in: moyas) {
                                empty(emptyMessage)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                        .padding(.bottom, isShortScreen ? 4 : 16)
                        .frame(maxWidth: .infinity)
                        .background(MoyaPalette.middle.color)
                        .id(Self.topID)

                        if let moya = DigPicker.current(in: moyas, selectedID: selectedID) {
                            question(for: moya)
                        }
                    }
                    .frame(minHeight: viewportHeight, alignment: .top)
                }
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height - proxy.safeAreaInsets.top - proxy.safeAreaInsets.bottom
                } action: { viewportHeight = max($0, 0) }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: dugCount) {
                    withAnimation(reduceMotion ? nil : .default) { scroller.scrollTo(Self.topID, anchor: .top) }
                }
            }
            .background { backdrop }
            .foregroundStyle(MoyaPalette.onGround.color)
            .navigationTitle("今週の 1 件を掘る")
            // 大きい題名は紫の地の上で黒くなって読めないので、小さい題名を白で置く（雲を画面の主役にする）
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MoyaPalette.middle.color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(found == nil ? "今週の 1 件を掘る" : "掘れた！")
                        .font(.headline.weight(.black))
                        .foregroundStyle(MoyaPalette.onGround.color)
                        .accessibilityAddTraits(.isHeader)
                }
                // 掘った直後は宝石が場所を取り、雲の下に置くと「掘った」が下のタブに隠れるので、上の帯に移す
                ToolbarItem(placement: .topBarTrailing) {
                    if canSwitch, showsSwitchInBar { switchButton.tint(MoyaPalette.onGround.color) }
                }
            }
            #if DEBUG
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if moyas.isEmpty {
                        Button("見本を入れる") { MoyaSample.insert(into: modelContext) }
                    }
                }
            }
            #endif
        }
        .sensoryFeedback(.success, trigger: dugCount)
        // ほかのタブで、書きかけの 1 件が消されていたら、書きかけの 1 語を捨てる（次の 1 件に入れてしまわないように。#8）
        .onAppear {
            if DigPicker.isSelectionGone(in: moyas, selectedID: selectedID) {
                selectedID = nil
                input = ""
            }
        }
        // ほかのタブへ行ったら「N 回目」を消す（戻ったときに、次の 1 件の上に前の結果が残らないように）
        .onDisappear {
            found = nil
            errorMessage = nil
        }
    }

    /// 引っぱったときも、上は浅い地面、下は問いの札と同じ深い地面に見える
    private var backdrop: some View {
        let hasQuestion = DigPicker.current(in: moyas, selectedID: selectedID) != nil
        return VStack(spacing: 0) {
            MoyaPalette.middle.color
            (hasQuestion ? MoyaPalette.deep : MoyaPalette.middle).color
        }
        .onGeometryChange(for: Bool.self) { $0.size.height < 700 } action: { isShortScreen = $0 }
        .ignoresSafeArea()
    }

    /// 掘り出した宝石。出たときに大きくはねる
    private func foundCard(_ text: String) -> some View {
        // 背の低い画面では横に並べて、次の 1 語を書く欄まで見えるようにする
        let isSideBySide = isShortScreen && !typeSize.isAccessibilitySize
        let layout = isSideBySide ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 8))
        return layout {
            PoppingGem(size: isSideBySide ? 56 : 96)
            Text(text)
                .font(.title2.weight(.black))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, isSideBySide ? 4 : 12)
        .id(dugCount)
        .accessibilityElement(children: .combine)
    }

    private func empty(_ message: String) -> some View {
        Text(message)
            .font(.title3.weight(.black))
            .foregroundStyle(MoyaPalette.ink.color)
            .multilineTextAlignment(.center)
            .onCloud(isLow: false)
            .padding(.top, 8)
    }

    @ViewBuilder
    private func picked(_ moya: Moya) -> some View {
        VStack(spacing: 6) {
            Text("\(moya.createdAt.formatted(.dateTime.month().day()))・\(moya.scene.label)")
                .font(.subheadline.bold())
                .multilineTextAlignment(.center)
            Text(moya.text)
                .font(.title3.weight(.black))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(MoyaPalette.ink.color)
        .onCloud(isLow: usesLowCloud)
        .accessibilityElement(children: .combine)

        if canSwitch, !showsSwitchInBar { switchButton.buttonStyle(.plain) }
    }

    /// 「別のにする」を上の帯に置くか。上の帯の文字は大きくならないので、特大の文字では画面の中に残す
    private var showsSwitchInBar: Bool { found != nil && !typeSize.isAccessibilitySize }

    /// ほかにも掘っていないものがあるか
    private var canSwitch: Bool { DigPicker.candidates(in: moyas).count > 1 }

    private var switchButton: some View {
        Button("別のにする") {
            selectedID = DigPicker.next(in: moyas, selectedID: selectedID)?.id
            input = ""
            found = nil
            errorMessage = nil
        }
        .font(.subheadline.bold())
        .frame(minWidth: showsSwitchInBar ? nil : 120, minHeight: 44)
        .contentShape(Rectangle())
    }

    private func question(for moya: Moya) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("本当は、何が大事だった？")
                    .font(.title2.weight(.black))
                    .accessibilityAddTraits(.isHeader)
                // 掘った直後は書き方をもう知っているので出さず、次の「掘った」まで見えるようにする
                if found == nil {
                    Text("自分の言葉で 1 語。前に使った言葉からも選べる。")
                        .font(.subheadline.weight(.medium))
                }
            }
            wordField(for: moya)

            let usedWords = DigWords.used(in: moyas)
            if !usedWords.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(usedWords, id: \.self) { word in
                            MoyaChip(title: word, isSelected: DigWords.cleaned(input) == word, place: .ground) {
                                input = word
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                // 続きがあると分かるように、横いっぱいまで流す
                .padding(.horizontal, -20)
            }

            Button("掘った") { dig(moya) }
                .buttonStyle(MoyaActionButtonStyle(fill: MoyaPalette.gem, label: MoyaPalette.ink))
                .disabled(DigWords.cleaned(input) == nil)

            if let errorMessage {
                Text(errorMessage)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, isShortScreen ? 20 : 28)
        .padding(.bottom, isShortScreen ? 12 : 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            MoyaPalette.deep.color,
            in: UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36)
        )
        // 丸い角の外は、上の地面の色
        .background(MoyaPalette.middle.color)
    }

    private func wordField(for moya: Moya) -> some View {
        HStack(spacing: 12) {
            // この画面は暗い表示なので、例の文字の色も札に合わせて決める
            TextField("例: 納得感", text: $input, prompt: Text("例: 納得感").foregroundStyle(MoyaPalette.hint.color.opacity(0.55)))
                .textFieldStyle(.plain)
                .font(.title2.weight(.black))
                .foregroundStyle(MoyaPalette.ink.color)
                .tint(MoyaPalette.accent.color)
                .focused($isInputFocused)
                .accessibilityLabel("大事だったこと（1 語）")
                .onChange(of: input) { _, newValue in
                    // 書き始めたらこの 1 件に決める。途中で「残す」に行って新しく足しても、別のモヤモヤに入れ替わらないように
                    if !newValue.isEmpty { selectedID = moya.id }
                }
            // 1 語が入ると、宝石が見えてくる
            GemView(size: 40)
                .opacity(DigWords.cleaned(input) == nil ? 0.25 : 1)
        }
        .padding(.horizontal, 20)
        .frame(minHeight: 68)
        .background(MoyaPalette.card.color, in: RoundedRectangle(cornerRadius: 24))
        .contentShape(Rectangle())
        .onTapGesture { isInputFocused = true }
    }

    private func dig(_ moya: Moya) {
        guard let word = DigWords.cleaned(input) else { return }
        moya.word = word
        moya.dugAt = .now
        do {
            try modelContext.save()
        } catch {
            // 掘っていない状態に戻し、入力は残して、もう一度押せるようにする
            moya.word = ""
            moya.dugAt = nil
            errorMessage = "保存できませんでした。もう一度押してください"
            return
        }
        found = DigWords.doneMessage(word: word, count: DigWords.count(of: word, in: moyas))
        errorMessage = nil
        input = ""
        selectedID = nil
        isInputFocused = false
        dugCount += 1
    }
}

/// 掘り出したときに、小さいところから大きくはねる宝石
private struct PoppingGem: View {
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    private var isShown: Bool { hasAppeared || reduceMotion }

    var body: some View {
        GemView(size: size)
            .scaleEffect(isShown ? 1 : 0.2)
            .rotationEffect(.degrees(isShown ? 0 : -25))
            .onAppear {
                withAnimation(.spring(duration: 0.6, bounce: 0.5)) { hasAppeared = true }
            }
    }
}

private extension View {
    /// 文を雲にのせる。長い文では雲の下が伸びる
    func onCloud(isLow: Bool) -> some View {
        padding(.horizontal, 32)
            .padding(.top, isLow ? 56 : 88)
            .padding(.bottom, isLow ? 24 : 32)
            .frame(maxWidth: .infinity, minHeight: isLow ? 148 : 212)
            .background(CloudShape(isLow: isLow).fill(MoyaPalette.cloud.color))
    }
}

#if DEBUG
/// 開発中に画面を確かめるための見本（試作のデータ）。
enum MoyaSample {
    static func insert(into context: ModelContext, now: Date = .now) {
        let samples: [(text: String, scene: MoyaScene, daysAgo: Double, word: String)] = [
            ("提案したやり方が通らず、前と同じ進め方に落ち着いた", .work, 19, "納得感"),
            ("いいと思った理由を、その場でうまく言えなかった", .work, 17, "言葉にする"),
            ("決まった後に、なぜそうなったか誰も説明しなかった", .work, 12, "納得感"),
            ("休みの日なのに予定を詰めすぎて疲れた", .myself, 8, ""),
            ("寝る前の読み聞かせを途中で切り上げた", .family, 3, ""),
            ("レビューで「いい感じです」だけ返ってきた", .work, 2, ""),
        ]
        for sample in samples {
            let createdAt = now.addingTimeInterval(-sample.daysAgo * 86_400)
            context.insert(
                Moya(
                    text: sample.text,
                    scene: sample.scene,
                    createdAt: createdAt,
                    word: sample.word,
                    dugAt: sample.word.isEmpty ? nil : createdAt.addingTimeInterval(86_400)
                )
            )
        }
    }
}

#Preview {
    DigView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
