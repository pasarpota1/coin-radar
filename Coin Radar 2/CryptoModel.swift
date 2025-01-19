import Foundation

struct CryptoModel: Codable, Identifiable {
    var id: String { symbol } // Assuming 'symbol' is unique
    let name: String
    let symbol: String
    let cmc_rank: Int
    let logo: String? // URL for the coin's icon
    var chartData: [Double]? // Changed from `let` to `var`
    let quote: Quote
    
    struct Quote: Codable {
        let USD: USDQuote
    }
    
    struct USDQuote: Codable {
        let price: Double
        let market_cap: Double?
        let percent_change_24h: Double?
    }
}
