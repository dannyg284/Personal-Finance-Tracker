import SwiftUI
import SwiftData

@main
struct PersonalFinanceTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: FinanceEntry.self)
    }
}
