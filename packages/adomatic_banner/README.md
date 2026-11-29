# adomatic_banner

[![pub package](https://img.shields.io/pub/v/adomatic_banner.svg)](https://pub.dev/packages/adomatic_banner)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)

Zero-dependency Flutter widget (`HouseAdBanner`) for [Ad-o-matic](https://ad-o-matic.com) — free, privacy-clean P2P cross-promotion for Android and iOS Flutter apps.

## Features

- **Zero dependencies & zero tracking:** Uses only standard `dart:io` and Flutter UI. No GAID, no IDFA, no cookies, no GDPR consent popups.
- **1-line integration:** Pass your `packageName`, concise `bannerText`, and free-form natural-language `targetAudience`.
- **Automatic AdMob cap-overflow fallback:** Optional `fallbackAdmobUnitId` / `fallbackBuilder` switches cleanly to your own AdMob or custom view if your app hits the 25,000 balance cap, and automatically returns below 85% (21,250).
- **Anti-scam store link lock:** Banner clicks are locked on server and client to official Google Play and Apple App Store listings.

## Install

```bash
flutter pub add adomatic_banner
```

Or add to `pubspec.yaml`:

```yaml
dependencies:
  adomatic_banner: ^5.9.0
```

## Usage

```dart
import 'package:adomatic_banner/adomatic_banner.dart';

const HouseAdBanner(
  packageName: 'io.studio.chordtuner',
  bannerText: 'Offline guitar tuner & chord library',
  targetAudience: 'guitarists, musicians, songwriting, global, 18-44',
)
```

For single-file usage without adding a package dependency, see [`HouseAdBanner.dart`](https://ad-o-matic.com/sdk/HouseAdBanner.dart).

## License

MIT
