// Official Ad-o-matic Single-File Zero-Dependency Flutter SDK (https://ad-o-matic.com/sdk/HouseAdBanner.dart)
// Supports Android & iOS Flutter apps with zero external pubspec.yaml dependencies.
//
// 1-Line Usage:
//   HouseAdBanner(
//     packageName: 'com.company.app',
//     bannerText: 'Short benefit-driven description of your app',
//     targetAudience: 'describe who this app is built for, 25-44',
//   )

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Color? _parseHexColor(String? raw) {
  if (raw == null) return null;
  var s = raw.trim();
  if (s.startsWith('#')) s = s.substring(1);
  if (s.length == 6) s = 'FF$s';
  if (s.length != 8) return null;
  final parsed = int.tryParse(s, radix: 16);
  if (parsed == null) return null;
  return Color(parsed);
}

class HouseAdThemeColors {
  final Color? surfaceBg;
  final Color? borderCol;
  final Color? inkPrimary;
  final Color? inkSecondary;
  final Color? ctaBg;
  final Color? hairline;
  final Color? prefixCol;
  final Color? brandCol;
  final Color? genesisCol;

  const HouseAdThemeColors({
    this.surfaceBg,
    this.borderCol,
    this.inkPrimary,
    this.inkSecondary,
    this.ctaBg,
    this.hairline,
    this.prefixCol,
    this.brandCol,
    this.genesisCol,
  });
}

class HouseAdUiConfig {
  final bool footerVisible;
  final bool showDivider;
  final double dividerHeight;
  final double dividerInsetH;
  final double footerPaddingH;
  final double footerPaddingTop;
  final double footerPaddingBottom;
  final String poweredPrefix;
  final String poweredBrand;
  final double poweredPrefixSize;
  final double poweredBrandSize;
  final String genesisLabel;
  final double genesisFontSize;
  final double genesisLetterSpacing;
  final double crownWidth;
  final double crownHeight;
  final double crownGap;
  final bool showCrown;
  final Map<String, HouseAdThemeColors> themeOverrides;

  const HouseAdUiConfig({
    this.footerVisible = true,
    this.showDivider = true,
    this.dividerHeight = 0.6,
    this.dividerInsetH = 8.0,
    this.footerPaddingH = 8.0,
    this.footerPaddingTop = 2.5,
    this.footerPaddingBottom = 3.0,
    this.poweredPrefix = 'Powered by ',
    this.poweredBrand = 'ad-o-matic',
    this.poweredPrefixSize = 6.8,
    this.poweredBrandSize = 8.8,
    this.genesisLabel = 'Genesis Member',
    this.genesisFontSize = 7.8,
    this.genesisLetterSpacing = 0.35,
    this.crownWidth = 9.0,
    this.crownHeight = 7.5,
    this.crownGap = 3.0,
    this.showCrown = true,
    this.themeOverrides = const {},
  });

