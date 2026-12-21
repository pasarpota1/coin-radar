import Foundation

class APIManager {
    static let shared = APIManager()
    private let baseURL = "https://pro-api.coinmarketcap.com/v1/cryptocurrency/listings/latest"
    // Set CMC_API_KEY in the Xcode scheme (Edit Scheme > Run > Environment Variables).
    private let apiKey = ProcessInfo.processInfo.environment["CMC_API_KEY"] ?? ""
    

     
    /// Fetches cryptocurrency data from CoinMarketCap

    
    func fetchCryptoData(for timeframe: String = "24h", completion: @escaping (Result<[CryptoModel], Error>) -> Void) {
        guard !apiKey.isEmpty else {
            completion(.failure(NSError(domain: "CoinRadar.Configuration", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Set CMC_API_KEY in the local run scheme."])))
            return
        }
        guard let url = URL(string: "\(baseURL)?limit=5000") else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1, userInfo: nil)))
            return
        }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-CMC_PRO_API_KEY")
        URLSession.shared.dataTask(with: request) { data, response, error in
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

    /// Fetches CoinGecko logos and sparkline data
    func fetchCoinGeckoLogos(completion: @escaping (Result<[String: CoinGeckoLogo], Error>) -> Void) {
        let urls = [
            "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=1&sparkline=true",
            "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=2&sparkline=true"
        ]

        var allLogos: [CoinGeckoLogo] = []
        let group = DispatchGroup()

        for urlString in urls {
            guard let url = URL(string: urlString) else { continue }

            group.enter()
            URLSession.shared.dataTask(with: url) { data, response, error in
                defer { group.leave() }

                if let data = data {
                    do {
                        let logos = try JSONDecoder().decode([CoinGeckoLogo].self, from: data)
                        allLogos.append(contentsOf: logos)
                    } catch {
                        print("Error decoding CoinGecko data: \(error)")
                    }
                }
            }.resume()
        }

        group.notify(queue: .main) {
            var logoDict: [String: CoinGeckoLogo] = [:]

            for logo in allLogos {
                let key = logo.symbol.uppercased()
                if logoDict[key] == nil {
                    logoDict[key] = logo
                } else {
                    print("Duplicate found for key: \(key), skipping...")
                }
            }

            completion(.success(logoDict))
        }
    }
}
