import SwiftUI

struct AddPlantView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedKey: String = PlantSpecies.presets.first!.key
    @State private var customName: String = ""
    @State private var customEmoji: String = "🌱"
    @State private var startDate: Date = Date()

    private let emojiChoices = ["🌱", "🌿", "🌸", "🌻", "🌷", "🍅", "🥕", "🌺", "🍀", "🎃"]
    private var isCustom: Bool { selectedKey == "custom" }

    var body: some View {
        NavigationStack {
            Form {
                Section(L("植物をえらぶ", "Choose a plant")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                        ForEach(PlantSpecies.presets) { sp in
                            speciesButton(key: sp.key, emoji: sp.emoji, name: sp.name)
                        }
                        speciesButton(key: "custom", emoji: "✏️", name: PlantSpecies.custom.name)
                    }
                    .padding(.vertical, 4)
                }

                if isCustom {
                    Section(L("なまえ", "Name")) {
                        TextField(L("れい: ミニトマト", "e.g. Basil"), text: $customName)
                        HStack {
                            ForEach(emojiChoices, id: \.self) { e in
                                Text(e).font(.title2)
                                    .padding(6)
                                    .background(customEmoji == e ? Theme.leaf.opacity(0.25) : .clear, in: Circle())
                                    .onTapGesture { customEmoji = e }
                            }
                        }
                    }
                }

                Section(L("種まき・植えつけの日", "Planting date")) {
                    DatePicker("", selection: $startDate, displayedComponents: .date)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                }
            }
            .navigationTitle(L("新しいかんさつ", "New observation"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("やめる", "Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("はじめる", "Start")) { save() }
                        .disabled(isCustom && customName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func speciesButton(key: String, emoji: String, name: String) -> some View {
        Button {
            selectedKey = key
        } label: {
            VStack(spacing: 6) {
                Text(emoji).font(.system(size: 32))
                Text(name).font(.caption).foregroundStyle(Theme.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(selectedKey == key ? Theme.leaf.opacity(0.22) : Theme.bg,
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(selectedKey == key ? Theme.leaf : .clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    private func save() {
        var plant = Plant(speciesKey: selectedKey, startDate: startDate)
        if isCustom {
            plant.customName = customName.trimmingCharacters(in: .whitespaces)
            plant.customEmoji = customEmoji
        }
        store.addPlant(plant)
        dismiss()
    }
}
