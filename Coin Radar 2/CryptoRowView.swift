//
//  CryptoRowView.swift
//  Coin Radar 2
//
//  Created by VINOD ASARPOTA on 1/23/25.
//


import SwiftUI

struct CryptoRowView: View {
    let crypto: CryptoModel
    let selectedTimeframe: String

    var body: some View {
        HStack(spacing: 16) {
            // Rank
            Text("#\(crypto.cmc_rank)")
                .font(.system(size: 14))
                .frame(width: 30, alignment: .leading)

            // Logo
            if let logoURL = crypto.logo {
                AsyncImage(url: URL(string: logoURL)) { image in
                    image.resizable()
                        .frame(width: 35, height: 35)
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .frame(width: 35, height: 35)
                        .foregroundColor(.gray)
                }
            }

            // Symbol and Market Cap
            VStack(alignment: .leading, spacing: 4) {
                Text(crypto.symbol)
                    .font(.headline)
                Text(formatMarketCap(crypto.quote.USD.market_cap))
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer()

            // Price and Percentage Change
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatPrice(crypto.quote.USD.price))
                    .font(.headline)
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
                    .frame(width: 80, height: 40)
            }
        }
        .padding(.vertical, 8)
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
