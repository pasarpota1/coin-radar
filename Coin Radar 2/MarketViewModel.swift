import Foundation

class MarketViewModel: ObservableObject {
    @Published var cryptoData: [CryptoModel] = []
    @Published var sortedCryptoData: [CryptoModel] = []
    @Published var selectedTimeframe: String = "24h"
    @Published var isAscending: Bool = false
    @Published var topLimit: Int = 50 // Default to top 50 coins

    /// Fetches data from both APIs and merges it
    func fetchCryptoData(timeframe: String = "24h") {
        // Fetch data from CoinMarketCap
        APIManager.shared.fetchCryptoData(for: timeframe) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let cmcData):
                    // Fetch CoinGecko data
                    APIManager.shared.fetchCoinGeckoLogos { geckoResult in
                        DispatchQueue.main.async {
                            switch geckoResult {
                            case .success(let geckoData):
                                // Merge the two datasets
                                self?.mergeData(cmcData: cmcData, geckoData: geckoData)
                            case .failure(let error):
                                print("Error fetching CoinGecko data: \(error)")
                            }
                        }
                    }
                case .failure(let error):
                    print("Error fetching CoinMarketCap data: \(error)")
                }
            }
        }
    }

    /// Merges CoinMarketCap and CoinGecko data
    private func mergeData(cmcData: [CryptoModel], geckoData: [String: CoinGeckoLogo]) {
        var mergedData: [CryptoModel] = []

        for coin in cmcData {
            if let geckoLogo = geckoData[coin.symbol.uppercased()] {
                var updatedCoin = coin
                updatedCoin.logo = geckoLogo.image
                updatedCoin.chartData = geckoLogo.sparkline_in_7d?.price
                mergedData.append(updatedCoin)
            }
        }

        self.cryptoData = mergedData
        refreshData()
    }


    /// Sorts the crypto data by market cap
    func sortCryptoData(by ascending: Bool) {
        sortedCryptoData = cryptoData.sorted {
            if ascending {
                return $0.quote.USD.market_cap ?? 0 < $1.quote.USD.market_cap ?? 0
            } else {
                return $0.quote.USD.market_cap ?? 0 > $1.quote.USD.market_cap ?? 0
            }
        }
    }

    /// Filters the top cryptocurrencies based on the selected limit
    func filterTopCryptos(limit: Int) {
        sortedCryptoData = Array(sortedCryptoData.prefix(limit))
    }

    /// Refreshes the data by sorting and filtering
    func refreshData() {
        sortCryptoData(by: isAscending)
        filterTopCryptos(limit: topLimit)
    }

    /// Updates the data for the selected timeframe
    func updateForTimeframe(_ timeframe: String) {
        selectedTimeframe = timeframe
        fetchCryptoData(timeframe: timeframe)
    }

    /// Toggles the market cap sorting order
    func toggleMarketCapOrder() {
        isAscending.toggle()
        refreshData()
    }

    /// Updates the top limit and refreshes the data
    func updateTopLimit(_ limit: Int) {
        topLimit = limit
        refreshData()
    }
}
