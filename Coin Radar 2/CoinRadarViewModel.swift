
import Foundation
import Combine

class CoinRadarViewModel: ObservableObject {
    @Published var filteredCoins: [Coin] = []
    private var cancellables = Set<AnyCancellable>()
    
    private let baseURL = "https://api.dexscreener.com/latest/dex/search?q="
    
    // Different Queries to Fetch More Coins
    private let queryURLs = [
        "raydium+solana",
        "solana",
        "raydium+fdv",
        "raydium+solana&fdv=<1000000",
        "raydium+solana&fdv=>1000000",
        "raydium+solana&age=<30",
        "raydium+solana&age=>30"
    ]
    
    func fetchHiddenGemCoins() {
        var allCoins: Set<Coin> = [] // Using Set to remove duplicates
        let dispatchGroup = DispatchGroup()
        
        for query in queryURLs {
            let apiURL = baseURL + query
            guard let url = URL(string: apiURL) else {
                print("❌ Invalid URL: \(apiURL)")
                continue
            }
            
            dispatchGroup.enter()
            
            URLSession.shared.dataTask(with: url) { data, response, error in
                defer { dispatchGroup.leave() }
                
                if let error = error {
                    print("❌ Network Error for \(query): \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    print("❌ No Data Received for \(query)")
                    return
                }
                
                do {
                    let decodedResponse = try JSONDecoder().decode(CoinResponse.self, from: data)
                    print("✅ \(query) fetched \(decodedResponse.pairs.count) coins")
                    allCoins.formUnion(decodedResponse.pairs) // Use Set to avoid duplicates
                } catch {
                    print("❌ Decoding Error for \(query): \(error)")
                }
            }.resume()
        }
        
        dispatchGroup.notify(queue: .main) {
            print("✅ Total Coins Before Filtering: \(allCoins.count)")
            self.filteredCoins = allCoins.filter { self.isHiddenGem($0) }
            print("✅ Fetched \(self.filteredCoins.count) Hidden Gems")
        }
    }
    
    private func isHiddenGem(_ coin: Coin) -> Bool {
        return (coin.liquidity >= 1000 && coin.liquidity <= 2000000) &&
               (coin.fdv >= 100000 && coin.fdv <= 5000000) &&
               (coin.oneHourVolume >= 5000 || coin.twentyFourHourVolume >= 500000)
    }
}

struct CoinResponse: Codable {
    let pairs: [Coin]
}

struct Coin: Identifiable, Codable, Hashable {
    let id: UUID = UUID()
    let pairAddress: String
    let name: String
    let symbol: String
    let liquidity: Double
    let fdv: Double
    let oneHourVolume: Double
    let twentyFourHourVolume: Double

    enum CodingKeys: String, CodingKey {
        case pairAddress
        case baseToken
        case liquidity
        case fdv
        case volume
    }

    enum BaseTokenKeys: String, CodingKey {
        case name
        case symbol
    }

    enum LiquidityKeys: String, CodingKey {
        case usd
    }

    enum VolumeKeys: String, CodingKey {
        case oneHourVolume = "h1"
        case twentyFourHourVolume = "h24"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        pairAddress = try container.decode(String.self, forKey: .pairAddress)

        let baseTokenContainer = try container.nestedContainer(keyedBy: BaseTokenKeys.self, forKey: .baseToken)
        name = try baseTokenContainer.decode(String.self, forKey: .name)
        symbol = try baseTokenContainer.decode(String.self, forKey: .symbol)

        let liquidityContainer = try container.nestedContainer(keyedBy: LiquidityKeys.self, forKey: .liquidity)
        liquidity = try liquidityContainer.decodeIfPresent(Double.self, forKey: .usd) ?? 0.0

        fdv = try container.decodeIfPresent(Double.self, forKey: .fdv) ?? 0.0

        let volumeContainer = try container.nestedContainer(keyedBy: VolumeKeys.self, forKey: .volume)
        oneHourVolume = try volumeContainer.decodeIfPresent(Double.self, forKey: .oneHourVolume) ?? 0.0
        twentyFourHourVolume = try volumeContainer.decodeIfPresent(Double.self, forKey: .twentyFourHourVolume) ?? 0.0
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(pairAddress, forKey: .pairAddress)

        var baseTokenContainer = container.nestedContainer(keyedBy: BaseTokenKeys.self, forKey: .baseToken)
        try baseTokenContainer.encode(name, forKey: .name)
        try baseTokenContainer.encode(symbol, forKey: .symbol)

        var liquidityContainer = container.nestedContainer(keyedBy: LiquidityKeys.self, forKey: .liquidity)
        try liquidityContainer.encode(liquidity, forKey: .usd)

        try container.encode(fdv, forKey: .fdv)

        var volumeContainer = container.nestedContainer(keyedBy: VolumeKeys.self, forKey: .volume)
        try volumeContainer.encode(oneHourVolume, forKey: .oneHourVolume)
        try volumeContainer.encode(twentyFourHourVolume, forKey: .twentyFourHourVolume)
    }

    // Hashable to allow using Set for duplicate removal
    func hash(into hasher: inout Hasher) {
        hasher.combine(pairAddress)
    }
    
