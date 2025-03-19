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

/// Formats numbers with commas (e.g., 1,000,000), ensures two decimal places (e.g., .20 instead of .2)
private func formatNumberWithCommas(_ value: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 2 // Ensure two decimal places
    formatter.minimumFractionDigits = 2 // Ensure two decimal places (e.g., .20 instead of .2)
    formatter.roundingMode = .down // Avoid rounding up the last decimal
    formatter.usesGroupingSeparator = true
    return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
}

/// Formats price with commas (e.g., $853,732.28)
private func formatPriceWithCommas(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "$"
    formatter.maximumFractionDigits = 2
    formatter.usesGroupingSeparator = true
    return formatter.string(from: NSNumber(value: value)) ?? "N/A"
}

struct CoinDetailView: View {
    let crypto: CryptoModel
    @State private var showFullMarketCap = false
    @State private var showFullFullyDilutedMarketCap = false
    @State private var showFullVolume = false
    @State private var showFullCirculatingSupply = false
    @State private var showFullTotalSupply = false
    @State private var showFullMaxSupply = false
    @State private var historicalData: [Double] = []
    @State private var isLoadingGraph = true
    @Environment(\.colorScheme) var colorScheme // Detect dark/light mode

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
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                        }

                        Text(crypto.symbol.uppercased())
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    // Price Display with Commas
                    Text(formatPriceWithCommas(crypto.quote.USD.price))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8) // Allow slight scaling to fit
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
                        .foregroundColor(colorScheme == .dark ? .white : .black)

                    HStack(alignment: .top) { // Align top to prevent vertical shifting
                        VStack(alignment: .leading, spacing: 8) { // Reduced spacing for compactness
                            Text("Market Cap:")
                            Text("Fully Diluted Market Cap:") // Ensure single line
                                .fixedSize(horizontal: true, vertical: false) // Prevent wrapping
                            Text("24h Volume:")
                            Text("Circulating Supply:")
                            Text("Total Supply:")
                            Text("Max Supply:")
                        }
                        .font(.body)
                        .foregroundColor(.gray)
                        .frame(minWidth: 150, alignment: .leading) // Keep original minWidth

                        Spacer()

                        VStack(alignment: .trailing, spacing: 8) { // Match spacing with labels
                            Text("$" + tappableText(value: crypto.quote.USD.market_cap, showFull: showFullMarketCap))
                                .font(showFullMarketCap ? dynamicFontSize(for: formatNumberWithCommas(crypto.quote.USD.market_cap ?? 0)) : .body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullMarketCap.toggle() }

                            Text("$" + tappableText(value: crypto.quote.USD.fully_diluted_market_cap ?? 0, showFull: showFullFullyDilutedMarketCap))
                                .font(showFullFullyDilutedMarketCap ? dynamicFontSize(for: formatNumberWithCommas(crypto.quote.USD.fully_diluted_market_cap ?? 0), reduceBy: 5) : .body) // Further reduce font size for Fully Diluted Market Cap
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullFullyDilutedMarketCap.toggle() }

                            Text("$" + tappableText(value: crypto.quote.USD.volume_24h ?? 0, showFull: showFullVolume))
                                .font(showFullVolume ? dynamicFontSize(for: formatNumberWithCommas(crypto.quote.USD.volume_24h ?? 0)) : .body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullVolume.toggle() }

                            Text(tappableText(value: crypto.circulating_supply, showFull: showFullCirculatingSupply) + " \(crypto.symbol)")
                                .font(showFullCirculatingSupply ? dynamicFontSize(for: formatNumberWithCommas(crypto.circulating_supply ?? 0)) : .body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullCirculatingSupply.toggle() }

                            Text(tappableText(value: crypto.total_supply, showFull: showFullTotalSupply) + " \(crypto.symbol)")
                                .font(showFullTotalSupply ? dynamicFontSize(for: formatNumberWithCommas(crypto.total_supply ?? 0)) : .body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullTotalSupply.toggle() }

                            Text(crypto.max_supply != nil ?
                                tappableText(value: crypto.max_supply!, showFull: showFullMaxSupply) + " \(crypto.symbol)" : "N/A")
                                .font(showFullMaxSupply ? dynamicFontSize(for: formatNumberWithCommas(crypto.max_supply ?? 0)) : .body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .onTapGesture { showFullMaxSupply.toggle() }
                        }
                        .fontWeight(.bold)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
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
                        .foregroundColor(colorScheme == .dark ? .white : .black)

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
            .background(Color(UIColor.systemBackground)) // Sync with dark/light mode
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

    // Helper function to dynamically adjust font size based on text length
    private func dynamicFontSize(for text: String, reduceBy: CGFloat = 0) -> Font {
        let baseFontSize: CGFloat = 17 // Default font size for .body
        let adjustedFontSize = baseFontSize - reduceBy // Reduce font size if specified
        let maxWidth: CGFloat = 200 // Approximate max width for the text (adjust as needed)

        let font = Font.system(size: adjustedFontSize, weight: .bold)
        let attributedString = NSAttributedString(
            string: text,
            attributes: [.font: UIFont.systemFont(ofSize: adjustedFontSize, weight: .bold)]
        )

        let textWidth = attributedString.size().width
        if textWidth > maxWidth {
            // Reduce font size proportionally to fit within maxWidth
            let scaleFactor = maxWidth / textWidth
            let newSize = adjustedFontSize * min(scaleFactor, 1.0) // Ensure font size doesn’t go below a readable size
            return Font.system(size: max(newSize, 12), weight: .bold) // Minimum font size of 12 for readability
        }
        return font
    }
}

// MARK: - Helper Views and Structs

private struct GraphResponse: Decodable {
    let prices: [[Double]]
}

private struct PercentageChangeView: View {
    let title: String
    let value: Double?
    @Environment(\.colorScheme) var colorScheme // Detect dark/light mode

    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text("\(String(format: "%.2f", value ?? 0))%")
                .font(.system(size: 14, weight: .bold)) // Reduced font size to fit on one line
                .foregroundColor((value ?? 0) >= 0 ? .green : .red)
                .lineLimit(1)
                .minimumScaleFactor(0.7) // Allow slight scaling to fit
        }
        .frame(maxWidth: .infinity)
    }
}
