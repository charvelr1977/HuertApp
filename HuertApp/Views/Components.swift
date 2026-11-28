import SwiftUI
import SwiftData

/// Two rows of buttons: who, and what kind of work. They combine.
struct FilterBar: View {
    @Binding var person: String?
    @Binding var activity: Activity?
    let people: [Person]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Chip(label: "Everyone", selected: person == nil, color: .primary) { person = nil }
                    ForEach(people) { p in
                        Chip(label: p.name, selected: person == p.name, color: .primary) { person = p.name }
                    }
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Chip(label: "All", selected: activity == nil, color: .primary) { activity = nil }
                    ForEach(Activity.allCases) { a in
                        Chip(label: a.label, selected: activity == a, color: a.color) { activity = a }
                    }
                }
            }
        }
    }
}

struct Chip: View {
    let label: String
    let selected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .foregroundStyle(selected ? Color(.systemBackground) : color)
                .background(Capsule().fill(selected ? color : Color.clear))
                .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct TaskRow: View {
    @Environment(\.modelContext) private var context
    let task: GardenTask

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation { TaskActions.toggle(task, in: context) }
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.activity.color)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isDone ? "Mark not done" : "Mark done")

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                HStack(spacing: 4) {
                    Text(task.activity.label)
                        .fontWeight(.semibold)
                        .foregroundStyle(task.activity.color)
                    Text("· \(detail)")
                        .foregroundStyle(isOverdue ? Color.red : Color.secondary)
                        .lineLimit(1)
                }
                .font(.caption)
            }
            Spacer(minLength: 4)
            Text(task.assignee)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .overlay(Capsule().stroke(Color.secondary.opacity(0.4), lineWidth: 1))
        }
        .padding(.vertical, 2)
    }

    private var isOverdue: Bool {
        !task.isDone && task.due < Calendar.current.startOfDay(for: .now)
    }

    private var detail: String {
        var parts: [String] = []
        if isOverdue {
            parts.append("Overdue")
        } else if !Calendar.current.isDateInToday(task.due) {
            parts.append(task.due.shortDay)
        }
        if !task.place.isEmpty { parts.append(task.place) }
        parts.append(TimeLabel.text(task.minutes))
        return parts.joined(separator: " · ")
    }
}

enum TimeLabel {
    static func text(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let hours = Double(minutes) / 60
        return hours == hours.rounded() ? "\(Int(hours)) h" : String(format: "%.1f h", hours)
    }
}

/// A plain card used for the Watering and Sowing shortcuts.
struct ShortcutCard: View {
    let title: String
    let line: String
    let symbol: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(line).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

extension Array where Element == GardenTask {
    func filtered(person: String?, activity: Activity?) -> [GardenTask] {
        filter { t in
            (person == nil || t.assignee == person) && (activity == nil || t.activity == activity)
        }
    }
}
