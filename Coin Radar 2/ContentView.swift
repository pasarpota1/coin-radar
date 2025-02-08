import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            MarketView()
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Markets")
                }

            NewsView()
                .tabItem {
                    Image(systemName: "newspaper")
                    Text("News")
                }
            CoinRadarView()
                        .tabItem {
                            Image(systemName: "chart.bar.fill")
                            Text("Coin Radar")
                        } 
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
