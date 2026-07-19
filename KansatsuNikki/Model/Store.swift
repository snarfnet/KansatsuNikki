import SwiftUI
import UIKit

@MainActor
final class Store: ObservableObject {
    @Published var plants: [Plant] = []
    @Published var observations: [Observation] = []

    private let plantsURL: URL
    private let obsURL: URL
    private let photosDir: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        plantsURL = docs.appendingPathComponent("plants.json")
        obsURL = docs.appendingPathComponent("observations.json")
        photosDir = docs.appendingPathComponent("photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: photosDir, withIntermediateDirectories: true)
        load()
    }

    // MARK: - 読み書き
    private func load() {
        if let d = try? Data(contentsOf: plantsURL),
           let p = try? JSONDecoder().decode([Plant].self, from: d) { plants = p }
        if let d = try? Data(contentsOf: obsURL),
           let o = try? JSONDecoder().decode([Observation].self, from: d) { observations = o }
    }

    private func savePlants() {
        if let d = try? JSONEncoder().encode(plants) { try? d.write(to: plantsURL) }
    }
    private func saveObs() {
        if let d = try? JSONEncoder().encode(observations) { try? d.write(to: obsURL) }
    }

    // MARK: - 植物
    func addPlant(_ p: Plant) { plants.append(p); savePlants() }

    func updatePlant(_ p: Plant) {
        if let i = plants.firstIndex(where: { $0.id == p.id }) { plants[i] = p; savePlants() }
    }

    func deletePlant(_ p: Plant) {
        for o in observations where o.plantId == p.id { deletePhoto(o) }
        observations.removeAll { $0.plantId == p.id }
        plants.removeAll { $0.id == p.id }
        savePlants(); saveObs()
    }

    // MARK: - 観察きろく
    func entries(for plant: Plant) -> [Observation] {
        observations.filter { $0.plantId == plant.id }.sorted { $0.date < $1.date }
    }

    func dayNumber(_ obs: Observation, in plant: Plant) -> Int {
        let cal = Calendar.current
        let a = cal.startOfDay(for: plant.startDate)
        let b = cal.startOfDay(for: obs.date)
        return max(0, (cal.dateComponents([.day], from: a, to: b).day ?? 0)) + 1
    }

    func addObservation(_ o: Observation, image: UIImage?) {
        var entry = o
        if let img = image { entry.photoFile = savePhoto(img) }
        observations.append(entry); saveObs()
    }

    func updateObservation(_ o: Observation, image: UIImage?) {
        var entry = o
        if let img = image {
            if let old = observations.first(where: { $0.id == o.id }), old.photoFile != nil { deletePhoto(old) }
            entry.photoFile = savePhoto(img)
        }
        if let i = observations.firstIndex(where: { $0.id == o.id }) { observations[i] = entry; saveObs() }
    }

    func deleteObservation(_ o: Observation) {
        deletePhoto(o)
        observations.removeAll { $0.id == o.id }
        saveObs()
    }

    // MARK: - 写真
    func savePhoto(_ image: UIImage) -> String {
        let name = UUID().uuidString + ".jpg"
        let url = photosDir.appendingPathComponent(name)
        let resized = image.resized(maxDimension: 1600)
        if let data = resized.jpegData(compressionQuality: 0.82) { try? data.write(to: url) }
        return name
    }

    func photo(_ obs: Observation) -> UIImage? {
        guard let f = obs.photoFile else { return nil }
        return UIImage(contentsOfFile: photosDir.appendingPathComponent(f).path)
    }

    private func deletePhoto(_ obs: Observation) {
        guard let f = obs.photoFile else { return }
        try? FileManager.default.removeItem(at: photosDir.appendingPathComponent(f))
    }
}

extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let m = max(size.width, size.height)
        guard m > maxDimension else { return self }
        let scale = maxDimension / m
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in self.draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}
