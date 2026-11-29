import Foundation
import SwiftData
import SwiftUI

/// The five kinds of garden work. Every task carries one.
enum Activity: String, CaseIterable, Identifiable {
    case plant, water, feed, tend, harvest

    var id: String { rawValue }
    var label: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .plant: return Color(red: 0.25, green: 0.47, blue: 0.29)
        case .water: return Color(red: 0.18, green: 0.47, blue: 0.62)
        case .feed: return Color(red: 0.72, green: 0.55, blue: 0.10)
        case .tend: return Color(red: 0.68, green: 0.34, blue: 0.16)
        case .harvest: return Color(red: 0.58, green: 0.25, blue: 0.46)
        }
    }

    var symbol: String {
        switch self {
        case .plant: return "leaf"
        case .water: return "drop"
        case .feed: return "bag"
        case .tend: return "scissors"
        case .harvest: return "basket"
        }
    }
}

@Model
final class GardenTask {
    var uid: UUID = UUID()
    var title: String = ""
    var place: String = ""
    var notes: String = ""
    var minutes: Int = 15
    var activityRaw: String = Activity.tend.rawValue
    var assignee: String = ""
    var due: Date = Date()
    var isDone: Bool = false
    var doneAt: Date? = nil
    /// 0 means it does not repeat. Otherwise a new copy is made this many days later when it is checked off.
    var repeatDays: Int = 0
    /// 1 Catch up (Dec), 2 Prune and feed (Jan–Feb), 3 Spring planting (Mar–Jun), 4 Harvest and fall (Jul–Nov).
    var phase: Int = 1

    init(title: String, place: String = "", minutes: Int = 15, activity: Activity,
         assignee: String, due: Date, repeatDays: Int = 0, phase: Int = 1, notes: String = "") {
        self.uid = UUID()
        self.title = title
        self.place = place
        self.minutes = minutes
        self.activityRaw = activity.rawValue
        self.assignee = assignee
        self.due = due
        self.repeatDays = repeatDays
        self.phase = phase
        self.notes = notes
    }

    var activity: Activity {
        get { Activity(rawValue: activityRaw) ?? .tend }
        set { activityRaw = newValue.rawValue }
    }
}

@Model
final class Person {
    var name: String = ""
    var role: String = ""
    var order: Int = 0
    var isGardener: Bool = false

    init(name: String, role: String, order: Int, isGardener: Bool = false) {
        self.name = name
        self.role = role
        self.order = order
        self.isGardener = isGardener
    }
}

@Model
final class Sowing {
    var crop: String = ""
    var bed: String = ""
    var seed: String = ""
    var sownOn: Date = Date()
    var sproutedOn: Date? = nil
    var pickingOn: Date? = nil

    init(crop: String, bed: String, seed: String, sownOn: Date) {
        self.crop = crop
        self.bed = bed
        self.seed = seed
        self.sownOn = sownOn
    }

    var status: String {
        if pickingOn != nil { return "Picking" }
        if sproutedOn != nil { return "Sprouted" }
        return "Sown"
    }
}

@Model
final class GermTest {
    var packet: String = ""
    var startedOn: Date = Date()
    var seeds: Int = 10
    var sprouted: Int = 0
    var checked: Bool = false

    init(packet: String, startedOn: Date = .now, seeds: Int = 10) {
        self.packet = packet
        self.startedOn = startedOn
        self.seeds = seeds
    }
}

@Model
final class WaterCheck {
    var date: Date = Date()
    var zone: String = ""
    var result: String = ""

    init(date: Date = .now, zone: String, result: String) {
        self.date = date
        self.zone = zone
        self.result = result
    }
}

@Model
final class Harvest {
    var crop: String = ""
    var amount: String = ""
    var picker: String = ""
    var date: Date = Date()

    init(crop: String, amount: String, picker: String, date: Date = .now) {
        self.crop = crop
        self.amount = amount
        self.picker = picker
        self.date = date
    }
}

