import SwiftUI

struct RadarView: View {
    @State private var radarData: [CryptoModel] = []

    var body: some View {
        NavigationView {
            List(radarData, id: \.id) { crypto in
                VStack(alignment: .leading) {
                    // Display the name and symbol of the coin
                    Text("\(crypto.name) (\(crypto.symbol))")
                        .font(.headline)
                    
                    // Display the price
                    Text("Price: $\(crypto.quote.USD.price ?? 0, specifier: "%.2f")")
                        .font(.subheadline)
                    
                    // Safely unwrap and display the market cap
                    if let marketCap = crypto.quote.USD.market_cap {
                        Text("Market Cap: $\(marketCap, specifier: "%.2f")")
                            .font(.footnote)
                    } else {
                        Text("Market Cap: N/A")
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Radar")
            .onAppear {
                fetchRadarData()
            }
        }
    }

    func fetchRadarData() {
        RadarViewModel.shared.fetchRadarCoins { data in
            DispatchQueue.main.async {
                self.radarData = data ?? []
            }
        }
    }
}
