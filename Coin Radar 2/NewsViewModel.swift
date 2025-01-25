import Foundation

class NewsViewModel: ObservableObject {
    @Published var newsData: [NewsModel] = []
    
    func fetchNews() {
        let urlString = "https://newsdata.io/api/1/news?apikey=REMOVED_NEWSDATA_KEY&q=cryptocurrency"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching news: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            do {
                let decodedResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
                DispatchQueue.main.async {
                    self.newsData = decodedResponse.results.unique
                }
            } catch {
                print("Error decoding news: \(error)")
            }
        }.resume()
    }
}

// Extension to ensure unique articles
extension Array where Element: Hashable {
    var unique: [Element] {
        var seen: Set<Element> = []
        return filter { seen.insert($0).inserted }
    }
}
