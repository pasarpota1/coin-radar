import SwiftUI

struct RadarView: View {
    @State private var radarData: [CryptoModel] = []

    var body: some View {
        NavigationView {
            List(radarData, id: \.id) { crypto in
                VStack(alignment: .leading) {
                    Text("\(crypto.name) (\(crypto.symbol))")
                        .font(.headline)
                    Text("Price: $\(crypto.quote.USD.price, specifier: "%.2f")")
                        .font(.subheadline)
                    
                    // Safely unwrap market_cap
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
