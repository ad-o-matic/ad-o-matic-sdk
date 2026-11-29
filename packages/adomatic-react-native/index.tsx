import React, { useEffect, useRef, useState } from 'react';
import {
  Alert,
  Image,
  Linking,
  Platform,
  Pressable,
  StyleSheet,
  Text,
  useColorScheme,
  View,
} from 'react-native';

/**
 * Ad-o-matic Zero-Dependency Single-File React Native SDK (v5.9)
 *
 * Official HTTPS Endpoint: https://ad-o-matic.com
 *
 * Usage (1 line, zero extra npm packages required):
 *   <HouseAdBanner
 *     appId="com.company.myapp"
 *     bannerText="Chromatic tuner & chord library for guitarists"
 *     targetAudience="guitarists, musicians, songwriting, 18-44"
 *   />
 */

export interface HouseAdBannerProps {
  appId: string;
  bannerText?: string;
  bannerImageUrl?: string;
  bannerImageFit?: 'cover' | 'contain';
  bannerHeight?: number;
  targetAudience?: string;
  developerId?: string;
  fallbackAdmobUnitId?: string;
  renderFallback?: (admobUnitId?: string | null) => React.ReactNode;
  onFallbackStateChanged?: (inFallback: boolean, admobUnitId?: string | null, reason?: string) => void;
}

interface AdModel {
  campaignId?: string;
  appId: string;
  title: string;
  description: string;
  iconUrl: string;
  customBannerUrl?: string | null;
  storeUrl: string;
  bannerTheme?: string;
  isGenesisMember?: boolean;
  active?: boolean;
  fallbackType?: string;
  admobUnitId?: string | null;
  capReached?: boolean;
  recheckAfterSeconds?: number;
}

interface UiStringsModel {
  adBadge: string;
  installCta: string;
  reportTitle: string;
  reportPrompt: string;
  cancelBtn: string;
  confirmReportBtn: string;
}

interface UiThemeOverride {
  surfaceBg?: string;
  borderCol?: string;
  inkPrimary?: string;
  inkSecondary?: string;
  ctaBg?: string;
  divider?: string;
  dividerAlpha?: number;
  prefix?: string;
  brand?: string;
  genesis?: string;
}

interface UiConfigModel {
  version: number;
  footerVisible: boolean;
  showDivider: boolean;
  dividerHeight: number;
  dividerInsetH: number;
  footerPaddingH: number;
  footerPaddingTop: number;
  footerPaddingBottom: number;
  poweredPrefix: string;
  poweredBrand: string;
  poweredPrefixSize: number;
  poweredBrandSize: number;
  genesisLabel: string;
  genesisFontSize: number;
  genesisLetterSpacing: number;
  crownWidth: number;
  crownHeight: number;
  crownGap: number;
  showCrown: boolean;
  themes: Record<string, UiThemeOverride>;
}

const DEFAULT_UI_CONFIG: UiConfigModel = {
  version: 1,
  footerVisible: true,
  showDivider: true,
  dividerHeight: 0.6,
  dividerInsetH: 8.0,
  footerPaddingH: 8.0,
  footerPaddingTop: 2.5,
  footerPaddingBottom: 3.0,
  poweredPrefix: 'Powered by ',
  poweredBrand: 'ad-o-matic',
  poweredPrefixSize: 6.8,
  poweredBrandSize: 8.8,
  genesisLabel: 'Genesis Member',
  genesisFontSize: 7.8,
  genesisLetterSpacing: 0.35,
  crownWidth: 9.0,
  crownHeight: 7.5,
  crownGap: 3.0,
  showCrown: true,
  themes: {},
};

function isValidHexColor(raw: unknown): raw is string {
  return typeof raw === 'string' && /^#[0-9A-Fa-f]{6}$/.test(raw.trim());
}

function hexWithAlpha(hex: string, alpha: number): string {
  const clean = hex.trim().replace('#', '');
  const r = parseInt(clean.slice(0, 2), 16);
  const g = parseInt(clean.slice(2, 4), 16);
  const b = parseInt(clean.slice(4, 6), 16);
  const a = Math.max(0.05, Math.min(1, alpha));
  return `rgba(${r},${g},${b},${a.toFixed(2)})`;
}

