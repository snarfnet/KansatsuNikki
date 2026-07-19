import Foundation

/// 端末が日本語なら true。UI は日英2言語だけ切り替える。
var isJa: Bool {
    (Locale.current.language.languageCode?.identifier ?? "en") == "ja"
}

/// 日本語・英語の2文字列から端末言語に合う方を返す簡易ローカライザ。
func L(_ ja: String, _ en: String) -> String { isJa ? ja : en }

extension Date {
    /// 2026年8月3日(月) / Aug 3, 2026 (Mon)
    var diaryLong: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: isJa ? "ja_JP" : "en_US")
        f.dateFormat = isJa ? "yyyy年M月d日(E)" : "MMM d, yyyy (E)"
        return f.string(from: self)
    }
    /// 8/3
    var diaryShort: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: isJa ? "ja_JP" : "en_US")
        f.dateFormat = isJa ? "M/d" : "M/d"
        return f.string(from: self)
    }
    var ymdKey: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: self)
    }
}
