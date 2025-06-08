import Foundation
import Combine
import SwiftUI

class CoinRadarViewModel: ObservableObject {
    @Published var filteredCoins: [Coin] = []
    private var cancellables = Set<AnyCancellable>()

    private let baseURL = "https://api.coingecko.com/api/v3/coins/markets"
    private let totalPages = 20 // 250 coins per page * 20 pages = 5000 coins
    
    func fetchHiddenGemCoins() {
        var allCoins: [Coin] = []
        let dispatchGroup = DispatchGroup()

        for page in 1...totalPages {
            guard let url = URL(string: "\(baseURL)?vs_currency=usd&order=market_cap_desc&per_page=250&page=\(page)&sparkline=false") else {
                print("❌ Invalid URL for page \(page)")
                continue
            }

            dispatchGroup.enter()
            URLSession.shared.dataTask(with: url) { data, response, error in
                defer { dispatchGroup.leave() }

                if let error = error {
                    print("❌ Network Error for page \(page): \(error.localizedDescription)")
                    return
                }

                guard let data = data else {
                    print("❌ No Data for page \(page)")
                    return
                }

                do {
                    let decodedResponse = try JSONDecoder().decode([Coin].self, from: data)
                    allCoins.append(contentsOf: decodedResponse)
                } catch {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("❌ Decoding Error on page \(page): Received unexpected response - \(json)")
                    } else {
                        print("❌ Decoding Error for page \(page): \(error)")
                    }
                }
            }.resume()
        }

        dispatchGroup.notify(queue: .main) {
            print("✅ Total Coins Before Filtering: \(allCoins.count)")
            self.filteredCoins = allCoins.filter { self.isHiddenGem($0) }
            print("✅ Fetched \(self.filteredCoins.count) Hidden Gems")
        }
    }


    // Apply filtering logic using Dexscreener rules
    private func isHiddenGem(_ coin: Coin) -> Bool {
        // You can tweak the filters here as per your provided screenshot logic
        let minLiquidity: Double = 5000
        let maxLiquidity: Double = 2000000
        let minFDV: Double = 100000
        let maxFDV: Double = 5000000
        let min1hVolume: Double = 20000
        let min24hVolume: Double = 1000000

        return coin.liquidity >= minLiquidity &&
               coin.liquidity <= maxLiquidity &&
               coin.fdv >= minFDV &&
               coin.fdv <= maxFDV &&
               (coin.oneHourVolume >= min1hVolume || coin.twentyFourHourVolume >= min24hVolume)
    }
}

// Coin model updated to match CoinGecko API structure
struct Coin: Identifiable, Codable {
    let id: String
    let name: String
    let symbol: String
    let current_price: Double
    let market_cap: Double
    let total_volume: Double
    let image: String
    let price_change_percentage_24h: Double? 
    
    // Custom properties mapped from Dexscreener logic (for simplicity)
    var liquidity: Double { total_volume } // Approximating total volume as liquidity for demo
    var fdv: Double { market_cap } // Approximating market cap as FDV for demo
    var oneHourVolume: Double { total_volume * 0.1 } // Mocking 1H volume as 10% of total volume
    var twentyFourHourVolume: Double { total_volume } // 24H volume mapped directly
}

