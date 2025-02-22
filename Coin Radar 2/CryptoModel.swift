import Foundation

struct CryptoModel: Identifiable, Decodable {
    let id: Int
    let cmc_rank: Int
    let symbol: String
    let name: String
    var logo: String?
    var chartData: [Double]?
    let quote: Quote
    let circulating_supply: Double?
    let total_supply: Double?
    let max_supply: Double?

    struct Quote: Decodable {
        struct USD: Decodable {
            let market_cap: Double?
            let fully_diluted_market_cap: Double? // ✅ Added previously
            let price: Double?
            let percent_change_1h: Double?
            let percent_change_24h: Double?
            let percent_change_7d: Double?
            let percent_change_30d: Double? // ✅ Add this
            let percent_change_60d: Double? // ✅ Add this
            let volume_24h: Double?

            func percentChange(for timeframe: String) -> Double? {
                switch timeframe {
                case "1h": return percent_change_1h
                case "24h": return percent_change_24h
                case "7d": return percent_change_7d
                case "30d": return percent_change_30d
                case "60d": return percent_change_60d
                default: return nil
                }
            }
        }
        let USD: USD
    }
}
