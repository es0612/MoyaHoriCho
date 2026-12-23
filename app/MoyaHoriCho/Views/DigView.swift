import SwiftData
import SwiftUI

/// 「掘る」画面（#1）: まだ掘っていないモヤモヤを 1 件出し、「本当は、何が大事だった？」に自分の 1 語で答えて残す。
/// どれを出すか・1 語の整え方・数え方は `DigPicker` と `DigWords`（View の外の純粋な型）が決める。
struct DigView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moyas: [Moya]

    @State private var selectedID: Moya.ID? = nil
    @State private var input = ""
    @State private var message: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let moya = DigPicker.current(in: moyas, selectedID: selectedID) {
                        Text("まだ掘っていないモヤモヤから 1 件。")
                            .font(.footnote)
                            .foregroundStyle(MoyaPalette.hint)
                        picked(moya)
                        question(for: moya)
                    } else {
                        Text("今週はぜんぶ掘りました")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 18).fill(MoyaPalette.card))
                    }

                    if let message {
                        Text(message)
                            .font(.headline)
                            .foregroundStyle(MoyaPalette.accent)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.doneBackground))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .background(MoyaPalette.background)
            .foregroundStyle(MoyaPalette.ink)
            .navigationTitle("今週の 1 件を掘る")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink("地図") { ValueMapView() }
                }
                #if DEBUG
                ToolbarItem(placement: .cancellationAction) {
                    if moyas.isEmpty {
                        Button("見本を入れる") { MoyaSample.insert(into: modelContext) }
                    }
                }
                #endif
            }
        }
        // 色は明るい表示の 1 組だけなので、ダークモードの端末でも明るく出す
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private func picked(_ moya: Moya) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(moya.createdAt.formatted(.dateTime.month().day())) ・ \(moya.scene.label)")
                .font(.caption)
                .foregroundStyle(MoyaPalette.hint)
            Text(moya.text)
                .font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(MoyaPalette.card))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(MoyaPalette.mist, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
        )
        .accessibilityElement(children: .combine)

        if DigPicker.candidates(in: moyas).count > 1 {
            chip("別のにする", isSelected: false) {
                selectedID = DigPicker.next(in: moyas, selectedID: selectedID)?.id
                input = ""
                message = nil
            }
        }
    }

    @ViewBuilder
    private func question(for moya: Moya) -> some View {
        Text("本当は、何が大事だった？")
            .font(.title3.bold())
            .padding(.top, 4)
        Text("自分の言葉で 1 語。前に使った言葉からも選べる。")
            .font(.footnote)
            .foregroundStyle(MoyaPalette.hint)
        TextField("例: 納得感", text: $input)
            .textFieldStyle(.plain)
            .font(.title3)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14).fill(MoyaPalette.card))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(MoyaPalette.border, lineWidth: 2))
            .accessibilityLabel("大事だったこと（1 語）")

        let usedWords = DigWords.used(in: moyas)
        if !usedWords.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(usedWords, id: \.self) { word in
                        chip(word, isSelected: DigWords.cleaned(input) == word) { input = word }
                    }
                }
            }
        }

        Button {
            dig(moya)
        } label: {
            Text("掘った")
                .font(.body.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.accent))
        }
        .buttonStyle(.plain)
        .disabled(DigWords.cleaned(input) == nil)
        .opacity(DigWords.cleaned(input) == nil ? 0.45 : 1)
    }

    private func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(isSelected ? Color.white : MoyaPalette.ink)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Capsule().fill(isSelected ? MoyaPalette.accent : MoyaPalette.card))
                .overlay(Capsule().strokeBorder(isSelected ? MoyaPalette.accent : MoyaPalette.border, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
            message = "保存できませんでした。もう一度押してください"
            return
        }
        message = DigWords.doneMessage(word: word, count: DigWords.count(of: word, in: moyas))
        input = ""
        selectedID = nil
    }
}

#if DEBUG
/// 「残す」画面（#3）ができるまで、開発中に画面を確かめるための見本（試作のデータ）。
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
