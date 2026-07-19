import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: Store
    @State private var showAddPlant = false
    @State private var showInfo = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                if store.plants.isEmpty {
                    emptyState
                } else {
                    plantList
                }
            }
            .navigationTitle(L("かんさつ日記", "Observation Diary"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showInfo = true } label: { Image(systemName: "info.circle") }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if !store.plants.isEmpty {
                        Button { showAddPlant = true } label: { Image(systemName: "plus.circle.fill") }
                    }
                }
            }
            .sheet(isPresented: $showAddPlant) { AddPlantView() }
            .sheet(isPresented: $showInfo) { InfoView() }
        }
    }

    private var plantList: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(store.plants) { plant in
                    NavigationLink(value: plant) {
                        PlantCard(plant: plant)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .navigationDestination(for: Plant.self) { plant in
            PlantDetailView(plant: plant)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Text("🌱").font(.system(size: 72))
            Text(L("かんさつをはじめよう", "Start observing"))
                .font(.title2.bold()).foregroundStyle(Theme.ink)
            Text(L("そだてている植物をえらんで、\n毎日写真ときろくをのこそう。",
                   "Pick a plant you're growing and\nrecord a photo every day."))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.subtle)
            Button {
                showAddPlant = true
            } label: {
                Label(L("植物をえらぶ", "Choose a plant"), systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 24).padding(.vertical, 12)
                    .background(Theme.leaf, in: Capsule())
                    .foregroundStyle(.white)
            }
            .padding(.top, 6)
        }
        .padding(32)
    }
}

struct PlantCard: View {
    @EnvironmentObject var store: Store
    let plant: Plant

    private var entries: [Observation] { store.entries(for: plant) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(Theme.bg)
                Text(plant.emoji).font(.system(size: 34))
            }
            .frame(width: 62, height: 62)

            VStack(alignment: .leading, spacing: 4) {
                Text(plant.displayName)
                    .font(.headline).foregroundStyle(Theme.ink)
                Text(L("\(entries.count)日ぶんのきろく", "\(entries.count) records"))
                    .font(.subheadline).foregroundStyle(Theme.subtle)
                Text(L("種まき: \(plant.startDate.diaryShort)", "Planted: \(plant.startDate.diaryShort)"))
                    .font(.caption).foregroundStyle(Theme.subtle)
            }
            Spacer()
            if let last = entries.last, let img = store.photo(last) {
                Image(uiImage: img).resizable().scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            Image(systemName: "chevron.right").foregroundStyle(Theme.subtle)
        }
        .padding(14)
        .card()
    }
}