/// A houseplant with its own care rhythm, separate from the backyard jobs.
@Model
final class HousePlant {
    var name: String = ""
    var spot: String = ""
    var light: String = ""
    var waterHow: String = ""
    var notes: String = ""
    var caretaker: String = "Rolando"
    var waterEveryDays: Int = 7
    var feedEveryDays: Int = 14
    var repotEveryMonths: Int = 24
    var lastWatered: Date = Date()
    var lastFed: Date = Date()
    var lastRepotted: Date = Date()

    init(name: String) {
        self.name = name
    }

    private func add(_ days: Int, to date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    }

    var nextWater: Date { add(waterEveryDays, to: lastWatered) }
    var nextFeed: Date { add(feedEveryDays, to: lastFed) }
    var nextRepot: Date {
        Calendar.current.date(byAdding: .month, value: repotEveryMonths, to: lastRepotted) ?? lastRepotted
    }

    private var endOfToday: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now)) ?? .now
    }

    var needsWater: Bool { nextWater < endOfToday }
    var needsFeed: Bool { nextFeed < endOfToday }
}

/// An outdoor plant in the backyard inventory.
@Model
final class GardenPlant {
    var name: String = ""
    var area: String = ""
    var spot: String = ""
    var zone: String = ""

    init(name: String, area: String, spot: String, zone: String = "") {
        self.name = name
        self.area = area
        self.spot = spot
        self.zone = zone
    }
}

/// Dated advice for one plant, indoor or outdoor, linked by the plant's name.
@Model
final class Advice {
    var plantName: String = ""
    var date: Date = Date()
    var source: String = ""
    var text: String = ""

    init(plantName: String, date: Date, source: String = "Photo check-in", text: String) {
        self.plantName = plantName
        self.date = date
        self.source = source
        self.text = text
    }
}

/// Fixed facts about the yard used across screens.
enum Yard {
    static let plantAreas = [
        "Citrus", "Fruit trees", "Berries", "Herbs", "Peppers", "Main veggie bed", "Flowers and ornamentals",
    ]

    static let beds = [
        "Herb box corner", "Rosemary corner", "Main veggie bed", "Pepper bed",
        "Blackberry bed", "Lower terrace", "Middle terrace", "Peach planter", "Pots",
    ]

    struct Zone: Identifiable {
        let station: Int
        let name: String
        let side: String
        let plants: String
        var id: Int { station }
    }

    static let zones = [
        Zone(station: 2, name: "Menchie", side: "North side",
             plants: "Blackberries, herb box, rosemary corner, main veggie bed, peach planter"),
        Zone(station: 3, name: "Talud", side: "Slope",
             plants: "All terraces and slope beds"),
        Zone(station: 4, name: "Mía", side: "South side",
             plants: "Citrus row, peppers, calla lilies, bay laurel"),
    ]

    struct Emitter: Identifiable {
        let plants: String
        let setting: String
        var id: String { plants }
    }

    static let emitters = [
        Emitter(plants: "Citrus", setting: "Fully open, at the canopy edge"),
        Emitter(plants: "Peppers", setting: "About ¼ open"),
        Emitter(plants: "Veggie and berry beds", setting: "About ½ open"),
        Emitter(plants: "Sage, lavender, rosemary", setting: "Closed"),
        Emitter(plants: "Plumeria", setting: "Closed Nov to Apr"),
    ]
}

enum TaskActions {
    /// Checks a task off (or back on). A repeating task makes its next copy.
    static func toggle(_ task: GardenTask, in context: ModelContext) {
        if task.isDone {
            task.isDone = false
            task.doneAt = nil
            return
        }
        task.isDone = true
        task.doneAt = .now
        if task.repeatDays > 0 {
            let start = max(task.due, Calendar.current.startOfDay(for: .now))
            let nextDue = Calendar.current.date(byAdding: .day, value: task.repeatDays, to: start) ?? start
            let next = GardenTask(title: task.title, place: task.place, minutes: task.minutes,
                                  activity: task.activity, assignee: task.assignee, due: nextDue,
                                  repeatDays: task.repeatDays, phase: task.phase, notes: task.notes)
            context.insert(next)
        }
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) }
}
