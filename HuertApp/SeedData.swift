import Foundation
import SwiftData

/// Loads the family, and the garden plan's jobs, the first time the app opens.
enum SeedData {
    static func loadIfNeeded(_ context: ModelContext) {
        loadIndoorIfNeeded(context)
        PlantSeed.loadIfNeeded(context)
        let count = (try? context.fetchCount(FetchDescriptor<Person>())) ?? 0
        guard count == 0 else { return }

        let people = [
            Person(name: "Rolando", role: "Heavy cuts, watering, feeding, planting decisions", order: 0),
            Person(name: "Wife", role: "Leads the detailed pruning", order: 1),
            Person(name: "Santi", role: "Sowing, planting, harvest", order: 2),
            Person(name: "Isaac", role: "Sowing, planting, harvest", order: 3),
            Person(name: "Gardener", role: "Every two weeks: cleanup and the jobs on his card", order: 4, isGardener: true),
        ]
        people.forEach { context.insert($0) }

        for task in planTasks() { context.insert(task) }
        try? context.save()
    }

    /// Adds the seven moth orchids (lettered A to G on the pots) once, and removes the
    /// placeholder orchids from earlier versions. Plants already present by name are kept.
    static func loadIndoorIfNeeded(_ context: ModelContext) {
        let key = "seededIndoorPlantsV4"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)

        let placeholders: Set<String> = [
            "Moth orchid 1", "Moth orchid 2", "Moth orchid 3",
            "Tall orchid on a stake", "Orchid in moss", "Orchid in square pot", "Orchid in clear pot",
        ]
        let current = (try? context.fetch(FetchDescriptor<HousePlant>())) ?? []
        for plant in current where placeholders.contains(plant.name) { context.delete(plant) }
        let existing = Set(current.filter { !placeholders.contains($0.name) }.map(\.name))

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        func daysFromToday(_ n: Int) -> Date { calendar.date(byAdding: .day, value: n, to: today) ?? today }

        let bark = "Soak 15 minutes in the sink, then drain completely. Water when the roots turn silvery. Keep water out of the crown."
        let moss = "Moss holds water. Water only when the moss is dry an inch down, then let it drain fully. Keep water out of the crown."
        let general = "Bright light without direct sun. Weak orchid fertilizer at quarter strength. Repot in fresh bark every 2 years, after blooming."

        // (letter, pot, how to water, water every N days, start feeding in N days, note)
        let orchids: [(letter: String, pot: String, water: String, every: Int, feedIn: Int, note: String)] = [
            ("A", "Round black pot, bark", bark, 7, 30,
             "Older leaves wrinkled and limp, firm new center leaf. Spike cut. No fertilizer for a month."),
            ("B", "Round black pot, sphagnum moss", moss, 12, 30,
             "Weak: long droopy leaves, shriveled roots. Move to bark when possible."),
            ("C", "Round black pot, moss and bark mix", moss, 8, 30,
             "Older leaves curled and limp, new ones smooth."),
            ("D", "Round black pot, bark with some moss", bark, 7, 30,
             "Smallest of A to E. Limp leaves, tiny new leaf, one plump aerial root. No fertilizer for a month."),
            ("E", "Round black pot, bark", bark, 7, 0,
             "Strongest: wide glossy leaves and a new leaf. If the spike is green partway, cut just above the highest green node. Most likely to rebloom."),
            ("F", "Small square black pot, bark (green sticker)", bark, 7, 0,
             "Healthy: firm leaves, many plump aerial roots. Leave the aerial roots alone."),
            ("G", "Small square black pot, moss (green sticker)", moss, 10, 30,
             "Weakest: wrinkled leaves, many dead roots. Trim dead roots and repot into fresh bark, then water weekly like the bark orchids."),
        ]

