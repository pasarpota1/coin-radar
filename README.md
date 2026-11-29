# Coin Radar

An iOS crypto tracker built in SwiftUI. It pulls live market data from CoinMarketCap, logos and price history from CoinGecko, and crypto news from newsdata.io.

Built by **Pranav Asarpota** and **Lakshya Motiani** (January – June 2025).

## Features

- **Market:** top cryptocurrencies by market cap, sortable ascending or descending, with CoinGecko logos.
- **Coin detail:** price charts for each coin.
- **Radar:** a screening view of coins by market data.
- **Portfolio and watchlist:** track holdings and favourite coins; both persist locally with `Codable` models in `UserDefaults`.
- **News:** crypto news by category (regulation, market updates, general), English only.

## How it works

- Networking with `URLSession`, decoding with `JSONDecoder` into Swift models (`CryptoModel`, `NewsModel`, `PortfolioAsset`, `WatchlistAsset`).
- MVVM: each tab has a view model (`MarketViewModel`, `RadarViewModel`, `PortfolioViewModel`, `WatchlistViewModel`, `NewsViewModel`).

## Run it

1. Open `Coin Radar 2.xcodeproj` in Xcode.
2. Get free API keys from [CoinMarketCap](https://coinmarketcap.com/api/) and [newsdata.io](https://newsdata.io/).
3. In Xcode, go to **Product > Scheme > Edit Scheme > Run > Arguments > Environment Variables** and add:
   - `CMC_API_KEY` = your CoinMarketCap key
   - `NEWSDATA_API_KEY` = your newsdata.io key
4. Run on an iOS simulator or device.

Keys are read with `ProcessInfo.processInfo.environment` and are never committed.
