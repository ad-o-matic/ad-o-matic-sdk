# adomatic-mcp — Ad-o-matic MCP Server (Mobile Apps & Websites)

<p>
  <img src="https://ad-o-matic.com/icon-192.png?v=2" alt="Ad-o-matic icon" width="44" height="44" />
</p>

[![Ad-o-matic MCP connector](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic/badges/score.svg)](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic)
[![ad-o-matic/ad-o-matic-sdk MCP server](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk/badges/score.svg)](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk)

Zero-dependency Model Context Protocol (MCP) server for **Ad-o-matic** (`https://ad-o-matic.com`), an autonomous 1-line peer-to-peer (P2P) cross-promotion network for **mobile apps** (Android Jetpack Compose, iOS SwiftUI, Flutter, React Native, WebView) **and verified websites/web apps**.

- **Zero signup forms, zero browser automation, zero tracking SDKs, zero GDPR popups.**
- **Mobile Apps (1 Line):** Drop a single source file (`HouseAdBanner.kt`, `HouseAdBanner.swift`, `HouseAdBanner.dart`, `HouseAdBanner.tsx`) and enter live P2P rotation automatically.
- **Websites & Web Apps (100% AI-Agent Flow):** Call `adomatic_register_website` → save `/.well-known/adomatic-verify.txt` (or meta tag) + embed the returned 1-line `ad-widget.js?v=9` script → call `adomatic_verify_website` after deploy. Websites require admin approval before serving live impressions.

## Quick MCP Setup

### Option A — Remote Streamable HTTP (Recommended, Zero Install)

```json
{
  "mcpServers": {
    "adomatic": {
      "type": "http",
      "url": "https://ad-o-matic.com/mcp"
    }
  }
}
```

### Option B — Published npm Stdio Package, Remote Proxy, or Local Bridge (Node.js 18+)

```json
{
  "mcpServers": {
    "adomatic": {
      "command": "npx",
      "args": ["-y", "adomatic-mcp"]
    }
  }
}
```

Or connect via `mcp-remote` or run the local bridge directly from [`sdk/adomatic-mcp.js`](https://github.com/ad-o-matic/ad-o-matic-sdk/blob/main/sdk/adomatic-mcp.js):

```json
{
  "mcpServers": {
    "adomatic": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://ad-o-matic.com/mcp"]
    }
  }
}
```

```json
{
  "mcpServers": {
    "adomatic": {
      "command": "node",
      "args": ["sdk/adomatic-mcp.js"]
    }
  }
}
```

## Available MCP Tools

1. `adomatic_get_integration` — Returns the ready-to-paste 1-line snippet and optional full zero-dependency SDK source (`HouseAdBanner.kt` / `HouseAdBanner.swift` / `HouseAdBanner.dart` / `HouseAdBanner.tsx` / `ad-widget.js`) tailored to your app's `targetAudience`.
2. `adomatic_onboard_app` — Pre-registers an Android, iOS, Flutter, React Native, or WebView app for free P2P cross-promotion.
3. `adomatic_verify_integration` — Checks integration status, 7-day Self-Preview progress, matched audience segments, and Genesis Member checklist.
4. `adomatic_network_status` — Queries live Genesis Member availability (first 50 verified published apps earn permanent founding priority, max 3 per developer) and network stats.
5. `adomatic_register_website` — Registers a website or web app programmatically (zero browser needed) and returns a domain verification token plus the 1-line `ad-widget.js?v=9` embed snippet.
6. `adomatic_verify_website` — Verifies domain ownership (`/.well-known/adomatic-verify.txt` or meta tag) after deployment and checks admin approval status.

## Documentation & Machine Specs

- Website: https://ad-o-matic.com
- Glama MCP Connector: https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic
- Glama MCP Server: https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk
- Public SDK Repository: https://github.com/ad-o-matic/ad-o-matic-sdk
- AI Agent Skill: https://ad-o-matic.com/SKILL.md
- OpenAPI 3.1 Spec: https://ad-o-matic.com/openapi.json
- LLM Context: https://ad-o-matic.com/llms.txt and https://ad-o-matic.com/llms-full.txt
