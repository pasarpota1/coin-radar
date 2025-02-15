import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 10) {
                // Top Menu: Top 50, Market Cap, USD, 24h
                HStack {
                    // Top 50 Dropdown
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
                    }

                    Spacer()

                    // USD Label (Now Consistent)
                    Text("USD")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))

                    Spacer()

                    // Timeframe Dropdown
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 5)

                // Dark Mode Toggle
                HStack {
                    Text("Dark Mode")
                        .font(.headline)
                        .bold()
                        .foregroundColor(Color.gray)

                    Spacer()

                    Toggle(isOn: $isDarkMode) {}
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal, 16)

                // List of Cryptos (Clickable)
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
                    NavigationLink(destination: CoinDetailView(crypto: crypto)) {
                        CryptoRowView(crypto: crypto, selectedTimeframe: selectedTimeframe)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Markets")
            .onAppear {
                viewModel.fetchCryptoData(timeframe: selectedTimeframe)
            }
        }
    }
}












/*
import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 10) {
                // Top Menu: Top 50, Market Cap, USD, 24h
                HStack {
                    // Top 50 Dropdown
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
                    }

                    Spacer()

                    // USD Label (Now Consistent)
                    Text("USD")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))

                    Spacer()

                    // Timeframe Dropdown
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.2)))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 5)

                // Dark Mode Toggle
                HStack {
                    Text("Dark Mode")
                        .font(.headline)
                        .bold()
                        .foregroundColor(Color.gray)

                    Spacer()

                    Toggle(isOn: $isDarkMode) {}
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal, 16)

                // List of Cryptos
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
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
}

*/






















/*
import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 10) {
                // USD in Fixed Circle Location (Cyan/Neon Blue)
                // Top Menu: Top 50, Market Cap, 24h
                // Top Menu: Top 50, Market Cap (Shifted Left), USD, 24h (Properly Aligned)
                // Top Menu: Top 50, Market Cap (Shifted Left), USD (Matching Color), 24h (Properly Aligned)
                HStack {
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
                            .foregroundColor(.blue) // ✅ Matches the other buttons
                    }

                    Spacer(minLength: 15) // ✅ Moves "Market Cap" left slightly

                    Button(action: {
                        selectedMarketCapOrder.toggle()
                        viewModel.toggleMarketCapOrder()
                    }) {
                        Text("Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")
                            .font(.headline)
                            .foregroundColor(.blue) // ✅ Matches the rest
                    }

                    Spacer(minLength: 15) // ✅ Adds spacing before "USD"

                    Text("USD") // ✅ Now matches the others in color
                        .font(.headline)
                        .foregroundColor(.blue) // ✅ No longer cyan, now uniform

                    Spacer(minLength: 15) // ✅ Adds spacing before "24h"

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
                            .foregroundColor(.blue) // ✅ Matches everything else
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 5)

                // Dark Mode Toggle (Neon Green Text)
                HStack {
                    Text("Dark Mode")
                        .font(.headline)
                        .bold()
                        .foregroundColor(Color.gray) // ✅ Neon Green text

                    Spacer()

                    Toggle(isOn: $isDarkMode) {}
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal, 16)

                // List of Cryptos
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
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
}
 */




















/*
import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 10) {
                // Top Menu: Top 50, Market Cap, 24h
                // Top Menu: Top 50, Market Cap (Shifted Left), 24h
                HStack {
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

                    Spacer(minLength: 20) // ✅ Adds space before "Market Cap"

                    Button(action: {
                        selectedMarketCapOrder.toggle()
                        viewModel.toggleMarketCapOrder()
                    }) {
                        Text("Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    .padding(.leading, -10) // ✅ Moves it slightly left

                    Spacer()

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
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 5)

                // Dark Mode Toggle (No "Theme:" Text)
                HStack {
                    Text("Dark Mode")
                        .font(.headline)
                        .foregroundColor(.gray)

                    Spacer()

                    Toggle(isOn: $isDarkMode) {}
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal, 16)

                // List of Cryptos
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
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
}
*/










