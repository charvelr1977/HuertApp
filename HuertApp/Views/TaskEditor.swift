import SwiftUI
import SwiftData

/// Add a new job, or change an existing one.
struct TaskEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Person.order) private var people: [Person]

    let task: GardenTask?

    @State private var title = ""
    @State private var place = ""
    @State private var notes = ""
    @State private var minutes = 15
    @State private var activity: Activity = .tend
    @State private var assignee = "Rolando"
    @State private var due = Date.now
    @State private var repeatDays = 0
    @State private var loaded = false
    @State private var confirmDelete = false

    private let repeatChoices = [0, 7, 14, 18, 30]

    private func repeatLabel(_ days: Int) -> String {
        switch days {
        case 0: return "Does not repeat"
        case 7: return "Every week"
        case 14: return "Every 2 weeks"
        case 18: return "Every 2½ weeks"
        case 30: return "Every month"
        default: return "Every \(days) days"
        }
    }

    var body: some View {
        Form {
            Section {
                TextField("What needs doing", text: $title)
                TextField("Where", text: $place)
            }
            Section {
                Picker("Kind of work", selection: $activity) {
                    ForEach(Activity.allCases) { a in
                        Label(a.label, systemImage: a.symbol).tag(a)
                    }
                }
                Picker("Who", selection: $assignee) {
                    ForEach(people) { p in Text(p.name).tag(p.name) }
                }
                DatePicker("When", selection: $due, displayedComponents: .date)
                Stepper("About \(TimeLabel.text(minutes))", value: $minutes, in: 5...600, step: 5)
                Picker("Repeat", selection: $repeatDays) {
                    ForEach(repeatChoices, id: \.self) { days in Text(repeatLabel(days)).tag(days) }
                }
            }
            Section("Notes") {
                TextField("How to do it, what to watch for", text: $notes, axis: .vertical)
                    .lineLimit(3...8)
            }
            if task != nil {
                Section {
                    Button("Delete this job", role: .destructive) { confirmDelete = true }
                }
            }
        }
        .navigationTitle(task == nil ? "New job" : "Job")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if task == nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .confirmationDialog("Delete this job?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let task { context.delete(task) }
                dismiss()
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let task else { return }
        title = task.title
        place = task.place
        notes = task.notes
        minutes = task.minutes
        activity = task.activity
        assignee = task.assignee
        due = task.due
        repeatDays = task.repeatDays
    }

    private func save() {
        if let task {
            task.title = title
            task.place = place
            task.notes = notes
            task.minutes = minutes
            task.activity = activity
            task.assignee = assignee
            task.due = due
            task.repeatDays = repeatDays
        } else {
            // Jobs added later are not part of the one-time catch-up (phases 1 and 2).
            let phase = 9
            context.insert(GardenTask(title: title, place: place, minutes: minutes, activity: activity,
                                      assignee: assignee, due: due, repeatDays: repeatDays,
                                      phase: phase, notes: notes))
        }
        dismiss()
    }
}
