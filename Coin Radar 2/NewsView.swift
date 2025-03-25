import SwiftUI
import Foundation

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @State private var selectedCategory: String = "Top News"

    let categories = ["Top News", "Crypto Policy", "Market Update"]

    // Get the current date in "MMMM d" format (e.g., "January 24")
    private var currentDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d"
        return formatter.string(from: Date())
    }

    // Computed property for filtered news
    private var filteredNews: [NewsModel] {
        viewModel.newsData.unique
    }

    // Computed property for smaller articles (excluding the featured article if possible)
    private var smallerArticles: [NewsModel] {
        let dropped = filteredNews.dropFirst()
        return dropped.isEmpty ? filteredNews : Array(dropped) // Convert ArraySlice to Array
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header (Title + Date)
                VStack(alignment: .leading, spacing: 2) {
                    Text("News")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    Text(currentDate)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(UIColor.systemBackground))

                // Category Filters and Dark Mode Toggle
                VStack(alignment: .leading, spacing: 8) {
                    // Category Filters
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                                viewModel.fetchNews(category: selectedCategory)
                            }) {
                                Text(category.uppercased())
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(selectedCategory == category ? Color.cyan : .gray)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(selectedCategory == category ? Color.cyan.opacity(0.1) : Color.clear)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        Spacer()
                        // Dark Mode Toggle
                        Toggle("", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: .cyan))
                            .frame(width: 40, height: 20)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(UIColor.systemBackground))

                // News List
                NewsListView(filteredNews: filteredNews, smallerArticles: smallerArticles)
                    .onAppear {
                        viewModel.fetchNews(category: selectedCategory)
                    }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    EmptyView()
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

// Extracted List view to reduce complexity in the main body
struct NewsListView: View {
    let filteredNews: [NewsModel]
    let smallerArticles: [NewsModel]

    var body: some View {
        List {
            // Featured Article Section
            if let topArticle = filteredNews.first {
                Section {
                    NavigationLink(destination: NewsDetailView(news: topArticle)) {
                        NewsHighlightView(news: topArticle)
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
                }
            }

            // Smaller Articles Section
            if filteredNews.isEmpty {
                Text("No articles available. Try a different category or check your internet connection.")
                    .foregroundColor(.gray)
                    .padding()
                    .multilineTextAlignment(.center)
            } else {
                ForEach(smallerArticles, id: \.article_id) { article in
                    NavigationLink(destination: NewsDetailView(news: article)) {
                        NewsRowView(news: article)
                    }
                    .listRowSeparatorTint(Color.cyan.opacity(0.2))
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }
            }
        }
        .listStyle(PlainListStyle())
    }
}

// Featured article (top of list)
struct NewsHighlightView: View {
    let news: NewsModel
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Image
            if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                } placeholder: {
                    ProgressView()
                        .frame(height: 200)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(12)
                }
            } else {
                // Placeholder for missing image
                Color.gray.opacity(0.3)
                    .frame(height: 200)
                    .cornerRadius(12)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                            .font(.system(size: 40))
                    )
            }

            // Overlay with Title and Source
            VStack(alignment: .leading, spacing: 4) {
                Text(news.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(3)
                Text(news.source_name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.black.opacity(0.6), Color.black.opacity(0.2)]),
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
            .cornerRadius(12)
        }
    }
}

struct NewsView_Previews: PreviewProvider {
    static var previews: some View {
        NewsView()
    }
}
