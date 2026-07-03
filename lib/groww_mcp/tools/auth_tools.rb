# frozen_string_literal: true

require "mcp"

module GrowwMcp
  module Tools
    class Authenticate < GrowwMcp::BaseTool
      description "Generate a fresh Groww access token using configured credentials (TOTP, API Key, or manual token). " \
                  "Call this if other tools return authentication errors. The token is valid until 6:00 AM IST daily."

      input_schema(
        properties: {
          force: {
            type: "boolean",
            description: "Force re-authentication even if current token is valid (default: false)",
          },
        },
      )

      class << self
        def call(server_context:, force: false)
          auth = server_context[:auth]

          if force || !auth.token_valid?
            auth.authenticate!
            MCP::Tool::Response.new([{
              type: "text",
              text: "✅ Authenticated successfully. Token valid until #{auth.token_expiry || 'unknown (manual token)'}.",
            }])
          else
            MCP::Tool::Response.new([{
              type: "text",
              text: "Token is still valid (expires: #{auth.token_expiry}). Use force: true to re-authenticate.",
            }])
          end
        rescue GrowwMcp::AuthError => e
          MCP::Tool::Response.new([{ type: "text", text: "❌ Authentication failed: #{e.message}" }])
        end
      end
    end
  end
end
