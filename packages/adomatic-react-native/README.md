# adomatic-react-native

Zero-dependency 1-line React Native / Expo cross-promotion banner (`HouseAdBanner`) for [Ad-o-matic](https://ad-o-matic.com).

## Features

- Zero native modules or extra third-party dependencies.
- Zero GAID/IDFA tracking and no GDPR consent popup needed.
- Automatic optional AdMob / custom-view cap-overflow fallback (`fallbackAdmobUnitId`, `renderFallback`, `onFallbackStateChanged`).
- Official Google Play & Apple App Store link lock on both server and client.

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
