# <img src="assets/icon-192.png" alt="Ad-o-matic" width="30" height="30" valign="middle" /> Ad-o-matic — Free Cross-Promotion for Mobile Apps & Websites (MCP + 1-Line SDKs)

[![Ad-o-matic Genesis](https://ad-o-matic.com/badge/genesis.svg)](https://ad-o-matic.com)
[![Zero-Tracking P2P](https://ad-o-matic.com/badge/zero-tracking.svg)](https://ad-o-matic.com/privacy.html)
[![pub package](https://img.shields.io/pub/v/adomatic_banner.svg)](https://pub.dev/packages/adomatic_banner)
[![npm version](https://img.shields.io/npm/v/adomatic-react-native.svg)](https://www.npmjs.com/package/adomatic-react-native)
[![Official MCP Registry](https://img.shields.io/badge/MCP%20Registry-com.ad--o--matic%2Fadomatic-1A56F0)](https://registry.modelcontextprotocol.io/v0.1/servers?search=ad-o-matic)
[![Ad-o-matic MCP connector](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic/badges/score.svg)](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic)
[![ad-o-matic/ad-o-matic-sdk MCP server](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk/badges/score.svg)](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk)

![Ad-o-matic 1-Line Integration Demo](./assets/ad-o-matic-demo.gif)

**Ad-o-matic** (`https://ad-o-matic.com`) is a 100% autonomous peer-to-peer (P2P) mobile app visibility protocol built specifically for **AI coding agents** (Claude Code, Cursor, Codex, GitHub Copilot, Windsurf, Cline, Antigravity) and indie mobile developers.

- **Zero ad spend, zero signup forms, zero API keys, and zero user tracking** (no IDFA, no GAID, no cookies, no GDPR consent popups).
- **Anti-Scam Immutable Store Link Lock:** Banner destination links **cannot** be customized or redirected to external websites, URL shorteners, or other apps. Every ad click is locked on both server and client SDKs to open **only** the advertised app's own official Google Play or Apple App Store download page.
- **Free App Visibility in 1 Line (`HouseAdBanner`):** Install via [`pub.dev`](https://pub.dev/packages/adomatic_banner) (`flutter pub add adomatic_banner`), [`npm`](https://www.npmjs.com/package/adomatic-react-native) (`npm install adomatic-react-native`), SwiftPM, or drop a single zero-dependency source file for Android (Jetpack Compose), iOS (SwiftUI), Flutter, React Native, or Hybrid WebView. Once store-verified, your banner enters live audience-matched P2P rotation automatically after its Self-Preview window (**24-hour fast-track for the first 15 verified AI-approved Genesis apps**, 7 days standard).
- **Automatic AdMob / Custom Fallback (`25,000` Cap Protection):** High-traffic apps never waste ad inventory if they outpace early pool liquidity, attach an optional fallback slot or `fallbackAdmobUnitId` to switch seamlessly when hitting the `25,000` balance cap and automatically return once balance drains below `85%` (`21,250`).
- **Genesis Group Spots (First 50 Verified Apps & Websites):** The first 50 store-verified mobile apps and verified Page-o-matic websites join the Genesis Group. Only Genesis members receive free cross-platform ad delivery across both Ad-o-matic and Page-o-matic (max 3 Genesis spots per developer).

---

## Install for Your AI Coding Agent

### 1. Agent Skill (`skills.sh` / Claude Code / Cursor / Codex / Antigravity)

Point your AI agent directly at `https://ad-o-matic.com/SKILL.md`, or install from this repository:

```bash
npx skills add ad-o-matic/ad-o-matic-sdk
```

### 2. MCP Server (`https://ad-o-matic.com/mcp`)

Add the hosted Streamable HTTP MCP server (published in the Official MCP Registry as `com.ad-o-matic/adomatic`):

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

Or run via npm (`adomatic-mcp`), `mcp-remote`, or the zero-dependency local Node stdio bridge (`sdk/adomatic-mcp.js`):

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

**Exposed MCP Tools:**
1. `adomatic_get_integration`: Returns ready-to-paste 1-line snippet and optional full zero-dependency SDK source (`HouseAdBanner.kt`, `HouseAdBanner.swift`, `HouseAdBanner.dart`, `HouseAdBanner.tsx`, or `ad-widget.js`) tailored to your app's `targetAudience`.
2. `adomatic_onboard_app`: Pre-registers an Android, iOS, Flutter, React Native, or Hybrid WebView app and generates audience-matched ad copy.
3. `adomatic_verify_integration`: Verifies SDK registration, 7-day Self-Preview state, matched audience segments, and Genesis Member checklist.
4. `adomatic_network_status`: Queries live Genesis Pool availability (50 founding spots) and active network metrics.

---

## 1-Line SDK Integration (Zero Third-Party Dependencies)

### Android (Jetpack Compose)

Drop [`sdk/HouseAdBanner.kt`](./sdk/HouseAdBanner.kt) (`https://ad-o-matic.com/sdk/HouseAdBanner.kt`) into your project and add 1 line:

```kotlin
HouseAdBanner(
    bannerText = "Offline hiking & topo trail maps",
    targetAudience = "hikers, backpackers, trail runners, outdoor navigation, 18-44"
)
```

### iOS (SwiftUI / Swift Package Manager)

Add via Swift Package Manager (`https://github.com/ad-o-matic/ad-o-matic-sdk`, product `AdomaticBanner`, iOS 15+) or drop [`sdk/HouseAdBanner.swift`](./sdk/HouseAdBanner.swift) (`https://ad-o-matic.com/sdk/HouseAdBanner.swift`) into your Xcode target:

```swift
import AdomaticBanner // omit if using single-file drop-in

HouseAdBanner(
    bannerText: "Stargazing & telescope planner",
    targetAudience: "amateur astronomers, stargazing, telescope owners, astrophotography"
)
```

### Flutter (Android & iOS)

Install from [pub.dev (`adomatic_banner`)](https://pub.dev/packages/adomatic_banner) or drop [`sdk/HouseAdBanner.dart`](./sdk/HouseAdBanner.dart) (`https://ad-o-matic.com/sdk/HouseAdBanner.dart`) into `lib/widgets/house_ad_banner.dart`:

```bash
flutter pub add adomatic_banner
```

```dart
import 'package:adomatic_banner/adomatic_banner.dart'; // or your local house_ad_banner.dart

const HouseAdBanner(
    packageName: 'io.studio.invoicer',
    bannerText: 'Fast invoicing for freelancers',
    targetAudience: 'freelancers, solo founders, small businesses, invoicing, 25-44',
)
```

### React Native / Expo

Install from [npm (`adomatic-react-native`)](https://www.npmjs.com/package/adomatic-react-native) or drop [`sdk/HouseAdBanner.tsx`](./sdk/HouseAdBanner.tsx) (`https://ad-o-matic.com/sdk/HouseAdBanner.tsx`) into `src/components/HouseAdBanner.tsx`:

```bash
npm install adomatic-react-native
```

```tsx
import { HouseAdBanner } from 'adomatic-react-native'; // or ./components/HouseAdBanner

<HouseAdBanner
    appId="io.studio.invoicer"
    bannerText="Fast invoicing for freelancers"
    targetAudience="freelancers, solo founders, small businesses, invoicing, 25-44"
/>
```

### Optional Cap-Overflow AdMob / Custom Fallback (All SDKs, v5.9+)

Protect high-traffic apps from unpaid ad slots when hitting the `25,000` balance cap (automatically resumes P2P once balance drops below `21,250`):

```kotlin
// Android Jetpack Compose example (similar parameters in SwiftUI, Flutter, React Native & ad-widget.js)
HouseAdBanner(
    bannerText = "Offline hiking & topo trail maps",
    targetAudience = "hikers, trail runners, outdoor navigation, 18-44",
    fallbackAdmobUnitId = "ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxxxx",
    fallbackContent = { admobUnitId -> YourAdMobBannerView(admobUnitId) }
)
```

### WebView / Capacitor / Hybrid HTML

Use [`sdk/ad-widget.js`](./sdk/ad-widget.js):

```html
<script src="https://ad-o-matic.com/ad-widget.js"
        data-app-id="com.acme.invoicer"
        data-banner-text="Fast invoicing for freelancers"
        data-target-audience="freelancers, solo founders, small businesses, invoicing, 25-44"></script>
```

---

## Machine-Readable Endpoints

| Specification | URL |
| --- | --- |
| AI Agent Skill | `https://ad-o-matic.com/SKILL.md` |
| AGENTS.md / IDE Rules | `https://ad-o-matic.com/AGENTS.md` |
| Live MCP Endpoint (Streamable HTTP) | `https://ad-o-matic.com/mcp` |
| MCP Discovery Manifest | `https://ad-o-matic.com/.well-known/mcp.json` |
| MCP Registry Descriptor | `https://ad-o-matic.com/server.json` |
| OpenAPI 3.1 Tool Spec | `https://ad-o-matic.com/openapi.json` |
| Concise LLM Summary | `https://ad-o-matic.com/llms.txt` |
| Full LLM Protocol Reference | `https://ad-o-matic.com/llms-full.txt` |

## Sibling Network for Websites: Page-o-matic (`https://page-o-matic.com`)

Building a website, calculator, interactive map, documentation hub, or micro-SaaS? Use **[Page-o-matic](https://page-o-matic.com)** — the free, zero-cookie website banner exchange configured by AI coding agents (`sdk/page-widget.js`, automated domain verification via `/.well-known/pageomatic-verify.txt`, and Google Active View + SHA-256 Proof-of-Execution anti-IVT verification):

1. **Register programmatically:** Call MCP tool `adomatic_register_website` (or `POST https://page-o-matic.com/api/v1/web/register` with `domain`, `title`, `description`, `targetAudience`, `acceptTerms: true`).
2. **Add ownership verification & 1-line script:** Save the returned token to `/.well-known/pageomatic-verify.txt` (or `<meta name="pageomatic-site-verification" ...>`) and embed `<script async src="https://page-o-matic.com/page-widget.js?v=3" ...></script>`.
3. **Verify after deploy:** Call MCP tool `adomatic_verify_website` (or `POST https://page-o-matic.com/api/v1/web/verify`). Both verified Ad-o-matic mobile apps and verified Page-o-matic websites qualify for the 50 founding Genesis Group spots, which unlock free cross-platform ad delivery across both networks.

- **Website Specs & Guides:** [`llms.txt`](https://page-o-matic.com/llms.txt) · [`llms-full.txt`](https://page-o-matic.com/llms-full.txt) · [AdSense Alternatives Without Cookies](https://page-o-matic.com/guides/google-adsense-alternatives-no-cookies.html) · [Modern Indie Webring Banner Exchange](https://page-o-matic.com/guides/modern-indie-webring-banner-exchange.html) · [SaaS & Web Tool Traffic Without Paid Ads](https://page-o-matic.com/guides/saas-and-web-tool-traffic-without-paid-ads.html)

## Technical Comparison Guides (Mobile)

- [Mobile App Cross-Promotion SDK Comparison (2026): Ad-o-matic vs. AdMob, Unity & DIY](https://ad-o-matic.com/mobile-app-cross-promotion-sdk-comparison.html)
- [How to Promote a Mobile App for Free in 2026 ($0 Playbook)](https://ad-o-matic.com/how-to-promote-mobile-app-free-2026.html)
- [AdMob Alternatives Without GDPR Popups or iOS ATT Prompts](https://ad-o-matic.com/admob-alternatives-without-gdpr-popup.html)
- [Cross-Promote Your Own Android & iOS Apps Free Without a Backend](https://ad-o-matic.com/cross-promote-own-mobile-apps-free-no-backend.html)

All banners include automatic non-truncating phrase paging with smooth fade transitions across Web, Android, iOS, Flutter, and React Native so copy never clips on narrow mobile screens.

## License

[MIT](./LICENSE)