  factory HouseAdUiConfig.fromJson(Map<String, dynamic>? obj) {
    if (obj == null) return const HouseAdUiConfig();
    double numOr(String k, double fallback, double min, double max) {
      final v = obj[k];
      if (v is num && !v.isNaN && !v.isInfinite) {
        return v.toDouble().clamp(min, max).toDouble();
      }
      return fallback;
    }

    String strOr(String k, String fallback, {int maxLen = 40}) {
      final v = obj[k];
      if (v is String) {
        return v.length > maxLen ? v.substring(0, maxLen) : v;
      }
      return fallback;
    }

    final themes = <String, HouseAdThemeColors>{};
    final rawThemes = obj['themes'];
    if (rawThemes is Map<String, dynamic>) {
      for (final entry in rawThemes.entries) {
        final t = entry.value;
        if (t is! Map<String, dynamic>) continue;
        final baseDivider = _parseHexColor(t['divider'] as String?);
        final divAlphaRaw = t['dividerAlpha'];
        final divAlpha = (divAlphaRaw is num && !divAlphaRaw.isNaN)
            ? divAlphaRaw.toDouble().clamp(0.05, 1.0).toDouble()
            : null;
        themes[entry.key] = HouseAdThemeColors(
          surfaceBg: _parseHexColor(t['surfaceBg'] as String?),
          borderCol: _parseHexColor(t['borderCol'] as String?),
          inkPrimary: _parseHexColor(t['inkPrimary'] as String?),
          inkSecondary: _parseHexColor(t['inkSecondary'] as String?),
          ctaBg: _parseHexColor(t['ctaBg'] as String?),
          hairline: baseDivider == null
              ? null
              : (divAlpha != null
                  ? baseDivider.withAlpha((divAlpha * 255).round().clamp(0, 255))
                  : baseDivider),
          prefixCol: _parseHexColor(t['prefix'] as String?),
          brandCol: _parseHexColor(t['brand'] as String?),
          genesisCol: _parseHexColor(t['genesis'] as String?),
        );
      }
    }

    return HouseAdUiConfig(
      footerVisible: obj['footerVisible'] is bool
          ? obj['footerVisible'] as bool
          : true,
      showDivider:
          obj['showDivider'] is bool ? obj['showDivider'] as bool : true,
      dividerHeight: numOr('dividerHeight', 0.6, 0.2, 3.0),
      dividerInsetH: numOr('dividerInsetH', 8.0, 0.0, 24.0),
      footerPaddingH: numOr('footerPaddingH', 8.0, 0.0, 24.0),
      footerPaddingTop: numOr('footerPaddingTop', 2.5, 0.0, 12.0),
      footerPaddingBottom: numOr('footerPaddingBottom', 3.0, 0.0, 12.0),
      poweredPrefix: strOr('poweredPrefix', 'Powered by '),
      poweredBrand: strOr('poweredBrand', 'ad-o-matic'),
      poweredPrefixSize: numOr('poweredPrefixSize', 6.8, 5.0, 14.0),
      poweredBrandSize: numOr('poweredBrandSize', 8.8, 6.0, 16.0),
      genesisLabel: strOr('genesisLabel', 'Genesis Member'),
      genesisFontSize: numOr('genesisFontSize', 7.8, 5.0, 14.0),
      genesisLetterSpacing: numOr('genesisLetterSpacing', 0.35, 0.0, 2.0),
      crownWidth: numOr('crownWidth', 9.0, 4.0, 20.0),
      crownHeight: numOr('crownHeight', 7.5, 4.0, 20.0),
      crownGap: numOr('crownGap', 3.0, 0.0, 12.0),
      showCrown: obj['showCrown'] is bool ? obj['showCrown'] as bool : true,
      themeOverrides: themes,
    );
  }
}

class HouseAdData {
  final String? campaignId;
  final String appId;
  final String title;
  final String description;
  final String iconUrl;
  final String storeUrl;
  final String? customBannerUrl;
  final String bannerSize;
  final String bannerTheme;
  final String fallbackType;
  final String? admobUnitId;
  final bool active;
  final bool capReached;
  final int recheckAfterSeconds;
  final bool isGenesisMember;
  final HouseAdUiConfig uiConfig;

  const HouseAdData({
    this.campaignId,
    required this.appId,
    required this.title,
    required this.description,
    required this.iconUrl,
    required this.storeUrl,
    this.customBannerUrl,
    this.bannerSize = '320x50',
    this.bannerTheme = 'modern_clean',
    this.fallbackType = 'NONE',
    this.admobUnitId,
    this.active = true,
    this.capReached = false,
    this.recheckAfterSeconds = 60,
    this.isGenesisMember = false,
    this.uiConfig = const HouseAdUiConfig(),
  });
}

class HouseAdBanner extends StatefulWidget {
  final String packageName;
  final String appTitle;
  final String bannerText;
  final String? bannerImageUrl;
  final String bannerImageFit;
  final double bannerHeight;
  final String targetAudience;
  final String? lang;
  final String apiKey;
  final String? developerId;
  final String? fallbackAdmobUnitId;
  final Widget Function(BuildContext context, String? admobUnitId)? fallbackBuilder;
  final void Function(bool inFallback, String? admobUnitId)? onFallbackStateChanged;
  final FutureOr<void> Function(Uri storeUri)? onOpenStore;

  const HouseAdBanner({
    super.key,
    this.packageName = '',
    this.appTitle = '',
    this.bannerText = '',
    this.bannerImageUrl,
    this.bannerImageFit = 'cover',
    this.bannerHeight = 60.0,
    this.targetAudience = '',
    this.lang,
    this.apiKey = 'auto',
    this.developerId,
    this.fallbackAdmobUnitId,
    this.fallbackBuilder,
    this.onFallbackStateChanged,
    this.onOpenStore,
  });

