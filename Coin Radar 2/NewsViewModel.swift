import Foundation

class NewsViewModel: ObservableObject {
    @Published var newsData: [NewsModel] = []
    @Published var isLoading: Bool = false
    
    func fetchNews() {
        isLoading = true  // Start loading
        let urlString = "https://newsdata.io/api/1/news?apikey=REMOVED_NEWSDATA_KEY&q=cryptocurrency"
        
        guard let url = URL(string: urlString) else {
            isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false  // Stop loading when done
            }

            if let error = error {
                print("Network Error: \(error.localizedDescription)")
                return
            }

            guard let data = data else { return }
            do {
                let decodedResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
                DispatchQueue.main.async {
                    if decodedResponse.results.isEmpty {
                        print("No news articles available.")
                    } else {
                        self.newsData = decodedResponse.results.unique.sorted { $0.pubDate > $1.pubDate }
                    }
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
