import SwiftUI

struct MarketView: View {
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTimeframe: String = "24h"
    @State private var selectedMarketCapOrder: Bool = false
    @State private var selectedTop: Int = 50
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false // Default to light mode as per screenshot
    @Environment(\.colorScheme) var colorScheme // Detect dark/light mode for dynamic styling

    var body: some View {
        NavigationView {
            VStack(spacing: 8) { // Reduced spacing for a cleaner look
                // Single "Markets" Title at the Top, Aligned Left, Dynamic for Light/Dark Mode
                Text("Markets")
                    .font(.largeTitle.bold())
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                    .shadow(color: .cyan.opacity(0.3), radius: 2, x: 0, y: 0)
                    .frame(maxWidth: .infinity, alignment: .leading) // Align left
                    .padding(.vertical, 12)
                    .padding(.leading, 16) // Add left padding to position it flush left
                    .background(Color(UIColor.systemBackground)) // Sync with system background for light/dark mode
                    .padding(.bottom, 4) // Small padding before filters

                // Header with Larger Filters and Dark Mode Toggle
                VStack(spacing: 6) { // Reduced spacing for compactness
                    // Larger Filters aligned with coin data (Top 50, Market Cap, USD, 24h)
                    HStack(spacing: 12) { // Maintained spacing for alignment and single-line fit
                        // Top 50 Dropdown (above rank) - Dynamic font scaling for overflow
                        Menu {
                            ForEach([50, 100, 250, 500], id: \.self) { limit in
                                Button(action: {
                                    selectedTop = limit
                                    viewModel.updateTopLimit(limit)
                                }) {
                                    Text("Top \(limit)")
                                        .foregroundColor(.white)
                                }
                            }
                        } label: {
                            Text("Top \(selectedTop) ▼")
                                .font(dynamicFontSize(for: "Top \(selectedTop) ▼")) // Dynamic font size
                                .foregroundColor(.white)
                                .lineLimit(1) // Ensure text stays on one line
                                .minimumScaleFactor(0.7) // Allow scaling to fit
                                .padding(.horizontal, 14) // Increased width padding for bigger buttons
                                .padding(.vertical, 12) // Increased vertical padding for taller buttons
                                .background(
                                    RoundedRectangle(cornerRadius: 12) // Slightly larger radius for bigger buttons
                                        .fill(Color.blue.opacity(0.2))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.cyan, lineWidth: 0.5) // Thinner stroke for subtlety
                                        )
                                )
                                .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)
                        }
                        .buttonStyle(PlainButtonStyle())

                        // Market Cap Button (above market cap) - Dynamic font scaling for overflow
                        Button(action: {
                            selectedMarketCapOrder.toggle()
                            viewModel.toggleMarketCapOrder()
                        }) {
                            Text("Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")
                                .font(dynamicFontSize(for: "Market Cap \(selectedMarketCapOrder ? "↑" : "↓")")) // Dynamic font size
                                .foregroundColor(.white)
                                .lineLimit(1) // Ensure text stays on one line
                                .minimumScaleFactor(0.7) // Allow scaling to fit
                                .padding(.horizontal, 14) // Increased width padding for bigger buttons
                                .padding(.vertical, 12) // Increased vertical padding for taller buttons
                                .background(
                                    RoundedRectangle(cornerRadius: 12) // Slightly larger radius for bigger buttons
                                        .fill(Color.blue.opacity(0.2))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.cyan, lineWidth: 0.5)
                                        )
                                )
                                .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)
                        }
                        .buttonStyle(PlainButtonStyle())

                        // USD Label (above price) - Dynamic font scaling for overflow
                        Text("USD")
                            .font(dynamicFontSize(for: "USD")) // Dynamic font size
                            .foregroundColor(.white)
                            .lineLimit(1) // Ensure text stays on one line
                            .minimumScaleFactor(0.7) // Allow scaling to fit
                            .padding(.horizontal, 14) // Increased width padding for bigger buttons
                            .padding(.vertical, 12) // Increased vertical padding for taller buttons
                            .background(
                                RoundedRectangle(cornerRadius: 12) // Slightly larger radius for bigger buttons
                                    .fill(Color.blue.opacity(0.2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.cyan, lineWidth: 0.5)
                                    )
                            )
                            .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)

                        // Timeframe Dropdown (above 24h change) - Dynamic font scaling for overflow
                        Menu {
                            ForEach(["1h", "24h", "7d"], id: \.self) { timeframe in
                                Button(action: {
                                    selectedTimeframe = timeframe
                                    viewModel.updateForTimeframe(timeframe)
                                }) {
                                    Text("\(timeframe)")
                                        .foregroundColor(.white)
                                }
                            }
                        } label: {
                            Text("\(selectedTimeframe) ▼")
                                .font(dynamicFontSize(for: "\(selectedTimeframe) ▼")) // Dynamic font size
                                .foregroundColor(.white)
                                .lineLimit(1) // Ensure text stays on one line
                                .minimumScaleFactor(0.7) // Allow scaling to fit
                                .padding(.horizontal, 14) // Increased width padding for bigger buttons
                                .padding(.vertical, 12) // Increased vertical padding for taller buttons
                                .background(
                                    RoundedRectangle(cornerRadius: 12) // Slightly larger radius for bigger buttons
                                        .fill(Color.blue.opacity(0.2))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.cyan, lineWidth: 0.5)
                                        )
                                )
                                .shadow(color: .cyan.opacity(0.2), radius: 2, x: 0, y: 0)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.top, 4) // Reduced top padding to maintain alignment

                    // Cleaned-up Dark Mode Toggle (No Cyan Border)
                    HStack {
                        Text("Dark Mode")
                            .font(.caption2.bold()) // Reduced font size for consistency
                            .foregroundColor(colorScheme == .dark ? .gray : .secondary)

                        Spacer()

                        Toggle("", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: .blue))
                            .frame(width: 50, height: 28) // Maintained size for consistency
                            .overlay(
                                // Removed cyan border and shadow for cleaner look
                                EmptyView()
                            )
                    }
                    .padding(.horizontal, 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4) // Reduced top padding to maintain alignment
                .background(Color(UIColor.systemBackground)) // Sync with light/dark mode

                // List of Cryptos (Clickable)
                List(viewModel.sortedCryptoData.prefix(selectedTop), id: \.id) { crypto in
                    CryptoRowView(crypto: crypto, selectedTimeframe: selectedTimeframe)
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("") // Remove default navigation title to avoid duplication
            .toolbar {
                ToolbarItem(placement: .principal) {
                    EmptyView() // Remove the toolbar title to ensure only one "Markets" appears
                }
            }
            .onAppear {
                viewModel.fetchCryptoData(timeframe: selectedTimeframe)
            }
        }
    }

    // Helper function to dynamically adjust font size based on text length
    private func dynamicFontSize(for text: String) -> Font {
        let baseFontSize: CGFloat = 12 // Default font size for .caption2
        let maxWidth: CGFloat = 80 // Approximate max width for buttons (adjust as needed)

        let font = Font.system(size: baseFontSize, weight: .bold)
        let attributedString = NSAttributedString(
            string: text,
            attributes: [.font: UIFont.systemFont(ofSize: baseFontSize, weight: .bold)]
        )

        let textWidth = attributedString.size().width
        if textWidth > maxWidth {
            // Reduce font size proportionally to fit within maxWidth
            let scaleFactor = maxWidth / textWidth
            let newSize = baseFontSize * min(scaleFactor, 1.0) // Ensure font size doesn’t go below a readable size
            return Font.system(size: max(newSize, 10), weight: .bold) // Minimum font size of 10 for readability
        }
        return font
    }
}

#Preview {
    MarketView()
}
