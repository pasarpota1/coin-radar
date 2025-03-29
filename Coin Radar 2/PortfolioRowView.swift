//
//  PortfolioRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

struct PortfolioRowView: View {
    let asset: PortfolioAsset
    @State private var showTransactions = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let isBullish = asset.profitLoss >= 0
        let borderGradient = LinearGradient(
            gradient: Gradient(colors: isBullish ? [.cyan, .blue] : [.red, .orange]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        VStack {
            HStack {
                // Logo (Fetch from CoinGecko or use a placeholder)
                Circle()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.gray)
                    .overlay(
                        Text(asset.cryptoSymbol.prefix(3))
                            .font(.caption)
                            .foregroundColor(.white)
                    )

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

                // Value & Profit/Loss
                VStack(alignment: .trailing, spacing: 2) {
                    Text("$\(asset.totalValue, specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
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
