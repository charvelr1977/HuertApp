import Foundation
import UserNotifications

/// Morning reminders (8 AM) on the day each job is due.
enum Reminders {
    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// Replaces all pending reminders with the next 50 open jobs.
    /// If this phone belongs to someone (set in Crew), only their jobs remind.
    static func refresh(tasks: [GardenTask], me: String) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let upcoming = tasks
            .filter { !$0.isDone && $0.due >= today && (me.isEmpty || $0.assignee == me) }
            .sorted { $0.due < $1.due }
            .prefix(50)

        for task in upcoming {
            var parts = calendar.dateComponents([.year, .month, .day], from: task.due)
            parts.hour = 8
            let content = UNMutableNotificationContent()
            content.title = task.title
            content.body = [task.activity.label, task.place, task.assignee]
                .filter { !$0.isEmpty }
                .joined(separator: " · ")
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            center.add(UNNotificationRequest(identifier: task.uid.uuidString, content: content, trigger: trigger))
        }
    }
}
