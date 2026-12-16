# GoldTrader

A responsive educational market-information dashboard with live, read-only cryptocurrency quotes and a virtual practice simulator.

## Run

Open `index.html` in a browser, or enable GitHub Pages from **Settings → Pages** and select the `main` branch / root folder.

## Market data

- Cryptocurrency prices and 24-hour percentage changes are loaded from the CoinPaprika public API.
- Supported assets: Bitcoin, Ethereum, Solana, XRP, BNB, Dogecoin, Cardano, TRON, Chainlink, and Litecoin.
- The free public feed requires no API key and is refreshed by the app every five minutes. The provider's free data is typically updated on an approximately five-minute cycle, so quotes may be delayed.
- The chart remains illustrative; live crypto quotes and 24-hour changes are shown separately.
- Gold (XAU/USD) and EUR/USD remain clearly labeled sample values, not live feeds.
- If the provider is unavailable or rate-limits requests, the dashboard displays a feed status.

## Educational use only

This project displays market information for learning. It does not connect to financial accounts, exchanges, or brokers, and it does not place real orders. The practice simulator uses virtual funds only. Market data may be delayed or temporarily unavailable and should not be treated as a recommendation.
