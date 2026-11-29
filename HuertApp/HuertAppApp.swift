import SwiftUI
import SwiftData

@main
struct HuertAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [GardenTask.self, Person.self, Sowing.self,
                              GermTest.self, WaterCheck.self, Harvest.self,
                              HousePlant.self, GardenPlant.self, Advice.self])
    }
}
