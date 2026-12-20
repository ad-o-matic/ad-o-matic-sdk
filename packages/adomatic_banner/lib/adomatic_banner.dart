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
import 'package:flutter/services.dart';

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

class HouseAdPeerItem {
  final String appId;
  final String title;
  final String url;
  final String storeUrl;

  const HouseAdPeerItem({
    required this.appId,
    required this.title,
    this.url = '',
    this.storeUrl = '',
  });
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
  final String bannerType;
  final String bannerTheme;
  final String fallbackType;
  final String? admobUnitId;
  final bool active;
  final bool capReached;
  final int recheckAfterSeconds;
  final bool isGenesisMember;
  final String appClass;
  final String? approvedWebDomain;
  final HouseAdUiConfig uiConfig;
  final bool isKindergartenPeerPrompt;
  final String? kgSetupStage;
  final String? stepBadge;
  final String? ctaLabel;
  final String? setupInstruction;
  final List<String> setupSteps;
  final String? copyToClipboard;
  final bool copyOnlyOnPress;
  final String copyBadgeLabel;
  final String copiedToastText;
  final bool isErrorBanner;
  final String? errorCode;
  final String? rejectionReason;
  final List<HouseAdPeerItem> missingPeers;

  const HouseAdData({
    this.campaignId,
    required this.appId,
    required this.title,
    required this.description,
    required this.iconUrl,
    required this.storeUrl,
    this.customBannerUrl,
    this.bannerSize = '320x50',
    this.bannerType = 'STRIP',
    this.bannerTheme = 'modern_clean',
    this.fallbackType = 'NONE',
    this.admobUnitId,
    this.active = true,
    this.capReached = false,
    this.recheckAfterSeconds = 60,
    this.isGenesisMember = false,
    this.appClass = 'NETWORK_APP',
    this.approvedWebDomain,
    this.uiConfig = const HouseAdUiConfig(),
    this.isKindergartenPeerPrompt = false,
    this.kgSetupStage,
    this.stepBadge,
    this.ctaLabel,
    this.setupInstruction,
    this.setupSteps = const [],
    this.copyToClipboard,
    this.copyOnlyOnPress = false,
    this.copyBadgeLabel = 'Copy group',
    this.copiedToastText = 'Copied to clipboard',
    this.isErrorBanner = false,
    this.errorCode,
    this.rejectionReason,
    this.missingPeers = const [],
  });
}

