import Foundation

/// プリセット植物。小学校の観察でよく使うものを中心に。
struct PlantSpecies: Identifiable, Hashable {
    let key: String
    let ja: String
    let en: String
    let emoji: String
    var id: String { key }
    var name: String { L(ja, en) }

    static let presets: [PlantSpecies] = [
        .init(key: "morning_glory", ja: "朝顔",       en: "Morning Glory",  emoji: "🌸"),
        .init(key: "sunflower",     ja: "ひまわり",   en: "Sunflower",      emoji: "🌻"),
        .init(key: "cherry_tomato", ja: "ミニトマト", en: "Cherry Tomato",  emoji: "🍅"),
        .init(key: "okra",          ja: "オクラ",     en: "Okra",           emoji: "🌿"),
        .init(key: "edamame",       ja: "枝豆",       en: "Edamame",        emoji: "🫛"),
        .init(key: "luffa",         ja: "ヘチマ",     en: "Luffa",          emoji: "🥒"),
        .init(key: "balsam",        ja: "ホウセンカ", en: "Balsam",         emoji: "🌺"),
        .init(key: "tulip",         ja: "チューリップ", en: "Tulip",        emoji: "🌷"),
        .init(key: "hyacinth",      ja: "ヒヤシンス", en: "Hyacinth",       emoji: "💠"),
        .init(key: "radish",        ja: "ハツカダイコン", en: "Radish",     emoji: "🌱"),
    ]

    static let custom = PlantSpecies(key: "custom", ja: "じぶんで入力", en: "Custom", emoji: "✏️")

    static func find(_ key: String) -> PlantSpecies {
        presets.first { $0.key == key } ?? custom
    }
}

/// 育てている植物1つ（＝観察プロジェクト1つ）。
struct Plant: Identifiable, Codable, Hashable {
    var id = UUID()
    var speciesKey: String          // PlantSpecies.key もしくは "custom"
    var customName: String = ""     // custom または名前を上書きしたい場合
    var customEmoji: String = "🌱"
    var startDate: Date = Date()    // 種まき・植えつけ日
    var createdAt: Date = Date()

    var species: PlantSpecies { PlantSpecies.find(speciesKey) }
    var displayName: String {
        if speciesKey == "custom" || !customName.isEmpty { return customName.isEmpty ? species.name : customName }
        return species.name
    }
    var emoji: String { speciesKey == "custom" ? customEmoji : species.emoji }
}

/// 1回分の観察きろく。
struct Observation: Identifiable, Codable, Hashable {
    var id = UUID()
    var plantId: UUID
    var date: Date = Date()
    var photoFile: String? = nil    // Documents/photos/ 内のファイル名
    var weatherCode: Int? = nil     // Open-Meteo WMO コード
    var temperature: Double? = nil  // ℃
    var heightCm: Double? = nil     // 草たけ
    var leafCount: Int? = nil
    var budCount: Int? = nil
    var flowerCount: Int? = nil
    var note: String = ""
    var createdAt: Date = Date()
}

/// WMO 天気コード → 絵文字と日英ラベル。
struct WeatherInfo {
    let emoji: String
    let ja: String
    let en: String
    var label: String { L(ja, en) }

    static func from(code: Int) -> WeatherInfo {
        switch code {
        case 0:            return .init(emoji: "☀️", ja: "快晴",   en: "Clear")
        case 1, 2:         return .init(emoji: "🌤", ja: "晴れ",   en: "Mostly clear")
        case 3:            return .init(emoji: "☁️", ja: "くもり", en: "Cloudy")
        case 45, 48:       return .init(emoji: "🌫", ja: "きり",   en: "Fog")
        case 51, 53, 55,
             56, 57:       return .init(emoji: "🌦", ja: "きりさめ", en: "Drizzle")
        case 61, 63, 65,
             80, 81, 82:   return .init(emoji: "🌧", ja: "雨",     en: "Rain")
        case 66, 67:       return .init(emoji: "🌧", ja: "こおり雨", en: "Freezing rain")
        case 71, 73, 75,
             77, 85, 86:   return .init(emoji: "❄️", ja: "雪",     en: "Snow")
        case 95, 96, 99:   return .init(emoji: "⛈", ja: "かみなり", en: "Thunder")
        default:           return .init(emoji: "🌡", ja: "天気",   en: "Weather")
        }
    }

    /// 天気を手動で選ぶ用のよく使う候補。
    static let picker: [(code: Int, info: WeatherInfo)] = [0, 2, 3, 61, 71, 95].map {
        ($0, WeatherInfo.from(code: $0))
    }
}
