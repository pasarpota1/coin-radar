import Foundation

class APIManager {
    static let shared = APIManager()
    private let baseURL = "https://pro-api.coinmarketcap.com/v1/cryptocurrency/listings/latest"
    private let apiKey = "REMOVED_CMC_KEY"

    func fetchCryptoData(completion: @escaping (Result<[CryptoModel], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)?CMC_PRO_API_KEY=\(apiKey)&limit=50") else {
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
}
