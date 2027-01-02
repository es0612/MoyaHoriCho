import SwiftData
import SwiftUI

/// 「地図」画面（#2）: 掘った 1 語を、回数の多いものほど大きい宝石で、地面の浅いところから並べる。押すと元のモヤモヤが開く。
/// 数え方・並べ方・層の分け方・一言は `ValueMap`（View の外の純粋な型）が決める。
struct ValueMapView: View {
    @Query private var moyas: [Moya]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 開いている行（`ValueMapRow.id`）
    @State private var openedIDs: Set<String> = []
    /// 直す・消すために開いている 1 件（#8）
    @State private var detail: MoyaDetail? = nil
    /// 画面の高さ。言葉が少なくても、地面を下までうめる
    @State private var viewportHeight: CGFloat = 0

    private static let grounds = [MoyaPalette.shallow, MoyaPalette.middle, MoyaPalette.deep]

    var body: some View {
        let rows = ValueMap.rows(in: moyas)
        let layers = ValueMap.layers(of: rows, limit: Self.grounds.count)

        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header(isEmpty: rows.isEmpty)
                    if layers.isEmpty {
                        emptyGround
                    } else {
                        // 次の層の波を、前の層の上に重ねる
                        VStack(spacing: -GroundShape.waveHeight) {
                            ForEach(Array(layers.enumerated()), id: \.offset) { index, layer in
                                ground(
                                    layer,
                                    index: index,
                                    firstRow: layers.prefix(index).map(\.count).reduce(0, +),
                                    insight: index == layers.count - 1 ? ValueMap.insight(for: rows) : nil
                                )
                            }
                        }
                    }
                }
                .frame(minHeight: viewportHeight, alignment: .top)
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height - proxy.safeAreaInsets.top - proxy.safeAreaInsets.bottom
            } action: { viewportHeight = max($0, 0) }
            .background {
                // 上へ引いても空、下へ引いても地面が続く
                VStack(spacing: 0) {
                    MoyaPalette.sky.color
                    Self.grounds[max(layers.count - 1, 0)].color
                }
                .ignoresSafeArea()
            }
            .foregroundStyle(MoyaPalette.ink.color)
            .navigationTitle("自分の価値観の地図")
            .sheet(item: $detail) { MoyaDetailView(detail: $0) }
        }
    }

    // MARK: 空（まだ掘っていないモヤモヤ）

    private func header(isEmpty: Bool) -> some View {
        let waiting = DigPicker.candidates(in: moyas).count
        return VStack(alignment: .leading, spacing: 12) {
            if isEmpty {
                Text(ValueMap.emptyMessage)
                    .font(.title3.weight(.black))
            }
            if waiting > 0 {
                // 雲の数は、まだ掘っていない件数（4 つまで）
                HStack(alignment: .bottom, spacing: 16) {
                    ForEach(0..<min(waiting, 4), id: \.self) { index in
                        CloudView(width: [72, 92, 60, 80][index])
                    }
                }
            }
            Text("まだ掘っていないモヤモヤ \(waiting) 件")
                .font(.subheadline.bold())
            if !isEmpty {
                Text("言葉を押すと、元のモヤモヤが出ます。")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(MoyaPalette.hint.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .background(MoyaPalette.sky.color)
    }

    private var emptyGround: some View {
        GroundShape()
            .fill(Self.grounds[0].color)
            .frame(maxWidth: .infinity, minHeight: 280, maxHeight: .infinity)
            .overlay {
                // 掘ると出てくる宝石を、うっすら見せておく
                HStack(alignment: .top, spacing: 36) {
                    GemView(size: 56)
                    GemView(size: 88).padding(.top, 44)
                    GemView(size: 48).padding(.top, 8)
                }
                .opacity(0.35)
            }
            .background(MoyaPalette.sky.color)
    }

    // MARK: 地面（掘った 1 語）

    private func ground(
        _ rows: [ValueMapRow<Moya>],
        index: Int,
        firstRow: Int,
        insight: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { offset, row in
                gemRow(row, isMirrored: (firstRow + offset).isMultiple(of: 2) == false)
            }
            if let insight {
                Text(insight)
                    .font(.headline)
                    .foregroundStyle(MoyaPalette.ink.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(MoyaPalette.cloud.color, in: RoundedRectangle(cornerRadius: 20))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, GroundShape.waveHeight + 20)
        .padding(.bottom, GroundShape.waveHeight + 20)
        .frame(maxWidth: .infinity, maxHeight: insight == nil ? nil : .infinity, alignment: .topLeading)
        .background(GroundShape(isFlipped: index.isMultiple(of: 2) == false).fill(Self.grounds[index].color))
        // いちばん上の波の上は空
        .background(index == 0 ? MoyaPalette.sky.color : .clear)
    }

    private func gemRow(_ row: ValueMapRow<Moya>, isMirrored: Bool) -> some View {
        let isOpen = openedIDs.contains(row.id)

        return VStack(spacing: 12) {
            Button {
                withAnimation(reduceMotion ? nil : .spring(duration: 0.35)) {
                    if isOpen {
                        openedIDs.remove(row.id)
                    } else {
                        openedIDs.insert(row.id)
                    }
                }
            } label: {
                GemLabel(row: row, isOpen: isOpen, isMirrored: isMirrored)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(row.accessibilityLabel)
            .accessibilityValue(isOpen ? "開いています" : "閉じています")
            .accessibilityHint("押すと元のモヤモヤを出したり隠したりします")
            .accessibilityAddTraits(.isButton)

            if isOpen {
                sources(row.items)
            }
        }
    }

    /// 元のモヤモヤ
    private func sources(_ items: [Moya]) -> some View {
        VStack(spacing: 0) {
            ForEach(items) { moya in
                Button {
                    detail = MoyaDetail(moya)
                } label: {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(moya.createdAt.formatted(.dateTime.month().day()))・\(moya.scene.label)")
                                .font(.footnote.bold())
                                .foregroundStyle(MoyaPalette.hint.color)
                            Text(moya.text)
                                .font(.body.weight(.medium))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundStyle(MoyaPalette.hint.color)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 12)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("押すと直したり消したりできます")
                if moya.id != items.last?.id {
                    Rectangle().fill(MoyaPalette.sky.color).frame(height: 2)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background(MoyaPalette.card.color, in: RoundedRectangle(cornerRadius: 20))
        .transition(.opacity)
    }
}

/// 宝石と、その 1 語と回数。1 つおきに左右を入れ替える
private struct GemLabel: View {
    let row: ValueMapRow<Moya>
    let isOpen: Bool
    let isMirrored: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// いちばん多い語を 116、少なくても 48 は下回らない
    private var gemSize: CGFloat { max(48, 116 * row.fraction.squareRoot()) }

    var body: some View {
        // 特大の文字では、言葉の幅を空けるために左右を入れ替えず、宝石も小さくする
        let swaps = isMirrored && !typeSize.isAccessibilitySize
        HStack(spacing: 18) {
            if swaps {
                Spacer(minLength: 0)
                words(alignment: .trailing)
            }
            GemView(size: typeSize.isAccessibilitySize ? 48 : gemSize)
            if !swaps {
                words(alignment: .leading)
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(MoyaPalette.onGround.color)
        .frame(maxWidth: .infinity, minHeight: 56)
        .contentShape(Rectangle())
    }

    private func words(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(row.word)
                .font(wordFont)
                .multilineTextAlignment(alignment == .leading ? .leading : .trailing)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                Text("\(row.count) 回")
                    .font(.subheadline.bold())
                    .monospacedDigit()
                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.black))
            }
        }
    }

    private var wordFont: Font {
        if row.fraction == 1 { return .title.weight(.black) }
        return row.fraction >= 0.5 ? .title2.weight(.black) : .title3.weight(.black)
    }
}

#if DEBUG
#Preview {
    ValueMapView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
