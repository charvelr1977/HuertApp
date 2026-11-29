import Foundation
import SwiftData

/// The backyard inventory, and the advice already given from photo check-ins in chat.
/// Runs once per phone.
enum PlantSeed {
    static func loadIfNeeded(_ context: ModelContext) {
        let key = "seededPlantsAndAdviceV1"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)

        let existing = Set(((try? context.fetch(FetchDescriptor<GardenPlant>())) ?? []).map(\.name))
        for p in plants where !existing.contains(p.name) { context.insert(p) }
        for a in advice { context.insert(a) }
        try? context.save()
    }

    private static func d(_ m: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: m, day: day, hour: 12)) ?? .now
    }

    private static let north = "Station 2, Menchie (north)"
    private static let slope = "Station 3, Talud (slope)"
    private static let south = "Station 4, Mía (south)"

    private static var plants: [GardenPlant] {
        typealias P = GardenPlant
        return [
            P(name: "Mexican lemon", area: "Citrus", spot: "Citrus row on the SE fence, nearest the house", zone: south),
            P(name: "Blood orange", area: "Citrus", spot: "Citrus row on the SE fence", zone: south),
            P(name: "Mandarin", area: "Citrus", spot: "Citrus row on the SE fence", zone: south),
            P(name: "Eureka lemon 1", area: "Citrus", spot: "Between the dining patio and the hammock area"),
            P(name: "Eureka lemon 2", area: "Citrus", spot: "Between the dining patio and the hammock area"),

            P(name: "Peach", area: "Fruit trees", spot: "Wooden planter on the NW fence, with two strawberry guavas", zone: north),
            P(name: "Nectarine", area: "Fruit trees", spot: "Top bed, left side", zone: slope),
            P(name: "Apricot", area: "Fruit trees", spot: "Top bed, beside the nectarine", zone: slope),
            P(name: "Pomegranates", area: "Fruit trees", spot: "Four trees: a young one by the loquat, three mature on the north half", zone: slope),
            P(name: "Loquat", area: "Fruit trees", spot: "Upper terrace", zone: slope),
            P(name: "Weeping mulberry", area: "Fruit trees", spot: "Old redwood planter at the dining patio"),
            P(name: "Strawberry guavas", area: "Fruit trees", spot: "Two large bushes in the peach planter", zone: north),

            P(name: "Blackberries", area: "Berries", spot: "Long narrow bed along the whole NW fence", zone: north),
            P(name: "Blueberries", area: "Berries", spot: "Blueberry bed on the terraces", zone: slope),

            P(name: "Rosemary", area: "Herbs", spot: "Corner leg of the L-shaped herb box", zone: north),
            P(name: "Rosemary hedge", area: "Herbs", spot: "Lower terrace", zone: slope),
            P(name: "Thyme", area: "Herbs", spot: "Long leg of the herb box", zone: north),
            P(name: "Chives", area: "Herbs", spot: "Long leg of the herb box", zone: north),
            P(name: "Parsley", area: "Herbs", spot: "Herb box corner, by the rosemary", zone: north),
            P(name: "Sage", area: "Herbs", spot: "Pots at the fire-pit corner (dead, to replace)"),
            P(name: "Lavender", area: "Herbs", spot: "Pot at the fire-pit corner"),
            P(name: "Mint", area: "Herbs", spot: "Pale green pot at the patio corner"),
            P(name: "Bay laurel", area: "Herbs", spot: "Pot at the BBQ end of the pepper bed", zone: south),

            P(name: "Tabasco", area: "Peppers", spot: "Pepper bed under the windows", zone: south),
            P(name: "Carolina Reaper", area: "Peppers", spot: "Pepper bed under the windows", zone: south),
            P(name: "Habanero", area: "Peppers", spot: "Pepper bed under the windows", zone: south),
            P(name: "Jalapeño", area: "Peppers", spot: "Pepper bed under the windows", zone: south),
            P(name: "Small hot chile", area: "Peppers", spot: "Pepper bed. Likely a bird's eye or pequin type", zone: south),

            P(name: "Kale", area: "Main veggie bed", spot: "Corten bed by the fire-pit patio", zone: north),
            P(name: "Chard", area: "Main veggie bed", spot: "Corten bed by the fire-pit patio", zone: north),
            P(name: "Leeks and bunching onions", area: "Main veggie bed", spot: "Corten bed by the fire-pit patio", zone: north),
            P(name: "Onions and garlic", area: "Main veggie bed", spot: "Corten bed by the fire-pit patio", zone: north),
            P(name: "Eggplant", area: "Main veggie bed", spot: "Corten bed, winding down", zone: north),
            P(name: "Silver dollar eucalyptus", area: "Main veggie bed", spot: "Young tree in the veggie bed, to move", zone: north),

            P(name: "White roses", area: "Flowers and ornamentals", spot: "Lower terrace, and one in a teal pot by the redbud", zone: slope),
            P(name: "Calla lilies", area: "Flowers and ornamentals", spot: "Low bed on the SE fence by the iron stairs", zone: south),
            P(name: "Plumeria", area: "Flowers and ornamentals", spot: "Blue Talavera pot at the patio corner"),
            P(name: "Jasmine", area: "Flowers and ornamentals", spot: "Three spots: green pot, tan pot, peach planter corner"),
            P(name: "Red bird of paradise", area: "Flowers and ornamentals", spot: "Pot by the navy umbrella"),
            P(name: "Bougainvillea", area: "Flowers and ornamentals", spot: "Pots on the 8×8 redwood pad"),
            P(name: "Redbud", area: "Flowers and ornamentals", spot: "Redwood bed beside the loquat", zone: slope),
            P(name: "Magnolia", area: "Flowers and ornamentals", spot: "Its own box along the top"),
            P(name: "Palo verde", area: "Flowers and ornamentals", spot: "Mid-yard in river stone, with dragon fruit on its trunk"),
            P(name: "Prickly pear", area: "Flowers and ornamentals", spot: "Tall black pot on the redwood pad"),
            P(name: "Boxwood hedge", area: "Flowers and ornamentals", spot: "End of the citrus row", zone: south),
        ]
    }

    private static let pepperBasics = """
    Winter slowdown is normal now; don't overreact to dropping leaves.
    • Cut dead stems back to live, green wood.
    • Give a light feeding.
    • Pull the wood chips back a few inches from the stems.
    • Keep its emitter about ¼ open. Peppers share the south valve with the citrus, which need much more water.
    """

    private static let citrusBasics = """
    • Open its emitter all the way and aim it at the soil at the edge of the canopy, not the trunk.
    • No shears on citrus: cut single branches only. Flat shearing removes next year's fruiting wood.
    • Feed in February, May and August.
    """

    private static func orchid(_ letter: String, _ text: String) -> Advice {
        Advice(plantName: "Orchid \(letter)", date: d(11, 27), text: text + """

        General orchid care: soak 15 minutes, then drain fully. Water when the roots turn silvery. Keep water out of the crown. Bright light without direct sun.
        """)
    }

    private static var advice: [Advice] {
        typealias A = Advice
        return [
            // Outdoor
            A(plantName: "Silver dollar eucalyptus", date: d(11, 26), text: """
            Move it out of the veggie bed this winter, to a spot where it can grow into a feature tree. Its roots and shade will crowd the vegetables as it grows.
            """),
            A(plantName: "Weeping mulberry", date: d(11, 26), text: """
            Prune it in January or February while it's bare. The long, thin, dark berries suggest a Pakistan (Shahtoot) type.
            """),
            A(plantName: "Sage", date: d(11, 27), text: """
            It's dead, most likely from overwatering: the old timer ran 2 minutes every single day. Replace it in a dry spot with gravelly soil and little or no drip.
            """),
            A(plantName: "Thyme", date: d(11, 27), text: "Healthy. Give it a light trim."),
            A(plantName: "Rosemary", date: d(11, 27), text: """
            Large and thriving. The empty soil around it in the herb box is a good place to sow cilantro, dill and parsley now.
            """),
            A(plantName: "Tabasco", date: d(11, 27), text: pepperBasics),
            A(plantName: "Habanero", date: d(11, 27), text: pepperBasics),
            A(plantName: "Jalapeño", date: d(11, 27), text: "Cut out the dead stems.\n" + pepperBasics),
            A(plantName: "Carolina Reaper", date: d(11, 27), text: "Prune it back by about half in late February or March.\n" + pepperBasics),
            A(plantName: "Small hot chile", date: d(11, 27), text: """
            Likely a bird's eye or pequin type, not a ghost pepper: small, smooth, tapered pods that blush purple and ripen red.
            """ + "\n" + pepperBasics),
            A(plantName: "Blackberries", date: d(11, 27), text: """
            • January: cut the canes that already fruited down to the ground.
            • Thin the rest and tie the strongest new canes to the trellis.
            • Feed in February.
            The bed is sparse with lots of open space; it can take more canes.
            """),
            A(plantName: "Peach", date: d(11, 27), text: """
            It barely fruits. Prune hard in January: remove the vertical shoots and open the center into a vase shape so light reaches inside. Cutting the two strawberry guavas back also gives it more light.
            """),
            A(plantName: "Nectarine", date: d(11, 27), text: """
            (Earlier mislabeled as a plum.) Prune hard in January: remove the vertical shoots and open the center into a vase shape.
            """),
            A(plantName: "Apricot", date: d(11, 27), text: "Prune in January while it's dormant."),
            A(plantName: "Pomegranates", date: d(11, 27), text: """
            In January keep 4 to 6 main trunks on each and remove the suckers coming up from the base.
            """),
            A(plantName: "Red bird of paradise", date: d(11, 27), text: """
            Likely Caesalpinia pulcherrima, not moringa. Its seed pods are toxic, so keep them away from kids and pets.
            """),
            A(plantName: "Mexican lemon", date: d(11, 28), text: citrusBasics),
            A(plantName: "Blood orange", date: d(11, 28), text: """
            The tips look sheared, likely by the gardener. Mark it with red tape so it isn't sheared again.
            """ + "\n" + citrusBasics),
            A(plantName: "Mandarin", date: d(11, 28), text: citrusBasics),
            A(plantName: "Eureka lemon 1", date: d(11, 28), text: citrusBasics),
            A(plantName: "Eureka lemon 2", date: d(11, 28), text: citrusBasics),
            A(plantName: "Strawberry guavas", date: d(11, 28), text: """
            Cut them back to a size marked with tape so the peach gets more light. This is a good job for the gardener.
            """),
            A(plantName: "Boxwood hedge", date: d(11, 28), text: """
            It's ornamental, so shearing is fine. A good regular job for the gardener.
            """),
            A(plantName: "Plumeria", date: d(11, 28), text: """
            Close its emitter from November through April. It rests in winter and rots if it stays wet.
            """),
            A(plantName: "Lavender", date: d(11, 28), text: """
            Looks like French lavender: healthy, with a woody brown center from age.
            1. Deadhead now: snip spent brown flower stalks down to the first set of leaves. Leave the purple ones.
            2. Clean the base: remove dead twigs and fallen leaves from the soil for airflow.
            3. Light shaping now, a harder prune in late February or March: cut back by about a third into a rounded mound, always above green leaves, never into bare brown wood.
            4. Go easy on water: in winter only when the top two inches are dry, roughly every 10 to 14 days, and none in rainy weeks. Turn its emitter down if it shares a schedule with thirstier pots.
            5. No fertilizer.
            6. In spring, root a few 4-inch soft green tip cuttings as a replacement, since lavender declines after about five years.
            """),

            // Indoor orchids (photos Nov 27)
            orchid("A", """
            Bark. Older leaves wrinkled and limp, firm new center leaf: it was underwatered. The dead spike is cut.
            • Soak weekly.
            • No fertilizer for a month.
            """),
            orchid("B", """
            Sphagnum moss. Long, dark, droopy leaves with old scars and shriveled roots. Weak.
            • Water every 10 to 14 days, only when the moss is dry an inch down.
            • Move it to bark when you can.
            """),
            orchid("C", """
            Moss and bark mix. Many leaves; older ones curled and limp, new ones smooth.
            • Water every 7 to 10 days.
            """),
            orchid("D", """
            Bark with some moss. Smallest of A to E: limp leaves, a tiny new leaf and one plump aerial root. Two spike stubs.
            • Soak weekly.
            • No fertilizer for a month.
            """),
            orchid("E", """
            Bark. The strongest: 6 to 7 wide, glossy leaves and a new leaf. Most likely to rebloom.
            • If the spike is green partway, cut just above the highest green node; it may branch and bloom again.
            • Quarter-strength fertilizer is fine.
            """),
            orchid("F", """
            Bark, square pot, green sticker. Healthy: 3 firm leaves and many plump aerial roots.
            • Leave the aerial roots alone.
            • Quarter-strength fertilizer is fine.
            """),
            orchid("G", """
            Moss, square pot, green sticker. The weakest: wrinkled leaves, a mix of dead tan roots and a few live silvery ones, a dead thin spike.
            • Trim the dead roots with clean scissors.
            • Repot into fresh bark.
            """),
        ]
    }
}
