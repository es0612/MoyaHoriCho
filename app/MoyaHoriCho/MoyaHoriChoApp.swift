import SwiftData
import SwiftUI

@main
struct MoyaHoriChoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Moya.self)
    }
}
