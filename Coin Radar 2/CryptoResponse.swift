import Foundation

struct CryptoResponse: Codable {
    let data: [CryptoModel]
    let status: Status

    struct Status: Codable {
        let timestamp: String
        let error_code: Int
        let error_message: String?
    }
}