function clampCfgNum(val: unknown, fallback: number, min: number, max: number): number {
  const n = typeof val === 'number' ? val : Number(val);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(min, Math.min(max, n));
}

function parseUiConfig(raw: any): UiConfigModel {
  if (!raw || typeof raw !== 'object') return DEFAULT_UI_CONFIG;
  const themes: Record<string, UiThemeOverride> = {};
  if (raw.themes && typeof raw.themes === 'object') {
    for (const [k, v] of Object.entries(raw.themes)) {
      if (!v || typeof v !== 'object') continue;
      const t = v as Record<string, unknown>;
      themes[k] = {
        surfaceBg: isValidHexColor(t.surfaceBg) ? t.surfaceBg.trim() : undefined,
        borderCol: isValidHexColor(t.borderCol) ? t.borderCol.trim() : undefined,
        inkPrimary: isValidHexColor(t.inkPrimary) ? t.inkPrimary.trim() : undefined,
        inkSecondary: isValidHexColor(t.inkSecondary) ? t.inkSecondary.trim() : undefined,
        ctaBg: isValidHexColor(t.ctaBg) ? t.ctaBg.trim() : undefined,
        divider: isValidHexColor(t.divider) ? t.divider.trim() : undefined,
        dividerAlpha:
          typeof t.dividerAlpha === 'number' && Number.isFinite(t.dividerAlpha)
            ? Math.max(0.05, Math.min(1, t.dividerAlpha))
            : undefined,
        prefix: isValidHexColor(t.prefix) ? t.prefix.trim() : undefined,
        brand: isValidHexColor(t.brand) ? t.brand.trim() : undefined,
        genesis: isValidHexColor(t.genesis) ? t.genesis.trim() : undefined,
      };
    }
  }
  return {
    version: typeof raw.version === 'number' ? raw.version : 1,
    footerVisible: typeof raw.footerVisible === 'boolean' ? raw.footerVisible : DEFAULT_UI_CONFIG.footerVisible,
    showDivider: typeof raw.showDivider === 'boolean' ? raw.showDivider : DEFAULT_UI_CONFIG.showDivider,
    dividerHeight: clampCfgNum(raw.dividerHeight, DEFAULT_UI_CONFIG.dividerHeight, 0.2, 3.0),
    dividerInsetH: clampCfgNum(raw.dividerInsetH, DEFAULT_UI_CONFIG.dividerInsetH, 0, 24),
    footerPaddingH: clampCfgNum(raw.footerPaddingH, DEFAULT_UI_CONFIG.footerPaddingH, 0, 24),
    footerPaddingTop: clampCfgNum(raw.footerPaddingTop, DEFAULT_UI_CONFIG.footerPaddingTop, 0, 12),
    footerPaddingBottom: clampCfgNum(raw.footerPaddingBottom, DEFAULT_UI_CONFIG.footerPaddingBottom, 0, 12),
    poweredPrefix: typeof raw.poweredPrefix === 'string' ? raw.poweredPrefix.slice(0, 40) : DEFAULT_UI_CONFIG.poweredPrefix,
    poweredBrand: typeof raw.poweredBrand === 'string' ? raw.poweredBrand.slice(0, 40) : DEFAULT_UI_CONFIG.poweredBrand,
    poweredPrefixSize: clampCfgNum(raw.poweredPrefixSize, DEFAULT_UI_CONFIG.poweredPrefixSize, 5, 14),
    poweredBrandSize: clampCfgNum(raw.poweredBrandSize, DEFAULT_UI_CONFIG.poweredBrandSize, 6, 16),
    genesisLabel: typeof raw.genesisLabel === 'string' ? raw.genesisLabel.slice(0, 40) : DEFAULT_UI_CONFIG.genesisLabel,
    genesisFontSize: clampCfgNum(raw.genesisFontSize, DEFAULT_UI_CONFIG.genesisFontSize, 5, 14),
    genesisLetterSpacing: clampCfgNum(raw.genesisLetterSpacing, DEFAULT_UI_CONFIG.genesisLetterSpacing, 0, 2),
    crownWidth: clampCfgNum(raw.crownWidth, DEFAULT_UI_CONFIG.crownWidth, 4, 20),
    crownHeight: clampCfgNum(raw.crownHeight, DEFAULT_UI_CONFIG.crownHeight, 4, 20),
    crownGap: clampCfgNum(raw.crownGap, DEFAULT_UI_CONFIG.crownGap, 0, 12),
    showCrown: typeof raw.showCrown === 'boolean' ? raw.showCrown : DEFAULT_UI_CONFIG.showCrown,
    themes,
  };
}

