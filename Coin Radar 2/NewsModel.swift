import Foundation

struct NewsResponse: Decodable {
    let status: String
    let totalResults: Int
    let results: [NewsModel]
}

struct NewsModel: Identifiable, Decodable, Hashable {
    let article_id: String
    let title: String
    let link: String
    let description: String?
    let pubDate: String
    let image_url: String?
    let source_name: String
    let source_icon: String?
  
    var id: String { article_id } // Ensures `id` matches `article_id`
    
    // Hashable conformance to compare NewsModel by `article_id`
    func hash(into hasher: inout Hasher) {
        hasher.combine(article_id)
    }

    // Equality check for Hashable
    static func == (lhs: NewsModel, rhs: NewsModel) -> Bool {
        lhs.article_id == rhs.article_id
    }

    var safeImageURL: String {
        return image_url ?? "https://example.com/default-news-image.png"
    }

    var safeSourceIcon: String {
        return source_icon ?? "https://example.com/default-source-icon.png"
    }
    
    enum CodingKeys: String, CodingKey {
        case article_id, title, link, description, pubDate, image_url, source_name, source_icon
    }
}
