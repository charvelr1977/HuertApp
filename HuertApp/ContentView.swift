import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("me") private var me: String = ""

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max") }
            PlanView()
                .tabItem { Label("Plan", systemImage: "calendar") }
            IndoorView()
                .tabItem { Label("Indoor", systemImage: "house") }
            CrewView()
                .tabItem { Label("Crew", systemImage: "person.2") }
            LogView()
                .tabItem { Label("Log", systemImage: "chart.bar") }
        }
        .task {
            SeedData.loadIfNeeded(context)
            await Reminders.requestPermission()
            refreshReminders()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { refreshReminders() }
        }
    }

    private func refreshReminders() {
        let tasks = (try? context.fetch(FetchDescriptor<GardenTask>())) ?? []
        let plants = (try? context.fetch(FetchDescriptor<HousePlant>())) ?? []
        Reminders.refresh(tasks: tasks, plants: plants, me: me)
    }
}
