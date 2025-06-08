//
//  PortfolioRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

struct PortfolioRowView: View {
    let asset: PortfolioAsset
    let logos: [String: String]
    let historicalPrices: [String: Double]
    @Environment(\.colorScheme) var colorScheme

    private var twentyFourHourChange: Double {
        if let currentPrice = asset.currentPrice,
           let historicalPrice = historicalPrices[asset.cryptoSymbol.lowercased()] {
            return (currentPrice - historicalPrice) / historicalPrice * 100
        }
        return 0.0
    }

    var body: some View {
        HStack {
            // Logo
            if let logoURL = logos[asset.cryptoSymbol.uppercased()],
               let url = URL(string: logoURL) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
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
                .padding(.leading, 8)

            Spacer()

            // Value & 24h Change
            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(asset.totalValue, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                Text("\(twentyFourHourChange >= 0 ? "+" : "")\(twentyFourHourChange, specifier: "%.2f")%")
                    .font(.subheadline)
                    .foregroundColor(twentyFourHourChange >= 0 ? .green : .red)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

/*
//
//  PortfolioRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

struct PortfolioRowView: View {
    let asset: PortfolioAsset
    let logos: [String: String]
    let historicalPrices: [String: Double]
    @State private var showTransactions = false
    @Environment(\.colorScheme) var colorScheme

    // Computed property to calculate 24-hour change
    private var twentyFourHourChange: Double {
        if let currentPrice = asset.currentPrice,
           let historicalPrice = historicalPrices[asset.cryptoSymbol.lowercased()] {
            return (currentPrice - historicalPrice) * asset.amount
        }
        return 0.0
    }

    var body: some View {
        let isBullish = asset.profitLoss >= 0
        let borderGradient = LinearGradient(
            gradient: Gradient(colors: isBullish ? [.cyan, .blue] : [.red, .orange]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        VStack {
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

                // Symbol & Amount
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.cryptoSymbol.uppercased())
                        .font(.headline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    Text("\(asset.amount, specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                // Value, 24h Change & Profit/Loss
                VStack(alignment: .trailing, spacing: 2) {
                    Text("$\(asset.totalValue, specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    Text("\(twentyFourHourChange >= 0 ? "+" : "")$\(twentyFourHourChange, specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(twentyFourHourChange >= 0 ? .green : .red)
                    Text("\(asset.profitLoss >= 0 ? "+" : "")$\(asset.profitLoss, specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(isBullish ? .green : .red)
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
            .onTapGesture {
                withAnimation {
                    showTransactions.toggle()
                }
            }

            // Transaction History (Collapsible)
            if showTransactions {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Transaction History")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.horizontal)

                    ForEach(asset.transactions) { transaction in
                        HStack {
                            Text("\(transaction.type.rawValue.capitalized) \(transaction.amount, specifier: "%.2f") \(asset.cryptoSymbol)")
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                            Spacer()
                            Text("$\(transaction.price, specifier: "%.2f")")
                                .foregroundColor(.gray)
                            Text(formatDate(transaction.date))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}
*/
