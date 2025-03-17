//
//  CryptoAPIManager.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import Foundation

class CryptoAPIManager {
    static let shared = CryptoAPIManager()
    private let baseURL = "https://api.coingecko.com/api/v3/simple/price"

    func fetchPrice(for symbol: String, completion: @escaping (Double?) -> Void) {
        let urlString = "\(baseURL)?ids=\(symbol)&vs_currencies=usd"
        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
               let priceData = json[symbol.lowercased()] as? [String: Double],
               let price = priceData["usd"] {
                completion(price)
            } else {
                completion(nil)
            }
        }.resume()
    }
}
