import SwiftUI
import Foundation

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @State private var selectedCategory: String = "Top News"

    let categories = ["Top News", "Crypto Policy", "Market Update"]

    var body: some View {
        NavigationView {
            VStack(spacing: 8) {
                // Title
                Text("News")
                    .font(.largeTitle.bold())
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                    .shadow(color: .cyan.opacity(0.3), radius: 2, x: 0, y: 0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                    .padding(.leading, 16)
                    .background(Color(UIColor.systemBackground))
                    .padding(.bottom, 4)

                // Filters and Dark Mode Toggle
                VStack(spacing: 6) {
                    // Category Filters Styled Like MarketView
                    HStack(spacing: 12) {
                        ForEach(categories, id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                Text(category)
                                    .font(.caption2.bold())
                                    .foregroundColor(selectedCategory == category ? .white : .gray)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.blue.opacity(0.2))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(selectedCategory == category ? Color.cyan : Color.gray, lineWidth: 0.5)
                                            )
                                    )
                                    .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }

                    // Dark Mode Toggle
                    HStack {
                        Text("Dark Mode")
                            .font(.caption2.bold())
                            .foregroundColor(colorScheme == .dark ? .gray : .secondary)

                        Spacer()

                        Toggle("", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: .blue))
                            .frame(width: 50, height: 28)
                    }
                    .padding(.horizontal, 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .background(Color(UIColor.systemBackground))

                // News List
                List {
                    let filteredNews = viewModel.newsData
                        .unique
                        .filter { $0.image_url != nil }

                    if let topArticle = filteredNews.first {
                        Section {
                            NavigationLink(destination: NewsDetailView(news: topArticle)) {
                                NewsHighlightView(news: topArticle)
                            }
                            .listRowSeparator(.hidden)
                        }
                    }

                    ForEach(filteredNews.dropFirst().prefix(50), id: \.article_id) { article in
                        NavigationLink(destination: NewsDetailView(news: article)) {
                            NewsRowView(news: article)
                        }
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(PlainListStyle())
                .onAppear {
                    viewModel.fetchNews()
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

// Reuse for featured article (top of list)
// Reuse for featured article (top of list)
struct NewsHighlightView: View {
    let news: NewsModel
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .scaledToFill()
                        .frame(height: 160) // Shorter height
                        .clipped()
                        .cornerRadius(12)
                } placeholder: {
                    ProgressView()
                        .frame(height: 160)
                }
            }

            Text(news.title)
                .font(.title3.bold())
                .foregroundColor(.primary)
                .lineLimit(3)

            Text("Source: \(news.source_name)")
                .font(.subheadline.bold())
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.cyan, Color.blue]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                )
                .shadow(color: Color.cyan.opacity(0.4), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 12)
    }
}

struct NewsView_Previews: PreviewProvider {
    static var previews: some View {
        NewsView()
    }
}
/*
 import SwiftUI
 import Foundation

 struct NewsView: View {
     @StateObject private var viewModel = NewsViewModel()
     @Environment(\.colorScheme) var colorScheme
     @AppStorage("isDarkMode") private var isDarkMode: Bool = false
     @State private var selectedCategory: String = "Top News"

     let categories = ["Top News", "Crypto Policy", "Market Update"]

     var body: some View {
         NavigationView {
             VStack(spacing: 8) {
                 // Title
                 Text("News")
                     .font(.largeTitle.bold())
                     .foregroundColor(colorScheme == .dark ? .white : .black)
                     .shadow(color: .cyan.opacity(0.3), radius: 2, x: 0, y: 0)
                     .frame(maxWidth: .infinity, alignment: .leading)
                     .padding(.vertical, 12)
                     .padding(.leading, 16)
                     .background(Color(UIColor.systemBackground))
                     .padding(.bottom, 4)

                 // Filters and Dark Mode Toggle
                 VStack(spacing: 6) {
                     // Category Filters Styled Like MarketView
                     HStack(spacing: 12) {
                         ForEach(categories, id: \.self) { category in
                             Button(action: {
                                 selectedCategory = category
                             }) {
                                 Text(category)
                                     .font(.caption2.bold())
                                     .foregroundColor(selectedCategory == category ? .white : .gray)
                                     .padding(.horizontal, 14)
                                     .padding(.vertical, 12)
                                     .background(
                                         RoundedRectangle(cornerRadius: 12)
                                             .fill(Color.blue.opacity(0.2))
                                             .overlay(
                                                 RoundedRectangle(cornerRadius: 12)
                                                     .stroke(selectedCategory == category ? Color.cyan : Color.gray, lineWidth: 0.5)
                                             )
                                     )
                                     .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)
                             }
                             .buttonStyle(PlainButtonStyle())
                         }
                     }

                     // Dark Mode Toggle
                     HStack {
                         Text("Dark Mode")
                             .font(.caption2.bold())
                             .foregroundColor(colorScheme == .dark ? .gray : .secondary)

                         Spacer()

                         Toggle("", isOn: $isDarkMode)
                             .toggleStyle(SwitchToggleStyle(tint: .blue))
                             .frame(width: 50, height: 28)
                     }
                     .padding(.horizontal, 8)
                 }
                 .padding(.horizontal, 16)
                 .padding(.top, 4)
                 .background(Color(UIColor.systemBackground))

                 // News List
                 List {
                     let filteredNews = viewModel.newsData
                         .unique
                         .filter { $0.image_url != nil }

                     if let topArticle = filteredNews.first {
                         Section {
                             NavigationLink(destination: NewsDetailView(news: topArticle)) {
                                 NewsHighlightView(news: topArticle)
                             }
                             .listRowSeparator(.hidden)
                         }
                     }

                     ForEach(filteredNews.dropFirst().prefix(50), id: \.article_id) { article in
                         NavigationLink(destination: NewsDetailView(news: article)) {
                             NewsRowView(news: article)
                         }
                         .listRowSeparator(.hidden)
                     }
                 }
                 .listStyle(PlainListStyle())
                 .onAppear {
                     viewModel.fetchNews()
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

 // Reuse for featured article (top of list)
 struct NewsHighlightView: View {
     let news: NewsModel

     var body: some View {
         VStack(alignment: .leading, spacing: 8) {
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
                 }
             }

             Text(news.title)
                 .font(.title3.bold())
                 .foregroundColor(.primary)
                 .lineLimit(3)

             Text("Source: \(news.source_name)")
                 .font(.subheadline.bold())
                 .foregroundColor(.secondary)
         }
         .padding()
         .background(
             RoundedRectangle(cornerRadius: 12)
                 .fill(Color(UIColor.secondarySystemBackground))
                 .shadow(color: Color.yellow.opacity(0.6), radius: 8, x: 0, y: 4)
         )
         .padding(.horizontal)
     }
 }

 struct NewsView_Previews: PreviewProvider {
     static var previews: some View {
         NewsView()
     }
 }
 } */
