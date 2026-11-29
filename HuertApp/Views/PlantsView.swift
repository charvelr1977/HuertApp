import SwiftUI
import SwiftData

/// Every plant, outdoor and indoor. Pick one to see its latest advice.
struct PlantsView: View {
    enum Place: String, CaseIterable, Identifiable {
        case outdoor = "Outdoor", indoor = "Indoor"
        var id: String { rawValue }
    }

    @State private var place: Place = .outdoor
    @State private var search = ""

    var body: some View {
        NavigationStack {
            Group {
                switch place {
                case .outdoor: OutdoorList(search: search)
                case .indoor: IndoorView(search: search)
                }
            }
            .navigationTitle("Plants")
            .searchable(text: $search, prompt: "Find a plant")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Where", selection: $place) {
                        ForEach(Place.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }
            }
        }
    }
}

private struct OutdoorList: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GardenPlant.name) private var allPlants: [GardenPlant]
    @Query(sort: \Advice.date, order: .reverse) private var advice: [Advice]
    let search: String
    @State private var showingAdd = false

    private var plants: [GardenPlant] {
        search.isEmpty ? allPlants : allPlants.filter {
            $0.name.localizedCaseInsensitiveContains(search) || $0.spot.localizedCaseInsensitiveContains(search)
        }
    }

    private var areas: [String] {
        var seen: [String] = []
        for area in Yard.plantAreas where plants.contains(where: { $0.area == area }) { seen.append(area) }
        for p in plants where !seen.contains(p.area) { seen.append(p.area) }
        return seen
    }

    private func latest(for name: String) -> Date? {
        advice.first(where: { $0.plantName == name })?.date
    }

    var body: some View {
        List {
            ForEach(areas, id: \.self) { area in
                Section(area) {
                    ForEach(plants.filter { $0.area == area }) { p in
                        NavigationLink { GardenPlantView(plant: p) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.name).font(.headline)
                                if let date = latest(for: p.name) {
                                    Text("Advice \(date.formatted(.dateTime.month(.abbreviated).day()))")
                                        .font(.caption)
                                        .foregroundStyle(Activity.plant.color)
                                } else {
                                    Text(p.spot).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete { offsets in
                        let inArea = plants.filter { $0.area == area }
                        for i in offsets { context.delete(inArea[i]) }
                    }
                }
            }
            Section {
                Button {
                    showingAdd = true
                } label: {
                    Label("Add a plant", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            NavigationStack { GardenPlantForm(plant: nil) }
        }
    }
}

struct GardenPlantView: View {
    @Bindable var plant: GardenPlant
    @State private var editing = false

    var body: some View {
        List {
            AdviceSection(plantName: plant.name)
            Section("Where it is") {
                LabeledContent("Area", value: plant.area)
                if !plant.spot.isEmpty { Text(plant.spot) }
                if !plant.zone.isEmpty { LabeledContent("Watering", value: plant.zone) }
            }
        }
        .navigationTitle(plant.name)
        .toolbar {
            Button("Edit") { editing = true }
        }
        .sheet(isPresented: $editing) {
            NavigationStack { GardenPlantForm(plant: plant) }
        }
    }
}

/// The plant's advice, newest first, each with the date it was given.
struct AdviceSection: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Advice.date, order: .reverse) private var allAdvice: [Advice]
    let plantName: String
    @State private var showingAdd = false

    private var entries: [Advice] { allAdvice.filter { $0.plantName == plantName } }

    var body: some View {
        Section {
            if entries.isEmpty {
                Text("No advice yet. After a photo check-in, add what you were told here.")
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().year()))
                            .font(.subheadline.weight(.semibold))
                        if index == 0 {
                            Text("Latest")
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Activity.plant.color.opacity(0.15)))
                                .foregroundStyle(Activity.plant.color)
                        }
                        Spacer()
                        Text(entry.source).font(.caption).foregroundStyle(.secondary)
                    }
                    Text(entry.text)
                        .font(index == 0 ? .body : .callout)
                        .foregroundStyle(index == 0 ? Color.primary : Color.secondary)
                }
                .padding(.vertical, 2)
            }
            .onDelete { offsets in
                for i in offsets { context.delete(entries[i]) }
            }
            Button {
                showingAdd = true
            } label: {
                Label("Add advice", systemImage: "plus.bubble")
            }
        } header: {
            Text("Advice")
        }
        .sheet(isPresented: $showingAdd) {
            NavigationStack { AdviceForm(plantName: plantName) }
        }
    }
}

private struct AdviceForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let plantName: String

    @State private var date = Date.now
    @State private var source = "Photo check-in"
    @State private var text = ""

    var body: some View {
        Form {
            DatePicker("Given on", selection: $date, displayedComponents: .date)
            TextField("Where it came from", text: $source)
            Section("Advice") {
                TextField("Paste or type the advice", text: $text, axis: .vertical)
                    .lineLimit(5...15)
            }
        }
        .navigationTitle(plantName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    context.insert(Advice(plantName: plantName, date: date, source: source, text: text))
                    dismiss()
                }
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}

private struct GardenPlantForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allAdvice: [Advice]
    let plant: GardenPlant?

    @State private var name = ""
    @State private var area = Yard.plantAreas[0]
    @State private var spot = ""
    @State private var zone = ""
    @State private var loaded = false

    var body: some View {
        Form {
            TextField("Name", text: $name)
            Picker("Area", selection: $area) {
                ForEach(Yard.plantAreas, id: \.self) { Text($0).tag($0) }
            }
            TextField("Where exactly", text: $spot)
            TextField("Watering zone (optional)", text: $zone)
        }
        .navigationTitle(plant == nil ? "New plant" : "Edit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            if let plant {
                name = plant.name
                area = Yard.plantAreas.contains(plant.area) ? plant.area : Yard.plantAreas[0]
                spot = plant.spot
                zone = plant.zone
            }
        }
    }

    private func save() {
        if let plant {
            if plant.name != name {
                for a in allAdvice where a.plantName == plant.name { a.plantName = name }
            }
            plant.name = name
            plant.area = area
            plant.spot = spot
            plant.zone = zone
        } else {
            context.insert(GardenPlant(name: name, area: area, spot: spot, zone: zone))
        }
        dismiss()
    }
}
