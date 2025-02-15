import SwiftUI

struct CryptoRowView: View {
    let crypto: CryptoModel
    let selectedTimeframe: String

    var body: some View {
        let percentChange = crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0

        NavigationLink(destination: CoinDetailView(crypto: crypto)) {
            HStack(spacing: 10) { // ✅ Reduced spacing between elements
                // Rank
                Text("#\(crypto.cmc_rank)")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 30, alignment: .leading)
                    .foregroundColor(.primary)

                // Logo
                if let logoURL = crypto.logo {
                    AsyncImage(url: URL(string: logoURL)) { image in
                        image.resizable()
                            .frame(width: 32, height: 32) // ✅ Slightly smaller logo
                            .clipShape(Circle())
                    } placeholder: {
                        Circle()
                            .frame(width: 32, height: 32)
                            .foregroundColor(.gray)
                    }
                }

                // Symbol & Market Cap
                VStack(alignment: .leading, spacing: 2) { // ✅ Tightened spacing
                    Text(crypto.symbol.uppercased())
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(minWidth: 70, alignment: .leading)

                Spacer()

                // Price & Percentage Change
                VStack(alignment: .trailing, spacing: 2) { // ✅ Tighter spacing
                    Text(formatPrice(crypto.quote.USD.price))
                        .font(.system(size: 14, weight: .bold))
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                        .frame(minWidth: 70, maxWidth: 80, alignment: .trailing)

                    Text("\(formatPercentage(percentChange))%")
                        .font(.system(size: 12))
                        .foregroundColor(percentChange >= 0 ? .green : .red)
                }

                // Chart
                if let chartData = crypto.chartData {
                    let lineColor: Color = percentChange >= 0 ? .green : .red

                    LineChartView(data: chartData, lineColor: lineColor)
                        .frame(width: 60, height: 35) // ✅ Smaller & properly aligned
                }
            }
            .padding(.vertical, 6) // ✅ Less padding to tighten rows
            .padding(.horizontal, 12) // ✅ More compact spacing between cards
            .frame(height: 65) // ✅ Reduced height for a tighter layout
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(UIColor.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: percentChange >= 0 ?
                                        [Color.blue, Color.cyan, Color.green] :
                                        [Color.red, Color.orange]
                                    ),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .shadow(color: percentChange >= 0 ? Color.blue.opacity(0.5) : Color.red.opacity(0.5),
                                    radius: 6, x: 0, y: 0)
                    )
            )
            .cornerRadius(10)
        }
    }
}

// Formatting functions remain unchanged
private func formatMarketCap(_ value: Double?) -> String {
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

private func formatPrice(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "$"
    formatter.maximumFractionDigits = 2
    formatter.usesGroupingSeparator = true
    return formatter.string(from: NSNumber(value: value)) ?? "N/A"
}

private func formatPercentage(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "%.2f", value)
}









/*
import SwiftUI

struct CryptoRowView: View {
    let crypto: CryptoModel
    let selectedTimeframe: String

    var body: some View {
        let percentChange = crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0

        HStack(spacing: 10) { // ✅ Reduced spacing between elements
            // Rank
            Text("#\(crypto.cmc_rank)")
                .font(.system(size: 14, weight: .bold))
                .frame(width: 30, alignment: .leading)
                .foregroundColor(.primary)

            // Logo
            if let logoURL = crypto.logo {
                AsyncImage(url: URL(string: logoURL)) { image in
                    image.resizable()
                        .frame(width: 32, height: 32) // ✅ Slightly smaller logo
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.gray)
                }
            }

            // Symbol & Market Cap
            VStack(alignment: .leading, spacing: 2) { // ✅ Tightened spacing
                Text(crypto.symbol.uppercased())
                    .font(.headline)
                    .foregroundColor(.primary)

                Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(minWidth: 70, alignment: .leading)

            Spacer()

            // Price & Percentage Change
            VStack(alignment: .trailing, spacing: 2) { // ✅ Tighter spacing
                Text(formatPrice(crypto.quote.USD.price))
                    .font(.system(size: 14, weight: .bold))
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
                    .frame(minWidth: 70, maxWidth: 80, alignment: .trailing)

                Text("\(formatPercentage(percentChange))%")
                    .font(.system(size: 12))
                    .foregroundColor(percentChange >= 0 ? .green : .red)
            }

            // Chart
            if let chartData = crypto.chartData {
                let lineColor: Color = percentChange >= 0 ? .green : .red

                LineChartView(data: chartData, lineColor: lineColor)
                    .frame(width: 60, height: 35) // ✅ Smaller & properly aligned
            }
        }
        .padding(.vertical, 6) // ✅ Less padding to tighten rows
        .padding(.horizontal, 12) // ✅ More compact spacing between cards
        .frame(height: 65) // ✅ Reduced height for a tighter layout
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(UIColor.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: percentChange >= 0 ?
                                    [Color.blue, Color.cyan, Color.green] :
                                    [Color.red, Color.orange]
                                ),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .shadow(color: percentChange >= 0 ? Color.blue.opacity(0.5) : Color.red.opacity(0.5),
                                radius: 6, x: 0, y: 0)
                )
        )
        .cornerRadius(10)
    }
}

// Formatting functions remain unchanged
private func formatMarketCap(_ value: Double?) -> String {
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

private func formatPrice(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "$"
    formatter.maximumFractionDigits = 2
    formatter.usesGroupingSeparator = true
    return formatter.string(from: NSNumber(value: value)) ?? "N/A"
}

private func formatPercentage(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "%.2f", value)
}
*/

