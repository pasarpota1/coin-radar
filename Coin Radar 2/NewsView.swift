import SwiftUI

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    
    var body: some View {
        NavigationView {
            List(viewModel.newsData, id: \.article_id) { news in
                VStack(alignment: .leading) {
                    Text(news.title)
                        .font(.headline)
                    
                    if let description = news.description {
                        Text(description)
                            .font(.subheadline)
                    }
                    
                    Text("Source: \(news.source_name)")
                        .font(.footnote)
                    
                    if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { image in
                            image.resizable()
                                .scaledToFill()
                                .frame(height: 150)
                                .clipped()
                        } placeholder: {
                            ProgressView()
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            .navigationTitle("News")
            .onAppear {
                viewModel.fetchNews()
            }
        }
    }
}
