import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        DigView()
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Moya.self, inMemory: true)
}
#endif
