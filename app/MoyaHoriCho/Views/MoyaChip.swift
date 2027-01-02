import SwiftUI

/// 押して選ぶ丸いボタン。「残す」の場面と、「掘る」の前に使った言葉で使う。
struct MoyaChip: View {
    /// 置く場所。空の上では白い札、地面の中では紫の札になる
    enum Place {
        case sky
        case ground
    }

    let title: String
    let isSelected: Bool
    var place: Place = .sky
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(label.color)
                .padding(.horizontal, 18)
                .frame(minHeight: 44)
                .background(Capsule().fill(fill.color))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var fill: MoyaTone {
        switch place {
        case .sky: isSelected ? MoyaPalette.accent : MoyaPalette.card
        case .ground: isSelected ? MoyaPalette.card : MoyaPalette.deepChip
        }
    }

    private var label: MoyaTone {
        switch place {
        case .sky: isSelected ? MoyaPalette.onGround : MoyaPalette.ink
        case .ground: isSelected ? MoyaPalette.ink : MoyaPalette.onGround
        }
    }
}
