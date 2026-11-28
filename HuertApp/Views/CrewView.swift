import SwiftUI
import SwiftData

struct CrewView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Person.order) private var people: [Person]
    @Query(sort: \GardenTask.due) private var tasks: [GardenTask]
    @AppStorage("me") private var me: String = ""

    private func openCount(_ name: String) -> Int {
        tasks.filter { !$0.isDone && $0.assignee == name }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(people) { p in
                        NavigationLink { PersonView(person: p) } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(p.name).font(.headline)
                                    if p.name == me {
                                        Text("This phone").font(.caption2.weight(.semibold))
                                            .foregroundStyle(Activity.plant.color)
                                    }
                                }
                                Text("\(openCount(p.name)) open jobs · \(p.role)")
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                        }
                    }
                } footer: {
                    Text("Tap a person to see their jobs, change their name, or mark this phone as theirs.")
                }

                Section {
                    NavigationLink { GardenerCardView() } label: {
                        ShortcutCard(title: "Card for the gardener", line: "Spanish and English, sent by text",
                                     symbol: "text.bubble.fill", color: Activity.tend.color)
                    }
                }
            }
            .navigationTitle("Crew")
        }
    }
}

struct PersonView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GardenTask.due) private var tasks: [GardenTask]
    @AppStorage("me") private var me: String = ""
    let person: Person

    @State private var draftName = ""

    private var open: [GardenTask] { tasks.filter { !$0.isDone && $0.assignee == person.name } }

    var body: some View {
        List {
            Section {
                TextField("Name", text: $draftName)
                    .onSubmit(rename)
                Toggle("This is my phone", isOn: Binding(
                    get: { me == person.name },
                    set: { me = $0 ? person.name : "" }
                ))
            } footer: {
                Text("On your own phone, Today opens showing your jobs, and reminders come only for them.")
            }
            Section("Open jobs") {
                if open.isEmpty { Text("Nothing open.").foregroundStyle(.secondary) }
                ForEach(open) { task in
                    NavigationLink { TaskEditor(task: task) } label: { TaskRow(task: task) }
                }
            }
        }
        .navigationTitle(person.name)
        .onAppear { draftName = person.name }
        .onDisappear(perform: rename)
    }

    /// Renames the person and moves their jobs to the new name.
    private func rename() {
        let newName = draftName.trimmingCharacters(in: .whitespaces)
        let oldName = person.name
        guard !newName.isEmpty, newName != oldName else { return }
        for task in tasks where task.assignee == oldName { task.assignee = newName }
        if me == oldName { me = newName }
        person.name = newName
    }
}

/// The do and don't card for the gardener's visit, ready to text.
struct GardenerCardView: View {
    @Query(sort: \GardenTask.due) private var tasks: [GardenTask]
    @Query(sort: \Person.order) private var people: [Person]

    private var gardenerName: String { people.first(where: \.isGardener)?.name ?? "Gardener" }

    private var jobs: [GardenTask] {
        let soon = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
        return tasks.filter { !$0.isDone && $0.assignee == gardenerName && $0.due <= soon }
    }

    private var cardText: String {
        let list = jobs.map { "• \($0.title)\($0.place.isEmpty ? "" : " (\($0.place))")" }
        let jobLines = list.isEmpty ? "• Leaf cleanup and general tidying" : list.joined(separator: "\n")
        return """
        Hoy, por favor / Today, please:
        \(jobLines)

        Por favor NO / Please do NOT:
        • No usar tijeras en árboles frutales, moras, rosas ni chiles / No shears on fruit trees, berries, roses or peppers
        • Nada dentro de las camas elevadas / Nothing inside the raised beds
        • No usar químicos / No chemicals
        • No tocar el riego / Hands off the drip irrigation
        • Cinta roja = no cortar / Red tape = do not cut

        ¡Gracias!
        """
    }

    var body: some View {
        List {
            Section {
                Text(cardText).font(.callout).textSelection(.enabled)
            } footer: {
                Text("Jobs come from everything assigned to \(gardenerName) in the next two weeks. Job titles stay in English; the standing rules are in both languages.")
            }
            Section {
                ShareLink(item: cardText) {
                    Label("Send by text", systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationTitle("Gardener card")
    }
}
