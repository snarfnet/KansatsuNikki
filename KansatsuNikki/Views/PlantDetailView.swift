import SwiftUI

struct PlantDetailView: View {
    @EnvironmentObject var store: Store
    let plant: Plant

    @State private var showAddEntry = false
    @State private var editEntry: Observation?
    @State private var shareURL: URL?
    @State private var showShare = false
    @State private var buildingPDF = false

    private var entries: [Observation] { store.entries(for: plant) }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 14) {
                    header
                    if entries.isEmpty {
                        emptyHint
                    } else {
                        ForEach(entries) { entry in
                            EntryCard(plant: plant, entry: entry)
                                .onTapGesture { editEntry = entry }
                        }
                    }
                    Color.clear.frame(height: 80)
                }
                .padding(16)
            }
            addButton
        }
        .navigationTitle(plant.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        exportPDF()
                    } label: { Label(L("観察日記をPDFにする", "Export diary PDF"), systemImage: "doc.richtext") }
                    Button(role: .destructive) {
                        store.deletePlant(plant)
                    } label: { Label(L("この植物をけす", "Delete plant"), systemImage: "trash") }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showAddEntry) { AddEntryView(plant: plant, existing: nil) }
        .sheet(item: $editEntry) { e in AddEntryView(plant: plant, existing: e) }
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
        .overlay {
            if buildingPDF {
                ProgressView().padding(24).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text(plant.emoji).font(.system(size: 54))
            Text(L("種まき: \(plant.startDate.diaryLong)", "Planted: \(plant.startDate.diaryLong)"))
                .font(.subheadline).foregroundStyle(Theme.subtle)
            Text(L("\(entries.count)日ぶんのきろく", "\(entries.count) records"))
                .font(.caption).foregroundStyle(Theme.subtle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .card()
    }

    private var emptyHint: some View {
        VStack(spacing: 10) {
            Text("📷").font(.system(size: 40))
            Text(L("さいしょのきろくをつけよう", "Add your first record"))
                .foregroundStyle(Theme.subtle)
        }
        .frame(maxWidth: .infinity).padding(28).card()
    }

    private var addButton: some View {
        VStack {
            Spacer()
            Button { showAddEntry = true } label: {
                Label(L("きょうのきろく", "Today's record"), systemImage: "camera.fill")
                    .font(.headline)
                    .padding(.horizontal, 26).padding(.vertical, 14)
                    .background(Theme.leaf, in: Capsule())
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            }
            .padding(.bottom, 20)
        }
    }

    private func exportPDF() {
        buildingPDF = true
        Task {
            let url = await DiaryPDF.make(plant: plant, entries: entries, store: store)
            await MainActor.run {
                buildingPDF = false
                if let url { shareURL = url; showShare = true }
            }
        }
    }
}

struct EntryCard: View {
    @EnvironmentObject var store: Store
    let plant: Plant
    let entry: Observation

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L("\(store.dayNumber(entry, in: plant))日目", "Day \(store.dayNumber(entry, in: plant))"))
                    .font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Theme.leaf.opacity(0.2), in: Capsule())
                    .foregroundStyle(Theme.leafDark)
                Text(entry.date.diaryLong).font(.subheadline).foregroundStyle(Theme.ink)
                Spacer()
                if let code = entry.weatherCode {
                    let w = WeatherInfo.from(code: code)
                    Text(w.emoji + (entry.temperature != nil ? " \(Int(entry.temperature!))℃" : ""))
                        .font(.subheadline)
                }
            }
            if let img = store.photo(entry) {
                Image(uiImage: img).resizable().scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            statsRow
            if !entry.note.isEmpty {
                Text(entry.note).font(.body).foregroundStyle(Theme.ink)
            }
        }
        .padding(14).card()
    }

    private var statsRow: some View {
        HStack(spacing: 16) {
            if let h = entry.heightCm { stat("📏", L("\(fmt(h))cm", "\(fmt(h))cm")) }
            if let l = entry.leafCount { stat("🍃", L("葉\(l)", "\(l) leaves")) }
            if let b = entry.budCount { stat("🌱", L("つぼみ\(b)", "\(b) buds")) }
            if let f = entry.flowerCount { stat("🌸", L("花\(f)", "\(f) flowers")) }
        }
        .font(.caption).foregroundStyle(Theme.subtle)
    }
    private func stat(_ e: String, _ t: String) -> some View { Text("\(e) \(t)") }
    private func fmt(_ v: Double) -> String { v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v) }
}

/// UIActivityViewController ラッパー。
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
