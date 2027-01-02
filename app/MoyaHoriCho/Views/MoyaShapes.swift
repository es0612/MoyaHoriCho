import SwiftUI

/// アイコンと同じ雲。幅に合わせて大きさが決まり、縦に長いときは下の四角いところが伸びる
struct CloudShape: Shape {
    /// 縦横の比。これより低い枠では、下が切れる
    static let minimumHeightRatio: CGFloat = 0.6

    /// 背の低い雲。小さい画面や、宝石と並べるときに使う（幅の 0.44 倍より低い枠では、つぶして収める）
    var isLow = false

    func path(in rect: CGRect) -> Path {
        let unit = rect.width / 100
        let unitY = isLow ? min(unit, rect.height / 44) : unit
        func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> CGRect {
            CGRect(
                x: rect.minX + (x - radius) * unit,
                y: rect.minY + (y - radius) * unitY,
                width: radius * 2 * unit,
                height: radius * 2 * unitY
            )
        }
        var path = Path()
        if isLow {
            path.addEllipse(in: circle(17, 28, 16))
            path.addEllipse(in: circle(42, 22, 22))
            path.addEllipse(in: circle(68, 26, 18))
            path.addEllipse(in: circle(86, 31, 13))
        } else {
            path.addEllipse(in: circle(21, 35, 21))
            path.addEllipse(in: circle(52, 29, 29))
            path.addEllipse(in: circle(81, 37, 19))
        }
        let top = rect.minY + (isLow ? 26 : 34) * unitY
        path.addRoundedRect(
            in: CGRect(x: rect.minX + unit, y: top, width: 98 * unit, height: max(rect.maxY - top, (isLow ? 18 : 24) * unitY)),
            cornerSize: CGSize(width: (isLow ? 9 : 12) * unit, height: (isLow ? 9 : 12) * unitY)
        )
        // 幅の広い機種で、丸の下が枠からふくらまないようにする
        return path.intersection(Path(rect))
    }
}

/// 飾りの小さい雲
struct CloudView: View {
    let width: CGFloat
    var tone: MoyaTone = MoyaPalette.mist

    var body: some View {
        CloudShape()
            .fill(tone.color)
            .frame(width: width, height: width * CloudShape.minimumHeightRatio)
            .accessibilityHidden(true)
    }
}

/// 掘って出てきた 1 語の宝石
struct GemView: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            facet([(0, 0.29), (0.23, 0), (0.77, 0), (1, 0.29)], MoyaPalette.gem)
            facet([(0, 0.29), (1, 0.29), (0.5, 1)], MoyaPalette.gemShade)
            facet([(0.3, 0.29), (0.7, 0.29), (0.5, 1)], MoyaPalette.gemLight)
            facet([(0.3, 0.29), (0.5, 0), (0.7, 0.29)], MoyaPalette.gemShine)
        }
        .frame(width: size, height: size * 1.03)
        .accessibilityHidden(true)
    }

    private func facet(_ points: [(CGFloat, CGFloat)], _ tone: MoyaTone) -> some View {
        Facet(points: points.map { CGPoint(x: $0.0, y: $0.1) }).fill(tone.color)
    }

    private struct Facet: Shape {
        let points: [CGPoint]

        func path(in rect: CGRect) -> Path {
            Path { path in
                path.addLines(points.map {
                    CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height)
                })
                path.closeSubpath()
            }
        }
    }
}

/// 地面の層。上の縁だけが波になる
struct GroundShape: Shape {
    static let waveHeight: CGFloat = 20
    /// 波を左右ひっくり返す（重なる層で同じ形が続かないように）
    var isFlipped = false

    func path(in rect: CGRect) -> Path {
        let wave = Self.waveHeight
        let heights: [CGFloat] = isFlipped ? [0.2, 0.9, 0.1, 0.7] : [0.8, 0.1, 0.9, 0.3]
        let step = rect.width / CGFloat(heights.count - 1)
        func point(_ index: Int) -> CGPoint {
            CGPoint(x: rect.minX + CGFloat(index) * step, y: rect.minY + heights[index] * wave)
        }
        return Path { path in
            path.move(to: point(0))
            for index in 1..<heights.count {
                let (from, to) = (point(index - 1), point(index))
                let middle = (from.x + to.x) / 2
                path.addCurve(
                    to: to,
                    control1: CGPoint(x: middle, y: from.y),
                    control2: CGPoint(x: middle, y: to.y)
                )
            }
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// 両端の丸い大きいボタン。「残す」は紫、「掘った」は宝石の色
struct MoyaActionButtonStyle: ButtonStyle {
    var fill: MoyaTone = MoyaPalette.accent
    var label: MoyaTone = MoyaPalette.onGround

    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, style: self)
    }

    private struct Face: View {
        let configuration: Configuration
        let style: MoyaActionButtonStyle
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.title3.weight(.black))
                .foregroundStyle(style.label.color)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(style.fill.color, in: Capsule())
                .contentShape(Capsule())
                .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
                .scaleEffect(configuration.isPressed ? 0.98 : 1)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 20) {
        CloudView(width: 200)
        GemView(size: 120)
        GroundShape().fill(MoyaPalette.shallow.color).frame(height: 120)
    }
}
#endif
