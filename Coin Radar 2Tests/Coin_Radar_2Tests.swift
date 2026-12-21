//
//  Coin_Radar_2Tests.swift
//  Coin Radar 2Tests
//
//  Created by VINOD ASARPOTA on 1/19/25.
//

import Foundation
import Testing
@testable import Coin_Radar_2

struct Coin_Radar_2Tests {

    @Test func savedWatchlistRoundTrip() throws {
        let asset = WatchlistAsset(id: UUID(), cryptoSymbol: "DEMO", currentPrice: 9.25,
                                   percentChange24h: nil, marketCap: nil)
        let data = try JSONEncoder().encode([asset])
        let saved = try JSONDecoder().decode([WatchlistAsset].self, from: data)
        #expect(saved.first?.id == asset.id)
        #expect(saved.first?.cryptoSymbol == "DEMO")
        #expect(saved.first?.currentPrice == 9.25)
        #expect(saved.first?.marketCap == nil)
    }

    @Test func newsIdentityUsesArticleID() throws {
        let data = Data(#"[{"article_id":"one","title":"Sample","link":"https://example.org","pubDate":"2025-01-01","source_name":"Sample"}]"#.utf8)
        let articles = try JSONDecoder().decode([NewsModel].self, from: data)
        let item = try #require(articles.first)
        #expect(item.id == "one")
        #expect(Set([item, item]).count == 1)
        #expect(item.image_url == nil)
    }

}
