import SwiftUI

struct NewsRowView: View {
    let news: NewsModel
    @Environment(\.colorScheme) var colorScheme // Dark/Light mode
    @State private var isPressed = false // For press animation

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Thumbnail Image
            if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .clipped()
                        .cornerRadius(8)
                } placeholder: {
                    Color.gray.opacity(0.3)
                        .frame(width: 80, height: 80)
                        .cornerRadius(8)
                }
            } else {
                // Placeholder for missing image
                Color.gray.opacity(0.3)
                    .frame(width: 80, height: 80)
                    .cornerRadius(8)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                            .font(.system(size: 20))
                    )
            }

            // Text Content
            VStack(alignment: .leading, spacing: 4) {
                Text(news.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(2)

                Text(news.source_name)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)

                Text(formatDate(news.pubDate))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isPressed)
        .onTapGesture {
            isPressed.toggle()
        }
    }

    // Helper to format ISO 8601 date string into relative time (e.g., "6m ago")
    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = ISO8601DateFormatter()
        let currentDate = Date()

        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }

        let timeInterval = currentDate.timeIntervalSince(date)
        
        let seconds = Int(timeInterval)
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24

        if seconds < 60 {
            return "\(seconds)s ago"
        } else if minutes < 60 {
            return "\(minutes)m ago"
        } else if hours < 24 {
            return "\(hours)h ago"
        } else if days < 30 {
            return "\(days)d ago"
        } else {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d"
            return outputFormatter.string(from: date)
        }
    }
}

// Preview
struct NewsRowView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleNews = NewsModel(
            article_id: "12345",
            title: "Breaking News: Crypto Market Surges",
            link: "https://example.com",
            description: "The cryptocurrency market saw a massive increase...",
            pubDate: "2025-03-22T17:06:43Z",
            image_url: "https://example.com/image.png",
            source_name: "Crypto Daily",
            source_icon: "https://example.com/icon.png"
        )

        NewsRowView(news: sampleNews)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
