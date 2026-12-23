import Foundation
import SwiftData

/// モヤモヤした場面
enum MoyaScene: String, Codable, CaseIterable, Sendable {
    case work = "仕事"
    case family = "家族"
    case myself = "自分"

    var label: String { rawValue }
}

/// モヤモヤ 1 件。残したときは本文と場面だけで、あとで掘ると自分の 1 語が入る。
@Model
final class Moya {
    /// 何に引っかかったか
    var text: String
    var scene: MoyaScene
    /// 残した日時
    var createdAt: Date
    /// 掘って出てきた 1 語。まだ掘っていなければ空
    var word: String
    /// 掘った日時。まだ掘っていなければ nil
    var dugAt: Date?

    init(text: String, scene: MoyaScene, createdAt: Date, word: String = "", dugAt: Date? = nil) {
        self.text = text
        self.scene = scene
        self.createdAt = createdAt
        self.word = word
        self.dugAt = dugAt
    }
}

extension Moya: Diggable, SceneTagged {}
