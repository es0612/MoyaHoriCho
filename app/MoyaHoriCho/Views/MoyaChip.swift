import SwiftUI

/// 押して選ぶ丸いボタン。「残す」の場面と、「掘る」の前に使った言葉で使う。
struct MoyaChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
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
}
