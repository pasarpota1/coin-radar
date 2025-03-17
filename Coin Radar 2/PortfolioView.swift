//
//  PortfolioView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//
import SwiftUI
import Charts
import UIKit

struct PortfolioView: View {
    @State private var holdings: [CryptoHolding] = []
    @State private var selectedCrypto: String = ""
    @State private var amount: String = ""
    @State private var isPressed: Bool = false

    let availableCryptos = ["BTC", "ETH", "USDT", "XRP", "BNB", "SOL", "USDC"]

    var body: some View {
        VStack {
            Text("Portfolio")
                .font(.largeTitle)
                .bold()
                .padding()

            ProgressView("Loading Portfolio Distribution...")
                .frame(height: 200)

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

                Button(action: addCrypto) {
                    Text("Add")
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .scaleEffect(isPressed ? 0.95 : 1.0)
                }
                .onLongPressGesture {
                    withAnimation { isPressed.toggle() }
                }
            }
            .padding()

            List {
                ForEach(holdings) { holding in
                    HStack {
                        Text(holding.crypto)
                            .bold()
                        Spacer()
                        Text("\(holding.amount, specifier: "%.2f")")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(
                        VisualEffectBlur(blurStyle: .systemMaterialDark)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.yellow.opacity(0.8), lineWidth: 2)
                            )
                    )
                }
                .onDelete(perform: removeCrypto)
            }
            .listStyle(PlainListStyle())
        }
        .padding()
        .background(
            Image("spiderweb")
                .resizable()
                .scaledToFill()
                .opacity(0.3)
        )
    }

    func addCrypto() {
        guard let amountDouble = Double(amount), !selectedCrypto.isEmpty else { return }
        let newHolding = CryptoHolding(id: UUID(), crypto: selectedCrypto, amount: amountDouble)
        holdings.append(newHolding)
        amount = ""
    }

    func removeCrypto(at offsets: IndexSet) {
        holdings.remove(atOffsets: offsets)
    }
}

struct CryptoHolding: Identifiable {
    let id: UUID
    let crypto: String
    let amount: Double
}

struct PortfolioView_Previews: PreviewProvider {
    static var previews: some View {
        PortfolioView()
    }
}

struct VisualEffectBlur: UIViewRepresentable {
    var blurStyle: UIBlurEffect.Style
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: blurStyle))
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) { }
}
