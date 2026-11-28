import SwiftUI
import SwiftData

/// Every job in the plan, month by month.
struct PlanView: View {
    @Query(sort: \GardenTask.due) private var tasks: [GardenTask]
    @Query(sort: \Person.order) private var people: [Person]

    @State private var person: String? = nil
    @State private var activity: Activity? = nil
    @State private var showDone = false
    @State private var showingAdd = false

    struct MonthGroup: Identifiable {
        let month: Date
        let tasks: [GardenTask]
        var id: Date { month }
    }

    private var months: [MonthGroup] {
        let shown = tasks.filtered(person: person, activity: activity).filter { showDone || !$0.isDone }
        let groups = Dictionary(grouping: shown) { t in
            Calendar.current.dateInterval(of: .month, for: t.due)?.start ?? t.due
        }
        return groups.keys.sorted().map { MonthGroup(month: $0, tasks: groups[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    FilterBar(person: $person, activity: $activity, people: people)
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                    Toggle("Show finished jobs", isOn: $showDone)
                }
                ForEach(months) { group in
                    Section {
                        ForEach(group.tasks) { task in
                            NavigationLink { TaskEditor(task: task) } label: { TaskRow(task: task) }
                        }
                    } header: {
                        HStack {
                            Text(group.month.formatted(.dateTime.month(.wide).year()))
                            Spacer()
                            Text(TimeLabel.text(group.tasks.reduce(0) { $0 + $1.minutes }))
                        }
                    }
                }
            }
            .navigationTitle("Plan")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add a job")
                }
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack { TaskEditor(task: nil) }
            }
        }
    }
}
