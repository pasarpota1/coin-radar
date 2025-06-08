//
//  WatchlistRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/29/25.
//
//
//  WatchlistRowView.swift
//  Coin Radar 2
//
//  Created by Grok on 3/29/25.
//

import SwiftUI

struct WatchlistRowView: View {
    let asset: WatchlistAsset
    let logos: [String: String]
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let isBullish = (asset.percentChange24h ?? 0) >= 0
        let borderGradient = LinearGradient(
            gradient: Gradient(colors: isBullish ? [.cyan, .blue] : [.red, .orange]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        HStack {
            // Logo
            if let logoURL = logos[asset.cryptoSymbol.uppercased()],
               let url = URL(string: logoURL) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.cyan, lineWidth: 1))
                } placeholder: {
                    Circle()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.gray)
                        .overlay(
                            Text(asset.cryptoSymbol.prefix(3))
                                .font(.caption)
                                .foregroundColor(.white)
                        )
                }
            } else {
                Circle()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.gray)
                    .overlay(
                        Text(asset.cryptoSymbol.prefix(3))
                            .font(.caption)
                            .foregroundColor(.white)
                    )
            }

            // Symbol
            Text(asset.cryptoSymbol.uppercased())
                .font(.headline)
                .foregroundColor(colorScheme == .dark ? .white : .black)

            Spacer()

            // Price, 24h Change & Market Cap
            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(asset.currentPrice ?? 0, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                Text("\(asset.percentChange24h ?? 0 >= 0 ? "+" : "")\(asset.percentChange24h ?? 0, specifier: "%.2f")%")
                    .font(.subheadline)
                    .foregroundColor(isBullish ? .green : .red)
                Text("MCap: $\(formatMarketCap(asset.marketCap))")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderGradient, lineWidth: 2)
                )
        )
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
}
