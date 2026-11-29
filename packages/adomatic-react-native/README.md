# adomatic-react-native

[![npm version](https://img.shields.io/npm/v/adomatic-react-native.svg)](https://www.npmjs.com/package/adomatic-react-native)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)

Zero-dependency 1-line React Native / Expo cross-promotion banner (`HouseAdBanner`) for [Ad-o-matic](https://ad-o-matic.com).

## Features

- Zero native modules or extra third-party dependencies.
- Zero GAID/IDFA tracking and no GDPR consent popup needed.
- Automatic optional AdMob / custom-view cap-overflow fallback (`fallbackAdmobUnitId`, `renderFallback`, `onFallbackStateChanged`).
- Official Google Play & Apple App Store link lock on both server and client.

## Install

```bash
npm install adomatic-react-native
```

For single-file usage without adding a package dependency, see [`HouseAdBanner.tsx`](https://ad-o-matic.com/sdk/HouseAdBanner.tsx).

## Usage

```tsx
import { HouseAdBanner } from 'adomatic-react-native';

<HouseAdBanner
  appId="io.studio.chordtuner"
  bannerText="Offline guitar tuner & chord charts"
  targetAudience="guitarists, musicians, songwriting, global, 18-44"
/>
```

## License

MIT
