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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("10 秒で残す。理由は考えなくていい。")
                        .font(.footnote)
                        .foregroundStyle(MoyaPalette.hint)

                    inputField
                    sceneChips
                    leaveButton

                    if let message {
                        Text(message)
                            .font(.headline)
                            .foregroundStyle(MoyaPalette.accent)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.doneBackground))
                    }

                    Text(Leaving.countText(in: moyas))
                        .font(.footnote.bold())
                        .foregroundStyle(MoyaPalette.hint)
                        .padding(.top, 8)
                    ForEach(Leaving.recent(in: moyas)) { moya in
                        Button {
                            isInputFocused = false
                            detail = MoyaDetail(moya)
                        } label: {
                            RecentMoyaRow(moya: moya)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("押すと直したり消したりできます")
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(MoyaPalette.background)
            .foregroundStyle(MoyaPalette.ink)
            .navigationTitle("モヤっとした？")
            .sheet(item: $detail) { MoyaDetailView(detail: $0) }
            .toolbar {
                // 開いてすぐ出るキーボードが下のタブを隠すので、残さずに「掘る」「地図」へ行けるようにする
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("閉じる") { isInputFocused = false }
                        .accessibilityLabel("キーボードを閉じる")
                }
            }
        }
        // 開いてすぐ書けるようにする
        .onAppear { isInputFocused = true }
    }

    private var scene: MoyaScene { chosenScene ?? Leaving.defaultScene(in: moyas) }

    private var inputField: some View {
        TextField("何に引っかかった？", text: $input, axis: .vertical)
            .textFieldStyle(.plain)
            .focused($isInputFocused)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.card))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(MoyaPalette.border, lineWidth: 2))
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

    private var leaveButton: some View {
        let canLeave = Leaving.cleaned(input) != nil

        return Button(action: leave) {
            Text("残す")
                .font(.body.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.accent))
        }
        .buttonStyle(.plain)
        .disabled(!canLeave)
        .opacity(canLeave ? 1 : 0.45)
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
        // キーボードを閉じて、残したものが下の一覧に入ったのを見せる
        isInputFocused = false
    }
}

/// 最近の 1 件。場面・本文・掘ってあればその 1 語
private struct RecentMoyaRow: View {
    let moya: Moya

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(moya.scene.label)
                .font(.caption.bold())
                .foregroundStyle(MoyaPalette.hint)
            Text(moya.text)
                .font(.subheadline)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if moya.isDug {
                Text(moya.word)
                    .font(.caption.bold())
                    .foregroundStyle(MoyaPalette.accent)
            }
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(MoyaPalette.hint)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14).fill(MoyaPalette.card))
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    LeaveView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
