//** import SwiftUI

//@main
//struct Coin_Radar_2App: App{

  //  @AppStorage("isDarkMode") private var isDarkMode: Bool = false

  //  var body: some Scene {
      //  WindowGroup {
        //    ContentView()
      //          .preferredColorScheme(isDarkMode ? .dark : .light) // Apply theme
    //    }
  //  }
//}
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
