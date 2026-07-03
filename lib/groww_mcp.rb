# frozen_string_literal: true

require_relative "groww_mcp/version"
require_relative "groww_mcp/auth"
require_relative "groww_mcp/client"
require_relative "groww_mcp/base_tool"
require_relative "groww_mcp/tools/auth_tools"
require_relative "groww_mcp/tools/portfolio_tools"
require_relative "groww_mcp/tools/order_tools"
require_relative "groww_mcp/tools/smart_order_tools"
require_relative "groww_mcp/tools/market_tools"
require_relative "groww_mcp/tools/option_chain_tools"
require_relative "groww_mcp/tools/instrument_tools"
require_relative "groww_mcp/tools/user_tools"

module GrowwMcp
  ALL_TOOLS = [
    # Auth
    Tools::Authenticate,
    # Portfolio
    Tools::GetHoldings,
    Tools::GetPositions,
    Tools::GetMargins,
    Tools::CalculateMargin,
    # Orders
    Tools::GetOrders,
    Tools::GetOrderDetail,
    Tools::GetOrderTrades,
    Tools::PlaceOrder,
    Tools::ModifyOrder,
    Tools::CancelOrder,
    # Smart Orders (GTT/OCO)
    Tools::GetSmartOrders,
    Tools::CreateSmartOrder,
    Tools::ModifySmartOrder,
    Tools::CancelSmartOrder,
    # Market Data
    Tools::GetQuote,
    Tools::GetLTP,
    Tools::GetOHLC,
    Tools::GetOptionChain,
    Tools::GetHistoricalData,
    # Instruments
    Tools::SearchInstruments,
    Tools::GetInstrumentDetail,
    Tools::DownloadInstruments,
    # Backtesting
    Tools::RunBacktest,
    # User
    Tools::GetProfile,
  ].freeze
end
