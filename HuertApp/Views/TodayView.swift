import SwiftUI
import SwiftData

struct TodayView: View {
    @Query(sort: \GardenTask.due) private var tasks: [GardenTask]
    @Query(sort: \Person.order) private var people: [Person]
    @Query(sort: \Sowing.sownOn, order: .reverse) private var sowings: [Sowing]
    @Query private var houseplants: [HousePlant]
    @AppStorage("me") private var me: String = ""

    @State private var person: String? = nil
    @State private var activity: Activity? = nil
    @State private var didSetDefault = false
    @State private var showingAdd = false

    private var weekEnd: Date {
        Calendar.current.date(byAdding: .day, value: 7, to: Calendar.current.startOfDay(for: .now)) ?? .now
    }

    /// Open jobs due in the next 7 days, plus anything overdue.
    private var thisWeek: [GardenTask] {
        tasks.filter { !$0.isDone && $0.due < weekEnd }.filtered(person: person, activity: activity)
    }

    private var doneToday: [GardenTask] {
        tasks.filter { t in
            guard t.isDone, let d = t.doneAt else { return false }
            return Calendar.current.isDateInToday(d)
        }.filtered(person: person, activity: activity)
    }

    private var catchUp: (done: Int, total: Int) {
        let jobs = tasks.filter { $0.phase <= 2 }
        let total = jobs.reduce(0) { $0 + $1.minutes }
        let done = jobs.filter(\.isDone).reduce(0) { $0 + $1.minutes }
        return (done, max(total, 1))
    }

    private var phaseName: String {
        let month = Calendar.current.component(.month, from: .now)
        switch month {
        case 12: return "Phase 1: water, clean up, winter crops"
        case 1, 2: return "Phase 2: prune and feed"
        case 3...6: return "Phase 3: spring planting"
        default: return "Phase 4: harvest and fall planting"
        }
    }

    private var cilantroLine: String {
        guard let last = sowings.first(where: { $0.crop.localizedCaseInsensitiveContains("cilantro") }) else {
            return "No batches logged yet. Sow every 2 to 3 weeks."
        }
        let next = Calendar.current.date(byAdding: .day, value: 18, to: last.sownOn) ?? last.sownOn
        let growing = sowings.filter { $0.crop.localizedCaseInsensitiveContains("cilantro") && $0.pickingOn == nil }.count
        return "\(growing) growing · next batch \(next.shortDay)"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Image("VineBanner")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .accessibilityHidden(true)
                        Text(phaseName).font(.subheadline).foregroundStyle(.secondary)
                        HStack {
                            Text("Catch-up: \(catchUp.done / 60) of \(catchUp.total / 60) hours")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                        }
                        ProgressView(value: Double(catchUp.done), total: Double(catchUp.total))
                            .tint(Activity.plant.color)
                    }
                    .padding(.vertical, 4)
                }

                Section {
                    FilterBar(person: $person, activity: $activity, people: people)
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                    if thisWeek.isEmpty {
                        Text("Nothing due this week for this filter.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(thisWeek) { task in
                        NavigationLink { TaskEditor(task: task) } label: { TaskRow(task: task) }
                    }
                    ForEach(doneToday) { task in
                        TaskRow(task: task)
                    }
                } header: {
                    Text("This week")
                }

                Section {
                    NavigationLink { WaterView() } label: {
                        ShortcutCard(title: "Watering", line: WaterView.nextRunLine(),
                                     symbol: "drop.fill", color: Activity.water.color)
                    }
                    NavigationLink { SowView() } label: {
                        ShortcutCard(title: "Cilantro and sowing", line: cilantroLine,
                                     symbol: "leaf.fill", color: Activity.plant.color)
                    }
                    let thirsty = houseplants.filter(\.needsWater).count
                    if thirsty > 0 {
                        ShortcutCard(title: "Houseplants", line: "\(thirsty) need water today. See the Indoor tab.",
                                     symbol: "house.fill", color: Activity.water.color)
                    }
                }
            }
            .navigationTitle(Date.now.formatted(.dateTime.weekday(.wide)))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add a job")
                }
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack { TaskEditor(task: nil) }
            }
            .onAppear {
                if !didSetDefault {
                    didSetDefault = true
                    if !me.isEmpty { person = me }
                }
            }
        }
    }
}
