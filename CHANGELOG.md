# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-07-03

### Added

- Initial release
- 15 MCP tools: portfolio, orders, market data, auth, user profile
- 3 authentication methods: TOTP (automated), API Key + Secret (approval), Direct token
- Groww API client with correct endpoint paths (`/v1/holdings/user`, `/v1/order/list`, etc.)
- Auto token refresh with 5-minute expiry buffer
- Clear error messages for paid subscription endpoints (₹499/mo)
- Rate limit handling with exponential backoff
- Comprehensive README with setup guide and comparison table
