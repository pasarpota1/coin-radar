import Foundation

class APIManager {
    static let shared = APIManager()
    private let baseURL = "https://pro-api.coinmarketcap.com/v1/cryptocurrency/listings/latest"
    private let infoURL = "https://pro-api.coinmarketcap.com/v2/cryptocurrency/info"
    private let apiKey = "REMOVED_CMC_KEY"

    /// Fetches cryptocurrency data based on the timeframe (24h, 7d, etc.).
    func fetchCryptoData(for timeframe: String = "24h", completion: @escaping (Result<[CryptoModel], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)?CMC_PRO_API_KEY=\(apiKey)&limit=500") else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1, userInfo: nil)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: -1, userInfo: nil)))
                return
            }

            do {
                let decodedResponse = try JSONDecoder().decode(CryptoResponse.self, from: data)
                completion(.success(decodedResponse.data))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    /// Fetches cryptocurrency logos and charts from CoinGecko.
    func fetchCoinGeckoLogos(completion: @escaping (Result<[String: CoinGeckoLogo], Error>) -> Void) {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&sparkline=true") else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1, userInfo: nil)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: -1, userInfo: nil)))
                return
            }

            do {
                let decodedResponse = try JSONDecoder().decode([CoinGeckoLogo].self, from: data)
                
                // Handle duplicate keys by using a dictionary initializer that ignores duplicates
                var logoDict = [String: CoinGeckoLogo]()
                for item in decodedResponse {
                    let key = item.symbol.uppercased()
                    if logoDict[key] == nil {
                        logoDict[key] = item
                    }
                }
                
                completion(.success(logoDict))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

}

/// Models for CoinGecko response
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
