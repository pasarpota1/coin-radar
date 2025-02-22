import SwiftUI

struct CoinDetailView: View {
    let crypto: CryptoModel
    @State private var showFullMarketCap = false
    @State private var showFullVolume = false
    @State private var showFullCirculatingSupply = false
    @State private var showFullTotalSupply = false
    @State private var showFullMaxSupply = false

    var body: some View {
        let percentChange = crypto.quote.USD.percent_change_24h ?? 0
        let isBullish = percentChange >= 0

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Coin Header (Logo + Name + Symbol)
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
                        Text(crypto.name)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(crypto.symbol.uppercased())
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    // Corrected Price (No Double Dollar Sign)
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

                // Graph (Placeholder for now)
                Text("Graph Placeholder")
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(12)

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

                // Key Market Data
                VStack(alignment: .leading, spacing: 10) {
                    Text("Market Data")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Market Cap:")
                            Text("24h Volume:")
                            Text("Circulating Supply:")
                            Text("Total Supply:")
                            Text("Max Supply:")
                        }
                        .foregroundColor(.gray)

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text(tappableText(value: crypto.quote.USD.market_cap, showFull: showFullMarketCap))
                                .onTapGesture { showFullMarketCap.toggle() }

                            Text(tappableText(value: crypto.quote.USD.volume_24h ?? 0, showFull: showFullVolume))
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

                // Percentage Changes
                VStack(alignment: .leading, spacing: 10) {
                    Text("Performance")
                        .font(.headline)

                    HStack {
                        PercentageChangeView(title: "1h Change", value: crypto.quote.USD.percent_change_1h)
                        PercentageChangeView(title: "24h Change", value: crypto.quote.USD.percent_change_24h)
                        PercentageChangeView(title: "7d Change", value: crypto.quote.USD.percent_change_7d)
                    }
                }
                .padding()
            }
            .padding()
        }
        .navigationTitle(crypto.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Formats the number with billion (B) or trillion (T) shorthand and toggles full number
    private func tappableText(value: Double?, showFull: Bool) -> String {
        guard let value = value else { return "N/A" }
        return showFull ? formatNumberWithCommas(value) : formatShorthand(value)
    }
}

// View for Percentage Change Display
struct PercentageChangeView: View {
    let title: String
    let value: Double?

    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text("\(formatPercentage(value))%")
                .font(.headline)
                .foregroundColor((value ?? 0) >= 0 ? .green : .red)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Helper Functions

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

/// Formats numbers with commas
private func formatNumberWithCommas(_ value: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 2
    return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
}

/// Formats price with dollar sign and two decimal places
private func formatPrice(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "$"
    formatter.maximumFractionDigits = 2
    return formatter.string(from: NSNumber(value: value)) ?? "N/A"
}

/// Formats percentage values
private func formatPercentage(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "%.2f", value)
}