        for o in orchids where !existing.contains("Orchid \(o.letter)") {
            let orchid = HousePlant(name: "Orchid \(o.letter)")
            orchid.spot = o.pot
            orchid.light = "Bright, indirect. No direct sun."
            orchid.waterHow = o.water
            orchid.notes = "\(o.note) \(general)"
            orchid.waterEveryDays = o.every
            orchid.feedEveryDays = 14
            orchid.repotEveryMonths = 24
            // All were underwatered, so each starts due for water today.
            orchid.lastWatered = daysFromToday(-o.every)
            // The first feeding lands o.feedIn days from today.
            orchid.lastFed = daysFromToday(o.feedIn - 14)
            orchid.lastRepotted = o.letter == "G" ? daysFromToday(-730) : daysFromToday(-365)
            context.insert(orchid)
        }
        try? context.save()
    }

    private static func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: day, hour: 9)) ?? .now
    }

    private static func planTasks() -> [GardenTask] {
        typealias T = GardenTask
        return [
            // Phase 1 · December: water, clean up, winter crops
            T(title: "Dig test after the watering run", place: "6 in deep by the main veggie bed", minutes: 5,
              activity: .water, assignee: "Isaac", due: d(2026, 12, 1), phase: 1,
              notes: "Moist is right. Dry: add 5 minutes. Soggy: water every 5 days instead of 4."),
            T(title: "Set the emitters", place: "All three zones", minutes: 45, activity: .water,
              assignee: "Rolando", due: d(2026, 12, 5), phase: 1,
              notes: "Citrus fully open at the canopy edge, peppers ¼, veggie and berry beds ½, dry lovers closed."),
            T(title: "Weekly harvest walk", place: "Whole yard", minutes: 20, activity: .harvest,
              assignee: "Isaac", due: d(2026, 12, 5), repeatDays: 7, phase: 1),
            T(title: "Sow cilantro", place: "Herb box corner", minutes: 15, activity: .plant,
              assignee: "Santi", due: d(2026, 12, 6), repeatDays: 18, phase: 1,
              notes: "Leisure Splits or Slow Bolt. ¼ in deep, keep moist until it sprouts."),
            T(title: "Sow cilantro, dill and parsley", place: "Rosemary corner", minutes: 20, activity: .plant,
              assignee: "Santi", due: d(2026, 12, 6), phase: 1),
            T(title: "Spread compost before sowing", place: "Main veggie bed", minutes: 20, activity: .feed,
              assignee: "Rolando", due: d(2026, 12, 6), phase: 1),
            T(title: "Pull spent eggplant", place: "Main veggie bed", minutes: 20, activity: .tend,
              assignee: "Rolando", due: d(2026, 12, 6), phase: 1),
            T(title: "Sow arugula, watermelon radish, carrots, kale", place: "Main veggie bed", minutes: 30,
              activity: .plant, assignee: "Isaac", due: d(2026, 12, 7), phase: 1),
            T(title: "Replace the dead sage in a dry spot, trim thyme", place: "Herb box", minutes: 30,
              activity: .tend, assignee: "Wife", due: d(2026, 12, 7), phase: 1,
              notes: "Gravelly soil with little drip. Sage dies when watered often."),
            T(title: "Cut back the strawberry guavas to the tape", place: "Peach planter", minutes: 45,
              activity: .tend, assignee: "Gardener", due: d(2026, 12, 8), phase: 1),
            T(title: "Rake leaves, pick up fallen fruit", place: "Whole yard", minutes: 60, activity: .tend,
              assignee: "Gardener", due: d(2026, 12, 8), repeatDays: 14, phase: 1),
            T(title: "Peppers: cut jalapeño dead stems, pull chips back from stems", place: "Pepper bed",
              minutes: 30, activity: .tend, assignee: "Wife", due: d(2026, 12, 12), phase: 1),
            T(title: "Germination test on old seed packets", place: "Kitchen, wet paper towels", minutes: 30,
              activity: .plant, assignee: "Santi", due: d(2026, 12, 12), phase: 1,
              notes: "10 seeds each. Start with the Seeds of Change packets and the water-damaged ones."),
            T(title: "Mulch the beds 2 to 3 in deep", place: "Beds outside the corten boxes", minutes: 120,
              activity: .feed, assignee: "Gardener", due: d(2026, 12, 22), phase: 1,
              notes: "Keep mulch a hand's width away from stems and trunks."),
            T(title: "Move the eucalyptus out of the veggie bed", place: "Main veggie bed", minutes: 60,
              activity: .tend, assignee: "Rolando", due: d(2026, 12, 20), phase: 1),
            T(title: "Measure the slope for the terraces", place: "Open slope", minutes: 45, activity: .tend,
              assignee: "Rolando", due: d(2026, 12, 27), phase: 1),

            // Phase 2 · January–February: prune and feed
            T(title: "Prune peach and nectarine hard, open vase", place: "Peach planter, top bed", minutes: 180,
              activity: .tend, assignee: "Wife", due: d(2027, 1, 9), phase: 2,
              notes: "Remove vertical shoots. Mark big limbs for Rolando to saw."),
            T(title: "Saw out the large limbs she marked", place: "Peach, apricot", minutes: 90, activity: .tend,
              assignee: "Rolando", due: d(2027, 1, 10), phase: 2),
            T(title: "Start peppers indoors", place: "Seed cells, warm windowsill", minutes: 30, activity: .plant,
              assignee: "Santi", due: d(2027, 1, 15), phase: 2),
            T(title: "Pomegranates: keep 4 to 6 trunks, remove suckers", place: "Middle terrace", minutes: 120,
              activity: .tend, assignee: "Wife", due: d(2027, 1, 16), phase: 2),
            T(title: "Prune the apricot", place: "Top bed", minutes: 60, activity: .tend,
              assignee: "Wife", due: d(2027, 1, 17), phase: 2),
            T(title: "Sow celery in cells", place: "Seed cells", minutes: 20, activity: .plant,
              assignee: "Isaac", due: d(2027, 1, 20), phase: 2),
            T(title: "Blackberries: cut fruited canes to the ground, tie to trellis", place: "Blackberry bed",
              minutes: 120, activity: .tend, assignee: "Wife", due: d(2027, 1, 23), phase: 2),
            T(title: "Prune the weeping mulberry while bare", place: "Dining patio", minutes: 60,
              activity: .tend, assignee: "Wife", due: d(2027, 1, 30), phase: 2),
            T(title: "Get quotes for the slope terraces", place: "Open slope", minutes: 120, activity: .tend,
              assignee: "Rolando", due: d(2027, 1, 31), phase: 2),
            T(title: "Plant blueberries and bare-root berries", place: "Blueberry bed, blackberry bed",
              minutes: 120, activity: .plant, assignee: "Rolando", due: d(2027, 2, 7), phase: 2),
            T(title: "Feed citrus", place: "Citrus row, Eureka lemons", minutes: 20, activity: .feed,
              assignee: "Rolando", due: d(2027, 2, 14), phase: 2),
            T(title: "Feed blackberries", place: "Blackberry bed", minutes: 15, activity: .feed,
              assignee: "Rolando", due: d(2027, 2, 14), phase: 2),
            T(title: "Start tomatoes and tomatillos indoors", place: "Seed cells", minutes: 30, activity: .plant,
              assignee: "Isaac", due: d(2027, 2, 15), phase: 2),
            T(title: "Feed peach, nectarine, apricot", place: "Fruit trees", minutes: 20, activity: .feed,
              assignee: "Rolando", due: d(2027, 2, 21), phase: 2),
            T(title: "Cut the Carolina Reaper back by half", place: "Pepper bed", minutes: 20, activity: .tend,
              assignee: "Wife", due: d(2027, 2, 28), phase: 2),

            // Phase 3 · March–June: spring planting
            T(title: "Plant tomatoes out", place: "Main veggie bed, terraces", minutes: 60, activity: .plant,
              assignee: "Santi", due: d(2027, 4, 10), phase: 3),
            T(title: "Switch the timer to the spring program", place: "B-hyve app", minutes: 15,
              activity: .water, assignee: "Rolando", due: d(2027, 4, 15), phase: 3),
            T(title: "Sow beans and cucumbers", place: "Terraces", minutes: 30, activity: .plant,
              assignee: "Isaac", due: d(2027, 4, 17), phase: 3),
            T(title: "Feed citrus", place: "Citrus row, Eureka lemons", minutes: 20, activity: .feed,
              assignee: "Rolando", due: d(2027, 5, 15), phase: 3),

            // Phase 4 · July–November: harvest and fall planting
            T(title: "Feed citrus", place: "Citrus row, Eureka lemons", minutes: 20, activity: .feed,
              assignee: "Rolando", due: d(2027, 8, 15), phase: 4),
            T(title: "Fall planting: brassicas, roots, greens", place: "All veggie beds", minutes: 180,
              activity: .plant, assignee: "Rolando", due: d(2027, 9, 18), phase: 4),
            T(title: "Switch the timer back to the fall program", place: "B-hyve app", minutes: 15,
              activity: .water, assignee: "Rolando", due: d(2027, 10, 15), phase: 4),
        ]
    }
}
