//
//  PortfolioRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 3/16/25.
//

import SwiftUI

struct PortfolioRowView: View {
    let asset: PortfolioAsset

    var body: some View {
        HStack {
            Text(asset.cryptoSymbol)
                .bold()
            Spacer()
            Text("\(asset.amount, specifier: "%.2f")")
            Spacer()
            Text("$\(asset.totalValue, specifier: "%.2f")")
                .foregroundColor(.green)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 10).stroke(Color.yellow, lineWidth: 2))
    }
}
