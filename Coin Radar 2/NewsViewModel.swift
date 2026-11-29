
import Foundation

class NewsViewModel: ObservableObject {
    @Published var newsData: [NewsModel] = []
    @Published var isLoading: Bool = false
    
    func fetchNews(category: String = "Top News") {
        isLoading = true  // Start loading
        var query = "cryptocurrency"
        
        // Adjust query based on category with slightly broader terms
        switch category {
        case "Crypto Policy":
            query += " policy regulation government law"
        case "Market Update":
            query += " market price trading trend"
        default:
            query += " bitcoin ethereum blockchain crypto"
        }
        
        // Add language parameter to fetch only English articles
        // Set NEWSDATA_API_KEY in the Xcode scheme (Edit Scheme > Run > Environment Variables).
        let newsKey = ProcessInfo.processInfo.environment["NEWSDATA_API_KEY"] ?? ""
        let urlString = "https://newsdata.io/api/1/news?apikey=\(newsKey)&q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "cryptocurrency")&language=en"
        
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            DispatchQueue.main.async {
                self.isLoading = false
            }
            return
        }

        print("Fetching articles for category: \(category), URL: \(urlString)")

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false  // Stop loading when done
            }

            if let error = error {
                print("Network Error: \(error.localizedDescription)")
                return
            }

            guard let data = data else {
                print("No data received from API")
                return
            }
            
            do {
                let decodedResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
                DispatchQueue.main.async {
                    if decodedResponse.results.isEmpty {
                        print("No news articles available for category: \(category)")
                    } else {
                        print("Fetched \(decodedResponse.results.count) articles for category: \(category)")
                        // Filter duplicates and sort by date
                        let filteredArticles = self.filterDuplicates(decodedResponse.results)
                        print("After duplicate filtering: \(filteredArticles.count) articles")
                        self.newsData = filteredArticles.sorted { $0.pubDate > $1.pubDate }
                        print("Final articles in newsData: \(self.newsData.count)")
                    }
                }
            } catch {
                print("Error decoding news: \(error)")
                if let dataString = String(data: data, encoding: .utf8) {
                    print("Raw API response: \(dataString)")
                }
            }
        }.resume()
    }
    
    // Filter out articles with similar titles, keeping the most recent one
    private func filterDuplicates(_ articles: [NewsModel]) -> [NewsModel] {
        var seenTitles: [String: NewsModel] = [:]
        let inputFormatter = ISO8601DateFormatter()
        
        for article in articles {
            let normalizedTitle = article.title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            
            // If we haven't seen this title or a similar one, add it
            if seenTitles.isEmpty {
                seenTitles[normalizedTitle] = article
                continue
            }
            
            var isDuplicate = false
            var existingKey: String?
            
            // Check for similarity with existing titles
            for (title, existingArticle) in seenTitles {
                let similarity = computeSimilarity(normalizedTitle, title)
                if similarity > 0.9 { // 90% similarity threshold
                    isDuplicate = true
                    existingKey = title
                    
                    // Compare dates to keep the most recent article
                    guard let currentDate = inputFormatter.date(from: article.pubDate),
                          let existingDate = inputFormatter.date(from: existingArticle.pubDate) else {
                        continue
                    }
                    
                    if currentDate > existingDate {
                        seenTitles[title] = article
                    }
                    break
                }
            }
            
            // If not a duplicate, add it to the dictionary
            if !isDuplicate {
                seenTitles[normalizedTitle] = article
            }
        }
        
        return Array(seenTitles.values)
    }
    
    // Compute similarity between two strings using Levenshtein distance
    private func computeSimilarity(_ s1: String, _ s2: String) -> Double {
        let levenshteinDistance = levenshtein(s1, s2)
        let maxLength = max(s1.count, s2.count)
        if maxLength == 0 { return 1.0 }
        return 1.0 - Double(levenshteinDistance) / Double(maxLength)
    }
    
    // Levenshtein distance implementation
    private func levenshtein(_ s1: String, _ s2: String) -> Int {
        let s1Array = Array(s1)
        let s2Array = Array(s2)
        let s1Length = s1Array.count
        let s2Length = s2Array.count
        
        // Create a matrix of size (s1Length + 1) x (s2Length + 1)
        var matrix = [[Int]](repeating: [Int](repeating: 0, count: s2Length + 1), count: s1Length + 1)
        
        // Initialize the first row and column
        for i in 0...s1Length {
            matrix[i][0] = i
        }
        for j in 0...s2Length {
            matrix[0][j] = j
        }
        
        // Fill the matrix
        for i in 1...s1Length {
            for j in 1...s2Length {
                if s1Array[i - 1] == s2Array[j - 1] {
                    matrix[i][j] = matrix[i - 1][j - 1]
                } else {
                    matrix[i][j] = min(
                        matrix[i - 1][j - 1] + 1, // substitution
                        min(matrix[i - 1][j] + 1, // insertion
                            matrix[i][j - 1] + 1) // deletion
                    )
                }
            }
        }
        
        return matrix[s1Length][s2Length]
    }
}

// Extension to ensure unique articles
extension Array where Element: Hashable {
    var unique: [Element] {
        var seen: Set<Element> = []
        return filter { seen.insert($0).inserted }
    }
}