    static func == (lhs: Coin, rhs: Coin) -> Bool {
        return lhs.pairAddress == rhs.pairAddress
    }
}





























/* import Foundation
import Combine

class CoinRadarViewModel: ObservableObject {
    @Published var filteredCoins: [Coin] = []
    private var cancellables = Set<AnyCancellable>()
    
    private let baseURL = "https://api.dexscreener.com/latest/dex/search?q="
    
    // Different Queries to Fetch More Coins
    private let queryURLs = [
        "raydium+solana",
        "solana",
        "raydium+fdv",
        "raydium+solana&fdv=<1000000",
        "raydium+solana&fdv=>1000000",
        "raydium+solana&age=<30",
        "raydium+solana&age=>30"
    ]
    
    func fetchHiddenGemCoins() {
        var allCoins: [Coin] = []
        let dispatchGroup = DispatchGroup()
        
        for query in queryURLs {
            let apiURL = baseURL + query
            guard let url = URL(string: apiURL) else {
                print("❌ Invalid URL: \(apiURL)")
                continue
            }
            
            dispatchGroup.enter()
            
            URLSession.shared.dataTask(with: url) { data, response, error in
                defer { dispatchGroup.leave() }
                
                if let error = error {
                    print("❌ Network Error for \(query): \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    print("❌ No Data Received for \(query)")
                    return
                }
                
                do {
                    let decodedResponse = try JSONDecoder().decode(CoinResponse.self, from: data)
                    print("✅ \(query) fetched \(decodedResponse.pairs.count) coins")
                    allCoins.append(contentsOf: decodedResponse.pairs)
                } catch {
                    print("❌ Decoding Error for \(query): \(error)")
                }
            }.resume()
        }
        
        dispatchGroup.notify(queue: .main) {
            print("✅ Total Coins Before Filtering: \(allCoins.count)")
            self.filteredCoins = allCoins.filter { self.isHiddenGem($0) }
            print("✅ Fetched \(self.filteredCoins.count) Hidden Gems")
        }
    }
    
    private func isHiddenGem(_ coin: Coin) -> Bool {
        return (coin.liquidity >= 1000 && coin.liquidity <= 2000000) &&
               (coin.fdv >= 100000 && coin.fdv <= 5000000) &&
               (coin.oneHourVolume >= 5000 || coin.twentyFourHourVolume >= 500000)
    }
}

struct CoinResponse: Codable {
    let pairs: [Coin]
}

struct Coin: Identifiable, Codable {
    let id: UUID = UUID()
    let pairAddress: String
    let name: String
    let symbol: String
    let liquidity: Double
    let fdv: Double
    let oneHourVolume: Double
    let twentyFourHourVolume: Double

    enum CodingKeys: String, CodingKey {
        case id
        case pairAddress
        case baseToken
        case liquidity
        case fdv
        case volume
    }

    enum BaseTokenKeys: String, CodingKey {
        case name
        case symbol
    }

    enum LiquidityKeys: String, CodingKey {
        case usd
    }

    enum VolumeKeys: String, CodingKey {
        case oneHourVolume = "h1"
        case twentyFourHourVolume = "h24"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        pairAddress = try container.decode(String.self, forKey: .pairAddress)

        let baseTokenContainer = try container.nestedContainer(keyedBy: BaseTokenKeys.self, forKey: .baseToken)
        name = try baseTokenContainer.decode(String.self, forKey: .name)
        symbol = try baseTokenContainer.decode(String.self, forKey: .symbol)

        let liquidityContainer = try container.nestedContainer(keyedBy: LiquidityKeys.self, forKey: .liquidity)
        liquidity = try liquidityContainer.decodeIfPresent(Double.self, forKey: .usd) ?? 0.0

        fdv = try container.decodeIfPresent(Double.self, forKey: .fdv) ?? 0.0

        let volumeContainer = try container.nestedContainer(keyedBy: VolumeKeys.self, forKey: .volume)
        oneHourVolume = try volumeContainer.decodeIfPresent(Double.self, forKey: .oneHourVolume) ?? 0.0
        twentyFourHourVolume = try volumeContainer.decodeIfPresent(Double.self, forKey: .twentyFourHourVolume) ?? 0.0
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        // Encode UUID as a String (Fix for Encodable)
        try container.encode(id.uuidString, forKey: .id)
        
        try container.encode(pairAddress, forKey: .pairAddress)

        var baseTokenContainer = container.nestedContainer(keyedBy: BaseTokenKeys.self, forKey: .baseToken)
        try baseTokenContainer.encode(name, forKey: .name)
        try baseTokenContainer.encode(symbol, forKey: .symbol)

        var liquidityContainer = container.nestedContainer(keyedBy: LiquidityKeys.self, forKey: .liquidity)
        try liquidityContainer.encode(liquidity, forKey: .usd)

        try container.encode(fdv, forKey: .fdv)

        var volumeContainer = container.nestedContainer(keyedBy: VolumeKeys.self, forKey: .volume)
        try volumeContainer.encode(oneHourVolume, forKey: .oneHourVolume)
        try volumeContainer.encode(twentyFourHourVolume, forKey: .twentyFourHourVolume)
    }
}
*/
