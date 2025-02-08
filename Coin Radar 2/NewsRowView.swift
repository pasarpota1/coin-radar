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
