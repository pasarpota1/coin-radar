import Foundation

struct NewsResponse: Decodable {
    let status: String
    let totalResults: Int
    let results: [NewsModel]
}

struct NewsModel: Decodable {
    let article_id: String
    let title: String
    let link: String
    let description: String?
    let pubDate: String
    let image_url: String?
    let source_name: String
    let source_icon: String?
}