class HouseAdBanner extends StatefulWidget {
  final String packageName;
  final String appTitle;
  final String bannerText;
  final String? bannerImageUrl;
  final String bannerImageFit;
  final double bannerHeight;
  final String bannerSize;
  final String targetAudience;
  final String? lang;
  final String apiKey;
  final String? developerId;
  final String? crossPromoMode;
  final bool kindergarten;
  final bool joinBetaPool;
  final bool continueTesting;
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
    this.bannerSize = '320x50',
    this.targetAudience = '',
    this.lang,
    this.apiKey = 'auto',
    this.developerId,
    this.crossPromoMode,
    this.kindergarten = true,
    this.joinBetaPool = true,
    this.continueTesting = false,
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
    bool isErrorBanner = false,
    String appClass = 'NETWORK_APP',
    String? approvedWebDomain,
  }) {
    if (isErrorBanner) {
      try {
        final u = Uri.parse(rawStoreUrl.trim());
        final h = u.host.toLowerCase();
        if (u.scheme == 'https' &&
            (h == 'ad-o-matic.com' || h == 'www.ad-o-matic.com')) {
          return u;
        }
      } catch (_) {}
      return Uri.parse('https://ad-o-matic.com/llms.txt');
    }
    final pkg = adAppId.trim();
    if (pkg == 'aom_founder_treasury') {
      try {
        final u = Uri.parse(rawStoreUrl.trim());
        final h = u.host.toLowerCase();
        if (u.scheme == 'https' &&
            (h == 'play.google.com' ||
                h == 'apps.apple.com' ||
                h == 'ad-o-matic.com' ||
                h == 'www.ad-o-matic.com' ||
                h == 'page-o-matic.com' ||
                h == 'www.page-o-matic.com')) {
          return u;
        }
      } catch (_) {}
      return Uri.parse('https://ad-o-matic.com/');
    }
    if (appClass.toUpperCase() == 'WEB_SITE' &&
        approvedWebDomain != null &&
        approvedWebDomain.trim().isNotEmpty) {
      final cleanDom = approvedWebDomain
          .trim()
          .toLowerCase()
          .replaceFirst(RegExp(r'^www\.'), '');
      if (RegExp(r'^[a-z0-9.-]+\.[a-z]{2,}$').hasMatch(cleanDom)) {
        try {
          final u = Uri.parse(rawStoreUrl.trim());
          final h = u.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
          if (u.scheme == 'https' &&
              (h == cleanDom || h.endsWith('.$cleanDom'))) {
            return u;
          }
        } catch (_) {}
        return Uri.parse('https://$cleanDom/');
      }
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
          u.host.toLowerCase() == 'groups.google.com' &&
          (u.path == '/g/ad-o-matic-beta-testers' ||
              u.path == '/g/ad-o-matic-beta-testers/')) {
        return Uri.https('groups.google.com', '/g/ad-o-matic-beta-testers');
      }
      if (u.scheme == 'https' &&
          (u.host.toLowerCase() == 'ad-o-matic.com' ||
              u.host.toLowerCase() == 'www.ad-o-matic.com') &&
          (u.path == '/play-console-setup' || u.path == '/google-group-setup')) {
        return u;
      }
      if (u.scheme == 'https' &&
          u.host.toLowerCase() == 'play.google.com' &&
          (u.path == '/console' || u.path.startsWith('/console/'))) {
        return u;
      }
      if (u.scheme == 'https' &&
          u.host.toLowerCase() == 'play.google.com' &&
          u.path == '/apps/testing/$pkg') {
        return Uri.https('play.google.com', '/apps/testing/$pkg');
      }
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
  String _installCtaLabel = 'Install';
  String _reportTitle = 'Report Ad';
  String _reportPrompt =
      'Report this ad for inappropriate content or a broken link?';
  String _cancelLabel = 'Cancel';
  String _reportConfirmLabel = 'Report';
  bool _copiedRecently = false;
  Timer? _copiedResetTimer;

  bool get _isIos => !kIsWeb && Platform.isIOS;

  String _detectHostPackageName() {
    final pkgRe = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z0-9_-]+)+$');
    if (!kIsWeb) {
      try {
        if (Platform.isAndroid) {
          final cmdline = File('/proc/self/cmdline')
              .readAsStringSync()
              .split('\u0000')
              .first
              .trim();
          if (pkgRe.hasMatch(cmdline)) return cmdline;
        } else if (Platform.isIOS || Platform.isMacOS) {
          final exeDir = File(Platform.resolvedExecutable).parent.path;
          final plist = File('$exeDir/Info.plist');
          if (plist.existsSync()) {
            final xml = plist.readAsStringSync();
            final m = RegExp(r'<key>CFBundleIdentifier</key>\s*<string>([^<]+)</string>')
                .firstMatch(xml);
            final bid = m?.group(1)?.trim() ?? '';
            if (pkgRe.hasMatch(bid)) return bid;
          }
        }
      } catch (_) {}
    }
    final rawHint = widget.appTitle.trim().isNotEmpty
        ? widget.appTitle.trim()
        : widget.bannerText.trim();
    final slug = rawHint
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (slug.isNotEmpty) {
      final clipped = slug.length > 28 ? slug.substring(0, 28) : slug;
      final prefixed = RegExp(r'^[a-z]').hasMatch(clipped) ? clipped : 'a$clipped';
      return 'com.adomaticapp.$prefixed';
    }
    return 'auto';
  }

  late final String _effectivePackage = widget.packageName.trim().isNotEmpty
      ? widget.packageName.trim()
      : _detectHostPackageName();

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
    if (_appResumed && (_currentAd?.isKindergartenPeerPrompt == true)) {
      _loadNextAd();
    }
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
        if ((widget.crossPromoMode ?? '').trim().isNotEmpty)
          'X-Cross-Promo-Mode': widget.crossPromoMode!.trim(),
      };

  Future<({int statusCode, String body})?> _requestJsonWithStatus({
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
      if (resp.statusCode == 200 || (resp.statusCode >= 400 && resp.statusCode < 500)) {
        final txt = await resp.transform(utf8.decoder).join();
        return (statusCode: resp.statusCode, body: txt);
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    return null;
  }

  Future<String?> _requestJson({
    required String pathAndQuery,
    required String method,
    String? jsonBody,
  }) async {
    final res = await _requestJsonWithStatus(
      pathAndQuery: pathAndQuery,
      method: method,
      jsonBody: jsonBody,
    );
    if (res != null && res.statusCode == 200) return res.body;
    return null;
  }

  void _copyTextToClipboard(String text, String toastMessage) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    Clipboard.setData(ClipboardData(text: clean));
    _copiedResetTimer?.cancel();
    if (mounted) {
      setState(() => _copiedRecently = true);
      _copiedResetTimer = Timer(const Duration(milliseconds: 3500), () {
        if (mounted) setState(() => _copiedRecently = false);
      });
      try {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(toastMessage.isNotEmpty ? toastMessage : clean),
            duration: const Duration(seconds: 2),
          ),
        );
      } catch (_) {}
    }
  }

  Future<void> _loadNextAd() async {
    final platformParam = _isIos ? 'ios' : 'android';
    final dbgFlag = kDebugMode ? '1' : '0';
    final langCode = _resolveLangCode();
    final reqSize = widget.bannerSize.trim().toUpperCase() == 'BOX'
        ? '300x250'
        : (widget.bannerSize.trim().isNotEmpty ? widget.bannerSize.trim() : '320x50');
    final qs = Uri(queryParameters: {
      'apiKey': widget.apiKey,
      'packageName': _effectivePackage,
      'appTitle': _effectiveTitle,
      'bannerSize': reqSize,
      'buildBannerText': widget.bannerText.trim(),
      if ((widget.bannerImageUrl ?? '').trim().isNotEmpty)
        'buildBannerImage': widget.bannerImageUrl!.trim(),
      'platform': platformParam,
      'lang': langCode,
      'isDebugBuild': dbgFlag,
      'kindergarten': (widget.kindergarten && widget.joinBetaPool) ? '1' : '0',
      if (widget.continueTesting) 'continueTesting': '1',
      if (_lastCampaignId != null && _lastCampaignId!.isNotEmpty)
        'excludeCampaignId': _lastCampaignId!,
      if (widget.targetAudience.trim().isNotEmpty)
        'targetAudience': widget.targetAudience.trim(),
      if ((widget.developerId ?? '').trim().isNotEmpty)
        'developerId': widget.developerId!.trim(),
      if ((widget.crossPromoMode ?? '').trim().isNotEmpty)
        'crossPromoMode': widget.crossPromoMode!.trim(),
      if (widget.fallbackBuilder != null ||
          (widget.fallbackAdmobUnitId ?? '').trim().isNotEmpty)
        'hasFallback': '1',
      if ((widget.fallbackAdmobUnitId ?? '').trim().isNotEmpty)
        'fallbackAdmobUnitId': widget.fallbackAdmobUnitId!.trim(),
    }).query;

    final resp = await _requestJsonWithStatus(
      pathAndQuery: '/api/v1/ad/request?$qs',
      method: 'GET',
    );
    if (!mounted || resp == null || resp.body.trim().isEmpty) return;

    try {
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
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
        _installCtaLabel =
            (uiMap['installCta'] as String?)?.trim().isNotEmpty == true
                ? (uiMap['installCta'] as String).trim()
                : _installCtaLabel;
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

      final isErrPayload = resp.statusCode != 200 ||
          json['isErrorBanner'] == true ||
          json['eligible'] == false ||
          json['placeholderPackageDetected'] == true;
      if (isErrPayload) {
        final uiCfg = HouseAdUiConfig.fromJson(
          json['uiConfig'] is Map<String, dynamic>
              ? json['uiConfig'] as Map<String, dynamic>
              : null,
        );
        final rawSteps = (adObj?['setupSteps'] is List)
            ? (adObj!['setupSteps'] as List)
            : ((json['setupSteps'] is List) ? (json['setupSteps'] as List) : const []);
        final parsedErrSteps = rawSteps
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final showErr = kDebugMode || json['placeholderPackageDetected'] == true;
        if (!showErr) {
          setState(() {
            _currentAd = HouseAdData(
              appId: _effectivePackage,
              title: '',
              description: '',
              iconUrl: '',
              storeUrl: '',
              fallbackType: 'CLEAN_UI_HIDE',
              active: false,
              isErrorBanner: true,
              errorCode: json['errorCode']?.toString(),
              rejectionReason: (json['rejectionReason'] ?? json['error'])?.toString(),
            );
          });
          return;
        }
        setState(() {
          _currentAd = HouseAdData(
            appId: (adObj?['appId'] as String?) ?? _effectivePackage,
            title: (adObj?['title'] as String?) ??
                (json['errorTitle'] as String?) ??
                'App Not Eligible',
            description: (adObj?['description'] as String?) ??
                (json['errorDescription'] as String?) ??
                (json['rejectionReason'] as String?) ??
                (json['error'] as String?) ??
                '',
            iconUrl: (adObj?['iconUrl'] as String?) ?? '',
            storeUrl: (adObj?['storeUrl'] as String?) ?? 'https://ad-o-matic.com/llms.txt',
            bannerSize: (adObj?['bannerSize'] as String?) ?? reqSize,
            bannerType: (adObj?['bannerType'] as String?) ?? (reqSize == '300x250' ? 'BOX' : 'STRIP'),
            uiConfig: uiCfg,
            stepBadge: (adObj?['stepBadge'] as String?) ??
                (uiMap?['errorBadge'] as String?) ??
                'ERROR',
            ctaLabel: (adObj?['ctaLabel'] as String?) ??
                (uiMap?['fixErrorCta'] as String?) ??
                'Fix setup',
            setupInstruction: (adObj?['setupInstruction'] as String?) ??
                (json['errorInstruction'] as String?) ??
                (json['remediation'] as String?),
            setupSteps: parsedErrSteps,
            isErrorBanner: true,
            errorCode: json['errorCode']?.toString(),
            rejectionReason: (json['rejectionReason'] ?? json['error'])?.toString(),
          );
        });
        return;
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
        final rawSetupInstr =
            (adObj['setupInstruction'] as String?)?.trim().isNotEmpty == true
                ? (adObj['setupInstruction'] as String).trim()
                : ((json['setupInstruction'] as String?)?.trim().isNotEmpty == true
                    ? (json['setupInstruction'] as String).trim()
                    : null);
        final rawStepsList = (adObj['setupSteps'] is List)
            ? (adObj['setupSteps'] as List)
            : ((json['setupSteps'] is List) ? (json['setupSteps'] as List) : const []);
        final parsedSteps = rawStepsList
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final clipText = ((adObj['copyToClipboard'] ??
                    json['copyToClipboard'] ??
                    adObj['clipboardText']) as String?)
                ?.trim();
        final clipLabel = ((adObj['copyBadgeLabel'] ??
                    json['copyBadgeLabel'] ??
                    uiMap?['copyGroupBtn']) as String?)
                ?.trim();
        final clipToast = ((adObj['copiedToastText'] ??
                    json['copiedToastText']) as String?)
                ?.trim();
        final rawPeers = (adObj['missingPeers'] is List)
            ? (adObj['missingPeers'] as List)
            : ((json['missingPeers'] is List)
                ? (json['missingPeers'] as List)
                : const []);
        final parsedPeers = <HouseAdPeerItem>[];
        for (final entry in rawPeers) {
          if (entry is Map) {
            final pid = (entry['appId'] ?? '').toString().trim();
            if (pid.isNotEmpty) {
              parsedPeers.add(HouseAdPeerItem(
                appId: pid,
                title: (entry['title'] ?? pid).toString(),
                url: (entry['url'] ?? '').toString(),
                storeUrl: (entry['storeUrl'] ?? '').toString(),
              ));
            }
          }
        }
        final isKgPrompt = adObj['isKindergartenPeerPrompt'] == true ||
            json['kindergartenPeerPrompt'] == true ||
            parsedPeers.isNotEmpty;
        final resolvedSize = (adObj['bannerSize'] as String?) ?? reqSize;
        final resolvedType = (adObj['bannerType'] as String?) ??
            (resolvedSize == '300x250' ? 'BOX' : 'STRIP');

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
            bannerSize: resolvedSize,
            bannerType: resolvedType,
            bannerTheme: (adObj['bannerTheme'] as String?) ?? 'modern_clean',
            fallbackType: fallbackType,
            admobUnitId: resolvedFallbackUnit,
            active: true,
            capReached: false,
            recheckAfterSeconds: recheckSec,
            isGenesisMember: (adObj['isGenesisMember'] as bool?) ?? false,
            appClass: (adObj['appClass'] as String?) ?? 'NETWORK_APP',
            approvedWebDomain: (adObj['approvedWebDomain'] as String?)?.trim().isNotEmpty == true
                ? (adObj['approvedWebDomain'] as String).trim()
                : null,
            uiConfig: uiCfg,
            isKindergartenPeerPrompt: isKgPrompt,
            kgSetupStage: (adObj['kgSetupStage'] ?? json['kgSetupStage'])?.toString(),
            stepBadge: (adObj['stepBadge'] ?? json['stepBadge'])?.toString(),
            ctaLabel: (adObj['ctaLabel'] as String?)?.trim(),
            setupInstruction: rawSetupInstr,
            setupSteps: parsedSteps,
            copyToClipboard: (clipText != null && clipText.isNotEmpty) ? clipText : null,
            copyOnlyOnPress: adObj['copyOnlyOnPress'] == true || json['copyOnlyOnPress'] == true,
            copyBadgeLabel: (clipLabel != null && clipLabel.isNotEmpty) ? clipLabel : 'Copy group',
            copiedToastText: (clipToast != null && clipToast.isNotEmpty) ? clipToast : 'Copied to clipboard',
            missingPeers: parsedPeers,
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

  Future<void> _handlePeerTap(HouseAdData ad, HouseAdPeerItem peer) async {
    if ((ad.copyToClipboard ?? '').trim().isNotEmpty) {
      _copyTextToClipboard(ad.copyToClipboard!, ad.copiedToastText);
    }
    final safeUri = HouseAdBanner.resolveLockedStoreUri(
      adAppId: peer.appId,
      rawStoreUrl: peer.url.isNotEmpty ? peer.url : peer.storeUrl,
      isIos: _isIos,
    );
    if (safeUri == null) return;

    final cn = _activeImpressionNonce;
    if (cn != null) {
      final body = jsonEncode({
        'campaignId': ad.campaignId ?? peer.appId,
        'targetPeerAppId': peer.appId,
        'publisherApiKey': widget.apiKey,
        'nonce': cn,
        'packageName': _effectivePackage,
      });
      unawaited(
        _requestJson(
          pathAndQuery: '/api/v1/ad/click',
          method: 'POST',
          jsonBody: body,
        ).then((_) {
          if (mounted) _loadNextAd();
        }),
      );
    }

    if (widget.onOpenStore != null) {
      await widget.onOpenStore!(safeUri);
    }
  }

  bool _isCopyOnlyStage(HouseAdData ad) =>
      ad.copyOnlyOnPress ||
      ad.kgSetupStage == 'ADD_PLAY_CONSOLE_GROUP' ||
      ad.kgSetupStage == 'BETA_ACCESS_UNREACHABLE';

  void _handleCopyInBannerTap(HouseAdData ad) {
    final clip = (ad.copyToClipboard ?? '').trim().isNotEmpty
        ? ad.copyToClipboard!.trim()
        : 'ad-o-matic-beta-testers@googlegroups.com';
    _copyTextToClipboard(clip, ad.copiedToastText);
    if (_isCopyOnlyStage(ad) && !ad.isErrorBanner && _activeImpressionNonce != null) {
      final cn = _activeImpressionNonce!;
      _activeImpressionNonce = null;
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
        ).then((_) {
          Timer(const Duration(milliseconds: 3200), () {
            if (mounted) _loadNextAd();
          });
        }),
      );
    }
  }

  Future<void> _handleTap(HouseAdData ad) async {
    if (_isCopyOnlyStage(ad)) {
      _handleCopyInBannerTap(ad);
      return;
    }
    if ((ad.copyToClipboard ?? '').trim().isNotEmpty) {
      _copyTextToClipboard(ad.copyToClipboard!, ad.copiedToastText);
    }
    if (ad.isKindergartenPeerPrompt && ad.missingPeers.isNotEmpty) {
      await _handlePeerTap(ad, ad.missingPeers.first);
      return;
    }
    final safeUri = HouseAdBanner.resolveLockedStoreUri(
      adAppId: ad.appId,
      rawStoreUrl: ad.storeUrl,
      isIos: _isIos,
      isErrorBanner: ad.isErrorBanner,
      appClass: ad.appClass,
      approvedWebDomain: ad.approvedWebDomain,
    );
    if (safeUri == null) return;

    final cn = _activeImpressionNonce;
    if (!ad.isErrorBanner && cn != null) {
      _activeImpressionNonce = null;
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
        ).then((_) {
          if (mounted) _loadNextAd();
        }),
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
    _copiedResetTimer?.cancel();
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
    final borderCol = ad.isErrorBanner
        ? const Color(0xFFDC2626).withAlpha(145)
        : palette.borderCol;
    final inkPrimary = palette.inkPrimary;
    final inkSecondary = palette.inkSecondary;
    final accentCol = ad.isErrorBanner
        ? const Color(0xFFDC2626)
        : const Color(0xFF2563EB);
    final isCopyStage = _isCopyOnlyStage(ad);
    final copiedShortLabel = '✓ ${ad.copiedToastText.split(':').first.split(' ').first}';
    final effectiveCta = (isCopyStage && _copiedRecently)
        ? copiedShortLabel
        : ((ad.ctaLabel ?? '').isNotEmpty ? ad.ctaLabel! : _installCtaLabel);
    final ctaColor = (isCopyStage && _copiedRecently)
        ? const Color(0xFF059669)
        : accentCol;
    final isBoxSlot = widget.bannerSize.trim().toUpperCase() == 'BOX' ||
        widget.bannerSize.trim() == '300x250' ||
        ad.bannerType.toUpperCase() == 'BOX' ||
        ad.bannerSize == '300x250';
    final stepItems = ad.setupSteps.isNotEmpty
        ? ad.setupSteps
        : ((ad.setupInstruction ?? '')
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList());

    final customBanner = (ad.customBannerUrl ?? '').trim();
    final hasCustomImage = customBanner.startsWith('https://');
    final clampedHeight = widget.bannerHeight.clamp(50.0, 120.0);

    return Material(
      color: bannerBg,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        constraints: isBoxSlot ? const BoxConstraints(minHeight: 250) : null,
        decoration: BoxDecoration(
          border: Border.all(color: borderCol, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: isBoxSlot
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            Stack(
              children: [
                InkWell(
                  onTap: () => _handleTap(ad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hasCustomImage)
                        SizedBox(
                          width: double.infinity,
                          height: isBoxSlot ? 140 : clampedHeight,
                          child: Image.network(
                            customBanner,
                            fit: widget.bannerImageFit.toLowerCase() == 'contain'
                                ? BoxFit.contain
                                : BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        ),
                      if (!hasCustomImage ||
                          ad.isKindergartenPeerPrompt ||
                          ad.isErrorBanner)
                        if (isBoxSlot)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                        ? accentCol.withAlpha(28)
                                        : inkSecondary.withAlpha(20),
                                    border: Border.all(
                                      color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                          ? accentCol.withAlpha(115)
                                          : inkSecondary.withAlpha(90),
                                      width: 0.7,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    (ad.stepBadge ?? '').isNotEmpty
                                        ? ad.stepBadge!
                                        : _adBadgeLabel,
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.45,
                                      color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                          ? accentCol
                                          : inkSecondary.withAlpha(215),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1D2024)
                                        : const Color(0xFFF1F5F9),
                                    border: Border.all(color: borderCol),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ad.iconUrl.startsWith('https://')
                                      ? Image.network(
                                          ad.iconUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.apps_sharp,
                                            size: 22,
                                            color: inkSecondary.withAlpha(178),
                                          ),
                                        )
                                      : Icon(
                                          Icons.apps_sharp,
                                          size: 22,
                                          color: inkSecondary.withAlpha(178),
                                        ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  ad.title,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                    color: inkPrimary,
                                  ),
                                ),
                                if (ad.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    ad.description,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10.6,
                                      height: 1.32,
                                      color: inkSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                    decoration: BoxDecoration(
                                    color: ctaColor,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    effectiveCta,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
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
                                    borderRadius: BorderRadius.circular(9),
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
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(top: 1.5),
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 0.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                                    ? accentCol.withAlpha(28)
                                                    : inkSecondary.withAlpha(20),
                                                border: Border.all(
                                                  color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                                      ? accentCol.withAlpha(115)
                                                      : inkSecondary.withAlpha(90),
                                                  width: 0.7,
                                                ),
                                                borderRadius: BorderRadius.circular(3),
                                              ),
                                              child: Text(
                                                (ad.stepBadge ?? '').isNotEmpty
                                                    ? ad.stepBadge!
                                                    : _adBadgeLabel,
                                                style: TextStyle(
                                                  fontSize: 7.5,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.4,
                                                  height: 1.1,
                                                  color: (ad.isErrorBanner || (ad.stepBadge ?? '').isNotEmpty)
                                                      ? accentCol
                                                      : inkSecondary.withAlpha(215),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Expanded(
                                              child: _AdomaticFadeText(
                                                text: ad.title,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.2,
                                                  color: inkPrimary,
                                                ),
                                                minFontSize: 10.0,
                                                startOffsetMs: 0,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (ad.description.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        _AdomaticFadeText(
                                          text: ad.description,
                                          style: TextStyle(
                                            fontSize: 10.6,
                                            height: 1.25,
                                            color: inkSecondary,
                                          ),
                                          minFontSize: 9.2,
                                          startOffsetMs: 500,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                    decoration: BoxDecoration(
                                    color: ctaColor,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    effectiveCta,
                                    style: const TextStyle(
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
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
            if (stepItems.isNotEmpty ||
                (ad.copyToClipboard ?? '').trim().isNotEmpty ||
                ad.missingPeers.isNotEmpty)
              Container(
                color: accentCol.withAlpha(ad.isErrorBanner ? 20 : 14),
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int idx = 0; idx < stepItems.length; idx++) ...[
                      if (idx > 0) const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            margin: const EdgeInsets.only(top: 1),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accentCol.withAlpha(35),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accentCol.withAlpha(120),
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              '${idx + 1}',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                                color: accentCol,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              stepItems[idx].replaceFirst(RegExp(r'^\d+\.\s*'), ''),
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                                color: inkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if ((ad.copyToClipboard ?? '').trim().isNotEmpty) ...[
                      if (stepItems.isNotEmpty) const SizedBox(height: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => _handleCopyInBannerTap(ad),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (_copiedRecently
                                    ? const Color(0xFF059669)
                                    : accentCol)
                                .withAlpha(26),
                            border: Border.all(
                              color: (_copiedRecently
                                      ? const Color(0xFF059669)
                                      : accentCol)
                                  .withAlpha(120),
                              width: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ad.copyToClipboard!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: inkPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _copiedRecently
                                      ? const Color(0xFF059669)
                                      : accentCol,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _copiedRecently ? copiedShortLabel : ad.copyBadgeLabel,
                                  style: const TextStyle(
                                    fontSize: 9.0,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (ad.missingPeers.isNotEmpty) ...[
                      if (stepItems.isNotEmpty || (ad.copyToClipboard ?? '').trim().isNotEmpty)
                        const SizedBox(height: 5),
                      ...ad.missingPeers.take(4).map((peer) {
                        final label =
                            peer.title.isNotEmpty ? peer.title : peer.appId;
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => _handlePeerTap(ad, peer),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: accentCol.withAlpha(24),
                                border: Border.all(
                                  color: accentCol.withAlpha(110),
                                  width: 0.8,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                        color: inkPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _installCtaLabel,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: accentCol,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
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

const Set<String> _aomDanglingWords = {
  'ja', 'tai', 'sekä', 'eli', 'mutta', 'kun',
  'and', 'or', 'for', 'with', 'of', 'in', 'on', 'to', 'the', 'a', 'an',
};

double _measureFlutterTextWidth(String s, TextStyle style, TextScaler textScaler) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: style),
    maxLines: 1,
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();
  return tp.width;
}

List<String> _packFlutterBalancedWords(
  List<String> words,
  double Function(String) measureFn,
  double maxW,
) {
  if (words.isEmpty) return const [];
  final greedy = <String>[];
  var cur = '';
  for (final w in words) {
    final cand = cur.isEmpty ? w : '$cur $w';
    if (cur.isEmpty || measureFn(cand) <= maxW) {
      cur = cand;
    } else {
      greedy.add(cur);
      cur = w;
    }
  }
  if (cur.isNotEmpty) greedy.add(cur);
  final k = greedy.length;
  if (k <= 1) return greedy;

  final n = words.length;
  final target = measureFn(words.join(' ')) / k;
  const inf = 1e15;
  final dp = List.generate(k + 1, (_) => List<double>.filled(n + 1, inf));
  final parent = List.generate(k + 1, (_) => List<int>.filled(n + 1, -1));
  dp[0][0] = 0.0;

  for (var c = 1; c <= k; c++) {
    for (var end = c; end <= n - (k - c); end++) {
      for (var start = c - 1; start < end; start++) {
        if (dp[c - 1][start] >= inf) continue;
        final seg = words.sublist(start, end).join(' ');
        final segW = measureFn(seg);
        if (segW > maxW && (end - start) > 1) continue;
        final diff = segW - target;
        final orphanPen = (end - start == 1 && n >= k + 2) ? target * target * 0.35 : 0.0;
        final lw = words[end - 1].toLowerCase().replaceAll(RegExp(r'[^a-zäöå]'), '');
        final dangPen = (end < n && _aomDanglingWords.contains(lw)) ? target * target * 0.45 : 0.0;
        final cost = dp[c - 1][start] + diff * diff + orphanPen + dangPen;
        if (cost < dp[c][end]) {
          dp[c][end] = cost;
          parent[c][end] = start;
        }
      }
    }
  }
  if (dp[k][n] >= inf) return greedy;
  final out = <String>[];
  var idx = n;
  for (var c = k; c >= 1; c--) {
    final st = parent[c][idx];
    if (st < 0) return greedy;
    out.insert(0, words.sublist(st, idx).join(' '));
    idx = st;
  }
  return out;
}

List<String> _splitAdomaticReadableChunks(
  String rawText,
  double Function(String) measureFn,
  double maxW,
) {
  final text = rawText.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.isEmpty || maxW <= 24 || measureFn(text) <= maxW) return [text];

  final sentences = RegExp(r'[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$')
      .allMatches(text)
      .map((m) => m.group(0)!.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final units = <(String, String)>[];
  final clauseSplit = RegExp(r'(?<=[,;:])\s+|\s+[·•|/]\s+');
  final sepRe = RegExp(r'\s+([·•|/])\s+');

  for (final sent in sentences) {
    if (measureFn(sent) <= maxW) {
      units.add((sent, ' '));
      continue;
    }
    final sepM = sepRe.firstMatch(sent);
    final listJoiner = sepM != null ? ' ${sepM.group(1)} ' : ' ';
    final clauses = sent.split(clauseSplit).map((c) => c.trim()).where((c) => c.isNotEmpty).toList();
    for (var j = 0; j < clauses.length; j++) {
      final cl = clauses[j];
      if (measureFn(cl) <= maxW) {
        units.add((cl, j > 0 ? listJoiner : ' '));
      } else {
        final packed = _packFlutterBalancedWords(
          cl.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList(),
          measureFn,
          maxW,
        );
        for (var idxP = 0; idxP < packed.length; idxP++) {
          units.add((packed[idxP], (j > 0 && idxP == 0) ? listJoiner : ' '));
        }
      }
    }
  }

  final out = <String>[];
  var acc = '';
  for (final item in units) {
    final cand = acc.isEmpty ? item.$1 : '$acc${item.$2}${item.$1}';
    if (acc.isEmpty || measureFn(cand) <= maxW) {
      acc = cand;
    } else {
      out.add(acc);
      acc = item.$1;
    }
  }
  if (acc.isNotEmpty) out.add(acc);
  return out.isEmpty ? [text] : out;
}

class _AdomaticFadeText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final double minFontSize;
  final int startOffsetMs;

  const _AdomaticFadeText({
    required this.text,
    required this.style,
    this.minFontSize = 9.5,
    this.startOffsetMs = 0,
  });

  @override
  State<_AdomaticFadeText> createState() => _AdomaticFadeTextState();
}

class _AdomaticFadeTextState extends State<_AdomaticFadeText> {
  List<String> _chunks = const [];
  int _idx = 0;
  double _opacity = 1.0;
  double _lastWidth = -1;
  Timer? _holdTimer;
  Timer? _fadeTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _fadeTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _AdomaticFadeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style.fontSize != widget.style.fontSize) {
      _lastWidth = -1;
    }
  }

  void _scheduleNext([int? delayOverride]) {
    _holdTimer?.cancel();
    _fadeTimer?.cancel();
    if (!mounted || _chunks.length <= 1) return;
    final cur = _chunks[_idx % _chunks.length];
    final holdMs = delayOverride ?? (1350 + cur.length * 46).clamp(2300, 4000);
    _holdTimer = Timer(Duration(milliseconds: holdMs), () {
      if (!mounted) return;
      setState(() => _opacity = 0.0);
      _fadeTimer = Timer(const Duration(milliseconds: 230), () {
        if (!mounted) return;
        setState(() {
          _idx = (_idx + 1) % _chunks.length;
          _opacity = 1.0;
        });
        _scheduleNext();
      });
    });
  }

  void _ensureChunks(double availW, TextScaler scaler) {
    final safeW = (availW - 2.0).clamp(24.0, double.infinity);
    if ((safeW - _lastWidth).abs() < 4.0 && _chunks.isNotEmpty) return;
    _lastWidth = safeW;
    final next = _splitAdomaticReadableChunks(
      widget.text,
      (s) => _measureFlutterTextWidth(s, widget.style, scaler),
      safeW,
    );
    _chunks = next;
    _idx = 0;
    _opacity = 1.0;
    _holdTimer?.cancel();
    _fadeTimer?.cancel();
    if (_chunks.length > 1) {
      final firstHold = (1350 + _chunks[0].length * 46).clamp(2300, 4000) + widget.startOffsetMs;
      _scheduleNext(firstHold);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final availW = constraints.maxWidth.isFinite ? constraints.maxWidth : 240.0;
        _ensureChunks(availW, scaler);
        final shown = _chunks.isEmpty ? widget.text : _chunks[_idx % _chunks.length];
        var effStyle = widget.style;
        var fs = effStyle.fontSize ?? 11.0;
        final safeW = (availW - 2.0).clamp(24.0, double.infinity);
        while (fs > widget.minFontSize && _measureFlutterTextWidth(shown, effStyle, scaler) > safeW) {
          fs = (fs - 0.5).clamp(widget.minFontSize, fs);
          effStyle = effStyle.copyWith(fontSize: fs);
        }
        return AnimatedOpacity(
          opacity: _opacity,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          child: Text(
            shown,
            maxLines: 1,
            softWrap: false,
            style: effStyle,
          ),
        );
      },
    );
  }
}
