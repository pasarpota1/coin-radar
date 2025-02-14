import SwiftUI

struct CryptoRowView: View {
    let crypto: CryptoModel
    let selectedTimeframe: String

    var body: some View {
        let percentChange = crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0

        HStack(spacing: 12) {
            // Rank
            Text("#\(crypto.cmc_rank)")
                .font(.system(size: 14, weight: .bold))
                .frame(width: 40, alignment: .leading)
                .foregroundColor(.primary)

            // Logo
            if let logoURL = crypto.logo {
                AsyncImage(url: URL(string: logoURL)) { image in
                    image.resizable()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .frame(width: 36, height: 36)
                        .foregroundColor(.gray)
                }
            }

            // Symbol and Market Cap
            VStack(alignment: .leading, spacing: 4) {
                Text(crypto.symbol)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer()

            // Price and Percentage Change
            // Price and Percentage Change
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatPrice(crypto.quote.USD.price))
                    .font(.system(size: 14, weight: .bold)) // ✅ Reduced size
                    .minimumScaleFactor(0.65) // ✅ Shrinks text dynamically
                    .lineLimit(1) // ✅ Ensures single-line display
                    .frame(minWidth: 70, maxWidth: 80, alignment: .trailing) // ✅ Ensures consistent spacing

                Text("\(formatPercentage(percentChange))%")
                    .font(.system(size: 12)) // ✅ Slightly smaller
                    .foregroundColor(percentChange >= 0 ? .green : .red)
            }

            // Chart
            if let chartData = crypto.chartData {
                let lineColor: Color = percentChange >= 0 ? .green : .red

                LineChartView(data: chartData, lineColor: lineColor)
                    .frame(width: 70, height: 40)
            }
        }
        .padding(8)
        .frame(height: 70)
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
                            lineWidth: 3
                        )
                        .shadow(color: percentChange >= 0 ? Color.blue.opacity(0.6) : Color.red.opacity(0.6),
                                radius: 8, x: 0, y: 0)
                )
        )
        .cornerRadius(10)
        .padding(.horizontal, 12)
    }
}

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
        HStack(spacing: 12) { // ✅ Reduced spacing between elements
            // Rank
            Text("#\(crypto.cmc_rank)")
                .font(.system(size: 14, weight: .bold))
                .frame(width: 40, alignment: .leading)
                .foregroundColor(.primary)

            // Logo
            if let logoURL = crypto.logo {
                AsyncImage(url: URL(string: logoURL)) { image in
                    image.resizable()
                        .frame(width: 36, height: 36) // ✅ Slightly smaller logo
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .frame(width: 36, height: 36)
                        .foregroundColor(.gray)
                }
            }

            // Symbol and Market Cap
            VStack(alignment: .leading, spacing: 4) { // ✅ Slightly tighter
                Text(crypto.symbol)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer()

            // Price and Percentage Change
            VStack(alignment: .trailing, spacing: 4) { // ✅ Tighter spacing
                Text(formatPrice(crypto.quote.USD.price))
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text("\(formatPercentage(crypto.quote.USD.percentChange(for: selectedTimeframe)))%")
                    .font(.subheadline)
                    .foregroundColor(crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0 >= 0 ? .green : .red)
            }

            // Chart
            if let chartData = crypto.chartData {
                let percentChange = crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0
                let lineColor: Color = percentChange >= 0 ? .green : .red

                LineChartView(data: chartData, lineColor: lineColor)
                    .frame(width: 70, height: 40) // ✅ Smaller & properly aligned
            }
        }
        .padding(8) // ✅ Slightly less padding inside the box
        .frame(height: 70) // ✅ Reduced height for a tighter layout
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(UIColor.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.cyan, Color.green]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .shadow(color: Color.blue.opacity(0.6), radius: 8, x: 0, y: 0) // ✅ Slightly toned-down glow
                )
        )
        .cornerRadius(10)
        .padding(.horizontal, 12) // ✅ More compact spacing between cards
    }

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
}
*/





