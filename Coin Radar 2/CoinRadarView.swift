//
//  CoinRadarView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 2/4/25.
//


import SwiftUI
import Charts

struct CoinRadarView: View {
    @ObservedObject var viewModel = CoinRadarViewModel()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.filteredCoins, id: \.id) { coin in
                    HStack {
                        // Ensure correct URL formatting for logos
                        AsyncImage(url: URL(string: "https://raw.githubusercontent.com/spothq/cryptocurrency-icons/master/128/color/\(coin.symbol.lowercased()).png")) { image in
                            image.resizable()
                        } placeholder: {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())

                        VStack(alignment: .leading) {
                            Text(coin.name)
                                .font(.headline)
                            Text(coin.symbol)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("Liquidity: $\(String(format: "%.2f", coin.liquidity))")
                                .font(.footnote)
                            Text("FDV: $\(String(format: "%.2f", coin.fdv))")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 4)
 
            }
        }
            .navigationTitle("Coin Radar")
            .onAppear {
        viewModel.fetchHiddenGemCoins()
            }
        }
    }
}
                    


