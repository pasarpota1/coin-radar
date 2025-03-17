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
    var currentPrice: Double? // This will be fetched from the API

    var totalValue: Double {
        return (currentPrice ?? 0) * amount
    }
}
