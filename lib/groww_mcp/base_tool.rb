# frozen_string_literal: true

require "mcp"
require "json"

module GrowwMcp
  # Extend MCP::Tool with response helpers used by all Groww tools
  class BaseTool < MCP::Tool
    class << self
      private

      def format_response(data)
        text = JSON.pretty_generate(data)
        MCP::Tool::Response.new([{ type: "text", text: text }])
      end

      def error_response(error)
        MCP::Tool::Response.new([{ type: "text", text: "❌ #{error.message}" }])
      end
    end
  end
end
