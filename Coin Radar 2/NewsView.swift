import SwiftUI

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @Environment(\.colorScheme) var colorScheme // Detect Dark/Light mode
    @State private var selectedCategory: String? // Added state for selected category

    var body: some View {
        VStack {
            // Title
            Text("News")
                .font(.largeTitle)
                .bold()
                .padding()

            // Scrollable filter buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(["Top News", "Crypto Policy", "Market Updates"], id: \.self) { category in
                        Button(action: {
                            selectedCategory = category
                        }) {
                            Text(category)
                                .padding()
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.blue, lineWidth: 2)
                                )
                        }
                    }
                }
                .padding()
            }

            ScrollView {
                VStack(spacing: 10) {
                    let filteredNews = viewModel.newsData
                        .unique
                        .filter { $0.image_url != nil }

                    // Display the newest article prominently
                    if let newestArticle = filteredNews.first {
                        NavigationLink(destination: NewsDetailView(news: newestArticle)) {
                            VStack(alignment: .leading, spacing: 8) {
                                if let imageUrl = newestArticle.image_url, let url = URL(string: imageUrl) {
                                    AsyncImage(url: url) { image in
                                        image.resizable()
                                            .scaledToFill()
                                            .frame(height: 200)
                                            .clipped()
                                            .cornerRadius(12)
                                    } placeholder: {
                                        ProgressView()
                                            .frame(height: 200)
                                    }
                                }

                                Text(newestArticle.title)
                                    .font(.title3)
                                    .bold()
                                    .foregroundColor(.primary)
                                    .lineLimit(3)

                                Text("Source: \(newestArticle.source_name)")
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(UIColor.secondarySystemBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color.yellow.opacity(1),
                                                        Color.orange.opacity(1),
                                                        Color.yellow.opacity(1)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 4
                                            )
                                    )
                                    .shadow(color: Color.yellow.opacity(0.6), radius: 8, x: 0, y: 4)
                            )
                            .padding(.horizontal)
                        }
                    }

                    // List remaining articles
                    ForEach(filteredNews.dropFirst().prefix(5), id: \.article_id) { news in
                        NavigationLink(destination: NewsDetailView(news: news)) {
                            HStack(spacing: 16) {
                                // Article details on the left
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(news.source_name)
                                        .font(.caption)
                                        .bold()
                                        .foregroundColor(.secondary)

                                    Text(news.title)
                                        .font(.footnote)
                                        .bold()
                                        .foregroundColor(.primary)
                                        .lineLimit(3)
                                }

                                Spacer()

                                // Article image on the right
                                if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                                    AsyncImage(url: url) { image in
                                        image.resizable()
                                            .scaledToFill()
                                            .frame(width: 90, height: 90)
                                            .clipped()
                                            .cornerRadius(10)
                                    } placeholder: {
                                        ProgressView()
                                            .frame(width: 90, height: 90)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(UIColor.secondarySystemBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color.yellow.opacity(1),
                                                        Color.orange.opacity(1),
                                                        Color.yellow.opacity(1)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.5
                                            )
                                    )
                                    .shadow(color: Color.yellow.opacity(0.6), radius: 8, x: 0, y: 4)
                            )
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.top)
            }
            .onAppear {
                viewModel.fetchNews()
            }
        }
        .preferredColorScheme(colorScheme == .dark ? .dark : .light)
    }
}

struct NewsView_Previews: PreviewProvider {
    static var previews: some View {
        NewsView()
    }
}
