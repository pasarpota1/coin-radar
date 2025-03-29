//
//  PortfolioViewModel.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

class PortfolioViewModel: ObservableObject {
    @Published var holdings: [PortfolioAsset] = []
    @Published var totalPortfolioValue: Double = 0.0
    @Published var twentyFourHourChange: Double = 0.0
    @Published var allTimeProfitLoss: Double = 0.0

    init() {
        loadHoldings()
        updatePrices()
    }

    func addCrypto(symbol: String, amount: Double, price: Double) {
        let transaction = PortfolioAsset.Transaction(
            id: UUID(),
            type: .buy,
            amount: amount,
            price: price,
            date: Date()
        )

        if let index = holdings.firstIndex(where: { $0.cryptoSymbol == symbol }) {
            // Update existing asset
            var asset = holdings[index]
            let totalAmount = asset.amount + amount
            let totalCost = (asset.purchasePrice ?? 0) * asset.amount + price * amount
            asset.amount = totalAmount
            asset.purchasePrice = totalCost / totalAmount
            asset.transactions.append(transaction)
            holdings[index] = asset
        } else {
            // Add new asset
            let newAsset = PortfolioAsset(
                id: UUID(),
                cryptoSymbol: symbol,
                amount: amount,
                currentPrice: nil,
                purchasePrice: price,
                transactions: [transaction]
            )
            holdings.append(newAsset)
        }
        updatePortfolioMetrics()
        saveHoldings()
    }

    func removeCrypto(at offsets: IndexSet) {
        holdings.remove(atOffsets: offsets)
        updatePortfolioMetrics()
        saveHoldings()
    }

    func updatePrices() {
        for index in holdings.indices {
            CryptoAPIManager.shared.fetchPrice(for: holdings[index].cryptoSymbol) { [weak self] price in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.holdings[index].currentPrice = price
                    self.updatePortfolioMetrics()
                    self.objectWillChange.send()
                }
            }
        }
    }

    private func updatePortfolioMetrics() {
        // Total portfolio value
        totalPortfolioValue = holdings.reduce(0) { $0 + $1.totalValue }

        // All-time profit/loss
        allTimeProfitLoss = holdings.reduce(0) { $0 + $1.profitLoss }

        // 24-hour change (requires historical price data, which we can approximate)
        // For simplicity, we'll assume the 24-hour change is based on the current price vs. purchase price
        // In a real app, you'd fetch historical data for accurate 24h change
        twentyFourHourChange = allTimeProfitLoss // Placeholder; replace with actual 24h data if available
    }

    private func saveHoldings() {
        if let encoded = try? JSONEncoder().encode(holdings) {
            UserDefaults.standard.set(encoded, forKey: "portfolioHoldings")
        }
    }

    private func loadHoldings() {
        if let data = UserDefaults.standard.data(forKey: "portfolioHoldings"),
           let decoded = try? JSONDecoder().decode([PortfolioAsset].self, from: data) {
            holdings = decoded
        }
    }
}
