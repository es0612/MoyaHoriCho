import SwiftData
import SwiftUI

/// 開いた 1 件の写し。消したあとにモデルを読まないよう、画面はこの写しだけを表示に使う
struct MoyaDetail: Identifiable {
    let id: Moya.ID
    let text: String
    let sceneLabel: String
    let createdAt: Date
    let word: String
    let isDug: Bool

    init(_ moya: Moya) {
        id = moya.id
        text = moya.text
        sceneLabel = moya.scene.label
        createdAt = moya.createdAt
        word = moya.word
        isDug = moya.isDug
    }
}

/// モヤモヤ 1 件を直す・戻す・消す画面（#8）。「地図」で開いた元のモヤモヤと、「残す」の最近の 4 件から開く。
/// 掘ったものは 1 語、まだ掘っていないものは本文を直せる。決まりは `MoyaEditing`（View の外）が持つ。
struct MoyaDetailView: View {
    let detail: MoyaDetail

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var moyas: [Moya]

    @State private var input: String
    @State private var isConfirmingDelete = false
    @State private var errorMessage: String? = nil

    init(detail: MoyaDetail) {
        self.detail = detail
        _input = State(initialValue: detail.isDug ? detail.word : detail.text)
    }

    var body: some View {
        NavigationStack {
            Form {
                if detail.isDug {
                    Section {
                        Text(detail.text)
                    } header: {
                        Text(dateAndScene)
                    }
                    Section("本当に大事だったこと（1 語）") {
                        TextField("例: 納得感", text: $input)
                            .frame(minHeight: 44)
                            .accessibilityLabel("大事だったこと（1 語）")
                    }
                    Section {
                        Button("掘る前に戻す", action: undig)
                            .frame(minHeight: 44)
                    } footer: {
                        Text("1 語を消して、「掘る」にもう一度出します")
                    }
                } else {
                    Section {
                        TextField("何に引っかかった？", text: $input, axis: .vertical)
                            .frame(minHeight: 44)
                            .accessibilityLabel("何に引っかかった？")
                    } header: {
                        Text(dateAndScene)
                    }
                }

                Section {
                    Button("このモヤモヤを消す", role: .destructive) { isConfirmingDelete = true }
                        .frame(minHeight: 44)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(MoyaPalette.error.color)
                }
            }
            .scrollContentBackground(.hidden)
            .background(MoyaPalette.sky.color)
            .navigationTitle(detail.isDug ? "1 語を直す" : "モヤモヤを直す")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("やめる") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: saveInput)
                        .disabled(!canSave)
                }
            }
            .alert("このモヤモヤを消しますか？", isPresented: $isConfirmingDelete) {
                Button("消す", role: .destructive, action: delete)
                Button("やめる", role: .cancel) {}
            } message: {
                Text(MoyaEditing.deleteWarning)
            }
        }
        .tint(MoyaPalette.accent.color)
        // 色は明るい表示の 1 組だけなので、ダークモードの端末でも明るく出す
        .preferredColorScheme(.light)
    }

    private var dateAndScene: String {
        "\(detail.createdAt.formatted(.dateTime.month().day())) ・ \(detail.sceneLabel)"
    }

    private var canSave: Bool {
        detail.isDug ? DigWords.cleaned(input) != nil : Leaving.cleaned(input) != nil
    }

    /// 開いた 1 件のモデル。操作するときだけ探す
    private var moya: Moya? { moyas.first { $0.id == detail.id } }

    private func saveInput() {
        guard let moya else { return dismiss() }
        let changed = detail.isDug
            ? MoyaEditing.correctWord(of: moya, to: input)
            : MoyaEditing.correctText(of: moya, to: input)
        guard changed else { return }
        commit()
    }

    private func undig() {
        guard let moya else { return dismiss() }
        MoyaEditing.undig(moya)
        commit()
    }

    private func delete() {
        guard let moya else { return dismiss() }
        modelContext.delete(moya)
        commit()
    }

    /// 保存して閉じる。保存できなければ元に戻し、入力は残して、もう一度押せるようにする
    private func commit() {
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            errorMessage = "保存できませんでした。もう一度押してください"
        }
    }
}

#if DEBUG
#Preview {
    MoyaDetailView(detail: MoyaDetail(Moya(text: "提案したやり方が通らなかった", scene: .work, createdAt: .now, word: "納得間", dugAt: .now)))
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
