import SwiftUI
import Charts

/// Formats the number with billion (B) or trillion (T) shorthand and toggles full number when tapped.
private func tappableText(value: Double?, showFull: Bool) -> String {
    guard let value = value else { return "N/A" }
    return showFull ? formatNumberWithCommas(value) : formatShorthand(value)
}

/// Formats large numbers to shorthand like 2.5B, 1.2T
private func formatShorthand(_ value: Double) -> String {
    if value >= 1_000_000_000_000 {
        return String(format: "%.2fT", value / 1_000_000_000_000)
    } else if value >= 1_000_000_000 {
        return String(format: "%.2fB", value / 1_000_000_000)
    } else if value >= 1_000_000 {
        return String(format: "%.2fM", value / 1_000_000)
    } else {
        return formatNumberWithCommas(value)
    }
}

/// Formats numbers with commas (e.g., 1,000,000)
private func formatNumberWithCommas(_ value: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 2
    return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
}






struct CoinDetailView: View {
    let crypto: CryptoModel
    @State private var showFullMarketCap = false
    @State private var showFullVolume = false
    @State private var showFullCirculatingSupply = false
    @State private var showFullTotalSupply = false
    @State private var showFullMaxSupply = false
    @State private var historicalData: [Double] = []
    @State private var isLoadingGraph = true

    var body: some View {
        let percentChange = crypto.quote.USD.percent_change_24h ?? 0
        let isBullish = percentChange >= 0

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Coin Header (Logo + Name + Symbol + Rank)
                HStack {
                    if let logoURL = crypto.logo, let imageURL = URL(string: logoURL) {
                        AsyncImage(url: imageURL) { image in
                            image.resizable()
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                        } placeholder: {
                            Circle()
                                .frame(width: 50, height: 50)
                                .foregroundColor(.gray)
                        }
                    } else {
                        Circle()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.gray)
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("#\(crypto.cmc_rank)")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)

                            Text(crypto.name)
                                .font(.title2)
                                .fontWeight(.bold)
                        }

                        Text(crypto.symbol.uppercased())
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    // Price Display
                    Text(formatPrice(crypto.quote.USD.price))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }

                // **Custom Neon Divider**
                Divider()
                    .frame(height: 3)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: isBullish ? [Color.green, Color.blue] : [Color.red, Color.orange]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                // **Graph Section**
                VStack {
                    if isLoadingGraph {
                        Text("Loading Graph...")
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(12)
                    } else {
                        Chart {
                            ForEach(historicalData.indices, id: \.self) { index in
                                LineMark(
                                    x: .value("Time", index),
                                    y: .value("Price", historicalData[index])
                                )
                                .foregroundStyle(isBullish ? Color.green : Color.red)
                            }
                        }
                        .frame(height: 200)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                    }
                }
                .onAppear {
                    fetchGraphData()
                }

                // **Custom Neon Divider**
                Divider()
                    .frame(height: 3)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: isBullish ? [Color.green, Color.blue] : [Color.red, Color.orange]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                // **Market Data Section**
                VStack(alignment: .leading, spacing: 10) {
                    Text("Market Data")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Market Cap:")
                            Text("Fully Diluted Market Cap:")
                            Text("24h Volume:")
                            Text("Circulating Supply:")
                            Text("Total Supply:")
                            Text("Max Supply:")
                        }
                        .foregroundColor(.gray)

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("$" + tappableText(value: crypto.quote.USD.market_cap, showFull: showFullMarketCap))
                                .onTapGesture { showFullMarketCap.toggle() }

                            Text("$" + tappableText(value: crypto.quote.USD.fully_diluted_market_cap ?? 0, showFull: false))

                            Text("$" + tappableText(value: crypto.quote.USD.volume_24h ?? 0, showFull: showFullVolume))
                                .onTapGesture { showFullVolume.toggle() }

                            Text(tappableText(value: crypto.circulating_supply, showFull: showFullCirculatingSupply) + " \(crypto.symbol)")
                                .onTapGesture { showFullCirculatingSupply.toggle() }

                            Text(tappableText(value: crypto.total_supply, showFull: showFullTotalSupply) + " \(crypto.symbol)")
                                .onTapGesture { showFullTotalSupply.toggle() }

                            Text(crypto.max_supply != nil ?
                                tappableText(value: crypto.max_supply!, showFull: showFullMaxSupply) + " \(crypto.symbol)" : "N/A")
                                .onTapGesture { showFullMaxSupply.toggle() }
                        }
                        .fontWeight(.bold)
                    }
                }
                .padding()

                // **Custom Neon Divider**
                Divider()
                    .frame(height: 3)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: isBullish ? [Color.green, Color.blue] : [Color.red, Color.orange]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                // **Performance Section (Table Format)**
                VStack(alignment: .leading, spacing: 10) {
                    Text("Performance")
                        .font(.headline)

                    HStack {
                        PercentageChangeView(title: "1h", value: crypto.quote.USD.percent_change_1h)
                        PercentageChangeView(title: "24h", value: crypto.quote.USD.percent_change_24h)
                        PercentageChangeView(title: "7d", value: crypto.quote.USD.percent_change_7d)
                        PercentageChangeView(title: "30d", value: crypto.quote.USD.percent_change_30d)
                        PercentageChangeView(title: "60d", value: crypto.quote.USD.percent_change_60d)
                    }
                }
                .padding()
            }
            .padding()
        }
        .navigationTitle(crypto.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // **Fetch Graph Data**
    private func fetchGraphData() {
        let urlString = "https://api.coingecko.com/api/v3/coins/\(crypto.symbol.lowercased())/market_chart?vs_currency=usd&days=30&interval=daily"

        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data {
                do {
                    let json = try JSONDecoder().decode(GraphResponse.self, from: data)
                    DispatchQueue.main.async {
                        self.historicalData = json.prices.map { $0[1] }
                        self.isLoadingGraph = false
                    }
                } catch {
                    print("Error fetching graph data: \(error)")
                }
            }
        }.resume()
    }
}

// MARK: - Helper Functions

private struct GraphResponse: Decodable {
    let prices: [[Double]]
}

private func formatPrice(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "$%.2f", value)
}

private struct PercentageChangeView: View {
    let title: String
    let value: Double?

    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text("\(String(format: "%.2f", value ?? 0))%")
                .font(.headline)
                .foregroundColor((value ?? 0) >= 0 ? .green : .red)
        }
        .frame(maxWidth: .infinity)
    }
}
