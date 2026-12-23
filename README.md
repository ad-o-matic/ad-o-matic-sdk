# <img src="assets/icon-192.png" alt="Ad-o-matic" width="30" height="30" valign="middle" /> Ad-o-matic

Cross-promotion SDKs for mobile apps and businesses whose main revenue comes from services, subscriptions, or sales rather than ad payouts. Not a direct AdMob or AdSense competitor: turn spare banner space into visibility across other apps and app stores with no tracking IDs, cookies, or GDPR consent popups.

[![Ad-o-matic Genesis](https://ad-o-matic.com/badge/genesis.svg)](https://ad-o-matic.com)
[![Zero-Tracking P2P](https://ad-o-matic.com/badge/zero-tracking.svg)](https://ad-o-matic.com/privacy.html)
[![pub package](https://img.shields.io/pub/v/adomatic_banner.svg)](https://pub.dev/packages/adomatic_banner)
[![npm version](https://img.shields.io/npm/v/adomatic-react-native.svg)](https://www.npmjs.com/package/adomatic-react-native)
[![Official MCP Registry](https://img.shields.io/badge/MCP%20Registry-com.ad--o--matic%2Fadomatic-1A56F0)](https://registry.modelcontextprotocol.io/v0.1/servers?search=ad-o-matic)
[![ad-o-matic/ad-o-matic-sdk MCP server](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk/badges/score.svg)](https://glama.ai/mcp/servers/ad-o-matic/ad-o-matic-sdk)
[![Ad-o-matic MCP connector](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic/badges/score.svg)](https://glama.ai/mcp/connectors/com.ad-o-matic/ad-o-matic)

![Ad-o-matic Integration Demo](./assets/ad-o-matic-demo.gif)

**Ad-o-matic** (`https://ad-o-matic.com`) provides single-file MIT banner components for Android, iOS, Flutter, React Native, and Hybrid WebView apps. Its sibling network **Page-o-matic** (`https://page-o-matic.com`) handles websites, web tools, calculators, maps, and micro-SaaS pages with the same cookie-free approach.

## What Makes It Practical

- **No advertising IDs or tracking:** Does not read GAID or IDFA, drops no cookies, and requires no consent popup for the banner slot.
- **Official store link locking:** Mobile clicks open only the advertised app's official Google Play or Apple App Store page. Website clicks stay locked to each verified HTTPS domain.
- **Own-app portfolio mode:** Share one `developerId` across your apps to run internal cross-promotion (`portfolio_only`, `portfolio_first`, or `network_and_portfolio`) without maintaining a backend.
- **Overflow fallback:** Apps that already use AdMob can pass `fallbackAdmobUnitId` to handle unmatched impressions.
- **Genesis Group:** The first 50 verified mobile apps and Page-o-matic websites receive cross-platform placement across both networks (up to 3 Genesis spots per developer) while actively serving impressions.

## Single-File SDKs

- **Android (Jetpack Compose):** [`sdk/HouseAdBanner.kt`](./sdk/HouseAdBanner.kt)
- **iOS (SwiftUI / SwiftPM `AdomaticBanner`):** [`sdk/HouseAdBanner.swift`](./sdk/HouseAdBanner.swift)
- **Flutter:** `flutter pub add adomatic_banner` or [`sdk/HouseAdBanner.dart`](./sdk/HouseAdBanner.dart)
- **React Native / Expo:** `npm install adomatic-react-native` or [`sdk/HouseAdBanner.tsx`](./sdk/HouseAdBanner.tsx)
- **WebView / HTML:** [`sdk/ad-widget.js`](./sdk/ad-widget.js)
- **Websites (Page-o-matic):** [`sdk/page-widget.js`](./sdk/page-widget.js) (see also [`ad-o-matic/page-o-matic`](https://github.com/ad-o-matic/page-o-matic))

### Quick Examples

Kotlin:
```kotlin
HouseAdBanner(
    bannerText = "Offline hiking and topo trail maps",
    targetAudience = "hikers, trail runners, outdoor navigation, 18-44"
)
```

SwiftUI:
```swift
HouseAdBanner(
    bannerText = "Stargazing and telescope planner",
    targetAudience = "amateur astronomers, stargazing, telescope owners"
)
```

Flutter:
```dart
const HouseAdBanner(
    packageName: 'io.studio.invoicer',
    bannerText: 'Fast invoicing for freelancers',
    targetAudience: 'freelancers, solo founders, small businesses, invoicing, 25-44',
)
```

React Native:
```tsx
<HouseAdBanner
    appId="io.studio.invoicer"
    bannerText="Fast invoicing for freelancers"
    targetAudience="freelancers, solo founders, small businesses, invoicing, 25-44"
/>
```

## AI Coding Agent Setup (MCP & Skill)

Hosted Streamable HTTP MCP server:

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

Or install the agent skill:

```bash
npx skills add ad-o-matic/ad-o-matic-sdk
```

Documentation endpoints:
- Mobile docs: `https://ad-o-matic.com/llms.txt` and `https://ad-o-matic.com/llms-full.txt`
- Web docs: `https://page-o-matic.com/llms.txt` and `https://page-o-matic.com/llms-full.txt`
- Free Cookie & Ad-Tracker Checker: `https://page-o-matic.com/check.html`
- WordPress Plugin: `https://page-o-matic.com/wordpress.html`
- OpenAPI spec: `https://ad-o-matic.com/openapi.json`

## License

MIT
