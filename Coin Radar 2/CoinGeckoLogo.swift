//
//  CoinGeckoLogo.swift
//  Coin Radar 2
//
//  Created by VINOD ASARPOTA on 1/23/25.
//


import Foundation

/// Model for CoinGecko API response
struct CoinGeckoLogo: Decodable {
    let id: String
    let symbol: String
    let name: String
    let image: String
    let sparkline_in_7d: Sparkline?

    struct Sparkline: Decodable {
        let price: [Double]?
    }
}
