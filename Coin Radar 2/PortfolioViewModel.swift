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
    @Published var logos: [String: String] = [:]
    @Published var isLoading: Bool = false // Add loading state
    @Published var errorMessage: String? // Add error state

    var priceCache: [String: (price: Double, timestamp: Date)] = [:]
    var historicalPriceCache: [String: Double] = [:]
    private let cacheDuration: TimeInterval = 300 // Cache prices for 5 minutes
    private let operationQueue = OperationQueue() // Serial queue for API calls
    
    // Add at the top of PortfolioViewModel
    private let symbolToIdMap: [String: String] = [
        "btc": "bitcoin",
        "eth": "ethereum",
        "usdt": "tether",
        "xrp": "ripple",
        "bnb": "binancecoin",
        "sol": "solana",
        "usdc": "usd-coin"
    ]

    init() {
        operationQueue.maxConcurrentOperationCount = 1 // Ensure serial execution
        loadHoldings()
        fetchLogos()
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
            var asset = holdings[index]
            let totalAmount = asset.amount + amount
            let totalCost = (asset.purchasePrice ?? 0) * asset.amount + price * amount
            asset.amount = totalAmount
            asset.purchasePrice = totalCost / totalAmount
            asset.transactions.append(transaction)
            holdings[index] = asset
        } else {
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
        updatePrices() // Trigger price update after adding a new holding
    }

    func removeCrypto(at offsets: IndexSet) {
        holdings.remove(atOffsets: offsets)
        updatePortfolioMetrics()
        saveHoldings()
    }

    func updatePrices() {
        guard !holdings.isEmpty else { return }

        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
        }

        for index in holdings.indices {
            let symbol = holdings[index].cryptoSymbol.lowercased()

            // Check if we have a cached price that's still valid
            if let cached = priceCache[symbol],
               Date().timeIntervalSince(cached.timestamp) < cacheDuration {
                holdings[index].currentPrice = cached.price
                continue
            }

            // Create an operation for fetching the current price
            let priceOperation = BlockOperation { [weak self] in
                guard let self = self else { return }
                let semaphore = DispatchSemaphore(value: 0)
                CryptoAPIManager.shared.fetchPrice(for: symbol) { price in
                    DispatchQueue.main.async {
                        if let price = price {
                            self.holdings[index].currentPrice = price
                            self.priceCache[symbol] = (price: price, timestamp: Date())
                        } else {
                            self.errorMessage = "Failed to fetch price for \(symbol.uppercased())"
                        }
                        self.updatePortfolioMetrics()
                        self.objectWillChange.send()
                    }
                    semaphore.signal()
                }
                semaphore.wait()
            }

            // Create an operation for fetching the historical price
            let historicalPriceOperation = BlockOperation { [weak self] in
                guard let self = self else { return }
                let semaphore = DispatchSemaphore(value: 0)
                self.fetchHistoricalPrice(for: symbol) { historicalPrice in
                    if let historicalPrice = historicalPrice {
                        self.historicalPriceCache[symbol] = historicalPrice
                        self.updatePortfolioMetrics()
                    } else {
                        DispatchQueue.main.async {
                            self.errorMessage = "Failed to fetch historical price for \(symbol.uppercased())"
                        }
                    }
                    semaphore.signal()
                }
                semaphore.wait()
            }

            // Add operations to the queue
            operationQueue.addOperation(priceOperation)
            operationQueue.addOperation(historicalPriceOperation)
        }

        // Add a final operation to update the loading state
        let completionOperation = BlockOperation { [weak self] in
            DispatchQueue.main.async {
                self?.isLoading = false
            }
        }
        for operation in operationQueue.operations {
            completionOperation.addDependency(operation)
        }
        operationQueue.addOperation(completionOperation)
    }

    private func fetchHistoricalPrice(for symbol: String, completion: @escaping (Double?) -> Void) {
        guard let coinId = symbolToIdMap[symbol] else {
            completion(nil)
            return
        }

        let date = Date().addingTimeInterval(-24 * 60 * 60)
        let timestamp = Int(date.timeIntervalSince1970)
        let urlString = "https://api.coingecko.com/api/v3/coins/\(coinId)/history?date=\(timestamp)&localization=false"

        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let marketData = json["market_data"] as? [String: Any],
                   let currentPrice = marketData["current_price"] as? [String: Any],
                   let price = currentPrice["usd"] as? Double {
                    completion(price)
                } else {
                    completion(nil)
                }
            } catch {
                completion(nil)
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
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to fetch logos: \(error.localizedDescription)"
                }
            }
        }
    }

    private func updatePortfolioMetrics() {
        totalPortfolioValue = holdings.reduce(0) { $0 + $1.totalValue }
        allTimeProfitLoss = holdings.reduce(0) { $0 + $1.profitLoss }
        twentyFourHourChange = holdings.reduce(0) { (sum, asset) in
            guard let currentPrice = asset.currentPrice,
                  let historicalPrice = historicalPriceCache[asset.cryptoSymbol.lowercased()] else {
                return sum
            }
            let priceChange = (currentPrice - historicalPrice) * asset.amount
            return sum + priceChange
        }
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








/*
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
    @Published var logos: [String: String] = [:] // Store logos: [symbol: logoURL]

    var priceCache: [String: (price: Double, timestamp: Date)] = [:] // Cache for prices
    var historicalPriceCache: [String: Double] = [:] // Cache for 24h historical prices (now internal)
    private let cacheDuration: TimeInterval = 300 // Cache prices for 5 minutes

    init() {
        loadHoldings()
        fetchLogos()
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
            let symbol = holdings[index].cryptoSymbol.lowercased()

            // Check if we have a cached price that's still valid
            if let cached = priceCache[symbol],
               Date().timeIntervalSince(cached.timestamp) < cacheDuration {
                holdings[index].currentPrice = cached.price
                continue
            }

            // Fetch current price
            CryptoAPIManager.shared.fetchPrice(for: symbol) { [weak self] price in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if let price = price {
                        self.holdings[index].currentPrice = price
                        self.priceCache[symbol] = (price: price, timestamp: Date())
                    }
                    self.updatePortfolioMetrics()
                    self.objectWillChange.send()
                }
            }

            // Fetch 24-hour historical price for accurate 24h change
            fetchHistoricalPrice(for: symbol) { [weak self] historicalPrice in
                guard let self = self else { return }
                if let historicalPrice = historicalPrice {
                    self.historicalPriceCache[symbol] = historicalPrice
                    self.updatePortfolioMetrics()
                }
            }
        }
    }

    private func fetchHistoricalPrice(for symbol: String, completion: @escaping (Double?) -> Void) {
        // Use CoinGecko API to fetch historical price (24 hours ago)
        let date = Date().addingTimeInterval(-24 * 60 * 60) // 24 hours ago
        let timestamp = Int(date.timeIntervalSince1970)
        let urlString = "https://api.coingecko.com/api/v3/coins/\(symbol)/history?date=\(timestamp)&localization=false"

        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let marketData = json["market_data"] as? [String: Any],
                   let currentPrice = marketData["current_price"] as? [String: Any],
                   let price = currentPrice["usd"] as? Double {
                    completion(price)
                } else {
                    completion(nil)
                }
            } catch {
                completion(nil)
            }
        }.resume()
    }

    private func fetchLogos() {
        // Fetch logos using CoinGecko API, similar to MarketViewModel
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

    private func updatePortfolioMetrics() {
        // Total portfolio value
        totalPortfolioValue = holdings.reduce(0) { $0 + $1.totalValue }

        // All-time profit/loss
        allTimeProfitLoss = holdings.reduce(0) { $0 + $1.profitLoss }

        // 24-hour change
        twentyFourHourChange = holdings.reduce(0) { (sum, asset) in
            guard let currentPrice = asset.currentPrice,
                  let historicalPrice = historicalPriceCache[asset.cryptoSymbol.lowercased()] else {
                return sum
            }
            let priceChange = (currentPrice - historicalPrice) * asset.amount
            return sum + priceChange
        }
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
/*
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
*/
*/
