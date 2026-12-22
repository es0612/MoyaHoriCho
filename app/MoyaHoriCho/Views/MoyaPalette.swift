import SwiftUI

/// 試作（docs/prototype.html の iPhone の画面）の色。明るい表示の 1 組だけ持つ。
enum MoyaPalette {
    static let background = Color(red: 0xF7 / 255, green: 0xF5 / 255, blue: 0xFC / 255)
    static let card = Color.white
    static let ink = Color(red: 0x24 / 255, green: 0x1F / 255, blue: 0x33 / 255)
    static let hint = Color(red: 0x6A / 255, green: 0x63 / 255, blue: 0x80 / 255)
    static let accent = Color(red: 0x6B / 255, green: 0x4F / 255, blue: 0xD8 / 255)
    static let mist = Color(red: 0xB9 / 255, green: 0xAE / 255, blue: 0xE0 / 255)
    static let border = Color(red: 0xD8 / 255, green: 0xD0 / 255, blue: 0xEF / 255)
    static let doneBackground = Color(red: 0xEF / 255, green: 0xE9 / 255, blue: 0xFF / 255)
}
