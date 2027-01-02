import SwiftData
import SwiftUI

/// 「残す」画面（#3）: 引っかかった瞬間に、1 行と場面だけを残す。
/// 残せるかの判断・場面の既定・最近の並び・件数は `Leaving`（View の外の純粋な型）が決める。
struct LeaveView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moyas: [Moya]

    @State private var input = ""
    /// 選び直した場面。nil なら前回残したものと同じ
    @State private var chosenScene: MoyaScene? = nil
    @State private var message: String? = nil
    /// 直す・消すために開いている 1 件（#8）
    @State private var detail: MoyaDetail? = nil
    @FocusState private var isInputFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 残した回数（手ざわりを返すきっかけ）
    @State private var leftCount = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("10 秒で残す。理由は考えなくていい。")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(MoyaPalette.hint.color)

                    inputField
                    sceneChips
                    Button("残す", action: leave)
                        .buttonStyle(MoyaActionButtonStyle())
                        .disabled(Leaving.cleaned(input) == nil)

                    if let message {
                        Text(message)
                            .font(.headline)
                            .foregroundStyle(MoyaPalette.error.color)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(MoyaPalette.card.color, in: RoundedRectangle(cornerRadius: 20))
                    }

                    recentList
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background { MoyaPalette.sky.color.ignoresSafeArea() }
            .foregroundStyle(MoyaPalette.ink.color)
            .navigationTitle("モヤっとした？")
            .sheet(item: $detail) { MoyaDetailView(detail: $0) }
            // 開いてすぐ出るキーボードが下のタブを隠すので、残さずに「掘る」「地図」へ行けるようにする。
            // キーボード用のツールバーは出ないことがあるので、キーボードのすぐ上に自分で置く
            .safeAreaInset(edge: .bottom, alignment: .trailing) {
                if isInputFocused { closeKeyboardButton }
            }
        }
        .sensoryFeedback(.success, trigger: leftCount)
        // 開いてすぐ書けるようにする
        .onAppear { isInputFocused = true }
    }

    private var closeKeyboardButton: some View {
        Button("閉じる") { isInputFocused = false }
            .font(.subheadline.bold())
            .foregroundStyle(MoyaPalette.onGround.color)
            .padding(.horizontal, 20)
            .frame(minHeight: 44)
            .background(MoyaPalette.accent.color, in: Capsule())
            .contentShape(Capsule())
            .buttonStyle(.plain)
            .padding(.trailing, 16)
            .padding(.bottom, 8)
            .accessibilityLabel("キーボードを閉じる")
    }

    private var recentList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Leaving.countText(in: moyas))
                .font(.subheadline.bold())
                .foregroundStyle(MoyaPalette.hint.color)
            ForEach(Leaving.recent(in: moyas)) { moya in
                Button {
                    isInputFocused = false
                    detail = MoyaDetail(moya)
                } label: {
                    RecentMoyaRow(moya: moya)
                }
                .buttonStyle(.plain)
                .accessibilityHint("押すと直したり消したりできます")
                .transition(.scale(scale: 0.8).combined(with: .opacity))
            }
        }
        // 残したものが、雲になって一覧の先頭に入る
        .animation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.35), value: moyas.count)
    }

    private var scene: MoyaScene { chosenScene ?? Leaving.defaultScene(in: moyas) }

    private var inputField: some View {
        TextField("何に引っかかった？", text: $input, axis: .vertical)
            .textFieldStyle(.plain)
            .focused($isInputFocused)
            .font(.title3.weight(.bold))
            .tint(MoyaPalette.accent.color)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .frame(minHeight: 84, alignment: .topLeading)
            .background(MoyaPalette.card.color, in: RoundedRectangle(cornerRadius: 24))
            // 白い札のどこを押しても書き始められる
            .contentShape(Rectangle())
            .onTapGesture { isInputFocused = true }
            .accessibilityLabel("何に引っかかった？")
    }

    /// 場面の 3 つ。大きい文字で横に入らないときは縦に並べる
    private var sceneChips: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { chips }
            VStack(alignment: .leading, spacing: 8) { chips }
        }
    }

    private var chips: some View {
        ForEach(MoyaScene.allCases, id: \.self) { choice in
            MoyaChip(title: choice.label, isSelected: choice == scene) { chosenScene = choice }
        }
    }

    private func leave() {
        guard let text = Leaving.cleaned(input) else { return }
        let moya = Moya(text: text, scene: scene, createdAt: .now)
        modelContext.insert(moya)
        do {
            try modelContext.save()
        } catch {
            // 入力は残したまま、もう一度押せるようにする
            modelContext.delete(moya)
            message = "保存できませんでした。もう一度押してください"
            return
        }
        message = nil
        input = ""
        leftCount += 1
        // キーボードを閉じて、残したものが下の一覧に入ったのを見せる
        isInputFocused = false
    }
}

/// 最近の 1 件。まだ掘っていないものは雲、掘ったものは宝石とその 1 語
private struct RecentMoyaRow: View {
    let moya: Moya

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if moya.isDug { GemView(size: 30) } else { CloudView(width: 38) }
            }
            .frame(width: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(moya.text)
                    .font(.body.weight(.medium))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Text(moya.scene.label)
                        .foregroundStyle(MoyaPalette.hint.color)
                    if moya.isDug {
                        Text(moya.word)
                            .foregroundStyle(MoyaPalette.accent.color)
                    }
                }
                .font(.footnote.bold())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(MoyaPalette.hint.color)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(MoyaPalette.card.color, in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    LeaveView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
