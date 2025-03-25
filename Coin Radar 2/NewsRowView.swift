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
                        .frame(width: 110, height: 110)
                        .clipped()
                        .cornerRadius(12)
                } placeholder: {
                    Color.gray.opacity(0.3)
                        .frame(width: 110, height: 110)
                        .cornerRadius(12)
                }
            }

            // Text Content
            VStack(alignment: .leading, spacing: 6) {
                Text(news.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                Text(news.source_name)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(formatDate(news.pubDate))
                    .font(.footnote)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(UIColor.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue.opacity(0.9),
                                    Color.cyan.opacity(0.9),
                                    Color.blue.opacity(0.9)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
        )
        .shadow(color: Color.blue.opacity(0.3), radius: 6, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isPressed)
        .onTapGesture {
            isPressed.toggle()
        }
        .padding(.horizontal, 12)
    }

    // Helper to format ISO 8601 date string
    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = ISO8601DateFormatter()
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        }
        return dateString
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
/*
import SwiftUI

struct NewsRowView: View {
    let news: NewsModel
    @Environment(\.colorScheme) var colorScheme // Detect Dark/Light mode
    @State private var isPressed = false // State for hover effect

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
                    .font(.title) // Adjusted font size for consistency
                    .foregroundColor(.primary)
                    .lineLimit(2)

                Text(news.source_name)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(news.pubDate)
                    .font(.footnote) // Adjusted font size for consistency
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
                            Color.blue.opacity(1), // Brighter blue
                            Color.cyan.opacity(1), // Stronger cyan
                            Color.blue.opacity(1)  // Brighter blue
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 4 // ✅ Increased width for better visibility
                )
                .background(Color(UIColor.systemBackground)) // ✅ Set background inside border
                .cornerRadius(12)
        )
        .shadow(color: Color.blue.opacity(0.8), radius: 10, x: 0, y: 5) // ✅ Enhanced glow effect
        .padding(.horizontal, 12)
        .scaleEffect(isPressed ? 0.97 : 1.0) // Smooth hover effect
        .animation(.easeInOut(duration: 0.2), value: isPressed) // Animation for hover effect
        .onTapGesture {
            isPressed.toggle() // Toggle press state
        }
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
