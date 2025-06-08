import SwiftUI

@main
struct Coin_Radar_2App: App {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some Scene {
        WindowGroup {
            TabView {
                MarketView()
                    .tabItem {
                        Label("Market", systemImage: "chart.bar")
                    }

                NewsView()
                    .tabItem {
                        Label("News", systemImage: "newspaper")
                    }

                CoinRadarView()
                    .tabItem {
                        Label("Coin Radar", systemImage: "magnifyingglass")
                    }

                PortfolioView() // 🔥 Add this line for the Portfolio Tab
                    .tabItem {
                        Label("Portfolio", systemImage: "briefcase.fill")
                    }
                WatchlistView() // Add the new Watchlist tab
                    .tabItem {
                        Label("Watchlist", systemImage: "star.fill")
                    }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}




/*
import SwiftUI

@main
struct Coin_Radar_2App: App {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some Scene {
        WindowGroup {
            TabView {
                MarketView()
                    .tabItem {
                        Label("Market", systemImage: "chart.bar")
                    }
                
                NewsView()
                    .tabItem {
                        Label("News", systemImage: "newspaper")
                    }
                
                CoinRadarView()
                    .tabItem {
                        Label("Coin Radar", systemImage: "magnifyingglass")
                    }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light) // Apply theme
        }
    }
}
*/
