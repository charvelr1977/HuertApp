import SwiftUI
import SwiftData

/// Cilantro batches and other sowings, plus germination tests for old seed.
struct SowView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Sowing.sownOn, order: .reverse) private var sowings: [Sowing]
    @Query(sort: \GermTest.startedOn, order: .reverse) private var tests: [GermTest]

    @State private var showingSow = false
    @State private var showingTest = false

    private var nextCilantro: Date? {
        guard let last = sowings.first(where: { $0.crop.localizedCaseInsensitiveContains("cilantro") }) else { return nil }
        return Calendar.current.date(byAdding: .day, value: 18, to: last.sownOn)
    }

    var body: some View {
        List {
            Section {
                if let nextCilantro {
                    LabeledContent("Next cilantro batch", value: nextCilantro.shortDay)
                } else {
                    Text("Log your first cilantro batch. The app then counts 2½ weeks to the next one.")
                        .foregroundStyle(.secondary)
                }
                Button {
                    showingSow = true
                } label: {
                    Label("Log a sowing", systemImage: "plus.circle.fill")
                }
            } footer: {
                Text("Cilantro every 2 to 3 weeks, Sep to May, rotating herb box corner, main veggie bed and a lower terrace. In summer switch to papalo or culantro.")
            }

            if !sowings.isEmpty {
                Section("Sowings") {
                    ForEach(sowings) { s in
                        SowingRow(sowing: s)
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(sowings[i]) }
                    }
                }
            }

            Section {
                ForEach(tests) { t in
                    GermTestRow(test: t)
                }
                .onDelete { offsets in
                    for i in offsets { context.delete(tests[i]) }
                }
                Button {
                    showingTest = true
                } label: {
                    Label("Start a germination test", systemImage: "plus.circle")
                }
            } header: {
                Text("Germination tests")
            } footer: {
                Text("Fold 10 seeds in a damp paper towel inside a bag. Count sprouts after 7 to 10 days. 7 or more of 10 is fine; fewer means sow thicker or buy fresh seed.")
            }
        }
        .navigationTitle("Sowing")
        .sheet(isPresented: $showingSow) {
            NavigationStack { NewSowingForm() }
        }
        .sheet(isPresented: $showingTest) {
            NavigationStack { NewGermTestForm() }
        }
    }
}

private struct SowingRow: View {
    @Bindable var sowing: Sowing

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(sowing.crop) · \(sowing.bed)").font(.headline)
                Text("Sown \(sowing.sownOn.shortDay)\(sowing.seed.isEmpty ? "" : " · \(sowing.seed)")")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(sowing.status)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Activity.plant.color)
        }
        .swipeActions(edge: .leading) {
            if sowing.sproutedOn == nil {
                Button("Sprouted") { sowing.sproutedOn = .now }.tint(Activity.plant.color)
            } else if sowing.pickingOn == nil {
                Button("Picking") { sowing.pickingOn = .now }.tint(Activity.harvest.color)
            }
        }
    }
}

private struct GermTestRow: View {
    @Bindable var test: GermTest

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(test.packet).font(.headline)
            Text("Started \(test.startedOn.shortDay) · check around \((Calendar.current.date(byAdding: .day, value: 8, to: test.startedOn) ?? test.startedOn).shortDay)")
                .font(.caption).foregroundStyle(.secondary)
            Stepper("\(test.sprouted) of \(test.seeds) sprouted", value: $test.sprouted, in: 0...max(test.seeds, 1))
                .font(.subheadline)
        }
    }
}

private struct NewSowingForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var crop = "Cilantro"
    @State private var bed = Yard.beds[0]
    @State private var seed = ""
    @State private var date = Date.now

    var body: some View {
        Form {
            TextField("Crop", text: $crop)
            Picker("Bed", selection: $bed) {
                ForEach(Yard.beds, id: \.self) { Text($0).tag($0) }
            }
            TextField("Seed packet (optional)", text: $seed)
            DatePicker("Sown on", selection: $date, displayedComponents: .date)
        }
        .navigationTitle("Log a sowing")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    context.insert(Sowing(crop: crop, bed: bed, seed: seed, sownOn: date))
                    dismiss()
                }
                .disabled(crop.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}

private struct NewGermTestForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var packet = ""
    @State private var seeds = 10

    var body: some View {
        Form {
            TextField("Seed packet, e.g. Sugar Pod 2 snow pea", text: $packet)
            Stepper("\(seeds) seeds", value: $seeds, in: 5...50, step: 5)
        }
        .navigationTitle("Germination test")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Start") {
                    context.insert(GermTest(packet: packet, seeds: seeds))
                    dismiss()
                }
                .disabled(packet.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}
