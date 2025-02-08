import Foundation

struct CryptoResponse: Decodable { // Changed to Decodable
    let data: [CryptoModel]
    let status: Status

    struct Status: Decodable {
        let timestamp: String
        let error_code: Int
        let error_message: String?
        
        
    }
}
