import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack {
                headerView
                
                // Light/Dark Mode Toggle
                HStack {
                    Text("Theme:")
                        .font(.headline)
                        .foregroundColor(.gray)

                    Spacer()

                    Toggle(isOn: $isDarkMode) {
                        Text(isDarkMode ? "Dark Mode" : "Light Mode")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal)

                List(viewModel.sortedCryptoData.prefix(selectedTop).map { $0 }, id: \.id) { crypto in
                    CryptoRowView(crypto: crypto, selectedTimeframe: selectedTimeframe)
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Markets")
            .onAppear {
                viewModel.fetchCryptoData(timeframe: selectedTimeframe)
            }
        }
    }

    private var headerView: some View {
        HStack {
            Text("USD")
                .font(.headline)
                .foregroundColor(.gray)

            Spacer()

            // Dropdown for Top X
            Menu {
                ForEach([50, 100, 250, 500], id: \.self) { limit in
                    Button(action: {
                        selectedTop = limit
                        viewModel.updateTopLimit(limit)
                    }) {
                        Text("Top \(limit)")
                    }
                }
            } label: {
                Text("Top \(selectedTop) ▾")
                    .font(.headline)
                    .foregroundColor(.blue)
            }

            Spacer()

            // Dropdown for Timeframe
            Menu {
                ForEach(["1h", "24h", "7d"], id: \.self) { timeframe in
                    Button(action: {
                        selectedTimeframe = timeframe
                        viewModel.updateForTimeframe(timeframe)
                    }) {
                        Text("\(timeframe)")
                    }
                }
            } label: {
                Text("\(selectedTimeframe) ▾")
                    .font(.headline)
                    .foregroundColor(.blue)
            }

            Spacer()

            // Market Cap Button
            Button(action: {
                selectedMarketCapOrder.toggle()
                viewModel.toggleMarketCapOrder()
            }) {
                Text("Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")
                    .font(.headline)
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
    }
}