  /// Immutable Anti-Scam Store Link Lock: opens ONLY official Google Play or Apple App Store pages.
  static Uri? resolveLockedStoreUri({
    required String adAppId,
    required String rawStoreUrl,
    required bool isIos,
  }) {
    final pkg = adAppId.trim();
    if (pkg == 'aom_founder_treasury') {
      try {
        final u = Uri.parse(rawStoreUrl.trim());
        if (u.scheme == 'https' &&
            (u.host == 'play.google.com' || u.host == 'apps.apple.com')) {
          return u;
        }
      } catch (_) {}
      return Uri.parse('https://ad-o-matic.com/');
    }

    if (isIos) {
      try {
        final u = Uri.parse(rawStoreUrl.trim());
        if (u.scheme == 'https' &&
            u.host.toLowerCase() == 'apps.apple.com' &&
            u.path.startsWith('/app/')) {
          return u;
        }
      } catch (_) {}
      return Uri.parse('https://ad-o-matic.com/');
    }

    final validPkg =
        RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z0-9_-]+)+$').hasMatch(pkg);
    if (!validPkg) return null;

    try {
      final u = Uri.parse(rawStoreUrl.trim());
      if (u.scheme == 'https' &&
          u.host.toLowerCase() == 'play.google.com' &&
          u.path == '/store/apps/details' &&
          u.queryParameters['id']?.toLowerCase() == pkg.toLowerCase()) {
        return Uri.https('play.google.com', '/store/apps/details', {
          'id': pkg,
          if (u.queryParameters['referrer'] != null)
            'referrer': u.queryParameters['referrer']!,
        });
      }
    } catch (_) {}

    return Uri.https('play.google.com', '/store/apps/details', {'id': pkg});
  }

  @override
  State<HouseAdBanner> createState() => _HouseAdBannerState();
}

