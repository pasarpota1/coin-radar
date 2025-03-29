//
//  PortfolioAsset.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import Foundation

struct PortfolioAsset: Identifiable, Codable {
    let id: UUID
    let cryptoSymbol: String
    var amount: Double
    var currentPrice: Double? // Fetched from the API
    var purchasePrice: Double? // Average purchase price for profit/loss calculation
    var transactions: [Transaction] // Transaction history

    var totalValue: Double {
        return (currentPrice ?? 0) * amount
    }

    var profitLoss: Double {
        guard let currentPrice = currentPrice, let purchasePrice = purchasePrice else { return 0 }
        return (currentPrice - purchasePrice) * amount
    }

    struct Transaction: Identifiable, Codable {
        let id: UUID
        let type: TransactionType
        let amount: Double
        let price: Double
        let date: Date

        enum TransactionType: String, Codable {
            case buy
            case sell
        }
    }
}
