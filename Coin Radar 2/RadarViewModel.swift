import Foundation

class RadarViewModel {
    static let shared = RadarViewModel()
    
    func fetchRadarCoins(completion: @escaping ([CryptoModel]?) -> Void) {
        APIManager.shared.fetchCryptoData { result in
            switch result {
            case .success(let data):
                // Safely unwrap 'market_cap' with '??'
                let radarCoins = data.filter { coin in
                    let marketCap = coin.quote.USD.market_cap ?? 0.0
                    return marketCap < 50_000_000
                }
                completion(radarCoins)
                
            case .failure(let error):
                print("Error fetching radar coins: \(error)")
                completion(nil)
            }
        }
    }
}
