import SwiftUI
import TuneSync

@main
struct TuneSyncApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Update Dependencies") {
                    NotificationCenter.default.post(name: Notification.Name("UpdateDependencies"), object: nil)
                }
            }
        }
    }
}
