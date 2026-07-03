# Contributing to Groww MCP

Thanks for your interest in contributing! This project aims to be the most complete MCP server for the Groww trading platform, and community contributions help make that happen.

## Getting Started

1. **Fork** the repository
2. **Clone** your fork: `git clone https://github.com/YOUR_USERNAME/groww-mcp.git`
3. **Install dependencies**: `bundle install` (Ruby >= 3.1 required)
4. **Create a branch**: `git checkout -b feature/your-feature`

## Development Setup

```bash
cp .env.example .env
# Fill in your Groww credentials (see README for auth setup)
ruby bin/groww-mcp  # Start the server locally
```

## Making Changes

- **One feature per PR** — keep changes focused and reviewable
- **Follow existing code style** — look at `lib/groww_mcp/tools/` for examples
- **Test your changes** — verify tools work against the Groww API
- **Update docs** — if you add a tool, add it to README.md and CHANGELOG.md

## Adding a New Tool

1. Create or update a file in `lib/groww_mcp/tools/`
2. Inherit from `GrowwMcp::BaseTool`
3. Add the API endpoint to `lib/groww_mcp/client.rb` if needed
4. Register the tool in `lib/groww_mcp.rb` → `ALL_TOOLS`
5. Document it in README.md under the appropriate category

Example tool structure:

```ruby
class YourTool < GrowwMcp::BaseTool
  description "What this tool does"

  input_schema(
    properties: {
      param: { type: "string", description: "Description" },
    },
    required: ["param"],
  )

  class << self
    def call(server_context:, param:)
      client = server_context[:client]
      result = client.your_endpoint(param)
      format_response(result)
    rescue GrowwMcp::ApiError => e
      error_response(e)
    end
  end
end
```

## Pull Request Process

1. Ensure your code follows the existing patterns
2. Update documentation for any new or changed tools
3. Write a clear PR description explaining what and why
4. PRs are reviewed by maintainers before merging

## Reporting Issues

- Use GitHub Issues for bugs and feature requests
- Include your Ruby version, error messages, and steps to reproduce
- For API-related issues, note whether you have the Live Data subscription

## Code of Conduct

Be respectful, constructive, and welcoming. We're building something useful for the Indian trading community — let's keep it positive.

## Questions?

Open a Discussion or reach out to [@developerjai](https://github.com/developerjai) on GitHub.
