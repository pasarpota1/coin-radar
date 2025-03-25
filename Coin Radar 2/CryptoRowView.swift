import SwiftUI

struct CryptoRowView: View {
    let crypto: CryptoModel
    let selectedTimeframe: String
    @Environment(\.colorScheme) var colorScheme // Detect dark/light mode

    var body: some View {
        let percentChange = crypto.quote.USD.percentChange(for: selectedTimeframe) ?? 0
        let isBullish = percentChange >= 0
        let lineColor: Color = isBullish ? .green : .red
        let borderGradient = LinearGradient(
            gradient: Gradient(colors: isBullish ? [.cyan, .blue] : [.red, .orange]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let textColor = colorScheme == .dark ? Color.white : Color.black // Dynamic text color for dark/light mode
        let secondaryTextColor = colorScheme == .dark ? Color.gray : Color.secondary // Dynamic secondary text color

        NavigationLink(destination: CoinDetailView(crypto: crypto)) {
            HStack(spacing: 6) { // Reduced spacing to fit larger numbers
                // Rank  
                Text("#\(crypto.cmc_rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textColor)
                    .shadow(color: .cyan.opacity(0.3), radius: 2, x: 0, y: 0)
                    .frame(width: 30, alignment: .leading)

                // Logo
                if let logoURL = crypto.logo {
                    AsyncImage(url: URL(string: logoURL)) { image in
                        image.resizable()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.cyan, lineWidth: 1))
                            .shadow(color: .cyan.opacity(0.2), radius: 4, x: 0, y: 0)
                    } placeholder: {
                        Circle()
                            .frame(width: 32, height: 32)
                            .foregroundColor(.gray)
                            .shadow(color: .gray.opacity(0.2), radius: 2, x: 0, y: 0)
                    }
                }

                // Symbol & Market Cap
                VStack(alignment: .leading, spacing: 2) {
                    Text(crypto.symbol.uppercased())
                        .font(.headline)
                        .foregroundColor(textColor)
                    Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                        .font(.system(size: 12))
                        .foregroundColor(secondaryTextColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7) // Allow smaller scaling to fit longer numbers
                }
                .frame(minWidth: 60, alignment: .leading) // Reduced minWidth to fit more text

                Spacer()

                // Price & Percentage Change
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatPrice(crypto.quote.USD.price))
                        .font(.system(size: 16, weight: .bold)) // Reduced to 16pt for better fitting
                        .foregroundColor(textColor)
                        .shadow(color: .cyan.opacity(0.1), radius: 1, x: 0, y: 0)
                        .minimumScaleFactor(0.7) // Allow scaling for longer prices
                        .lineLimit(1)
                        .frame(minWidth: 70, maxWidth: 90, alignment: .trailing) // Increased maxWidth to accommodate larger numbers

                    HStack(spacing: 4) {
                        Text("\(formatPercentage(percentChange))%")
                            .font(.system(size: 12, weight: .bold)) // Reduced to 12pt for compactness
                            .foregroundColor(isBullish ? .green : .red)
                        Image(systemName: isBullish ? "arrow.up" : "arrow.down")
                            .font(.system(size: 10))
                            .foregroundColor(isBullish ? .green : .red)
                    }
                }

                // Chart
                if let chartData = crypto.chartData {
                    LineChartView(data: chartData, lineColor: lineColor)
                        .frame(width: 60, height: 35)
                        .shadow(color: lineColor.opacity(0.5), radius: 4, x: 0, y: 0)
                        // Removed .clipShape to eliminate the rounded box effect
                        // Removed background to blend with card background, keeping only the glow
                }
            }
            .padding(.vertical, 4) // Reduced vertical padding for compactness
            .padding(.horizontal, 10) // Reduced horizontal padding for compactness
            .frame(height: 60) // Reduced height to fit content better
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(UIColor.systemBackground)) // Sync with dark/light mode
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(borderGradient, lineWidth: 4)
                            .shadow(color: isBullish ? .blue.opacity(0.5) : .red.opacity(0.5), radius: 6, x: 0, y: 0)
                    )
                    .shadow(color: .gray.opacity(0.2), radius: 8, x: 0, y: 4)
            )
            .cornerRadius(16)
            .scaleEffect(1.0)
            .animation(.easeInOut(duration: 0.2), value: isBullish)
            .onTapGesture {
                withAnimation(.easeInOut) {
                    // Optional: Add a slight scale effect on tap for interactivity
                    // (Currently set to scaleEffect(1.0) to maintain current state)
                }
            }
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
