import SwiftUI
import PhotosUI

struct AddEntryView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @StateObject private var weather = WeatherService()

    let plant: Plant
    let existing: Observation?

    @State private var date = Date()
    @State private var image: UIImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false

    @State private var weatherCode: Int?
    @State private var temperature: Double?
    @State private var fetchingWeather = false

    @State private var heightText = ""
    @State private var leafText = ""
    @State private var budText = ""
    @State private var flowerText = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                Section(L("日づけ", "Date")) {
                    DatePicker("", selection: $date, displayedComponents: .date).labelsHidden()
                }
                weatherSection
                measureSection
                Section(L("きづいたこと", "Notes")) {
                    TextField(L("大きくなった、花がさいた…", "It grew, a flower bloomed…"),
                              text: $note, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .navigationTitle(existing == nil ? L("きろくをつける", "New record") : L("きろくをなおす", "Edit record"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("やめる", "Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("ほぞん", "Save")) { save() }
                }
                if existing != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(role: .destructive) {
                            if let e = existing { store.deleteObservation(e) }
                            dismiss()
                        } label: { Image(systemName: "trash") }
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker { img in image = img }.ignoresSafeArea()
            }
            .onChange(of: pickerItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) { image = img }
                }
            }
            .onAppear(perform: setup)
        }
    }

    private var photoSection: some View {
        Section {
            if let image {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(maxHeight: 240).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            HStack {
                Button {
                    showCamera = true
                } label: { Label(L("さつえい", "Camera"), systemImage: "camera") }
                Spacer()
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label(L("ライブラリ", "Library"), systemImage: "photo")
                }
            }
        }
    }

    private var weatherSection: some View {
        Section(L("天気・気温", "Weather")) {
            HStack {
                ForEach(WeatherInfo.picker, id: \.code) { item in
                    Button {
                        weatherCode = item.code
                    } label: {
                        Text(item.info.emoji).font(.title2)
                            .padding(8)
                            .background(weatherCode == item.code ? Theme.sky.opacity(0.3) : .clear, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Button {
                    autoWeather()
                } label: {
                    if fetchingWeather { ProgressView() }
                    else { Image(systemName: "location.circle") }
                }
            }
            HStack {
                Text(L("気温", "Temp"))
                TextField("℃", value: $temperature, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                Text("℃")
            }
        }
    }

    private var measureSection: some View {
        Section(L("そだち具合", "Growth")) {
            numberRow("📏", L("草たけ (cm)", "Height (cm)"), $heightText, decimal: true)
            numberRow("🍃", L("葉の数", "Leaves"), $leafText, decimal: false)
            numberRow("🌱", L("つぼみの数", "Buds"), $budText, decimal: false)
            numberRow("🌸", L("花の数", "Flowers"), $flowerText, decimal: false)
        }
    }

    private func numberRow(_ emoji: String, _ label: String, _ text: Binding<String>, decimal: Bool) -> some View {
        HStack {
            Text(emoji); Text(label)
            Spacer()
            TextField("-", text: text)
                .keyboardType(decimal ? .decimalPad : .numberPad)
                .multilineTextAlignment(.trailing).frame(width: 80)
        }
    }

    private func setup() {
        guard let e = existing else { autoWeather(); return }
        date = e.date
        image = store.photo(e)
        weatherCode = e.weatherCode
        temperature = e.temperature
        heightText = e.heightCm.map { fmt($0) } ?? ""
        leafText = e.leafCount.map(String.init) ?? ""
        budText = e.budCount.map(String.init) ?? ""
        flowerText = e.flowerCount.map(String.init) ?? ""
        note = e.note
    }

    private func autoWeather() {
        fetchingWeather = true
        Task {
            let r = await weather.fetchCurrent()
            await MainActor.run {
                fetchingWeather = false
                if let r {
                    weatherCode = r.code
                    if temperature == nil { temperature = (r.temperature * 10).rounded() / 10 }
                }
            }
        }
    }

    private func save() {
        var o = existing ?? Observation(plantId: plant.id)
        o.date = date
        o.weatherCode = weatherCode
        o.temperature = temperature
        o.heightCm = Double(heightText.replacingOccurrences(of: ",", with: "."))
        o.leafCount = Int(leafText)
        o.budCount = Int(budText)
        o.flowerCount = Int(flowerText)
        o.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if existing == nil {
            store.addObservation(o, image: image)
        } else {
            store.updateObservation(o, image: image)
        }
        dismiss()
    }

    private func fmt(_ v: Double) -> String { v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v) }
}
