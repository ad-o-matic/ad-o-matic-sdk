## 5.9.0

- Added automatic balance-cap overflow fallback (`fallbackAdmobUnitId`, `fallbackBuilder`, `onFallbackStateChanged`) with `ADMOB_MEDIATION` / `CLEAN_UI_HIDE` switching and automatic return below 85% hysteresis threshold.
- Zero external third-party dependencies (`dart:async`, `dart:convert`, `dart:io`, `package:flutter/material.dart`).
- Immutable official Google Play / Apple App Store download link lock on both server and client SDK.
