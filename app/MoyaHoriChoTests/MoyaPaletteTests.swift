import Foundation
import Testing
@testable import MoyaHoriCho

/// 文字と地の色の組が読めるか（WCAG の比。小さい文字は 4.5 以上）
struct MoyaPaletteTests {
    struct Pair: Sendable, CustomTestStringConvertible {
        let name: String
        let front: MoyaTone
        let back: MoyaTone
        var testDescription: String { name }
    }

    static let pairs = [
        Pair(name: "文字/空", front: MoyaPalette.ink, back: MoyaPalette.sky),
        Pair(name: "補助/空", front: MoyaPalette.hint, back: MoyaPalette.sky),
        Pair(name: "補助/札", front: MoyaPalette.hint, back: MoyaPalette.card),
        Pair(name: "1 語/札", front: MoyaPalette.accent, back: MoyaPalette.card),
        Pair(name: "文字/雲", front: MoyaPalette.ink, back: MoyaPalette.cloud),
        Pair(name: "白/浅い地面", front: MoyaPalette.onGround, back: MoyaPalette.shallow),
        Pair(name: "白/中の地面", front: MoyaPalette.onGround, back: MoyaPalette.middle),
        Pair(name: "白/深い地面", front: MoyaPalette.onGround, back: MoyaPalette.deep),
        Pair(name: "白/地面の丸", front: MoyaPalette.onGround, back: MoyaPalette.deepChip),
        Pair(name: "文字/掘ったボタン", front: MoyaPalette.ink, back: MoyaPalette.gem),
        Pair(name: "知らせ/札", front: MoyaPalette.error, back: MoyaPalette.card),
    ]

    @Test(arguments: pairs) func 文字は地の上で読める(pair: Pair) {
        #expect(Self.contrast(pair.front.hex, pair.back.hex) >= 4.5)
    }

    private static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let (x, y) = (luminance(a), luminance(b))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    private static func luminance(_ hex: UInt32) -> Double {
        func linear(_ shift: UInt32) -> Double {
            let value = Double((hex >> shift) & 0xFF) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
}
