import SwiftUI

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Filter news for the newest article with an image
                    let filteredNews = viewModel.newsData
                        .unique
                        .filter { $0.image_url != nil }

                    // Display the newest article at the top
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

                                Text("Newest Article")
                                    .font(.headline)
                                    .foregroundColor(.red)
                                    .bold()

                                Text(newestArticle.title)
                                    .font(.title3)
                                    .foregroundColor(.black)
                                    .bold()
                                    .lineLimit(3)

                                Text("Source: \(newestArticle.source_name)")
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(UIColor.secondarySystemBackground))
                            )
                            .padding(.horizontal) // Ensure rounded corners are visible
                        }
                    }

                    // Display remaining articles
                    ForEach(filteredNews.dropFirst().prefix(5), id: \.article_id) { news in
                        NavigationLink(destination: NewsDetailView(news: news)) {
                            HStack(spacing: 16) {
                                // Article details on the left
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(news.source_name)
                                        .font(.caption)
                                        .bold()
                                        .foregroundColor(.gray)

                                    Text(news.title)
                                        .font(.footnote) // Adjusted font size to ensure full title fits
                                        .bold()
                                        .foregroundColor(.black)
                                        .lineLimit(3) // Ensures title fits within space
                                }

                                Spacer()

                                // Article image on the right
                                if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                                    AsyncImage(url: url) { image in
                                        image.resizable()
                                            .scaledToFill()
                                            .frame(width: 90, height: 90) // Increased image size
                                            .clipShape(RoundedRectangle(cornerRadius: 10)) // Rounded corners
                                    } placeholder: {
                                        ProgressView()
                                            .frame(width: 90, height: 90)
                                    }
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(UIColor.secondarySystemBackground))
                            )
                            .padding(.horizontal) // Ensure rounded corners are visible
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Crypto News")
            .onAppear {
                viewModel.fetchNews()
            }
        }
    }
}
