import SwiftUI

/// やさしいパステル配色。低学年でも親しみやすい観察ノート風。
enum Theme {
    static let bg       = Color(red: 0.96, green: 0.98, blue: 0.94)   // うすい若草
    static let card     = Color.white
    static let leaf     = Color(red: 0.42, green: 0.68, blue: 0.40)   // 葉みどり
    static let leafDark = Color(red: 0.28, green: 0.52, blue: 0.30)
    static let sky      = Color(red: 0.55, green: 0.78, blue: 0.90)
    static let sun      = Color(red: 0.98, green: 0.80, blue: 0.35)
    static let soil     = Color(red: 0.70, green: 0.55, blue: 0.42)
    static let ink      = Color(red: 0.24, green: 0.28, blue: 0.24)
    static let subtle   = Color(red: 0.55, green: 0.60, blue: 0.55)

    static let corner: CGFloat = 18
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }
}
