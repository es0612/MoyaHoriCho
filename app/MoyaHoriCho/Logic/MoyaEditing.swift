import Foundation

/// 残したモヤモヤ 1 件を直す・掘る前に戻す（#8）。
/// 本人が書き直した言葉をそのまま入れるだけで、アプリの側で言い換えたりまとめたりしない。
enum MoyaEditing {
    /// 消す前に確かめる一言
    static let deleteWarning = "書いたことと掘った 1 語が消えます。元には戻せません"

    /// 掘った 1 語を直す。掘った日時は変えない（同じ回数の言葉の並びが、掘った日時で決まるため）。
    /// 空か、まだ掘っていないものなら、何も変えず false を返す
    @discardableResult
    static func correctWord(of moya: Moya, to input: String) -> Bool {
        guard moya.isDug, let word = DigWords.cleaned(input) else { return false }
        moya.word = word
        return true
    }

    /// 本文を直す。直せるのは、まだ掘っていないものだけ。空か、掘ったものなら、何も変えず false を返す
    @discardableResult
    static func correctText(of moya: Moya, to input: String) -> Bool {
        guard !moya.isDug, let text = Leaving.cleaned(input) else { return false }
        moya.text = text
        return true
    }

    /// 掘る前に戻す。1 語と掘った日時を消し、「掘る」の候補に戻す。本文と残した日時は変えない
    static func undig(_ moya: Moya) {
        moya.word = ""
        moya.dugAt = nil
    }
}
