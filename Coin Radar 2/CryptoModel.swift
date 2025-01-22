import Foundation

struct CryptoModel: Identifiable, Codable {
    let id: Int
    let name: String
    let symbol: String
    let cmc_rank: Int
    var logo: String? // Add this to store the coin logo URL
    var chartData: [Double]? // Mock data for charts
    let quote: Quote
    
    struct Quote: Codable {
        let USD: USDQuote
    }
    
    struct USDQuote: Codable {
        let price: Double
        let market_cap: Double?
        let percent_change_1h: Double?
        let percent_change_24h: Double?
        let percent_change_7d: Double?
        
        func percentChange(for timeframe: String) -> Double? {
            switch timeframe {
            case "1h": return percent_change_1h
            case "24h": return percent_change_24h
            case "7d": return percent_change_7d
            default: return nil
            }
        }
    }
}
