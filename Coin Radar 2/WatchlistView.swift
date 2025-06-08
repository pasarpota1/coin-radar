//
//  WatchlistView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/29/25.
//
//
//  WatchlistView.swift
//  Coin Radar 2
//
//  Created by Grok on 3/29/25.
//

import SwiftUI

struct WatchlistView: View {
    @StateObject private var viewModel = WatchlistViewModel()
    @State private var selectedCrypto: String = "BTC"
    @Environment(\.colorScheme) var colorScheme

    let availableCryptos = ["BTC", "ETH", "USDT", "XRP", "BNB", "SOL", "USDC"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 2) {
                    Text("Watchlist")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    Text("Track your favorite coins")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(UIColor.systemBackground))

                // Add Coin Form
                VStack(spacing: 8) {
                    HStack {
                        Picker("Select Crypto", selection: $selectedCrypto) {
                            ForEach(availableCryptos, id: \.self) { crypto in
                                Text(crypto).tag(crypto)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())

                        Button(action: addToWatchlist) {
                            Text("Add to Watchlist")
                                .bold()
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(8)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))

                // Watchlist
                List {
                    if viewModel.watchlist.isEmpty {
                        Text("Your watchlist is empty. Add some coins above!")
                            .foregroundColor(.gray)
                            .padding()
                            .multilineTextAlignment(.center)
                    } else {
                        ForEach(viewModel.watchlist) { asset in
                            NavigationLink(destination: CoinDetailView(crypto: dummyCryptoModel(for: asset))) {
                                WatchlistRowView(asset: asset, logos: viewModel.logos)
                            }
                        }
                        .onDelete(perform: viewModel.removeFromWatchlist)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    EmptyView()
                }
            }
        }
    }

    private func addToWatchlist() {
        viewModel.addToWatchlist(symbol: selectedCrypto)
    }

    // Temporary function to create a CryptoModel for CoinDetailView
    private func dummyCryptoModel(for asset: WatchlistAsset) -> CryptoModel {
        return CryptoModel(
            id: Int(asset.id.uuidString.hashValue),
            cmc_rank: 0,
            symbol: asset.cryptoSymbol,
            name: asset.cryptoSymbol,
            logo: viewModel.logos[asset.cryptoSymbol.uppercased()],
            chartData: nil,
            quote: CryptoModel.Quote(
                USD: CryptoModel.Quote.USD(
                    market_cap: asset.marketCap,
                    fully_diluted_market_cap: nil,
                    price: asset.currentPrice,
                    percent_change_1h: nil,
                    percent_change_24h: asset.percentChange24h,
                    percent_change_7d: nil,
                    percent_change_30d: nil,
                    percent_change_60d: nil,
                    volume_24h: nil
                )
            ),
            circulating_supply: nil,
            total_supply: nil,
            max_supply: nil
        )
    }
}
