import SwiftUI

@main
struct PageLensApp: App {
    var body: some Scene {
        #if os(macOS)
        Window("PageLens", id: "main") {
            ContentView()
                .frame(minWidth: 420, idealWidth: 480, minHeight: 480, idealHeight: 760)
        }
        .defaultSize(width: 480, height: 760)
        #else
        WindowGroup {
            ContentView()
        }
        #endif
    }
}
