import SwiftUI
import SwiftData

/// Houseplants, each with its own watering, feeding and repotting rhythm.
/// Kept apart from the backyard jobs.
struct IndoorView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \HousePlant.name) private var allPlants: [HousePlant]
    var search: String = ""

    private var plants: [HousePlant] {
        search.isEmpty ? allPlants : allPlants.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }
    @State private var showingAdd = false

    private var needsCare: [HousePlant] { plants.filter { $0.needsWater || $0.needsFeed } }

    var body: some View {
            List {
                if !needsCare.isEmpty {
                    Section("Needs care today") {
                        ForEach(needsCare) { p in
                            QuickCareRow(plant: p)
                        }
                    }
                }
                Section {
                    ForEach(plants) { p in
                        NavigationLink { HousePlantView(plant: p) } label: { HousePlantRow(plant: p) }
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(plants[i]) }
                    }
                    Button {
                        showingAdd = true
                    } label: {
                        Label("Add a houseplant", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("All houseplants")
                }
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack { HousePlantForm(plant: nil) }
            }
    }
}

private struct HousePlantRow: View {
    let plant: HousePlant

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(plant.name).font(.headline)
            Text("\(plant.spot) · water \(plant.nextWater.shortDay)")
                .font(.caption)
                .foregroundStyle(plant.needsWater ? Activity.water.color : Color.secondary)
        }
    }
}

private struct QuickCareRow: View {
    @Bindable var plant: HousePlant

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.name).font(.headline)
                Text(plant.waterHow).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer()
            if plant.needsWater {
                Button("Watered") { plant.lastWatered = .now }
                    .buttonStyle(.borderedProminent)
                    .tint(Activity.water.color)
            }
            if plant.needsFeed {
                Button("Fed") { plant.lastFed = .now }
                    .buttonStyle(.bordered)
                    .tint(Activity.feed.color)
            }
        }
    }
}

struct HousePlantView: View {
    @Bindable var plant: HousePlant
    @State private var editing = false

    var body: some View {
        List {
            Section {
                careLine("Water", every: plant.waterEveryDays, last: plant.lastWatered,
                         next: plant.nextWater, due: plant.needsWater, color: Activity.water.color) {
                    plant.lastWatered = .now
                }
                careLine("Feed", every: plant.feedEveryDays, last: plant.lastFed,
                         next: plant.nextFeed, due: plant.needsFeed, color: Activity.feed.color) {
                    plant.lastFed = .now
                }
                LabeledContent("Repot", value: plant.nextRepot.formatted(.dateTime.month(.wide).year()))
                Button("Repotted today") { plant.lastRepotted = .now }
            }
            Section("How to care for it") {
                LabeledContent("Light", value: plant.light)
                Text(plant.waterHow)
                if !plant.notes.isEmpty { Text(plant.notes) }
            }
            AdviceSection(plantName: plant.name)
            Section {
                LabeledContent("Spot", value: plant.spot)
                LabeledContent("Looked after by", value: plant.caretaker)
            }
        }
        .navigationTitle(plant.name)
        .toolbar {
            Button("Edit") { editing = true }
        }
        .sheet(isPresented: $editing) {
            NavigationStack { HousePlantForm(plant: plant) }
        }
    }

    @ViewBuilder
    private func careLine(_ label: String, every: Int, last: Date, next: Date, due: Bool,
                          color: Color, done: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(label) every \(every) days").font(.headline)
                Text("Last \(last.shortDay) · next \(next.shortDay)")
                    .font(.caption)
                    .foregroundStyle(due ? color : Color.secondary)
            }
            Spacer()
            Button(due ? "Done today" : "Did it early", action: done)
                .buttonStyle(.bordered)
                .tint(color)
        }
    }
}

struct HousePlantForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Person.order) private var people: [Person]
    let plant: HousePlant?

    @State private var name = ""
    @State private var spot = ""
    @State private var light = "Bright, indirect"
    @State private var waterHow = ""
    @State private var notes = ""
    @State private var waterEvery = 7
    @State private var feedEvery = 14
    @State private var repotMonths = 24
    @State private var caretaker = "Rolando"
    @State private var loaded = false

    var body: some View {
        Form {
            Section {
                TextField("Name, e.g. Pothos by the stairs", text: $name)
                TextField("Where it sits", text: $spot)
                TextField("Light", text: $light)
                Picker("Looked after by", selection: $caretaker) {
                    ForEach(people) { p in Text(p.name).tag(p.name) }
                }
            }
            Section("Rhythm") {
                Stepper("Water every \(waterEvery) days", value: $waterEvery, in: 1...60)
                Stepper("Feed every \(feedEvery) days", value: $feedEvery, in: 7...180)
                Stepper("Repot every \(repotMonths) months", value: $repotMonths, in: 6...60, step: 6)
            }
            Section("How to water, and notes") {
                TextField("How to water", text: $waterHow, axis: .vertical).lineLimit(2...5)
                TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...6)
            }
        }
        .navigationTitle(plant == nil ? "New houseplant" : "Edit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let plant else { return }
        name = plant.name
        spot = plant.spot
        light = plant.light
        waterHow = plant.waterHow
        notes = plant.notes
        waterEvery = plant.waterEveryDays
        feedEvery = plant.feedEveryDays
        repotMonths = plant.repotEveryMonths
        caretaker = plant.caretaker
    }

    private func save() {
        if let plant, plant.name != name {
            let advice = (try? context.fetch(FetchDescriptor<Advice>())) ?? []
            for a in advice where a.plantName == plant.name { a.plantName = name }
        }
        let target = plant ?? HousePlant(name: name)
        target.name = name
        target.spot = spot
        target.light = light
        target.waterHow = waterHow
        target.notes = notes
        target.waterEveryDays = waterEvery
        target.feedEveryDays = feedEvery
        target.repotEveryMonths = repotMonths
        target.caretaker = caretaker
        if plant == nil { context.insert(target) }
        dismiss()
    }
}
