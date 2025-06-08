//
//  WatchlistAsset.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/29/25.
//

import Foundation

struct WatchlistAsset: Identifiable, Codable {
    let id: UUID
    let cryptoSymbol: String
    var currentPrice: Double? // Fetched from the API
    var percentChange24h: Double? // Fetched from the API
    var marketCap: Double? // Fetched from the API
}

