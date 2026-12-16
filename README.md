# GoldTrader

A responsive educational market-information dashboard with live, read-only cryptocurrency market data and a virtual practice simulator.

## Run

Open `index.html` in a browser, or enable GitHub Pages from **Settings → Pages** and select the `main` branch / root folder.

## Market data

- Cryptocurrency prices and 24-hour percentage changes are requested from the CoinGecko public API.
- Supported assets: Bitcoin, Ethereum, Solana, XRP, BNB, Dogecoin, Cardano, TRON, Chainlink, and Litecoin.
- Historical crypto chart data is requested for the selected time range.
- Crypto refresh is scheduled every five minutes to reduce unnecessary API requests.
- Gold (XAU/USD) and EUR/USD remain clearly labeled sample values; they are not live feeds.
- API availability, caching, and rate limits may affect freshness. The dashboard shows a feed status when the provider cannot be reached.

## Educational use only

This project displays market information for learning. It does not connect to financial accounts, exchanges, or brokers, and it does not place real orders. The practice simulator uses virtual funds only. Market data may be delayed or temporarily unavailable and should not be treated as a recommendation.
