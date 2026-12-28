import SwiftData
import SwiftUI

/// 「地図」画面（#2）: 掘った 1 語を回数の多い順に棒で並べる。押すと元のモヤモヤが開く。
/// 数え方・並べ方・一言は `ValueMap`（View の外の純粋な型）が決める。
struct ValueMapView: View {
    @Query private var moyas: [Moya]

    /// 開いている行（`ValueMapRow.id`）
    @State private var openedIDs: Set<String> = []
    /// 直す・消すために開いている 1 件（#8）
    @State private var detail: MoyaDetail? = nil

    var body: some View {
        let rows = ValueMap.rows(in: moyas)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if rows.isEmpty {
                        Text(ValueMap.emptyMessage)
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 18).fill(MoyaPalette.card))
                    } else {
                        Text("掘った 1 語の回数。押すと元のモヤモヤが出る。元のモヤモヤを押すと、直したり消したりできる。")
                            .font(.footnote)
                            .foregroundStyle(MoyaPalette.hint)
                    }

                    ForEach(rows) { row in
                        rowCard(row)
                    }

                    if let insight = ValueMap.insight(for: rows) {
                        Text(insight)
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(MoyaPalette.ink))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .background(MoyaPalette.background)
            .foregroundStyle(MoyaPalette.ink)
            .navigationTitle("自分の価値観の地図")
            .sheet(item: $detail) { MoyaDetailView(detail: $0) }
        }
    }

    private func rowCard(_ row: ValueMapRow<Moya>) -> some View {
        let isOpen = openedIDs.contains(row.id)

        return VStack(alignment: .leading, spacing: 10) {
            Button {
                if isOpen {
                    openedIDs.remove(row.id)
                } else {
                    openedIDs.insert(row.id)
                }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.word)
                            .font(.headline)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        Text("\(row.count) 回")
                            .font(.subheadline.bold())
                            .monospacedDigit()
                        Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                            .font(.caption.bold())
                            .foregroundStyle(MoyaPalette.hint)
                    }
                    bar(fraction: row.fraction)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(row.accessibilityLabel)
            .accessibilityValue(isOpen ? "開いています" : "閉じています")
            .accessibilityHint("押すと元のモヤモヤを出したり隠したりします")
            .accessibilityAddTraits(.isButton)

            if isOpen {
                ForEach(row.items) { moya in
                    Button {
                        detail = MoyaDetail(moya)
                    } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(moya.createdAt.formatted(.dateTime.month().day())) ・ \(moya.scene.label)")
                                    .font(.caption)
                                    .foregroundStyle(MoyaPalette.hint)
                                Text(moya.text)
                                    .font(.subheadline)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(MoyaPalette.hint)
                                .accessibilityHidden(true)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("押すと直したり消したりできます")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14).fill(MoyaPalette.card))
    }

    private func bar(fraction: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(MoyaPalette.doneBackground)
                Capsule()
                    .fill(MoyaPalette.accent)
                    .frame(width: proxy.size.width * fraction)
            }
        }
        .frame(height: 12)
    }
}

#if DEBUG
#Preview {
    ValueMapView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
