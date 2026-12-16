# GoldTrader

A responsive educational market dashboard with live, read-only cryptocurrency quotes, real OHLC candlestick charts, and a virtual practice simulator.

## Run

Open `index.html` in a browser, or enable GitHub Pages from **Settings → Pages** and select the `main` branch / root folder.

## Market data and charts

- Cryptocurrency prices and 24-hour percentage changes are loaded from the CoinPaprika public API.
- Supported crypto assets: BTC, ETH, SOL, XRP, BNB, DOGE, ADA, TRX, LINK, and LTC.
- Real historical OHLC candlesticks and volume are loaded from Binance public market-data endpoints; no API key is required.
- Chart ranges: 1D (15-minute candles), 1W (1-hour), 1M (4-hour), and 1Y (daily).
- A secondary Binance market-data hostname is tried if the primary endpoint is unavailable.
- Gold (XAU/USD) and EUR/USD remain clearly labeled sample values; no live candle feed is provided for those sample instruments.
- Public API availability, caching, and regional access may affect freshness or availability.

## Educational use only

This project displays market information for learning. It does not connect to financial accounts, exchanges, or brokers, and it does not place real orders. The practice simulator uses virtual funds only. Market data may be delayed or temporarily unavailable and should not be treated as a recommendation.


## Automated market intelligence
The dashboard now generates an educational market brief for the selected supported cryptocurrency using recent Binance OHLCV candles. It refreshes automatically every 30 minutes while the page is open, and users can refresh it manually. The brief describes EMA-based trend structure, RSI momentum, recent candle-range volatility, relative volume activity, and the observed 24-candle high-low range. It is descriptive only, not a forecast or trading signal. Gold and EUR/USD remain sample data and are excluded from live analysis.
