import Foundation

class MarketViewModel: ObservableObject {
    @Published var cryptoData: [CryptoModel] = []
    
    func fetchCryptoData() {
        APIManager.shared.fetchCryptoData { result in
            DispatchQueue.main.async { [weak self] in
                switch result {
                case .success(let data):
                    // Dynamically assign chartData
                    self?.cryptoData = data.map { crypto in
                        var modifiedCrypto = crypto
                        modifiedCrypto.chartData = (1...7).map { _ in
                            Double.random(in: crypto.quote.USD.price * 0.9...crypto.quote.USD.price * 1.1)
                        }
                        return modifiedCrypto
                    }
                case .failure(let error):
                    print("Error fetching crypto data: \(error)")
                }
            }
        }
    }
}
