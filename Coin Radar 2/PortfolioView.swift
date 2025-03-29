//
//  PortfolioView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//
import SwiftUI
import Charts

struct PortfolioView: View {
    @StateObject private var viewModel = PortfolioViewModel()
    @State private var selectedCrypto: String = "BTC"
    @State private var amount: String = ""
    @State private var purchasePrice: String = ""
    @State private var sortBy: SortOption = .value
    @State private var isAscending: Bool = false
    @Environment(\.colorScheme) var colorScheme

    let availableCryptos = ["BTC", "ETH", "USDT", "XRP", "BNB", "SOL", "USDC"]

    enum SortOption: String, CaseIterable {
        case value = "Value"
        case profitLoss = "Profit/Loss"
        case amount = "Amount"
    }

    var sortedHoldings: [PortfolioAsset] {
        viewModel.holdings.sorted { asset1, asset2 in
            switch sortBy {
            case .value:
                return isAscending ? asset1.totalValue < asset2.totalValue : asset1.totalValue > asset2.totalValue
            case .profitLoss:
                return isAscending ? asset1.profitLoss < asset2.profitLoss : asset1.profitLoss > asset2.profitLoss
            case .amount:
                return isAscending ? asset1.amount < asset2.amount : asset1.amount > asset2.amount
            }
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 2) {
                    Text("Portfolio")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    Text("Total: $\(viewModel.totalPortfolioValue, specifier: "%.2f")")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(UIColor.systemBackground))

                // Portfolio Metrics
                VStack(spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("24h Change")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("\(viewModel.twentyFourHourChange >= 0 ? "+" : "")$\(viewModel.twentyFourHourChange, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundColor(viewModel.twentyFourHourChange >= 0 ? .green : .red)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("All-Time P/L")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("\(viewModel.allTimeProfitLoss >= 0 ? "+" : "")$\(viewModel.allTimeProfitLoss, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundColor(viewModel.allTimeProfitLoss >= 0 ? .green : .red)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                // Pie Chart
                if !viewModel.holdings.isEmpty {
                    Chart {
                        ForEach(viewModel.holdings) { asset in
                            SectorMark(
                                angle: .value("Value", asset.totalValue),
                                innerRadius: .ratio(0.5),
                                angularInset: 2
                            )
                            .foregroundStyle(by: .value("Crypto", asset.cryptoSymbol))
                            .cornerRadius(8)
                        }
                    }
                    .frame(height: 200)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                } else {
                    Text("Your portfolio is empty. Add some crypto to get started!")
                        .foregroundColor(.gray)
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }

                // Sorting Options
                HStack {
                    Menu {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Button(action: {
                                sortBy = option
                            }) {
                                Text("Sort by \(option.rawValue)")
                            }
                        }
                    } label: {
                        Text("Sort by \(sortBy.rawValue) ▼")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                    }

                    Button(action: {
                        isAscending.toggle()
                    }) {
                        Text(isAscending ? "↑" : "↓")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                    }

                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                // Holdings List
                List {
                    if viewModel.holdings.isEmpty {
                        Text("No holdings yet. Add some crypto below!")
                            .foregroundColor(.gray)
                            .padding()
                            .multilineTextAlignment(.center)
                    } else {
                        ForEach(sortedHoldings) { asset in
                            PortfolioRowView(asset: asset)
                        }
                        .onDelete(perform: viewModel.removeCrypto)
                    }
                }
                .listStyle(PlainListStyle())

                // Add Holding Form
                VStack(spacing: 8) {
                    HStack {
                        Picker("Select Crypto", selection: $selectedCrypto) {
                            ForEach(availableCryptos, id: \.self) { crypto in
                                Text(crypto).tag(crypto)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())

                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())

                        TextField("Purchase Price", text: $purchasePrice)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }

                    Button(action: addCrypto) {
                        Text("Add Holding")
                            .bold()
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    EmptyView()
                }
            }
        }
    }

    func addCrypto() {
        guard let amountDouble = Double(amount),
              let priceDouble = Double(purchasePrice),
              !selectedCrypto.isEmpty else { return }
        viewModel.addCrypto(symbol: selectedCrypto, amount: amountDouble, price: priceDouble)
        amount = ""
        purchasePrice = ""
    }
}

struct PortfolioView_Previews: PreviewProvider {
    static var previews: some View {
        PortfolioView()
    }
}
