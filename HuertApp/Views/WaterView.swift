import SwiftUI
import SwiftData

/// Mirrors the B-hyve timer and keeps the dig-test history.
/// The app does not control the timer; changes are made in the B-hyve app.
struct WaterView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WaterCheck.date, order: .reverse) private var checks: [WaterCheck]

    @AppStorage("waterLastRun") private var lastRun: Double = WaterView.defaultLastRun
    @AppStorage("waterEveryDays") private var everyDays: Int = 4
    @AppStorage("waterMinutes") private var minutes: Int = 15

    @State private var zone = Yard.zones[0].name
    @State private var advice: String? = nil

    static let defaultLastRun: Double =
        (Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 27, hour: 7)) ?? .now)
            .timeIntervalSinceReferenceDate

    /// Next scheduled run, counting forward from the last run you entered.
    static func nextRun(lastRun: Double, everyDays: Int) -> Date {
        let calendar = Calendar.current
        var next = Date(timeIntervalSinceReferenceDate: lastRun)
        let today = calendar.startOfDay(for: .now)
        let step = max(everyDays, 1)
        while calendar.startOfDay(for: next) < today {
            next = calendar.date(byAdding: .day, value: step, to: next) ?? today
        }
        return next
    }

    static func nextRunLine() -> String {
        let defaults = UserDefaults.standard
        let last = defaults.object(forKey: "waterLastRun") as? Double ?? defaultLastRun
        let every = defaults.object(forKey: "waterEveryDays") as? Int ?? 4
        let next = nextRun(lastRun: last, everyDays: every)
        return Calendar.current.isDateInToday(next) ? "Runs today, 6:50 AM" : "Next run \(next.shortDay), 6:50 AM"
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Next run", value: WaterView.nextRun(lastRun: lastRun, everyDays: everyDays).shortDay)
                Stepper("Every \(everyDays) days", value: $everyDays, in: 1...14)
                Stepper("\(minutes) min per zone", value: $minutes, in: 1...60)
                DatePicker("Last run", selection: Binding(
                    get: { Date(timeIntervalSinceReferenceDate: lastRun) },
                    set: { lastRun = $0.timeIntervalSinceReferenceDate }
                ), displayedComponents: .date)
            } header: {
                Text("B-hyve timer, Fall program")
            } footer: {
                Text("Change the timer itself in the B-hyve app, then match these numbers. After ½ in of rain, pause watering for at least 2 days (Otay Water District's 48-hour rule).")
            }

            Section("Zones") {
                ForEach(Yard.zones) { z in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(z.station) · \(z.name), \(z.side)").font(.headline)
                        Text(z.plants).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Picker("Zone", selection: $zone) {
                    ForEach(Yard.zones) { z in Text(z.name).tag(z.name) }
                }
                HStack(spacing: 8) {
                    ForEach(["Dry", "Moist", "Soggy"], id: \.self) { result in
                        Button(result) { record(result) }
                            .buttonStyle(.bordered)
                            .tint(result == "Moist" ? Activity.plant.color : Activity.water.color)
                            .frame(maxWidth: .infinity)
                    }
                }
                if let advice {
                    Text(advice).font(.callout)
                }
            } header: {
                Text("Dig test")
            } footer: {
                Text("The morning after a run, dig 6 inches down and feel the soil.")
            }

            Section("Emitter settings") {
                ForEach(Yard.emitters) { item in
                    LabeledContent(item.plants, value: item.setting)
                }
            }

            if !checks.isEmpty {
                Section("Dig test history") {
                    ForEach(checks) { c in
                        LabeledContent("\(c.date.shortDay) · \(c.zone)", value: c.result)
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(checks[i]) }
                    }
                }
            }
        }
        .navigationTitle("Watering")
    }

    private func record(_ result: String) {
        context.insert(WaterCheck(zone: zone, result: result))
        switch result {
        case "Dry": advice = "Too dry. Add 5 minutes per zone in the B-hyve app, then test again after the next run."
        case "Soggy": advice = "Too wet. Change the timer to every 5 days, then test again."
        default: advice = "Just right. Keep the schedule and test again next month."
        }
    }
}