class _HouseAdBannerState extends State<HouseAdBanner>
    with WidgetsBindingObserver {
  static const String _primaryBase = 'https://ad-o-matic.com';

  HouseAdData? _currentAd;
  String? _currentNonce;
  String? _activeImpressionNonce;
  String? _activeReportNonce;
  String? _lastCampaignId;
  Timer? _visibilityTick;
  int _visibleAccumMs = 0;
  int _rotationAccumMs = 0;
  int _recheckIntervalMs = 60000;
  bool _wasInFallback = false;
  bool _verifiedCurrentAd = false;
  bool _appResumed = true;

  void _notifyFallbackTransition(bool inFallback, String? admobId) {
    if (inFallback != _wasInFallback) {
      _wasInFallback = inFallback;
      widget.onFallbackStateChanged?.call(inFallback, admobId);
    }
  }

  String _adBadgeLabel = 'AD';
  String _reportTitle = 'Report Ad';
  String _reportPrompt =
      'Report this ad for inappropriate content or a broken link?';
  String _cancelLabel = 'Cancel';
  String _reportConfirmLabel = 'Report';

  bool get _isIos => !kIsWeb && Platform.isIOS;

  String get _effectivePackage =>
      widget.packageName.trim().isNotEmpty ? widget.packageName.trim() : 'auto';

  String get _effectiveTitle =>
      widget.appTitle.trim().isNotEmpty ? widget.appTitle.trim() : 'App';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final customImg = widget.bannerImageUrl?.trim();
    _currentAd = HouseAdData(
      appId: _effectivePackage,
      title: _effectiveTitle,
      description: widget.bannerText.trim().isNotEmpty
          ? widget.bannerText.trim()
          : 'Discover $_effectiveTitle',
      iconUrl: '',
      storeUrl: _isIos
          ? 'https://apps.apple.com'
          : 'https://play.google.com/store/apps/details?id=$_effectivePackage',
      customBannerUrl:
          (customImg != null && customImg.isNotEmpty) ? customImg : null,
      isGenesisMember: false,
    );
    _loadNextAd();
    _startViewabilityAndRotationLoop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
  }

  String _resolveLangCode() {
    final explicit = (widget.lang ?? '').trim().toLowerCase();
    if (explicit.length >= 2) return explicit.substring(0, 2);
    return WidgetsBinding.instance.platformDispatcher.locale.languageCode
        .toLowerCase();
  }

  Map<String, String> _commonHeaders() => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-App-Package': _effectivePackage,
        'X-App-Debug-Build': kDebugMode ? '1' : '0',
        if (widget.targetAudience.trim().isNotEmpty)
          'X-Target-Audience': widget.targetAudience.trim(),
        if ((widget.developerId ?? '').trim().isNotEmpty)
          'X-Developer-Id': widget.developerId!.trim(),
      };

  Future<String?> _requestJson({
    required String pathAndQuery,
    required String method,
    String? jsonBody,
  }) async {
    if (kIsWeb) return null;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final uri = Uri.parse('$_primaryBase$pathAndQuery');
      final req = method == 'POST'
          ? await client.postUrl(uri)
          : await client.getUrl(uri);
      _commonHeaders().forEach(req.headers.set);
      if (method == 'POST' && jsonBody != null) {
        final bytes = utf8.encode(jsonBody);
        req.contentLength = bytes.length;
        req.add(bytes);
      }
      final resp = await req.close().timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        return await resp.transform(utf8.decoder).join();
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    return null;
  }

  Future<void> _loadNextAd() async {
    final platformParam = _isIos ? 'ios' : 'android';
    final dbgFlag = kDebugMode ? '1' : '0';
    final langCode = _resolveLangCode();
    final qs = Uri(queryParameters: {
      'apiKey': widget.apiKey,
      'packageName': _effectivePackage,
      'appTitle': _effectiveTitle,
      'buildBannerText': widget.bannerText.trim(),
      if ((widget.bannerImageUrl ?? '').trim().isNotEmpty)
        'buildBannerImage': widget.bannerImageUrl!.trim(),
      'platform': platformParam,
      'lang': langCode,
      'isDebugBuild': dbgFlag,
      if (_lastCampaignId != null && _lastCampaignId!.isNotEmpty)
        'excludeCampaignId': _lastCampaignId!,
      if (widget.targetAudience.trim().isNotEmpty)
        'targetAudience': widget.targetAudience.trim(),
      if ((widget.developerId ?? '').trim().isNotEmpty)
        'developerId': widget.developerId!.trim(),
      if (widget.fallbackBuilder != null ||
          (widget.fallbackAdmobUnitId ?? '').trim().isNotEmpty)
        'hasFallback': '1',
      if ((widget.fallbackAdmobUnitId ?? '').trim().isNotEmpty)
        'fallbackAdmobUnitId': widget.fallbackAdmobUnitId!.trim(),
    }).query;

    final bodyStr = await _requestJson(
      pathAndQuery: '/api/v1/ad/request?$qs',
      method: 'GET',
    );
    if (!mounted || bodyStr == null) return;

    try {
      final json = jsonDecode(bodyStr) as Map<String, dynamic>;
      final fallbackType = (json['fallbackType'] as String?) ?? 'NONE';
      final admobId = (json['admobUnitId'] as String?)?.trim();
      final rawRecheck = json['recheckAfterSeconds'];
      final recheckSec = (rawRecheck is num ? rawRecheck.toInt() : 60).clamp(15, 300);
      final resolvedFallbackUnit =
          (admobId != null && admobId.isNotEmpty) ? admobId : widget.fallbackAdmobUnitId?.trim();
      final adObj = json['ad'] as Map<String, dynamic>?;
      final nonce = json['nonce'] as String?;
      final uiMap = json['uiStrings'] as Map<String, dynamic>?;

      if (uiMap != null) {
        _adBadgeLabel =
            (uiMap['adBadge'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['adBadge'] as String).trim()
                : _adBadgeLabel;
        _reportTitle =
            (uiMap['reportTitle'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['reportTitle'] as String).trim()
                : _reportTitle;
        _reportPrompt =
            (uiMap['reportPrompt'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['reportPrompt'] as String).trim()
                : _reportPrompt;
        _cancelLabel =
            (uiMap['cancelBtn'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['cancelBtn'] as String).trim()
                : _cancelLabel;
        _reportConfirmLabel =
            (uiMap['confirmReportBtn'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['confirmReportBtn'] as String).trim()
                : _reportConfirmLabel;
      }

      if (json['capReached'] == true ||
          json['hideSlot'] == true ||
          (adObj == null &&
              (fallbackType == 'CLEAN_UI_HIDE' ||
                  fallbackType == 'ADMOB_MEDIATION'))) {
        _recheckIntervalMs = recheckSec * 1000;
        _rotationAccumMs = 0;
        setState(() {
          _currentAd = HouseAdData(
            appId: _effectivePackage,
            title: '',
            description: '',
            iconUrl: '',
            storeUrl: '',
            fallbackType: fallbackType,
            admobUnitId: resolvedFallbackUnit,
            active: false,
            capReached: true,
            recheckAfterSeconds: recheckSec,
          );
        });
        _notifyFallbackTransition(true, resolvedFallbackUnit);
        return;
      }

      final uiCfg = HouseAdUiConfig.fromJson(
        json['uiConfig'] is Map<String, dynamic>
            ? json['uiConfig'] as Map<String, dynamic>
            : null,
      );

      if (adObj != null) {
        _currentNonce = (nonce != null && nonce.isNotEmpty) ? nonce : null;
        _activeImpressionNonce = _currentNonce;
        _activeReportNonce = _currentNonce;
        _visibleAccumMs = 0;
        _rotationAccumMs = 0;
        _recheckIntervalMs = recheckSec * 1000;
        _verifiedCurrentAd = false;
        final cid = adObj['campaignId'] as String?;
        if (cid != null && cid.isNotEmpty) _lastCampaignId = cid;

        setState(() {
          _currentAd = HouseAdData(
            campaignId: cid,
            appId: (adObj['appId'] as String?) ?? _effectivePackage,
            title: (adObj['title'] as String?) ?? _effectiveTitle,
            description:
                (adObj['description'] as String?) ?? widget.bannerText.trim(),
            iconUrl: (adObj['iconUrl'] as String?) ?? '',
            storeUrl: (adObj['storeUrl'] as String?) ??
                (_isIos
                    ? 'https://apps.apple.com'
                    : 'https://play.google.com/store/apps/details?id=$_effectivePackage'),
            customBannerUrl: adObj['customBannerUrl'] as String?,
            bannerSize: (adObj['bannerSize'] as String?) ?? '320x50',
            bannerTheme: (adObj['bannerTheme'] as String?) ?? 'modern_clean',
            fallbackType: fallbackType,
            admobUnitId: resolvedFallbackUnit,
            active: true,
            capReached: false,
            recheckAfterSeconds: recheckSec,
            isGenesisMember: (adObj['isGenesisMember'] as bool?) ?? false,
            uiConfig: uiCfg,
          );
        });
        final nowFallbackFromAd =
            fallbackType == 'ADMOB_MEDIATION' && widget.fallbackBuilder != null;
        _notifyFallbackTransition(nowFallbackFromAd, resolvedFallbackUnit);
      }
    } catch (_) {}
  }

  void _startViewabilityAndRotationLoop() {
    _visibilityTick?.cancel();
    final rotationIntervalMs = kDebugMode ? 10000 : 45000;
    _visibilityTick = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      _rotationAccumMs += 500;
      final isFallbackMode = _currentAd == null ||
          _currentAd!.active == false ||
          _currentAd!.fallbackType == 'CLEAN_UI_HIDE' ||
          (_currentAd!.fallbackType == 'ADMOB_MEDIATION' &&
              (_currentAd!.capReached || widget.fallbackBuilder != null));
      if (!isFallbackMode && _appResumed && !_verifiedCurrentAd && _currentAd?.active == true) {
        _visibleAccumMs += 500;
        if (_visibleAccumMs >= 2500) {
          _verifiedCurrentAd = true;
          _verifyImpression(_visibleAccumMs / 1000.0);
        }
      }
      final targetIntervalMs =
          isFallbackMode ? _recheckIntervalMs : rotationIntervalMs;
      if (_rotationAccumMs >= targetIntervalMs) {
        _rotationAccumMs = 0;
        _loadNextAd();
      }
    });
  }

  Future<void> _verifyImpression(double durationSec) async {
    final nonce = _currentNonce;
    if (nonce == null) return;
    _currentNonce = null;
    final body = jsonEncode({
      'apiKey': widget.apiKey,
      'nonce': nonce,
      'viewDurationSeconds': durationSec,
      'bannerSize': _currentAd?.bannerSize ?? '320x50',
      'packageName': _effectivePackage,
      'renderedWidthDp': 340.0,
      'renderedHeightDp': 60.0,
      'visibleRatio': 1.0,
    });
    await _requestJson(
      pathAndQuery: '/api/v1/ad/verify',
      method: 'POST',
      jsonBody: body,
    );
  }

  Future<void> _handleTap(HouseAdData ad) async {
    final safeUri = HouseAdBanner.resolveLockedStoreUri(
      adAppId: ad.appId,
      rawStoreUrl: ad.storeUrl,
      isIos: _isIos,
    );
    if (safeUri == null) return;

    final cn = _activeImpressionNonce;
    _activeImpressionNonce = null;
    if (cn != null) {
      final body = jsonEncode({
        'campaignId': ad.campaignId ?? ad.appId,
        'targetPeerAppId': ad.appId,
        'publisherApiKey': widget.apiKey,
        'nonce': cn,
        'packageName': _effectivePackage,
      });
      unawaited(
        _requestJson(
          pathAndQuery: '/api/v1/ad/click',
          method: 'POST',
          jsonBody: body,
        ),
      );
    }

    if (widget.onOpenStore != null) {
      await widget.onOpenStore!(safeUri);
    }
  }

  Future<void> _reportCurrentAd(HouseAdData ad) async {
    final rn = _activeReportNonce;
    if (rn == null) return;
    _activeReportNonce = null;
    final body = jsonEncode({
      'ad_id': ad.campaignId ?? ad.appId,
      'nonce': rn,
      'reason': 'inappropriate',
    });
    await _requestJson(
      pathAndQuery: '/api/v1/ad/report',
      method: 'POST',
      jsonBody: body,
    );
    if (mounted) {
      _loadNextAd();
    }
  }

  Future<void> _showReportDialog(HouseAdData ad) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_reportTitle),
        content: Text(_reportPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_cancelLabel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _reportCurrentAd(ad);
            },
            child: Text(_reportConfirmLabel),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _visibilityTick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _currentAd;
    final inFallback = ad == null ||
        !ad.active ||
        ad.fallbackType == 'CLEAN_UI_HIDE' ||
        (ad.fallbackType == 'ADMOB_MEDIATION' &&
            (ad.capReached || widget.fallbackBuilder != null));
    if (inFallback) {
      if (ad != null &&
          ad.fallbackType == 'ADMOB_MEDIATION' &&
          widget.fallbackBuilder != null) {
        return widget.fallbackBuilder!(
          context,
          ad.admobUnitId ?? widget.fallbackAdmobUnitId,
        );
      }
      return const SizedBox.shrink();
    }

    final systemDark = Theme.of(context).brightness == Brightness.dark;
    final uiCfg = ad.uiConfig;
    final palette = _resolveThemePalette(ad.bannerTheme, systemDark, uiCfg);
    final isDark = systemDark || ad.bannerTheme == 'modern_dark';
    final bannerBg = palette.surfaceBg;
    final borderCol = palette.borderCol;
    final inkPrimary = palette.inkPrimary;
    final inkSecondary = palette.inkSecondary;

    final customBanner = (ad.customBannerUrl ?? '').trim();
    final hasCustomImage = customBanner.startsWith('https://');
    final clampedHeight = widget.bannerHeight.clamp(50.0, 120.0);

    return Material(
      color: bannerBg,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: borderCol, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                InkWell(
                  onTap: () => _handleTap(ad),
                  child: hasCustomImage
                      ? SizedBox(
                          width: double.infinity,
                          height: clampedHeight,
                          child: Image.network(
                            customBanner,
                            fit: widget.bannerImageFit.toLowerCase() == 'contain'
                                ? BoxFit.contain
                                : BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        )
                      : Container(
                          constraints: const BoxConstraints(minHeight: 54),
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF1D2024)
                                      : const Color(0xFFF1F5F9),
                                  border: Border.all(color: borderCol),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ad.iconUrl.startsWith('https://')
                                    ? Image.network(
                                        ad.iconUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.apps_sharp,
                                          size: 18,
                                          color: inkSecondary.withAlpha(178),
                                        ),
                                      )
                                    : Icon(
                                        Icons.apps_sharp,
                                        size: 18,
                                        color: inkSecondary.withAlpha(178),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 16),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 0.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: inkSecondary.withAlpha(20),
                                              border: Border.all(
                                                color: inkSecondary.withAlpha(90),
                                                width: 0.7,
                                              ),
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                            child: Text(
                                              _adBadgeLabel,
                                              style: TextStyle(
                                                fontSize: 7.5,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.4,
                                                height: 1.1,
                                                color: inkSecondary.withAlpha(215),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              ad.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w600,
                                                height: 1.15,
                                                color: inkPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (ad.description.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        ad.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.6,
                                          height: 1.2,
                                          color: inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _showReportDialog(ad),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.info_outline,
                        size: 12,
                        color: inkSecondary.withAlpha(108),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (uiCfg.footerVisible && uiCfg.showDivider)
              Container(
                height: uiCfg.dividerHeight,
                margin: EdgeInsets.symmetric(horizontal: uiCfg.dividerInsetH),
                color: palette.hairline,
              ),
            if (uiCfg.footerVisible) _buildAttributionFooter(ad, palette, uiCfg),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributionFooter(
    HouseAdData ad,
    _AdomaticThemePalette palette,
    HouseAdUiConfig uiCfg,
  ) {
    final prefixCol = palette.prefixCol;
    final brandCol = palette.brandCol;
    final genesisCol = palette.genesisCol;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        uiCfg.footerPaddingH,
        uiCfg.footerPaddingTop,
        uiCfg.footerPaddingH,
        uiCfg.footerPaddingBottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                widget.onOpenStore?.call(Uri.parse('https://ad-o-matic.com/'));
              },
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: uiCfg.poweredPrefix,
                      style: TextStyle(
                        fontSize: uiCfg.poweredPrefixSize,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.1,
                        height: 1.0,
                        color: prefixCol,
                      ),
                    ),
                    TextSpan(
                      text: uiCfg.poweredBrand,
                      style: TextStyle(
                        fontSize: uiCfg.poweredBrandSize,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                        height: 1.0,
                        color: brandCol,
                      ),
                    ),
                  ],
                ),
                textScaler: TextScaler.noScaling,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (ad.isGenesisMember && uiCfg.genesisLabel.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                widget.onOpenStore?.call(
                  Uri.parse('https://ad-o-matic.com/#genesis-members'),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    uiCfg.genesisLabel,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: 'Science Gothic',
                      fontFamilyFallback: const [
                        'Science Gothic',
                        'Orbitron',
                        'Rajdhani',
                        'Eurostile',
                        'sans-serif',
                      ],
                      fontSize: uiCfg.genesisFontSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing: uiCfg.genesisLetterSpacing,
                      height: 1.0,
                      color: genesisCol,
                    ),
                  ),
                  if (uiCfg.showCrown) ...[
                    SizedBox(width: uiCfg.crownGap),
                    CustomPaint(
                      size: Size(uiCfg.crownWidth, uiCfg.crownHeight),
                      painter: const _GenesisCrownPainter(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AdomaticThemePalette {
  final Color surfaceBg;
  final Color borderCol;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color hairline;
  final Color prefixCol;
  final Color brandCol;
  final Color genesisCol;

  const _AdomaticThemePalette({
    required this.surfaceBg,
    required this.borderCol,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.hairline,
    required this.prefixCol,
    required this.brandCol,
    required this.genesisCol,
  });
}

_AdomaticThemePalette _resolveThemePalette(
  String bannerTheme,
  bool systemDark,
  HouseAdUiConfig uiCfg,
) {
  final String themeKey;
  final _AdomaticThemePalette base;
  if (bannerTheme == 'modern_dark' || (systemDark && bannerTheme != 'modern_blue' && bannerTheme != 'modern_emerald')) {
    themeKey = 'dark';
    base = const _AdomaticThemePalette(
      surfaceBg: Color(0xFF16181B),
      borderCol: Color(0xFF2A2D33),
      inkPrimary: Color(0xFFEDEDEB),
      inkSecondary: Color(0xFF989CA4),
      hairline: Color(0x47FFFFFF),
      prefixCol: Color(0xFF8B929C),
      brandCol: Color(0xFFA7AEB8),
      genesisCol: Color(0xFFAEB5BF),
    );
  } else if (bannerTheme == 'modern_blue') {
    themeKey = systemDark ? 'modern_blue_dark' : 'modern_blue_light';
    base = systemDark
        ? const _AdomaticThemePalette(
            surfaceBg: Color(0xFF0F172A),
            borderCol: Color(0xFF1E3A5F),
            inkPrimary: Color(0xFFF1F5F9),
            inkSecondary: Color(0xFF94A3B8),
            hairline: Color(0x4794A3B8),
            prefixCol: Color(0xFF8EA0B5),
            brandCol: Color(0xFFAEBFD2),
            genesisCol: Color(0xFFB6C4D4),
          )
        : const _AdomaticThemePalette(
            surfaceBg: Color(0xFFF8FAFF),
            borderCol: Color(0xFFBFDBFE),
            inkPrimary: Color(0xFF0F172A),
            inkSecondary: Color(0xFF475569),
            hairline: Color(0x2E1E40AF),
            prefixCol: Color(0xFF64748B),
            brandCol: Color(0xFF334155),
            genesisCol: Color(0xFF334155),
          );
  } else if (bannerTheme == 'modern_emerald') {
    themeKey = systemDark ? 'modern_emerald_dark' : 'modern_emerald_light';
    base = systemDark
        ? const _AdomaticThemePalette(
            surfaceBg: Color(0xFF0B1F19),
            borderCol: Color(0xFF14533C),
            inkPrimary: Color(0xFFECFDF5),
            inkSecondary: Color(0xFF86C5B0),
            hairline: Color(0x3D86EFAC),
            prefixCol: Color(0xFF7EB3A0),
            brandCol: Color(0xFF9ECAC0),
            genesisCol: Color(0xFFA7D1C6),
          )
        : const _AdomaticThemePalette(
            surfaceBg: Color(0xFFF0FDF4),
            borderCol: Color(0xFF86EFAC),
            inkPrimary: Color(0xFF064E3B),
            inkSecondary: Color(0xFF065F46),
            hairline: Color(0x2E064E3B),
            prefixCol: Color(0xFF3B7A67),
            brandCol: Color(0xFF065F46),
            genesisCol: Color(0xFF065F46),
          );
  } else {
    themeKey = 'light';
    base = const _AdomaticThemePalette(
      surfaceBg: Color(0xFFFFFFFF),
      borderCol: Color(0xFFE2E8F0),
      inkPrimary: Color(0xFF0F172A),
      inkSecondary: Color(0xFF475569),
      hairline: Color(0x290F172A),
      prefixCol: Color(0xFF64748B),
      brandCol: Color(0xFF475569),
      genesisCol: Color(0xFF475569),
    );
  }
  final ov = uiCfg.themeOverrides[themeKey];
  if (ov == null) return base;
  return _AdomaticThemePalette(
    surfaceBg: ov.surfaceBg ?? base.surfaceBg,
    borderCol: ov.borderCol ?? base.borderCol,
    inkPrimary: ov.inkPrimary ?? base.inkPrimary,
    inkSecondary: ov.inkSecondary ?? base.inkSecondary,
    hairline: ov.hairline ?? base.hairline,
    prefixCol: ov.prefixCol ?? base.prefixCol,
    brandCol: ov.brandCol ?? base.brandCol,
    genesisCol: ov.genesisCol ?? base.genesisCol,
  );
}

class _GenesisCrownPainter extends CustomPainter {
  const _GenesisCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final goldGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFDE047),
        Color(0xFFF59E0B),
        Color(0xFFD97706),
      ],
    ).createShader(rect);

    final fillPaint = Paint()
      ..shader = goldGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = const Color(0xFF92400E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.45
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    // Clean, sharp 3-peak crown without balls on the tips
    final crownPath = Path()
      ..moveTo(size.width * 0.10, size.height * 0.24)
      ..lineTo(size.width * 0.18, size.height * 0.68)
      ..lineTo(size.width * 0.82, size.height * 0.68)
      ..lineTo(size.width * 0.90, size.height * 0.24)
      ..lineTo(size.width * 0.67, size.height * 0.50)
      ..lineTo(size.width * 0.50, size.height * 0.12)
      ..lineTo(size.width * 0.33, size.height * 0.50)
      ..close();

    canvas.drawPath(crownPath, fillPaint);
    canvas.drawPath(crownPath, strokePaint);

    // Distinct royal base bar separated by a clean gap
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.18,
        size.height * 0.78,
        size.width * 0.64,
        size.height * 0.14,
      ),
      const Radius.circular(0.5),
    );
    canvas.drawRRect(baseRect, fillPaint);
    canvas.drawRRect(baseRect, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
