import SwiftUI

struct CoinRadarView: View {
    @ObservedObject var viewModel = CoinRadarViewModel()
    
    var body: some View {
        NavigationView {
            List(viewModel.filteredCoins) { coin in
                HStack(spacing: 12) {
                    // Coin Logo
                    AsyncImage(url: URL(string: coin.image)) { image in
                        image.resizable()
                    } placeholder: {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(width: 50, height: 50) // Slightly larger image size
                    .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(coin.name)
                            .font(.headline)
                            .bold()
                        Text(coin.symbol.uppercased())
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Liquidity: $\(String(format: "%.2f", coin.liquidity))")
                            .font(.footnote)
                        Text("FDV: $\(String(format: "%.2f", coin.fdv))")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.vertical, 6)
            }
            .navigationTitle("Coin Radar")
            .onAppear {
                viewModel.fetchHiddenGemCoins()
            }
        }
    }
}
