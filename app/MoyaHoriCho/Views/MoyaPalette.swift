import SwiftUI

/// 色 1 つ。読みやすさの比をテストで確かめられるように、数で持つ
struct MoyaTone: Equatable, Sendable {
    let hex: UInt32

    init(_ hex: UInt32) { self.hex = hex }

    var color: Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// アプリの色はここだけで決める。元はアイコン（紫の地・うすい紫の雲・だいだいの宝石）。明るい表示の 1 組だけ持つ。
/// 雲 = まだ掘っていないモヤモヤ、宝石 = 掘って出てきた 1 語。だいだいは宝石と「掘った」ボタンにだけ使う
enum MoyaPalette {
    /// 空（「残す」と「地図」の上のほう）
    static let sky = MoyaTone(0xECE7FB)
    static let card = MoyaTone(0xFFFFFF)
    static let ink = MoyaTone(0x241F33)
    /// 補助の文字
    static let hint = MoyaTone(0x5F5876)
    static let accent = MoyaTone(0x6B4FD8)

    /// 雲（文字をのせるもの）と、飾りの雲
    static let cloud = MoyaTone(0xD9D1F5)
    static let mist = MoyaTone(0xB8AEE0)

    /// 地面。浅いところから深いところへ
    static let shallow = MoyaTone(0x7860DA)
    static let middle = MoyaTone(0x6B4FD8)
    static let deep = MoyaTone(0x4A34A6)
    static let onGround = MoyaTone(0xFFFFFF)
    /// 深いところに置く、押せる丸の地
    static let deepChip = MoyaTone(0x6654B3)

    /// 宝石の 4 つの面
    static let gem = MoyaTone(0xE88A4A)
    static let gemShade = MoyaTone(0xD4703A)
    static let gemLight = MoyaTone(0xF3A36B)
    static let gemShine = MoyaTone(0xFFC598)

    static let error = MoyaTone(0xB3261E)
}
