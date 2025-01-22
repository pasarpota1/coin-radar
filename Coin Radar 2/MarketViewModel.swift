import Foundation

class MarketViewModel: ObservableObject {
    @Published var cryptoData: [CryptoModel] = []
    @Published var sortedCryptoData: [CryptoModel] = []
    @Published var selectedTimeframe: String = "24h" // Default timeframe
    @Published var isAscending: Bool = false // Default to descending
    @Published var topLimit: Int = 10 // Default top limit

    /// Fetches both CoinMarketCap and CoinGecko data
    func fetchCryptoData(timeframe: String = "24h") {
        APIManager.shared.fetchCryptoData(for: timeframe) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    self?.cryptoData = data
                    self?.fetchCoinGeckoData() // Fetch logos and charts from CoinGecko
                case .failure(let error):
                    print("Error fetching data: \(error)")
                }
            }
        }
    }

    /// Fetches CoinGecko logos and chart data
    func fetchCoinGeckoData() {
        APIManager.shared.fetchCoinGeckoLogos { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let logos):
                    // Safely iterate over the indices of cryptoData
                    guard let cryptoData = self?.cryptoData else { return }
                    for index in cryptoData.indices {
                        let symbol = cryptoData[index].symbol.uppercased()
                        if let logo = logos[symbol] {
                            self?.cryptoData[index].logo = logo.image
                            self?.cryptoData[index].chartData = logo.sparkline_in_7d?.price
                        }
                    }
                    self?.refreshData()
                case .failure(let error):
                    print("Error fetching CoinGecko data: \(error)")
                }
            }
        }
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
        // Ensure the range doesn't exceed the array bounds
        if limit <= sortedCryptoData.count {
            sortedCryptoData = Array(sortedCryptoData.prefix(limit))
        } else {
            sortedCryptoData = Array(sortedCryptoData)
        }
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
