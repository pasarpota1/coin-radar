//
//  PortfolioViewModel.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

class PortfolioViewModel: ObservableObject {
    @Published var holdings: [PortfolioAsset] = []
    
    func addCrypto(symbol: String, amount: Double) {
        let newAsset = PortfolioAsset(id: UUID(), cryptoSymbol: symbol, amount: amount, currentPrice: nil)
        holdings.append(newAsset)
        updatePrices()
    }

    func updatePrices() {
        for index in holdings.indices {
            CryptoAPIManager.shared.fetchPrice(for: holdings[index].cryptoSymbol) { price in
                DispatchQueue.main.async {
                    self.holdings[index].currentPrice = price
                    self.objectWillChange.send()
                }
            }
        }
    }
}
