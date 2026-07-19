import UIKit

/// 観察きろくを A4 の観察日記PDFに変換する。1ページ＝1日ぶん。
enum DiaryPDF {
    // A4 (72dpi)
    static let pageSize = CGSize(width: 595, height: 842)
    static let margin: CGFloat = 40

    @MainActor
    static func make(plant: Plant, entries: [Observation], store: Store) async -> URL? {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("kansatsu_\(plant.displayName).pdf")

        // 写真を先に取り出す（描画はメインで）
        let photos: [UUID: UIImage] = Dictionary(uniqueKeysWithValues:
            entries.compactMap { e in store.photo(e).map { (e.id, $0) } })

        do {
            try renderer.writePDF(to: url) { ctx in
                drawCover(plant: plant, count: entries.count)
                for (i, e) in entries.enumerated() {
                    ctx.beginPage()
                    drawEntry(plant: plant, entry: e, day: store.dayNumber(e, in: plant),
                              index: i + 1, image: photos[e.id])
                }
                if entries.isEmpty { ctx.beginPage() }
            }
            return url
        } catch {
            return nil
        }
    }

    // MARK: - 表紙
    private static func drawCover(plant: Plant, count: Int) {
        let title = L("かんさつ日記", "Observation Diary")
        draw(text: plant.emoji, font: .systemFont(ofSize: 90), at: CGRect(x: 0, y: 220, width: pageSize.width, height: 110), align: .center)
        draw(text: plant.displayName, font: .boldSystemFont(ofSize: 40), color: ink,
             at: CGRect(x: margin, y: 340, width: pageSize.width - margin*2, height: 60), align: .center)
        draw(text: title, font: .systemFont(ofSize: 22), color: subtle,
             at: CGRect(x: margin, y: 405, width: pageSize.width - margin*2, height: 34), align: .center)
        let sub = L("種まき: \(plant.startDate.diaryLong)   ・   \(count)日ぶん",
                    "Planted: \(plant.startDate.diaryLong)   ・   \(count) records")
        draw(text: sub, font: .systemFont(ofSize: 16), color: subtle,
             at: CGRect(x: margin, y: 450, width: pageSize.width - margin*2, height: 30), align: .center)
        drawLine(y: 500)
        draw(text: L("なまえ: ____________________", "Name: ____________________"),
             font: .systemFont(ofSize: 16), color: ink,
             at: CGRect(x: margin, y: 540, width: pageSize.width - margin*2, height: 26), align: .left)
    }

    // MARK: - 1日ぶん
    private static func drawEntry(plant: Plant, entry: Observation, day: Int, index: Int, image: UIImage?) {
        var y: CGFloat = margin

        let dayStr = L("\(day)日目", "Day \(day)")
        draw(text: "\(dayStr)   \(entry.date.diaryLong)", font: .boldSystemFont(ofSize: 22), color: ink,
             at: CGRect(x: margin, y: y, width: pageSize.width - margin*2 - 120, height: 30), align: .left)
        if let code = entry.weatherCode {
            let w = WeatherInfo.from(code: code)
            let t = entry.temperature != nil ? "  \(Int(entry.temperature!))℃" : ""
            draw(text: "\(w.emoji) \(w.label)\(t)", font: .systemFont(ofSize: 18), color: subtle,
                 at: CGRect(x: pageSize.width - margin - 160, y: y + 2, width: 160, height: 26), align: .right)
        }
        y += 40
        drawLine(y: y); y += 16

        // 写真
        let photoH: CGFloat = 320
        let box = CGRect(x: margin, y: y, width: pageSize.width - margin*2, height: photoH)
        if let image {
            let rect = aspectFit(image.size, into: box)
            image.draw(in: rect)
        } else {
            UIColor(white: 0.95, alpha: 1).setFill()
            UIBezierPath(roundedRect: box, cornerRadius: 10).fill()
            draw(text: L("（写真なし）", "(no photo)"), font: .systemFont(ofSize: 16), color: subtle,
                 at: box, align: .center)
        }
        y += photoH + 20

        // そだち具合
        var stats: [String] = []
        if let h = entry.heightCm { stats.append("📏 " + L("草たけ \(fmt(h))cm", "Height \(fmt(h))cm")) }
        if let l = entry.leafCount { stats.append("🍃 " + L("葉 \(l)まい", "\(l) leaves")) }
        if let b = entry.budCount { stats.append("🌱 " + L("つぼみ \(b)", "\(b) buds")) }
        if let f = entry.flowerCount { stats.append("🌸 " + L("花 \(f)", "\(f) flowers")) }
        if !stats.isEmpty {
            draw(text: stats.joined(separator: "    "), font: .systemFont(ofSize: 17), color: ink,
                 at: CGRect(x: margin, y: y, width: pageSize.width - margin*2, height: 26), align: .left)
            y += 34
        }

        // きづいたこと
        draw(text: L("きづいたこと", "Notes"), font: .boldSystemFont(ofSize: 16), color: leafDark,
             at: CGRect(x: margin, y: y, width: 200, height: 22), align: .left)
        y += 26
        let noteRect = CGRect(x: margin, y: y, width: pageSize.width - margin*2, height: pageSize.height - y - margin)
        let noteText = entry.note.isEmpty ? " " : entry.note
        draw(text: noteText, font: .systemFont(ofSize: 16), color: ink, at: noteRect, align: .left)
    }

    // MARK: - 描画ヘルパ
    private static let ink = UIColor(red: 0.24, green: 0.28, blue: 0.24, alpha: 1)
    private static let subtle = UIColor(red: 0.5, green: 0.55, blue: 0.5, alpha: 1)
    private static let leafDark = UIColor(red: 0.28, green: 0.52, blue: 0.30, alpha: 1)

    private static func draw(text: String, font: UIFont, color: UIColor = .black,
                             at rect: CGRect, align: NSTextAlignment) {
        let p = NSMutableParagraphStyle(); p.alignment = align; p.lineBreakMode = .byWordWrapping
        let attr: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color, .paragraphStyle: p]
        (text as NSString).draw(in: rect, withAttributes: attr)
    }

    private static func drawLine(y: CGFloat) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: margin, y: y))
        path.addLine(to: CGPoint(x: pageSize.width - margin, y: y))
        UIColor(white: 0.85, alpha: 1).setStroke()
        path.lineWidth = 1
        path.stroke()
    }

    private static func aspectFit(_ size: CGSize, into box: CGRect) -> CGRect {
        guard size.width > 0, size.height > 0 else { return box }
        let scale = min(box.width / size.width, box.height / size.height)
        let w = size.width * scale, h = size.height * scale
        return CGRect(x: box.midX - w/2, y: box.midY - h/2, width: w, height: h)
    }

    private static func fmt(_ v: Double) -> String { v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v) }
}
