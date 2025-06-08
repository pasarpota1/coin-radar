//
//  WatchlistViewModel.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/29/25.
//
//
//  WatchlistViewModel.swift
//  Coin Radar 2
//
//  Created by Grok on 3/29/25.
//

import SwiftUI

class WatchlistViewModel: ObservableObject {
    @Published var watchlist: [WatchlistAsset] = []
    @Published var logos: [String: String] = [:] // Store logos: [symbol: logoURL]

    private var priceCache: [String: (price: Double, timestamp: Date)] = [:]
    private var cacheDuration: TimeInterval = 300 // Cache prices for 5 minutes

    init() {
        loadWatchlist()
        fetchLogos()
        updatePrices()
    }

    func addToWatchlist(symbol: String) {
        if !watchlist.contains(where: { $0.cryptoSymbol == symbol }) {
            let newAsset = WatchlistAsset(
                id: UUID(),
                cryptoSymbol: symbol,
                currentPrice: nil,
                percentChange24h: nil,
                marketCap: nil
            )
            watchlist.append(newAsset)
            updatePrices()
            saveWatchlist()
        }
    }

    func removeFromWatchlist(at offsets: IndexSet) {
        watchlist.remove(atOffsets: offsets)
        saveWatchlist()
    }

    func updatePrices() {
        for index in watchlist.indices {
            let symbol = watchlist[index].cryptoSymbol.lowercased()

            // Check if we have a cached price that's still valid
            if let cached = priceCache[symbol],
               Date().timeIntervalSince(cached.timestamp) < cacheDuration {
                watchlist[index].currentPrice = cached.price
                continue
            }

            // Fetch current price, 24h change, and market cap
            CryptoAPIManager.shared.fetchPrice(for: symbol) { [weak self] price in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if let price = price {
                        self.watchlist[index].currentPrice = price
                        self.priceCache[symbol] = (price: price, timestamp: Date())
                    }
                    self.objectWillChange.send()
                }
            }

            // Fetch additional data (24h change, market cap) from CoinGecko
            fetchCoinData(for: symbol) { [weak self] percentChange, marketCap in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.watchlist[index].percentChange24h = percentChange
                    self.watchlist[index].marketCap = marketCap
                    self.objectWillChange.send()
                }
            }
        }
    }

    private func fetchCoinData(for symbol: String, completion: @escaping (Double?, Double?) -> Void) {
        let urlString = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=\(symbol)&order=market_cap_desc&per_page=1&page=1&sparkline=false"

        guard let url = URL(string: urlString) else {
            completion(nil, nil)
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil, nil)
                return
            }

            do {
                let coins = try JSONDecoder().decode([Coin].self, from: data)
                if let coin = coins.first {
                    let percentChange = coin.price_change_percentage_24h
                    let marketCap = coin.market_cap
                    completion(percentChange, marketCap)
                } else {
                    completion(nil, nil)
                }
            } catch {
                completion(nil, nil)
            }
        }.resume()
    }

    private func fetchLogos() {
        APIManager.shared.fetchCoinGeckoLogos { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let geckoData):
                DispatchQueue.main.async {
                    self.logos = geckoData.reduce(into: [String: String]()) { dict, item in
                        dict[item.key] = item.value.image
                    }
                    self.objectWillChange.send()
                }
            case .failure(let error):
                print("Error fetching CoinGecko logos: \(error)")
            }
        }
    }

    private func saveWatchlist() {
        if let encoded = try? JSONEncoder().encode(watchlist) {
            UserDefaults.standard.set(encoded, forKey: "watchlist")
        }
    }

    private func loadWatchlist() {
        if let data = UserDefaults.standard.data(forKey: "watchlist"),
           let decoded = try? JSONDecoder().decode([WatchlistAsset].self, from: data) {
            watchlist = decoded
        }
    }
}
