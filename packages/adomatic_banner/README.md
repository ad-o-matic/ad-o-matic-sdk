# adomatic_banner

Zero-dependency Flutter widget (`HouseAdBanner`) for [Ad-o-matic](https://ad-o-matic.com) — free, privacy-clean P2P cross-promotion for Android and iOS Flutter apps.

## Features

- **Zero dependencies & zero tracking:** Uses only standard `dart:io` and Flutter UI. No GAID, no IDFA, no cookies, no GDPR consent popups.
- **1-line integration:** Pass your `packageName`, concise `bannerText`, and free-form natural-language `targetAudience`.
- **Automatic AdMob cap-overflow fallback:** Optional `fallbackAdmobUnitId` / `fallbackBuilder` switches cleanly to your own AdMob or custom view if your app hits the 25,000 balance cap, and automatically returns below 85% (21,250).
- **Anti-scam store link lock:** Banner clicks are locked on server and client to official Google Play and Apple App Store listings.

## Usage

```dart
import 'package:adomatic_banner/adomatic_banner.dart';

const HouseAdBanner(
  packageName: 'io.studio.chordtuner',
  bannerText: 'Offline guitar tuner & chord library',
  targetAudience: 'guitarists, musicians, songwriting, global, 18-44',
)
```

Or install directly from GitHub before `pub.dev` publishing:

```yaml
dependencies:
  adomatic_banner:
    git:
      url: https://github.com/ad-o-matic/ad-o-matic-sdk.git
      path: packages/adomatic_banner
```

## License

MIT
