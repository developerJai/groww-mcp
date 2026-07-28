# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-07-28

First public release.

### Added

- 25 MCP tools across 8 categories:
  - **Auth** — `authenticate`
  - **Portfolio** — `get_holdings`, `get_positions`, `get_margins`, `calculate_margin`
  - **Orders** — `get_orders`, `get_order_detail`, `get_order_trades`, `place_order`, `modify_order`, `cancel_order`
  - **Smart Orders (GTT/OCO)** — `get_smart_orders`, `create_smart_order`, `modify_smart_order`, `cancel_smart_order`
  - **Market Data** — `get_quote`, `get_ltp`, `get_ohlc`, `get_option_chain`, `get_greeks`, `get_historical_data`
  - **Instruments** — `search_instruments`, `get_instrument_detail`, `download_instruments`
  - **User** — `get_profile`
- 3 authentication methods: TOTP (fully automated), API Key + Secret (approval flow), direct access token
- Auto token refresh with 5-minute expiry buffer
- Option chain with Greeks (Delta, Gamma, Theta, Vega)
- Local CSV-based instrument search — no API calls needed for symbol lookup
- Rate limit handling with exponential backoff
- Clear error messages for endpoints that require a paid Groww API subscription

### Fixed (pre-release hardening)

- Critical order-safety bugs in the API client and order tools
- All endpoint paths aligned with the official Groww API (holdings, orders, market data, option chain)
