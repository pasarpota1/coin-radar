//
//  NewsRowView.swift
//  Coin Radar 2
//
//  Created by Lakshya Motiani on 1/27/25.
//

import SwiftUI

struct NewsRowView: View {
    let news: NewsModel

    var body: some View {
        VStack(alignment: .leading) {
            Text(news.title)
                .font(.headline)
                .foregroundColor(.primary) // Adapts dynamically

            Text(news.source)
                .font(.subheadline)
                .foregroundColor(.secondary) // Adapts dynamically
        }
        .padding()
        .background(Color(.systemBackground)) // Adapts dynamically
        .cornerRadius(10)
    }
}
