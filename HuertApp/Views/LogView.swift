import SwiftUI
import SwiftData
import Charts

/// Harvest log, with the "something to pick every month" chart.
struct LogView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @State private var showingAdd = false

    struct MonthCount: Identifiable {
        let month: Date
        let kinds: Int
        var id: Date { month }
    }

    /// Number of different foods picked in each of the last 12 months.
    private var lastYear: [MonthCount] {
        let calendar = Calendar.current
        let thisMonth = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
        return (0..<12).reversed().compactMap { back in
            guard let month = calendar.date(byAdding: .month, value: -back, to: thisMonth) else { return nil }
            let kinds = Set(harvests
                .filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
                .map { $0.crop.lowercased() }).count
            return MonthCount(month: month, kinds: kinds)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Chart(lastYear) { m in
                        BarMark(x: .value("Month", m.month, unit: .month),
                                y: .value("Foods", m.kinds))
                            .foregroundStyle(m.kinds == 0 ? Activity.tend.color : Activity.harvest.color)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisValueLabel(format: .dateTime.month(.narrow))
                        }
                    }
                    .frame(height: 140)
                    .padding(.vertical, 6)
                } header: {
                    Text("Different foods picked, by month")
                } footer: {
                    Text("The goal is something to pick every month. A month with nothing shows where to plant next.")
                }

                Section {
                    Button {
                        showingAdd = true
                    } label: {
                        Label("Log a harvest", systemImage: "basket.fill")
                    }
                    ForEach(harvests) { h in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(h.crop).font(.headline)
                                Text("\(h.date.shortDay)\(h.amount.isEmpty ? "" : " · \(h.amount)")")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(h.picker).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(harvests[i]) }
                    }
                } header: {
                    Text("Harvests")
                }
            }
            .navigationTitle("Log")
            .sheet(isPresented: $showingAdd) {
                NavigationStack { NewHarvestForm() }
            }
        }
    }
}

private struct NewHarvestForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Person.order) private var people: [Person]
    @AppStorage("me") private var me: String = ""

    @State private var crop = ""
    @State private var amount = ""
    @State private var picker = ""
    @State private var date = Date.now

    private let common = ["Eureka lemons", "Cilantro", "Kale", "Mandarins", "Blood oranges",
                          "Peppers", "Strawberry guavas", "Pomegranates", "Loquats", "Mulberries"]

    var body: some View {
        Form {
            Section {
                TextField("What", text: $crop)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(common, id: \.self) { c in
                            Chip(label: c, selected: crop == c, color: Activity.harvest.color) { crop = c }
                        }
                    }
                }
            }
            Section {
                TextField("How much, e.g. 14 or 2 bunches", text: $amount)
                Picker("Picked by", selection: $picker) {
                    ForEach(people) { p in Text(p.name).tag(p.name) }
                }
                DatePicker("When", selection: $date, displayedComponents: .date)
            }
        }
        .navigationTitle("Log a harvest")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    context.insert(Harvest(crop: crop, amount: amount, picker: picker, date: date))
                    dismiss()
                }
                .disabled(crop.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            if picker.isEmpty { picker = me.isEmpty ? (people.first?.name ?? "") : me }
        }
    }
}
