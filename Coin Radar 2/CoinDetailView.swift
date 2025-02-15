//
//  CoinDetailView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 2/14/25.
//

import SwiftUI

struct CoinDetailView: View {
    let crypto: CryptoModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Coin Header (Logo + Name + Symbol)
                HStack {
                    AsyncImage(url: URL(string: crypto.logo ?? "")) { image in
                        image.resizable()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                    } placeholder: {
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

                    // Current Price
                    Text("$\(formatPrice(crypto.quote.USD.price))")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }

                Divider()

                // Graph (Placeholder for now)
                Text("Graph Placeholder")
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(12)

                Divider()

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
                            Text("$\(formatMarketCap(crypto.quote.USD.market_cap))")
                            Text("$\(formatMarketCap(crypto.quote.USD.volume_24h ?? 0))")
                            Text("\(formatNumber(crypto.circulating_supply)) \(crypto.symbol)")
                            Text("\(formatNumber(crypto.total_supply)) \(crypto.symbol)")
                            Text(crypto.max_supply != nil ? "\(formatNumber(crypto.max_supply!)) \(crypto.symbol)" : "N/A")
                        }
                        .fontWeight(.bold)
                    }
                }
                .padding()

                Divider()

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

// Helper Functions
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

private func formatNumber(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "%.0f", value)
}

private func formatPrice(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "$"
    formatter.maximumFractionDigits = 2
    return formatter.string(from: NSNumber(value: value)) ?? "N/A"
}

private func formatPercentage(_ value: Double?) -> String {
    guard let value = value else { return "N/A" }
    return String(format: "%.2f", value)
}
