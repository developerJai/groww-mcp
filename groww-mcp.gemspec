# frozen_string_literal: true

require_relative "lib/groww_mcp/version"

Gem::Specification.new do |spec|
  spec.name = "groww-mcp"
  spec.version = GrowwMcp::VERSION
  spec.authors = ["Jai Kumar Rajput"]
  spec.email = ["jairajput2105@gmail.com"]

  spec.summary = "MCP server for Groww Trading API"
  spec.description = "A Model Context Protocol (MCP) server that connects AI assistants to the Groww trading platform. Supports automated TOTP authentication, portfolio management, order execution, and live market data."
  spec.homepage = "https://github.com/developerjai/groww-mcp"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir["lib/**/*", "bin/*", "LICENSE", "README.md", "CHANGELOG.md", ".env.example"]
  spec.bindir = "bin"
  spec.executables = ["groww-mcp"]

  spec.add_dependency "mcp", "~> 0.21"
  spec.add_dependency "rotp", "~> 6.3"
end