const BASE_URL = 'https://ad-o-matic.com';

function resolveLockedStoreUrl(adAppId: string, rawUrl: string): string | null {
  const pkg = String(adAppId || '').trim();
  const trimmed = String(rawUrl || '').trim();
  if (pkg === 'aom_founder_treasury') {
    if (
      /^https:\/\/play\.google\.com\/store\/apps\/details\?/.test(trimmed) ||
      /^https:\/\/apps\.apple\.com\/([a-z]{2}\/)?app\//i.test(trimmed)
    ) {
      return trimmed;
    }
    return `${BASE_URL}/`;
  }
  if (!trimmed.startsWith('https://')) return null;
  if (Platform.OS === 'ios') {
    if (/^https:\/\/apps\.apple\.com\/([a-z]{2}\/)?app\//i.test(trimmed)) return trimmed;
    return null;
  }
  if (/^https:\/\/play\.google\.com\/store\/apps\/details\?/.test(trimmed)) return trimmed;
  return null;
}

async function fetchAdomatic(path: string, init?: RequestInit): Promise<any | null> {
  try {
    const res = await fetch(`${BASE_URL}${path}`, {
      ...init,
      headers: { Accept: 'application/json', ...(init?.headers || {}) },
    });
    if (res.ok) return await res.json();
  } catch {
    // Ignore transient offline errors
  }
  return null;
}

function resolveThemePalette(
  bannerTheme: string | undefined,
  systemDark: boolean,
  uiCfg: UiConfigModel,
) {
  const theme = bannerTheme || 'modern_clean';
  let themeKey = 'light';
  let base = {
    surfaceBg: '#FFFFFF',
    borderCol: '#E2E8F0',
    inkPrimary: '#0F172A',
    inkSecondary: '#475569',
    ctaBg: '#01875F',
    hairlineBg: 'rgba(15,23,42,0.16)',
    prefixColor: '#64748B',
    brandColor: '#475569',
    silverGenesisInk: '#475569',
  };

  if (theme === 'modern_dark' || (systemDark && theme !== 'modern_blue' && theme !== 'modern_emerald')) {
    themeKey = 'dark';
    base = {
      surfaceBg: '#16181B',
      borderCol: '#2A2D33',
      inkPrimary: '#EDEDEB',
      inkSecondary: '#989CA4',
      ctaBg: '#2563EB',
      hairlineBg: 'rgba(255,255,255,0.28)',
      prefixColor: '#8B929C',
      brandColor: '#A7AEB8',
      silverGenesisInk: '#AEB5BF',
    };
  } else if (theme === 'modern_blue') {
    themeKey = systemDark ? 'modern_blue_dark' : 'modern_blue_light';
    base = systemDark
      ? {
          surfaceBg: '#0F172A',
          borderCol: '#1E3A5F',
          inkPrimary: '#F1F5F9',
          inkSecondary: '#94A3B8',
          ctaBg: '#38BDF8',
          hairlineBg: 'rgba(148,163,184,0.28)',
          prefixColor: '#8EA0B5',
          brandColor: '#AEBFD2',
          silverGenesisInk: '#B6C4D4',
        }
      : {
          surfaceBg: '#F8FAFF',
          borderCol: '#BFDBFE',
          inkPrimary: '#0F172A',
          inkSecondary: '#475569',
          ctaBg: '#2563EB',
          hairlineBg: 'rgba(30,64,175,0.18)',
          prefixColor: '#64748B',
          brandColor: '#334155',
          silverGenesisInk: '#334155',
        };
  } else if (theme === 'modern_emerald') {
    themeKey = systemDark ? 'modern_emerald_dark' : 'modern_emerald_light';
    base = systemDark
      ? {
          surfaceBg: '#0B1F19',
          borderCol: '#14533C',
          inkPrimary: '#ECFDF5',
          inkSecondary: '#86C5B0',
          ctaBg: '#10B981',
          hairlineBg: 'rgba(134,239,172,0.24)',
          prefixColor: '#7EB3A0',
          brandColor: '#9ECAC0',
          silverGenesisInk: '#A7D1C6',
        }
      : {
          surfaceBg: '#F0FDF4',
          borderCol: '#86EFAC',
          inkPrimary: '#064E3B',
          inkSecondary: '#065F46',
          ctaBg: '#059669',
          hairlineBg: 'rgba(6,78,59,0.18)',
          prefixColor: '#3B7A67',
          brandColor: '#065F46',
          silverGenesisInk: '#065F46',
        };
  }

  const ov = uiCfg.themes[themeKey];
  if (!ov) return base;
  return {
    surfaceBg: ov.surfaceBg || base.surfaceBg,
    borderCol: ov.borderCol || base.borderCol,
    inkPrimary: ov.inkPrimary || base.inkPrimary,
    inkSecondary: ov.inkSecondary || base.inkSecondary,
    ctaBg: ov.ctaBg || base.ctaBg,
    hairlineBg: ov.divider ? hexWithAlpha(ov.divider, ov.dividerAlpha ?? 0.28) : base.hairlineBg,
    prefixColor: ov.prefix || base.prefixColor,
    brandColor: ov.brand || base.brandColor,
    silverGenesisInk: ov.genesis || base.silverGenesisInk,
  };
}

const GenesisCrownMark: React.FC<{ width: number; height: number }> = ({ width, height }) => (
  <View style={{ width, height, alignItems: 'center', justifyContent: 'center' }}>
    <View
      style={[
        styles.crownWrap,
        {
          transform: [
            { scaleX: width / 9 },
            { scaleY: height / 7.5 },
          ],
        },
      ]}
    >
      <View style={styles.crownPeaks}>
        <View style={styles.crownPeakSide} />
        <View style={styles.crownPeakCenter} />
        <View style={styles.crownPeakSide} />
      </View>
      <View style={styles.crownBody} />
      <View style={styles.crownBase} />
    </View>
  </View>
);

export const HouseAdBanner: React.FC<HouseAdBannerProps> = ({
  appId,
  bannerText = '',
  bannerImageUrl,
  bannerImageFit = 'cover',
  bannerHeight = 60,
  targetAudience = '',
  developerId,
  fallbackAdmobUnitId,
  renderFallback,
  onFallbackStateChanged,
}) => {
  const colorScheme = useColorScheme();
  const clampedHeight = Math.min(120, Math.max(50, bannerHeight));
  const [ad, setAd] = useState<AdModel>({
    appId,
    title: appId,
    description: bannerText.trim() || '',
    iconUrl: '',
    customBannerUrl: bannerImageUrl?.trim() || null,
    storeUrl:
      Platform.OS === 'ios'
        ? 'https://apps.apple.com'
        : `https://play.google.com/store/apps/details?id=${encodeURIComponent(appId)}`,
    isGenesisMember: false,
    active: true,
    fallbackType: 'NONE',
    admobUnitId: fallbackAdmobUnitId?.trim() || null,
    capReached: false,
    recheckAfterSeconds: 60,
  });
  const [ui, setUi] = useState<UiStringsModel>({
    adBadge: 'AD',
    installCta: 'Install',
    reportTitle: 'Report Ad',
    reportPrompt: 'Report this ad for inappropriate content or a broken link?',
    cancelBtn: 'Cancel',
    confirmReportBtn: 'Report',
  });
  const [uiCfg, setUiCfg] = useState<UiConfigModel>(DEFAULT_UI_CONFIG);

  const nonceRef = useRef<string | null>(null);
  const clickNonceRef = useRef<string | null>(null);
  const reportNonceRef = useRef<string | null>(null);
  const lastCampaignIdRef = useRef<string | null>(null);
  const pollTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const verifyTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const wasInFallbackRef = useRef(false);
  const mountedRef = useRef(true);
  const renderFallbackRef = useRef(renderFallback);
  const onFallbackStateChangedRef = useRef(onFallbackStateChanged);
  renderFallbackRef.current = renderFallback;
  onFallbackStateChangedRef.current = onFallbackStateChanged;

  const scheduleNextPoll = (delaySeconds: number) => {
    if (!mountedRef.current) return;
    if (pollTimerRef.current) clearTimeout(pollTimerRef.current);
    const ms = Math.min(300, Math.max(15, delaySeconds)) * 1000;
    pollTimerRef.current = setTimeout(() => {
      loadAd();
    }, ms);
  };

  const notifyFallbackTransition = (nextInFallback: boolean, admobId?: string | null, reason?: string) => {
    if (nextInFallback !== wasInFallbackRef.current) {
      wasInFallbackRef.current = nextInFallback;
      onFallbackStateChangedRef.current?.(nextInFallback, admobId ?? fallbackAdmobUnitId?.trim() ?? null, reason);
    }
  };

  const loadAd = async () => {
    const cleanFallbackId = fallbackAdmobUnitId?.trim() || '';
    const hasConfiguredFallback = Boolean(renderFallbackRef.current || cleanFallbackId);
    const qs = new URLSearchParams({
      apiKey: 'auto',
      packageName: appId,
      platform: Platform.OS === 'ios' ? 'ios' : 'android',
      bannerSize: '320x50',
      buildBannerText: bannerText.trim(),
      buildBannerImage: (bannerImageUrl || '').trim(),
      targetAudience: targetAudience.trim(),
      isDebugBuild: typeof __DEV__ !== 'undefined' && __DEV__ ? '1' : '0',
    });
    if (developerId?.trim()) qs.set('developerId', developerId.trim());
    if (lastCampaignIdRef.current) qs.set('excludeCampaignId', lastCampaignIdRef.current);
    if (hasConfiguredFallback) qs.set('hasFallback', '1');
    if (cleanFallbackId) qs.set('fallbackAdmobUnitId', cleanFallbackId);

    const data = await fetchAdomatic(`/api/v1/ad/request?${qs.toString()}`);
    if (!mountedRef.current) return;
    if (!data) {
      scheduleNextPoll(wasInFallbackRef.current ? 60 : 45);
      return;
    }

    if (data.uiStrings && typeof data.uiStrings === 'object') {
      setUi((prev) => ({
        adBadge: data.uiStrings.adBadge || prev.adBadge,
        installCta: data.uiStrings.installCta || prev.installCta,
        reportTitle: data.uiStrings.reportTitle || prev.reportTitle,
        reportPrompt: data.uiStrings.reportPrompt || prev.reportPrompt,
        cancelBtn: data.uiStrings.cancelBtn || prev.cancelBtn,
        confirmReportBtn: data.uiStrings.confirmReportBtn || prev.confirmReportBtn,
      }));
    }
    if (data.uiConfig && typeof data.uiConfig === 'object') {
      setUiCfg(parseUiConfig(data.uiConfig));
    }

    const fallbackType = String(data.fallbackType || 'NONE');
    const resolvedAdmobId = (typeof data.admobUnitId === 'string' && data.admobUnitId.trim()) ? data.admobUnitId.trim() : (cleanFallbackId || null);
    const recheckSec = Math.min(300, Math.max(15, Number(data.recheckAfterSeconds || 60)));
    const isCapOrHideFallback = Boolean(
      data.capReached ||
      data.hideSlot ||
      (!data.ad && (fallbackType === 'CLEAN_UI_HIDE' || fallbackType === 'ADMOB_MEDIATION'))
    );

    if (isCapOrHideFallback) {
      if (verifyTimerRef.current) clearTimeout(verifyTimerRef.current);
      nonceRef.current = null;
      setAd((prev) => ({
        ...prev,
        active: false,
        fallbackType,
        admobUnitId: resolvedAdmobId,
        capReached: true,
        recheckAfterSeconds: recheckSec,
      }));
      notifyFallbackTransition(true, resolvedAdmobId, data.reason || fallbackType);
      scheduleNextPoll(recheckSec);
      return;
    }

    if (!data.ad) {
      scheduleNextPoll(wasInFallbackRef.current ? recheckSec : 45);
      return;
    }

    nonceRef.current = data.nonce || null;
    clickNonceRef.current = data.nonce || null;
    reportNonceRef.current = data.nonce || null;
    if (data.ad.campaignId) lastCampaignIdRef.current = data.ad.campaignId;
    const fallbackFromEmptyPool = fallbackType === 'ADMOB_MEDIATION' && Boolean(renderFallbackRef.current);
    setAd({
      ...data.ad,
      active: true,
      fallbackType,
      admobUnitId: resolvedAdmobId,
      capReached: false,
      recheckAfterSeconds: recheckSec,
    });
    notifyFallbackTransition(fallbackFromEmptyPool, resolvedAdmobId, fallbackFromEmptyPool ? (data.reason || fallbackType) : 'RESUMED');

    if (data.nonce && !fallbackFromEmptyPool) {
      const issuedNonce = data.nonce;
      if (verifyTimerRef.current) clearTimeout(verifyTimerRef.current);
      verifyTimerRef.current = setTimeout(() => {
        if (!mountedRef.current || nonceRef.current !== issuedNonce) return;
        nonceRef.current = null;
        fetchAdomatic('/api/v1/ad/verify', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-App-Package': appId,
            'X-App-Debug-Build': typeof __DEV__ !== 'undefined' && __DEV__ ? '1' : '0',
          },
          body: JSON.stringify({
            apiKey: 'auto',
            packageName: appId,
            nonce: issuedNonce,
            viewDurationSeconds: 2.2,
            renderedWidthDp: 340,
            renderedHeightDp: 68,
            visibleRatio: 1.0,
          }),
        });
      }, 2250);
    }

    scheduleNextPoll(fallbackFromEmptyPool ? recheckSec : 45);
  };

  useEffect(() => {
    mountedRef.current = true;
    loadAd();
    return () => {
      mountedRef.current = false;
      if (pollTimerRef.current) clearTimeout(pollTimerRef.current);
      if (verifyTimerRef.current) clearTimeout(verifyTimerRef.current);
    };
  }, [appId, bannerText, bannerImageUrl, targetAudience, developerId, fallbackAdmobUnitId]);

  const inFallback =
    ad.active === false ||
    ad.fallbackType === 'CLEAN_UI_HIDE' ||
    (ad.fallbackType === 'ADMOB_MEDIATION' && (Boolean(ad.capReached) || Boolean(renderFallback)));

  if (inFallback) {
    if (ad.fallbackType === 'ADMOB_MEDIATION' && renderFallback) {
      return <>{renderFallback(ad.admobUnitId ?? fallbackAdmobUnitId ?? null)}</>;
    }
    return null;
  }

  const isDark = colorScheme === 'dark' || ad.bannerTheme === 'modern_dark';
  const palette = resolveThemePalette(ad.bannerTheme, colorScheme === 'dark', uiCfg);
  const { surfaceBg, borderCol, inkPrimary, inkSecondary, ctaBg } = palette;

  const handlePress = () => {
    const target = resolveLockedStoreUrl(ad.appId, ad.storeUrl);
    if (!target) return;
    if (clickNonceRef.current) {
      const cn = clickNonceRef.current;
      clickNonceRef.current = null;
      fetchAdomatic('/api/v1/ad/click', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          campaignId: ad.campaignId || ad.appId,
          targetPeerAppId: ad.appId,
          publisherApiKey: 'auto',
          nonce: cn,
          packageName: appId,
        }),
      });
    }
    Linking.openURL(target).catch(() => {});
  };

  const handleReport = () => {
    Alert.alert(ui.reportTitle, ui.reportPrompt, [
      { text: ui.cancelBtn, style: 'cancel' },
      {
        text: ui.confirmReportBtn,
        style: 'destructive',
        onPress: async () => {
          const rn = reportNonceRef.current;
          if (!rn) return;
          reportNonceRef.current = null;
          await fetchAdomatic('/api/v1/ad/report', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              ad_id: ad.campaignId || ad.appId,
              nonce: rn,
              reason: 'inappropriate',
            }),
          });
          loadAd();
        },
      },
    ]);
  };

  const customUrl = (ad.customBannerUrl || '').trim();
  const hasCustomImage = customUrl.startsWith('https://');
  const { hairlineBg, prefixColor, brandColor, silverGenesisInk } = palette;

  return (
    <View style={styles.wrapper}>
      <View style={[styles.card, { backgroundColor: surfaceBg, borderColor: borderCol }]}>
        <View style={styles.adBodyWrap}>
          <Pressable
            onPress={handlePress}
            accessibilityLabel={`Sponsored app: ${ad.title}`}
          >
            {hasCustomImage ? (
              <Image
                source={{ uri: customUrl }}
                style={[styles.customImg, { height: clampedHeight, backgroundColor: surfaceBg }]}
                resizeMode={bannerImageFit === 'contain' ? 'contain' : 'cover'}
              />
            ) : (
              <View style={styles.bodyRow}>
                {ad.iconUrl?.startsWith('https://') ? (
                  <Image source={{ uri: ad.iconUrl }} style={styles.icon} resizeMode="cover" />
                ) : null}
                <View style={styles.textCol}>
                  <View style={styles.titleRow}>
                    <View
                      style={[
                        styles.adPill,
                        {
                          borderColor: isDark ? 'rgba(152,156,164,0.35)' : 'rgba(71,85,105,0.35)',
                          backgroundColor: isDark ? 'rgba(152,156,164,0.10)' : 'rgba(71,85,105,0.06)',
                        },
                      ]}
                    >
                      <Text style={[styles.adPillText, { color: inkSecondary }]}>{ui.adBadge}</Text>
                    </View>
                    <Text style={[styles.title, { color: inkPrimary }]} numberOfLines={1}>
                      {ad.title}
                    </Text>
                  </View>
                  {ad.description ? (
                    <Text style={[styles.desc, { color: inkSecondary }]} numberOfLines={1}>
                      {ad.description}
                    </Text>
                  ) : null}
                </View>
                <View style={[styles.ctaBtn, { backgroundColor: ctaBg }]}>
                  <Text style={styles.ctaText}>{ui.installCta}</Text>
                </View>
              </View>
            )}
          </Pressable>

          <Pressable onPress={handleReport} hitSlop={8} style={styles.reportBtn}>
            <Text style={[styles.reportText, { color: inkSecondary }]}>i</Text>
          </Pressable>
        </View>

        {uiCfg.footerVisible && uiCfg.showDivider ? (
          <View
            style={[
              styles.divider,
              {
                height: uiCfg.dividerHeight,
                marginHorizontal: uiCfg.dividerInsetH,
                backgroundColor: hairlineBg,
              },
            ]}
          />
        ) : null}

        {uiCfg.footerVisible ? (
          <View
            style={[
              styles.captionRow,
              {
                paddingHorizontal: uiCfg.footerPaddingH,
                paddingTop: uiCfg.footerPaddingTop,
                paddingBottom: uiCfg.footerPaddingBottom,
              },
            ]}
          >
            <Pressable onPress={() => Linking.openURL('https://ad-o-matic.com/').catch(() => {})}>
              <Text allowFontScaling={false} numberOfLines={1}>
                <Text
                  style={[
                    styles.poweredPrefix,
                    { color: prefixColor, fontSize: uiCfg.poweredPrefixSize },
                  ]}
                >
                  {uiCfg.poweredPrefix}
                </Text>
                <Text
                  style={[
                    styles.poweredBrand,
                    { color: brandColor, fontSize: uiCfg.poweredBrandSize },
                  ]}
                >
                  {uiCfg.poweredBrand}
                </Text>
              </Text>
            </Pressable>
            {ad.isGenesisMember && uiCfg.genesisLabel.length > 0 ? (
              <Pressable onPress={() => Linking.openURL('https://ad-o-matic.com/#genesis-members').catch(() => {})}>
                <View style={[styles.genesisRow, { gap: uiCfg.crownGap }]}>
                  <Text
                    allowFontScaling={false}
                    style={[
                      styles.genesisText,
                      {
                        color: silverGenesisInk,
                        fontSize: uiCfg.genesisFontSize,
                        letterSpacing: uiCfg.genesisLetterSpacing,
                      },
                    ]}
                  >
                    {uiCfg.genesisLabel}
                  </Text>
                  {uiCfg.showCrown ? (
                    <GenesisCrownMark width={uiCfg.crownWidth} height={uiCfg.crownHeight} />
                  ) : null}
                </View>
              </Pressable>
            ) : null}
          </View>
        ) : null}
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  wrapper: { width: '100%' },
  card: {
    borderRadius: 8,
    borderWidth: 1,
    overflow: 'hidden',
  },
  adBodyWrap: { position: 'relative' },
  customImg: { width: '100%' },
  bodyRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 10,
    paddingVertical: 8,
    gap: 10,
    minHeight: 54,
  },
  icon: { width: 38, height: 38, borderRadius: 8 },
  textCol: { flex: 1, minWidth: 0, gap: 3, justifyContent: 'center' },
  titleRow: { flexDirection: 'row', alignItems: 'center', gap: 5, paddingRight: 14 },
  adPill: { borderWidth: 0.6, borderRadius: 3, paddingHorizontal: 4, paddingVertical: 0.5 },
  adPillText: { fontSize: 7.5, fontWeight: '600', letterSpacing: 0.4 },
  title: { fontSize: 12, fontWeight: '600', flex: 1 },
  desc: { fontSize: 10.5 },
  ctaBtn: {
    paddingHorizontal: 10,
    paddingVertical: 4.5,
    borderRadius: 999,
  },
  ctaText: { color: '#FFFFFF', fontSize: 10, fontWeight: '600' },
  divider: {
    height: 0.6,
    marginHorizontal: 8,
  },
  captionRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 8,
    paddingTop: 2.5,
    paddingBottom: 3,
  },
  poweredPrefix: { fontSize: 6.8, fontWeight: '400', letterSpacing: 0.1 },
  poweredBrand: { fontSize: 8.8, fontWeight: '500', letterSpacing: 0.1 },
  genesisRow: { flexDirection: 'row', alignItems: 'center', gap: 3 },
  genesisText: { fontSize: 7.8, fontWeight: '600', letterSpacing: 0.35 },
  crownWrap: { width: 9, height: 7.5, alignItems: 'center', justifyContent: 'flex-end' },
  crownPeaks: { flexDirection: 'row', alignItems: 'flex-end', height: 4.5 },
  crownPeakSide: {
    width: 0,
    height: 0,
    borderLeftWidth: 1.5,
    borderRightWidth: 1.5,
    borderBottomWidth: 3.5,
    borderLeftColor: 'transparent',
    borderRightColor: 'transparent',
    borderBottomColor: '#F59E0B',
  },
  crownPeakCenter: {
    width: 0,
    height: 0,
    marginHorizontal: -0.8,
    borderLeftWidth: 2,
    borderRightWidth: 2,
    borderBottomWidth: 4.5,
    borderLeftColor: 'transparent',
    borderRightColor: 'transparent',
    borderBottomColor: '#FBBF24',
  },
  crownBody: { width: 7.5, height: 1.2, backgroundColor: '#F59E0B' },
  crownBase: { width: 7.5, height: 1.2, marginTop: 0.8, borderRadius: 0.5, backgroundColor: '#D97706' },
  reportBtn: {
    position: 'absolute',
    top: 3,
    right: 5,
    paddingHorizontal: 4,
    paddingVertical: 1,
  },
  reportText: { fontSize: 9, fontStyle: 'italic', fontWeight: '700', opacity: 0.45 },
});
