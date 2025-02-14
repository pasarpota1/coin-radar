import SwiftUI

struct NewsRowView: View {
    let news: NewsModel
    @Environment(\.colorScheme) var colorScheme // Detect Dark/Light mode

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // News Thumbnail
            if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .scaledToFit() // ✅ Fixes zoom issue
                        .frame(height: 150) // ✅ Ensures proper size
                        .cornerRadius(12)
                } placeholder: {
                    Color.gray
                        .frame(height: 150) // ✅ Matches size of actual image
                        .cornerRadius(12)
                }
            }

            // News Content
            VStack(alignment: .leading) {
                Text(news.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                Text(news.source_name)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(news.pubDate)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.yellow.opacity(1), // Brighter yellow
                            Color.orange.opacity(1), // Stronger orange
                            Color.yellow.opacity(1)  // Brighter yellow
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 4 // ✅ Increased width for better visibility
                )
                .background(Color(UIColor.systemBackground)) // ✅ Set background inside border
                .cornerRadius(12)
        )
        .shadow(color: Color.yellow.opacity(0.8), radius: 10, x: 0, y: 5) // ✅ Enhanced glow effect
        .padding(.horizontal, 12)
    }
}

// ✅ Updated Preview
struct NewsRowView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleNews = NewsModel(
            article_id: "12345",
            title: "Breaking News: Crypto Market Surges",
            link: "https://example.com",
            description: "The cryptocurrency market saw a massive increase...",
            pubDate: "2025-02-01",
            image_url: "https://example.com/image.png",
            source_name: "Crypto Daily",
            source_icon: "https://example.com/icon.png"
        )

        NewsRowView(news: sampleNews)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}


















/*
import SwiftUI

struct NewsRowView: View {
    let news: NewsModel

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // News Thumbnail
            if let imageURL = news.image_url, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .cornerRadius(8)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 80, height: 80)
                }
            }

            // News Content
            VStack(alignment: .leading) {
                Text(news.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                Text(news.source_name)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(news.pubDate)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// ✅ Updated Preview
struct NewsRowView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleNews = NewsModel(
            article_id: "12345",
            title: "Breaking News: Crypto Market Surges",
            link: "https://example.com",
            description: "The cryptocurrency market saw a massive increase...",
            pubDate: "2025-02-01",
            image_url: "https://example.com/image.png",
            source_name: "Crypto Daily",
            source_icon: "https://example.com/icon.png"
        )

        NewsRowView(news: sampleNews)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
*/
