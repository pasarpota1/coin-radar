import SwiftUI

@main
struct Coin_Radar_2App: App {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(isDarkMode ? .dark : .light) // Apply theme
        }
    }
}
