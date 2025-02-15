import Foundation

struct CryptoModel: Identifiable, Decodable {
    let id: Int // Ensure this matches the ID field from your API
    let cmc_rank: Int // Add this property for ranking
    let symbol: String
    let name: String
    var logo: String? // Coin logo URL
    var chartData: [Double]? // Chart data for sparkline
    let quote: Quote
    let circulating_supply: Double?  // ✅ Add this property
    let total_supply: Double?
    let max_supply: Double?

    struct Quote: Decodable {
        struct USD: Decodable {
            let market_cap: Double?
            let price: Double?
            let percent_change_1h: Double?
            let percent_change_24h: Double?
            let percent_change_7d: Double?
            let volume_24h: Double?

            func percentChange(for timeframe: String) -> Double? {
                switch timeframe {
                case "1h": return percent_change_1h
                case "24h": return percent_change_24h
                case "7d": return percent_change_7d
                default: return nil
                }
            }
        }
        let USD: USD
    }
}
