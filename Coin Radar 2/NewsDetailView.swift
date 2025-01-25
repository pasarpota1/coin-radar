import SwiftUI

struct NewsDetailView: View {
    let news: NewsModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let imageUrl = news.image_url, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                            .scaledToFit()
                            .cornerRadius(10)
                    } placeholder: {
                        ProgressView()
                            .frame(height: 200)
                    }
                }

                Text(news.title)
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.leading)

                if let description = news.description {
                    Text(description)
                        .font(.body)
                        .lineSpacing(5)
                        .multilineTextAlignment(.leading)
                } else {
                    Text("No additional description available.")
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                }

                Text("Source: \(news.source_name)")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.gray)

                if let link = news.link, let url = URL(string: link) {
                    Button(action: {
                        UIApplication.shared.open(url)
                    }) {
                        Text("Read Full Article")
                            .bold()
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, maxHeight: 44)
                            .background(Color.blue)
                            .cornerRadius(10)
                            .padding(.top, 16)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
    }
}
