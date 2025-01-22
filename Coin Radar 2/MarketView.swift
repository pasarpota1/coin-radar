import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false // Default to descending
    @State private var selectedTop: Int = 25 // Options: 10, 25, 50

    var body: some View {
        NavigationView {
            VStack {
                // Header
                HStack {
                    Text("USD")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Dropdown for Top X
                    Menu {
                        Button(action: { selectedTop = 10; fetchData() }) { Text("Top 10") }
                        Button(action: { selectedTop = 25; fetchData() }) { Text("Top 25") }
                        Button(action: { selectedTop = 50; fetchData() }) { Text("Top 50") }
                    } label: {
                        Text("Top \(selectedTop) ▾")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    // Dropdown for Timeframe
                    Menu {
                        Button(action: { selectedTimeframe = "1h"; fetchData() }) { Text("1h") }
                        Button(action: { selectedTimeframe = "24h"; fetchData() }) { Text("24h") }
                        Button(action: { selectedTimeframe = "7d"; fetchData() }) { Text("7d") }
                    } label: {
                        Text("\(selectedTimeframe) ▾")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    // Market Cap Button
                    Button(action: {
                        selectedMarketCapOrder.toggle()
                        viewModel.toggleMarketCapOrder()
                    }) {
                        Text("Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal)

                // List of Coins
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
                    HStack(spacing: 16) {
                        // Rank
                        Text("#\(crypto.cmc_rank)")
                            .font(.headline)
                            .frame(width: 40, alignment: .leading)
                        
                        // Logo
                        if let logoURL = crypto.logo {
                            AsyncImage(url: URL(string: logoURL)) { image in
                                image.resizable()
                                    .frame(width: 40, height: 40)
                                    .clipShape(Circle())
                            } placeholder: {
                                Circle()
                                    .frame(width: 40, height: 40)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(crypto.symbol).font(.headline)
                            Text("$\(formattedMarketCap(crypto.quote.USD.market_cap))")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("$\(formattedPrice(crypto.quote.USD.price))")
                                .font(.headline)
                            Text("\(formattedPercentageChange(crypto.quote.USD.percentChange(for: selectedTimeframe)))%")
                                .font(.subheadline)
                                .foregroundColor(crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0 >= 0 ? .green : .red)
                        }
                        
                        // Line Chart Placeholder
                        LineChartView(data: crypto.chartData ?? [])
                            .frame(width: 80, height: 40)
                    }
                    .padding(.vertical, 8)
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Markets")
            .onAppear {
                fetchData()
            }
        }
    }

    private func fetchData() {
        viewModel.fetchCryptoData(timeframe: selectedTimeframe)
    }

    private func formattedMarketCap(_ value: Double?) -> String {
        guard let value = value else { return "N/A" }
        if value >= 1_000_000_000_000 {
            return String(format: "%.1fT", value / 1_000_000_000_000)
        } else if value >= 1_000_000_000 {
            return String(format: "%.1fB", value / 1_000_000_000)
        } else if value >= 1_000_000 {
            return String(format: "%.1fM", value / 1_000_000)
        } else {
            return String(format: "%.0f", value)
        }
    }

    private func formattedPrice(_ value: Double?) -> String {
        guard let value = value else { return "N/A" }
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.maximumFractionDigits = 2
        return numberFormatter.string(from: NSNumber(value: value)) ?? "N/A"
    }

    private func formattedPercentageChange(_ value: Double?) -> String {
        guard let value = value else { return "N/A" }
        return String(format: "%.2f", value)
    }
}
