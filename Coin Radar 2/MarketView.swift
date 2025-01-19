import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    
    var body: some View {
        NavigationView {
            List(viewModel.cryptoData) { crypto in
                HStack {
                    // Coin Rank
                    Text("#\(crypto.cmc_rank)")
                        .font(.headline)
                        .frame(width: 40, alignment: .leading)
                    
                    // Coin Icon
                    if let iconURL = crypto.logo {
                        AsyncImage(url: URL(string: iconURL)) { image in
                            image
                                .resizable()
                                .frame(width: 40, height: 40)
                                .clipShape(Circle())
                        } placeholder: {
                            ProgressView()
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        // Coin Name and Symbol
                        Text("\(crypto.name) (\(crypto.symbol))")
                            .font(.headline)
                        
                        // Coin Price
                        Text("Price: $\(crypto.quote.USD.price, specifier: "%.2f")")
                            .font(.subheadline)
                        
                        // Market Cap
                        Text("Market Cap: $\(crypto.quote.USD.market_cap ?? 0, specifier: "%.2f")")
                            .font(.footnote)
                        
                        // Percentage Change
                        Text("\(crypto.quote.USD.percent_change_24h ?? 0, specifier: "%.2f")%")
                            .foregroundColor(crypto.quote.USD.percent_change_24h ?? 0 > 0 ? .green : .red)
                            .font(.footnote)
                    }
                    
                    Spacer()
                    
                    // Line Chart Placeholder
                    LineChartView(data: crypto.chartData ?? []) // Fallback to empty array
                        .frame(width: 100, height: 50)
                }
                .padding(.vertical, 8)
            }
            .navigationTitle("Markets")
            .onAppear {
                viewModel.fetchCryptoData()
            }
        }
    }
}
