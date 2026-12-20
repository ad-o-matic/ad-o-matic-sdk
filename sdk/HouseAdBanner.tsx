import React, { useEffect, useRef, useState } from 'react';
import * as ReactNativeAll from 'react-native';
import {
  Alert,
  Animated,
  AppState,
  Image,
  Linking,
  NativeModules,
  Platform,
  Pressable,
  Share,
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
  appId?: string;
  packageName?: string;
  bundleId?: string;
  appTitle?: string;
  bannerText?: string;
  bannerImageUrl?: string;
  bannerImageFit?: 'cover' | 'contain';
  bannerHeight?: number;
  bannerSize?: '320x50' | '320x100' | '300x250' | '468x60' | '728x90' | 'BOX' | 'STRIP';
  appIconUrl?: string;
  targetAudience?: string;
  lang?: string;
  developerId?: string;
  crossPromoMode?: 'network_and_portfolio' | 'portfolio_first' | 'portfolio_only';
  kindergarten?: boolean;
  joinBetaPool?: boolean;
  continueTesting?: boolean;
  fallbackAdmobUnitId?: string;
  renderFallback?: (admobUnitId?: string | null) => React.ReactNode;
  onFallbackStateChanged?: (inFallback: boolean, admobUnitId?: string | null, reason?: string) => void;
}

interface KindergartenPeerItem {
  appId: string;
  title?: string;
  url?: string;
  storeUrl?: string;
}

interface AdModel {
  campaignId?: string;
  appId: string;
  title: string;
  description: string;
  iconUrl: string;
  customBannerUrl?: string | null;
  storeUrl: string;
  bannerSize?: string;
  bannerType?: string;
  bannerTheme?: string;
  isGenesisMember?: boolean;
  appClass?: string;
  approvedWebDomain?: string | null;
  active?: boolean;
  fallbackType?: string;
  admobUnitId?: string | null;
  capReached?: boolean;
  recheckAfterSeconds?: number;
  isKindergartenPeerPrompt?: boolean;
  kgSetupStage?: string | null;
  stepBadge?: string | null;
  ctaLabel?: string | null;
  setupInstruction?: string | null;
  setupSteps?: string[];
  copyToClipboard?: string | null;
  copyOnlyOnPress?: boolean;
  copyBadgeLabel?: string;
  copiedToastText?: string;
  isErrorBanner?: boolean;
  errorCode?: string | null;
  rejectionReason?: string | null;
  missingPeers?: KindergartenPeerItem[];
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

function resolveLockedStoreUrl(
  adAppId: string,
  rawUrl: string,
  isErrorBanner = false,
  appClass = 'NETWORK_APP',
  approvedWebDomain?: string | null
): string | null {
  const pkg = String(adAppId || '').trim();
  const trimmed = String(rawUrl || '').trim();
  if (isErrorBanner) {
    if (/^https:\/\/(www\.)?ad-o-matic\.com(\/|$)/i.test(trimmed)) return trimmed;
    return `${BASE_URL}/llms.txt`;
  }
  if (pkg === 'aom_founder_treasury') {
    if (
      /^https:\/\/play\.google\.com\/store\/apps\/details\?/.test(trimmed) ||
      /^https:\/\/apps\.apple\.com\/([a-z]{2}\/)?app\//i.test(trimmed) ||
      /^https:\/\/(www\.)?(ad-o-matic\.com|page-o-matic\.com)(\/|$)/i.test(trimmed)
    ) {
      return trimmed;
    }
    return `${BASE_URL}/`;
  }
  if (String(appClass || '').toUpperCase() === 'WEB_SITE' && approvedWebDomain) {
    const cleanDom = String(approvedWebDomain).trim().toLowerCase().replace(/^www\./, '');
    if (/^[a-z0-9.-]+\.[a-z]{2,}$/.test(cleanDom)) {
      try {
        const u = new URL(trimmed);
        const host = u.hostname.toLowerCase().replace(/^www\./, '');
        if (u.protocol === 'https:' && (host === cleanDom || host.endsWith('.' + cleanDom))) {
          return u.toString();
        }
      } catch {
        // fallback below
      }
      return `https://${cleanDom}/`;
    }
  }
  if (!trimmed.startsWith('https://')) return null;
  if (Platform.OS === 'ios') {
    if (/^https:\/\/apps\.apple\.com\/([a-z]{2}\/)?app\//i.test(trimmed)) return trimmed;
    return null;
  }
  if (/^https:\/\/groups\.google\.com\/g\/ad-o-matic-beta-testers\/?$/i.test(trimmed)) {
    return 'https://groups.google.com/g/ad-o-matic-beta-testers';
  }
  if (/^https:\/\/(www\.)?ad-o-matic\.com\/(play-console-setup|google-group-setup)(\?|$)/i.test(trimmed)) {
    return trimmed;
  }
  if (/^https:\/\/play\.google\.com\/console(\/|$)/i.test(trimmed)) {
    return trimmed;
  }
  if (/^https:\/\/play\.google\.com\/apps\/testing\/[a-zA-Z0-9._-]+/.test(trimmed)) return trimmed;
  if (/^https:\/\/play\.google\.com\/store\/apps\/details\?/.test(trimmed)) return trimmed;
  return null;
}

function detectClientLanguageCode(explicitLang?: string): string {
  const manual = String(explicitLang || '').trim().toLowerCase().split(/[-_]/)[0];
  if (manual && /^[a-z]{2}$/.test(manual)) return manual;
  try {
    const intlLoc = Intl?.DateTimeFormat?.().resolvedOptions?.().locale || '';
    const code = String(intlLoc).trim().toLowerCase().split(/[-_]/)[0];
    if (code && /^[a-z]{2}$/.test(code)) return code;
  } catch {
    // ignore
  }
  try {
    const navLang = typeof navigator !== 'undefined' ? (navigator as any)?.language : '';
    const code = String(navLang || '').trim().toLowerCase().split(/[-_]/)[0];
    if (code && /^[a-z]{2}$/.test(code)) return code;
  } catch {
    // ignore
  }
  return 'en';
}

function copyToClipboardZeroDep(text: string): boolean {
  const clean = String(text || '').trim();
  if (!clean) return false;
  // 1. Expo JSI built-in ExpoClipboard module (works in Expo Go & Expo dev/prebuild)
  try {
    const expoClip = (globalThis as any)?.expo?.modules?.ExpoClipboard;
    if (expoClip && typeof expoClip.setStringAsync === 'function') {
      void Promise.resolve(expoClip.setStringAsync(clean)).catch(() => {});
      return true;
    }
  } catch {
    // ignore
  }
  // 2. React Native built-in Clipboard TurboModule & NativeModules (zero extra npm deps)
  try {
    const rnAll = ReactNativeAll as any;
    const turboClip = rnAll?.TurboModuleRegistry?.get?.('Clipboard');
    if (turboClip && typeof turboClip.setString === 'function') {
      turboClip.setString(clean);
      return true;
    }
    const turboRnc = rnAll?.TurboModuleRegistry?.get?.('RNCClipboard');
    if (turboRnc && typeof turboRnc.setString === 'function') {
      turboRnc.setString(clean);
      return true;
    }
    if (NativeModules?.Clipboard?.setString) {
      NativeModules.Clipboard.setString(clean);
      return true;
    }
    if (NativeModules?.RNCClipboard?.setString) {
      NativeModules.RNCClipboard.setString(clean);
      return true;
    }
    if (rnAll?.Clipboard?.setString) {
      rnAll.Clipboard.setString(clean);
      return true;
    }
  } catch {
    // ignore
  }
  // 3. Optional installed clipboard packages (expo-clipboard / @react-native-clipboard/clipboard)
  try {
    const dynamicReq: any = typeof require === 'function' ? require : null;
    if (dynamicReq) {
      try {
        const expClip = dynamicReq('expo-clipboard');
        if (expClip?.setStringAsync) {
          void Promise.resolve(expClip.setStringAsync(clean)).catch(() => {});
          return true;
        }
      } catch {
        // ignore missing expo-clipboard
      }
      try {
        const rncMod = dynamicReq('@react-native-clipboard/clipboard');
        const setter = rncMod?.default?.setString || rncMod?.setString;
        if (typeof setter === 'function') {
          setter(clean);
          return true;
        }
      } catch {
        // ignore missing @react-native-clipboard/clipboard
      }
    }
  } catch {
    // ignore
  }
  // 4. Web / Hybrid WebView clipboard + textarea fallback
  let copiedWeb = false;
  try {
    if (typeof navigator !== 'undefined' && (navigator as any)?.clipboard?.writeText) {
      (navigator as any).clipboard.writeText(clean).catch(() => {});
      copiedWeb = true;
    }
  } catch {
    // ignore
  }
  try {
    if (typeof document !== 'undefined' && document.body && typeof document.execCommand === 'function') {
      const ta = document.createElement('textarea');
      ta.value = clean;
      ta.setAttribute('readonly', '');
      ta.style.position = 'fixed';
      ta.style.left = '-9999px';
      document.body.appendChild(ta);
      ta.select();
      if (document.execCommand('copy')) copiedWeb = true;
      document.body.removeChild(ta);
    }
  } catch {
    // ignore
  }
  return copiedWeb;
}

async function fetchAdomatic(path: string, init?: RequestInit): Promise<any | null> {
  try {
    const res = await fetch(`${BASE_URL}${path}`, {
      ...init,
      headers: { Accept: 'application/json', ...(init?.headers || {}) },
    });
    if (res.ok || (res.status >= 400 && res.status < 500)) {
      const payload = await res.json().catch(() => null);
      if (payload && typeof payload === 'object') {
        return { ...payload, _httpStatus: res.status };
      }
    }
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
  packageName,
  bundleId,
  appTitle,
  bannerText = '',
  bannerImageUrl,
  bannerImageFit = 'cover',
  bannerHeight = 60,
  bannerSize = '320x50',
  appIconUrl = '',
  targetAudience = '',
  lang,
  developerId,
  crossPromoMode,
  kindergarten = true,
  joinBetaPool = true,
  continueTesting = false,
  fallbackAdmobUnitId,
  renderFallback,
  onFallbackStateChanged,
}) => {
  const cleanTitleHint = (appTitle || '').trim();
  const explicitAppId = (appId || packageName || bundleId || '').trim();
  const resolvedAppId = explicitAppId || 'missing';
  const reqBannerSize = String(bannerSize || '320x50').trim().toUpperCase() === 'BOX'
    ? '300x250'
    : (['320x50', '320x100', '300x250', '468x60', '728x90'].includes(String(bannerSize || '').trim())
        ? String(bannerSize).trim()
        : '320x50');
  const colorScheme = useColorScheme();
  const clampedHeight = Math.min(120, Math.max(50, bannerHeight));
  const [copiedRecently, setCopiedRecently] = useState(false);
  const copiedTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const [ad, setAd] = useState<AdModel>({
    appId: resolvedAppId,
    title: cleanTitleHint || resolvedAppId,
    description: bannerText.trim() || '',
    iconUrl: '',
    customBannerUrl: bannerImageUrl?.trim() || null,
    storeUrl:
      Platform.OS === 'ios'
        ? 'https://apps.apple.com'
        : `https://play.google.com/store/apps/details?id=${encodeURIComponent(resolvedAppId)}`,
    bannerSize: reqBannerSize,
    bannerType: reqBannerSize === '300x250' ? 'BOX' : 'STRIP',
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

  const triggerClipboardCopy = (text?: string | null, toastMsg?: string | null) => {
    const clean = String(text || '').trim();
    if (!clean) return;
    const copied = copyToClipboardZeroDep(clean);
    if (copied) {
      try {
        if (Platform.OS === 'android') {
          const msg = String(toastMsg || clean).trim();
          (ReactNativeAll as any)?.ToastAndroid?.show?.(msg, 0);
        }
      } catch {
        // ignore
      }
      setCopiedRecently(true);
      if (copiedTimerRef.current) clearTimeout(copiedTimerRef.current);
      copiedTimerRef.current = setTimeout(() => {
        if (mountedRef.current) setCopiedRecently(false);
      }, 3500);
      return;
    }
    Share.share({ message: clean }).catch(() => {});
  };

  const loadAd = async () => {
    const cleanFallbackId = fallbackAdmobUnitId?.trim() || '';
    const hasConfiguredFallback = Boolean(renderFallbackRef.current || cleanFallbackId);
    const detectedLang = detectClientLanguageCode(lang);
    const isDevMode = typeof __DEV__ !== 'undefined' && __DEV__;
    const qs = new URLSearchParams({
      apiKey: 'auto',
      packageName: resolvedAppId === 'missing' ? '' : resolvedAppId,
      appTitle: cleanTitleHint || resolvedAppId,
      platform: Platform.OS === 'ios' ? 'ios' : 'android',
      bannerSize: reqBannerSize,
      lang: detectedLang,
      buildBannerText: bannerText.trim(),
      buildBannerImage: (bannerImageUrl || '').trim(),
      targetAudience: targetAudience.trim(),
      isDebugBuild: isDevMode ? '1' : '0',
      kindergarten: kindergarten && joinBetaPool ? '1' : '0',
    });
    if (appIconUrl?.trim()) qs.set('appIcon', appIconUrl.trim());
    if (continueTesting) qs.set('continueTesting', '1');
    if (developerId?.trim()) qs.set('developerId', developerId.trim());
    if (crossPromoMode?.trim()) qs.set('crossPromoMode', crossPromoMode.trim());
    if (lastCampaignIdRef.current) qs.set('excludeCampaignId', lastCampaignIdRef.current);
    if (hasConfiguredFallback) qs.set('hasFallback', '1');
    if (cleanFallbackId) qs.set('fallbackAdmobUnitId', cleanFallbackId);

    const data = await fetchAdomatic(`/api/v1/ad/request?${qs.toString()}`, {
      headers: {
        'X-App-Package': resolvedAppId === 'missing' ? '' : resolvedAppId,
        'X-App-Lang': detectedLang,
      },
    });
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

    const isErrorPayload = Boolean(
      (typeof data._httpStatus === 'number' && data._httpStatus !== 200) ||
      data.isErrorBanner ||
      data.eligible === false ||
      data.placeholderPackageDetected
    );
    if (isErrorPayload) {
      if (verifyTimerRef.current) clearTimeout(verifyTimerRef.current);
      nonceRef.current = null;
      const canShowErr = isDevMode || Boolean(data.placeholderPackageDetected);
      if (!canShowErr) {
        setAd((prev) => ({
          ...prev,
          active: false,
          fallbackType: 'CLEAN_UI_HIDE',
          isErrorBanner: true,
          errorCode: data.errorCode || 'NOT_ELIGIBLE',
          rejectionReason: data.rejectionReason || data.error || null,
        }));
        scheduleNextPoll(60);
        return;
      }
      const errAd = data.ad || {};
      const errSteps = Array.isArray(errAd.setupSteps)
        ? errAd.setupSteps
        : (Array.isArray(data.setupSteps) ? data.setupSteps : []);
      setAd({
        campaignId: undefined,
        appId: errAd.appId || resolvedAppId,
        title: errAd.title || data.errorTitle || 'App Not Eligible',
        description: errAd.description || data.errorDescription || data.rejectionReason || data.error || '',
        iconUrl: errAd.iconUrl || '',
        storeUrl: errAd.storeUrl || `${BASE_URL}/llms.txt`,
        bannerSize: errAd.bannerSize || reqBannerSize,
        bannerType: errAd.bannerType || (reqBannerSize === '300x250' ? 'BOX' : 'STRIP'),
        active: true,
        fallbackType: 'NONE',
        capReached: false,
        recheckAfterSeconds: 60,
        isErrorBanner: true,
        errorCode: data.errorCode || 'NOT_ELIGIBLE',
        rejectionReason: data.rejectionReason || data.error || null,
        stepBadge: errAd.stepBadge || data.uiStrings?.errorBadge || 'ERROR',
        ctaLabel: errAd.ctaLabel || data.uiStrings?.fixErrorCta || 'Fix setup',
        setupInstruction: errAd.setupInstruction || data.errorInstruction || data.remediation || null,
        setupSteps: errSteps,
      });
      scheduleNextPoll(45);
      return;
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
    const parsedMissingPeers: KindergartenPeerItem[] = Array.isArray(data.ad.missingPeers)
      ? data.ad.missingPeers
      : (Array.isArray(data.missingPeers) ? data.missingPeers : []);
    const parsedSetupInstruction = (typeof data.ad.setupInstruction === 'string' && data.ad.setupInstruction.trim())
      ? data.ad.setupInstruction.trim()
      : ((typeof data.setupInstruction === 'string' && data.setupInstruction.trim()) ? data.setupInstruction.trim() : null);
    const parsedSteps = Array.isArray(data.ad.setupSteps)
      ? data.ad.setupSteps
      : (Array.isArray(data.setupSteps) ? data.setupSteps : []);
    const clipText = String(data.ad.copyToClipboard || data.copyToClipboard || data.ad.clipboardText || '').trim() || null;
    const clipLabel = String(data.ad.copyBadgeLabel || data.copyBadgeLabel || data.uiStrings?.copyGroupBtn || 'Copy group').trim();
    const clipToast = String(data.ad.copiedToastText || data.copiedToastText || data.uiStrings?.copiedToast || 'Copied to clipboard').trim();
    const cleanSelfIconFallback = appIconUrl?.trim() || '';
    const rawIconUrl = String(data.ad.iconUrl || '').trim();
    const resolvedIconUrl =
      rawIconUrl.startsWith('https://') || rawIconUrl.startsWith('data:image/png') || rawIconUrl.startsWith('data:image/jpeg') || rawIconUrl.startsWith('data:image/webp')
        ? rawIconUrl
        : (data.ad.appId === resolvedAppId && (cleanSelfIconFallback.startsWith('https://') || cleanSelfIconFallback.startsWith('data:image/'))
            ? cleanSelfIconFallback
            : '');
    setAd({
      ...data.ad,
      iconUrl: resolvedIconUrl,
      bannerSize: data.ad.bannerSize || reqBannerSize,
      bannerType: data.ad.bannerType || (reqBannerSize === '300x250' ? 'BOX' : 'STRIP'),
      active: true,
      fallbackType,
      admobUnitId: resolvedAdmobId,
      capReached: false,
      recheckAfterSeconds: recheckSec,
      isKindergartenPeerPrompt: Boolean(data.ad.isKindergartenPeerPrompt || data.kindergartenPeerPrompt || parsedMissingPeers.length > 0),
      kgSetupStage: data.ad.kgSetupStage || data.kgSetupStage || null,
      stepBadge: data.ad.stepBadge || data.stepBadge || null,
      ctaLabel: data.ad.ctaLabel || null,
      setupInstruction: parsedSetupInstruction,
      setupSteps: parsedSteps,
      copyToClipboard: clipText,
      copyOnlyOnPress: Boolean(data.ad.copyOnlyOnPress || data.copyOnlyOnPress),
      copyBadgeLabel: clipLabel,
      copiedToastText: clipToast,
      isErrorBanner: false,
      missingPeers: parsedMissingPeers,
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
            'X-App-Package': resolvedAppId,
            'X-App-Debug-Build': isDevMode ? '1' : '0',
          },
          body: JSON.stringify({
            apiKey: 'auto',
            packageName: resolvedAppId,
            nonce: issuedNonce,
            bannerSize: data.ad.bannerSize || reqBannerSize,
            viewDurationSeconds: 2.2,
            renderedWidthDp: reqBannerSize === '300x250' ? 300 : 340,
            renderedHeightDp: reqBannerSize === '300x250' ? 250 : 68,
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
    const sub = AppState.addEventListener('change', (nextState) => {
      if (nextState === 'active' && mountedRef.current) {
        loadAd();
      }
    });
    return () => {
      mountedRef.current = false;
      sub.remove();
      if (pollTimerRef.current) clearTimeout(pollTimerRef.current);
      if (verifyTimerRef.current) clearTimeout(verifyTimerRef.current);
      if (copiedTimerRef.current) clearTimeout(copiedTimerRef.current);
    };
  }, [resolvedAppId, cleanTitleHint, bannerText, bannerImageUrl, reqBannerSize, targetAudience, developerId, fallbackAdmobUnitId]);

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
  const accentCol = ad.isErrorBanner ? '#DC2626' : ctaBg;
  const effectiveBorderCol = ad.isErrorBanner ? 'rgba(220,38,38,0.55)' : borderCol;
  const isBoxSlot = reqBannerSize === '300x250' || ad.bannerType === 'BOX' || ad.bannerSize === '300x250';
  const isCopyOnlyStage = Boolean(
    ad.copyOnlyOnPress ||
      ad.kgSetupStage === 'ADD_PLAY_CONSOLE_GROUP' ||
      ad.kgSetupStage === 'BETA_ACCESS_UNREACHABLE',
  );
  const copiedShortLabel = `✓ ${(ad.copiedToastText || 'Copied').split(':')[0].split(' ')[0]}`;
  const effectiveCta = (isCopyOnlyStage && copiedRecently)
    ? copiedShortLabel
    : ((ad.ctaLabel && ad.ctaLabel.trim()) ? ad.ctaLabel.trim() : ui.installCta);
  const effectiveAccentCol = isCopyOnlyStage && copiedRecently ? '#059669' : accentCol;
  const stepItems = (ad.setupSteps && ad.setupSteps.length > 0)
    ? ad.setupSteps
    : (ad.setupInstruction ? ad.setupInstruction.split('\n').map(s => s.trim()).filter(Boolean) : []);

  const handleCopyInBannerAction = () => {
    triggerClipboardCopy(
      ad.copyToClipboard || 'ad-o-matic-beta-testers@googlegroups.com',
      ad.copiedToastText,
    );
    if (isCopyOnlyStage && !ad.isErrorBanner && clickNonceRef.current) {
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
          packageName: resolvedAppId,
        }),
      }).finally(() => {
        if (mountedRef.current && ad.isKindergartenPeerPrompt) {
          if (copiedTimerRef.current) clearTimeout(copiedTimerRef.current);
          copiedTimerRef.current = setTimeout(() => {
            if (mountedRef.current) {
              setCopiedRecently(false);
              loadAd();
            }
          }, 3200);
        }
      });
    }
  };

  const handlePeerPress = (peer: KindergartenPeerItem) => {
    if (ad.copyToClipboard) triggerClipboardCopy(ad.copyToClipboard, ad.copiedToastText);
    const target = resolveLockedStoreUrl(peer.appId, peer.url || peer.storeUrl || '');
    if (!target) return;
    if (clickNonceRef.current) {
      const cn = clickNonceRef.current;
      fetchAdomatic('/api/v1/ad/click', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          campaignId: ad.campaignId || peer.appId,
          targetPeerAppId: peer.appId,
          publisherApiKey: 'auto',
          nonce: cn,
          packageName: resolvedAppId,
        }),
      }).finally(() => {
        if (mountedRef.current && ad.isKindergartenPeerPrompt) loadAd();
      });
    }
    Linking.openURL(target).catch(() => {});
  };

  const handlePress = () => {
    if (isCopyOnlyStage) {
      handleCopyInBannerAction();
      return;
    }
    if (ad.copyToClipboard) triggerClipboardCopy(ad.copyToClipboard, ad.copiedToastText);
    if (ad.isKindergartenPeerPrompt && ad.missingPeers && ad.missingPeers.length > 0) {
      handlePeerPress(ad.missingPeers[0]);
      return;
    }
    const target = resolveLockedStoreUrl(
      ad.appId,
      ad.storeUrl,
      Boolean(ad.isErrorBanner),
      ad.appClass || 'NETWORK_APP',
      ad.approvedWebDomain || null
    );
    if (!target) return;
    if (!ad.isErrorBanner && clickNonceRef.current) {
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
          packageName: resolvedAppId,
        }),
      }).finally(() => {
        if (mountedRef.current && ad.isKindergartenPeerPrompt) loadAd();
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
      <View style={[styles.card, isBoxSlot ? styles.cardBox : null, { backgroundColor: surfaceBg, borderColor: effectiveBorderCol }]}>
        <View style={styles.adBodyWrap}>
          <Pressable
            onPress={handlePress}
            accessibilityLabel={`Sponsored app: ${ad.title}`}
          >
            {hasCustomImage ? (
              <Image
                source={{ uri: customUrl }}
                style={[styles.customImg, { height: isBoxSlot ? 140 : clampedHeight, backgroundColor: surfaceBg }]}
                resizeMode={bannerImageFit === 'contain' ? 'contain' : 'cover'}
              />
            ) : null}
            {!hasCustomImage || ad.isKindergartenPeerPrompt || ad.isErrorBanner ? (
              isBoxSlot ? (
                <View style={styles.boxBodyCol}>
                  <View
                    style={[
                      styles.adPill,
                      {
                        borderColor: (ad.isErrorBanner || ad.stepBadge) ? accentCol : (isDark ? 'rgba(152,156,164,0.35)' : 'rgba(71,85,105,0.35)'),
                        backgroundColor: (ad.isErrorBanner || ad.stepBadge) ? (ad.isErrorBanner ? 'rgba(220,38,38,0.12)' : 'rgba(37,99,235,0.12)') : (isDark ? 'rgba(152,156,164,0.10)' : 'rgba(71,85,105,0.06)'),
                      },
                    ]}
                  >
                    <Text style={[styles.adPillText, { color: (ad.isErrorBanner || ad.stepBadge) ? accentCol : inkSecondary }]}>
                      {ad.stepBadge || ui.adBadge}
                    </Text>
                  </View>
                  {ad.iconUrl?.startsWith('https://') || ad.iconUrl?.startsWith('data:image/') ? (
                    <Image source={{ uri: ad.iconUrl }} style={styles.boxIcon} resizeMode="cover" />
                  ) : null}
                  <Text style={[styles.boxTitle, { color: inkPrimary }]}>{ad.title}</Text>
                  {ad.description ? (
                    <Text selectable={Boolean(ad.isKindergartenPeerPrompt)} style={[styles.boxDesc, { color: inkSecondary }]}>{ad.description}</Text>
                  ) : null}
                  <View style={[styles.boxCtaBtn, { backgroundColor: effectiveAccentCol }]}>
                    <Text style={styles.ctaText}>{effectiveCta}</Text>
                  </View>
                </View>
              ) : (
                <View style={styles.bodyRow}>
                  {ad.iconUrl?.startsWith('https://') || ad.iconUrl?.startsWith('data:image/') ? (
                    <Image source={{ uri: ad.iconUrl }} style={styles.icon} resizeMode="cover" />
                  ) : null}
                  <View style={styles.textCol}>
                    <View style={styles.titleRow}>
                      <View
                        style={[
                          styles.adPill,
                          {
                            borderColor: (ad.isErrorBanner || ad.stepBadge) ? accentCol : (isDark ? 'rgba(152,156,164,0.35)' : 'rgba(71,85,105,0.35)'),
                            backgroundColor: (ad.isErrorBanner || ad.stepBadge) ? (ad.isErrorBanner ? 'rgba(220,38,38,0.12)' : 'rgba(37,99,235,0.12)') : (isDark ? 'rgba(152,156,164,0.10)' : 'rgba(71,85,105,0.06)'),
                          },
                        ]}
                      >
                        <Text style={[styles.adPillText, { color: (ad.isErrorBanner || ad.stepBadge) ? accentCol : inkSecondary }]}>
                          {ad.stepBadge || ui.adBadge}
                        </Text>
                      </View>
                      <AdomaticFadeText
                        text={ad.title}
                        fontSize={12}
                        lineHeight={15}
                        startOffsetMs={0}
                        containerStyle={{ flex: 1, minWidth: 0 }}
                        style={[styles.title, { color: inkPrimary }]}
                      />
                    </View>
                    {ad.description ? (
                      <AdomaticFadeText
                        text={ad.description}
                        fontSize={10.6}
                        lineHeight={14}
                        startOffsetMs={500}
                        selectable={Boolean(ad.isKindergartenPeerPrompt)}
                        containerStyle={{ alignSelf: 'stretch', minWidth: 0 }}
                        style={[styles.desc, { color: inkSecondary }]}
                      />
                    ) : null}
                  </View>
                  <View style={[styles.ctaBtn, { backgroundColor: effectiveAccentCol }]}>
                    <Text style={styles.ctaText}>{effectiveCta}</Text>
                  </View>
                </View>
              )
            ) : null}
          </Pressable>

          <Pressable onPress={handleReport} hitSlop={8} style={styles.reportBtn}>
            <Text style={[styles.reportText, { color: inkSecondary }]}>i</Text>
          </Pressable>
        </View>

        {stepItems.length > 0 || ad.copyToClipboard || (ad.missingPeers && ad.missingPeers.length > 0) ? (
          <View style={[styles.kgBox, { backgroundColor: ad.isErrorBanner ? (isDark ? 'rgba(220,38,38,0.16)' : 'rgba(220,38,38,0.08)') : (isDark ? 'rgba(37,99,235,0.12)' : 'rgba(37,99,235,0.06)') }]}>
            {stepItems.map((stepLine, idx) => (
              <View key={idx} style={styles.stepRow}>
                <View style={[styles.stepDot, { backgroundColor: ad.isErrorBanner ? 'rgba(220,38,38,0.18)' : 'rgba(37,99,235,0.16)', borderColor: accentCol }]}>
                  <Text style={[styles.stepDotText, { color: accentCol }]}>{idx + 1}</Text>
                </View>
                <Text selectable style={[styles.kgInstr, { color: inkPrimary, flex: 1 }]}>
                  {stepLine.replace(/^\d+\.\s*/, '')}
                </Text>
              </View>
            ))}
            {ad.copyToClipboard ? (
              <Pressable
                onPress={handleCopyInBannerAction}
                style={[
                  styles.copyChip,
                  {
                    borderColor: copiedRecently ? '#059669' : accentCol,
                    backgroundColor: copiedRecently ? 'rgba(5,150,105,0.12)' : 'rgba(37,99,235,0.10)',
                  },
                ]}
              >
                <Text selectable numberOfLines={1} style={[styles.copyChipText, { color: inkPrimary }]}>
                  {ad.copyToClipboard}
                </Text>
                <View style={[styles.copyChipBadge, { backgroundColor: copiedRecently ? '#059669' : accentCol }]}>
                  <Text style={styles.copyChipBadgeText}>
                    {copiedRecently ? copiedShortLabel : (ad.copyBadgeLabel || 'Copy group')}
                  </Text>
                </View>
              </Pressable>
            ) : null}
            {ad.missingPeers && ad.missingPeers.length > 0 ? (
              <View style={styles.kgPeersCol}>
                {ad.missingPeers.slice(0, 4).map((peer) => (
                  <Pressable
                    key={peer.appId}
                    onPress={() => handlePeerPress(peer)}
                    style={[
                      styles.kgPeerChip,
                      {
                        borderColor: isDark ? 'rgba(96,165,250,0.45)' : 'rgba(37,99,235,0.35)',
                        backgroundColor: isDark ? 'rgba(37,99,235,0.18)' : 'rgba(37,99,235,0.09)',
                      },
                    ]}
                  >
                    <Text style={[styles.kgPeerTitle, { color: inkPrimary }]}>
                      {peer.title || peer.appId}
                    </Text>
                    <Text style={[styles.kgPeerCta, { color: accentCol }]}>{ui.installCta}</Text>
                  </Pressable>
                ))}
              </View>
            ) : null}
          </View>
        ) : null}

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
    borderRadius: 10,
    borderWidth: 1,
    overflow: 'hidden',
  },
  cardBox: {
    minHeight: 250,
    justifyContent: 'space-between',
  },
  boxBodyCol: {
    alignItems: 'center',
    paddingHorizontal: 14,
    paddingVertical: 12,
    gap: 7,
  },
  boxIcon: { width: 52, height: 52, borderRadius: 12 },
  boxTitle: { fontSize: 13, fontWeight: '700', textAlign: 'center', lineHeight: 16 },
  boxDesc: { fontSize: 10.5, textAlign: 'center', lineHeight: 14.5 },
  boxCtaBtn: {
    width: '86%',
    alignItems: 'center',
    paddingHorizontal: 14,
    paddingVertical: 7,
    borderRadius: 999,
    marginTop: 2,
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
  icon: { width: 38, height: 38, borderRadius: 9 },
  textCol: { flex: 1, minWidth: 0, gap: 3, justifyContent: 'center' },
  titleRow: { flexDirection: 'row', alignItems: 'flex-start', gap: 5, paddingRight: 14 },
  adPill: { borderWidth: 0.6, borderRadius: 3, paddingHorizontal: 4, paddingVertical: 0.5, marginTop: 1.5 },
  adPillText: { fontSize: 7.5, fontWeight: '700', letterSpacing: 0.4 },
  title: { fontSize: 12, fontWeight: '600', flex: 1 },
  desc: { fontSize: 10.5 },
  ctaBtn: {
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: 999,
  },
  ctaText: { color: '#FFFFFF', fontSize: 10, fontWeight: '600' },
  kgBox: { paddingHorizontal: 10, paddingVertical: 7, gap: 5 },
  stepRow: { flexDirection: 'row', alignItems: 'flex-start', gap: 6 },
  stepDot: {
    width: 15,
    height: 15,
    borderRadius: 8,
    borderWidth: 0.7,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 1,
  },
  stepDotText: { fontSize: 8.5, fontWeight: '700' },
  kgInstr: { fontSize: 10, fontWeight: '500', lineHeight: 13.5 },
  copyChip: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    borderWidth: 0.8,
    borderRadius: 6,
    paddingHorizontal: 8,
    paddingVertical: 5,
    gap: 6,
  },
  copyChipText: {
    fontSize: 9.5,
    fontFamily: Platform.OS === 'ios' ? 'Courier' : 'monospace',
    fontWeight: '600',
    flex: 1,
  },
  copyChipBadge: {
    borderRadius: 4,
    paddingHorizontal: 7,
    paddingVertical: 2,
  },
  copyChipBadgeText: { color: '#FFFFFF', fontSize: 9, fontWeight: '700' },
  kgPeersCol: { gap: 4 },
  kgPeerChip: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 8,
    paddingVertical: 5,
    borderRadius: 6,
    borderWidth: 0.8,
  },
  kgPeerTitle: { fontSize: 10, fontWeight: '600', flex: 1, marginRight: 6 },
  kgPeerCta: { fontSize: 9.5, fontWeight: '700', color: '#2563EB' },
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

const ADOMATIC_RN_DANGLING = new Set([
  'ja', 'tai', 'sekä', 'eli', 'mutta', 'kun',
  'and', 'or', 'for', 'with', 'of', 'in', 'on', 'to', 'the', 'a', 'an',
]);

function packRnBalancedWords(words: string[], maxChars: number): string[] {
  if (!words.length) return [];
  const greedy: string[] = [];
  let cur = '';
  for (const w of words) {
    const cand = cur ? `${cur} ${w}` : w;
    if (!cur || cand.length <= maxChars) cur = cand;
    else { greedy.push(cur); cur = w; }
  }
  if (cur) greedy.push(cur);
  const k = greedy.length;
  if (k <= 1) return greedy;

  const n = words.length;
  const target = words.join(' ').length / k;
  const INF = 1e15;
  const dp = Array.from({ length: k + 1 }, () => new Array(n + 1).fill(INF));
  const parent = Array.from({ length: k + 1 }, () => new Array(n + 1).fill(-1));
  dp[0][0] = 0;

  for (let c = 1; c <= k; c++) {
    for (let end = c; end <= n - (k - c); end++) {
      for (let start = c - 1; start < end; start++) {
        if (dp[c - 1][start] >= INF) continue;
        const seg = words.slice(start, end).join(' ');
        if (seg.length > maxChars && end - start > 1) continue;
        const diff = seg.length - target;
        const orphan = end - start === 1 && n >= k + 2 ? target * target * 0.35 : 0;
        const lw = words[end - 1].toLowerCase().replace(/[^a-zäöå]/g, '');
        const dang = end < n && ADOMATIC_RN_DANGLING.has(lw) ? target * target * 0.45 : 0;
        const cost = dp[c - 1][start] + diff * diff + orphan + dang;
        if (cost < dp[c][end]) {
          dp[c][end] = cost;
          parent[c][end] = start;
        }
      }
    }
  }
  if (dp[k][n] >= INF) return greedy;
  const out: string[] = [];
  let idx = n;
  for (let c = k; c >= 1; c--) {
    const st = parent[c][idx];
    if (st < 0) return greedy;
    out.unshift(words.slice(st, idx).join(' '));
    idx = st;
  }
  return out;
}

function splitRnReadableChunks(rawText: string, maxChars: number): string[] {
  const text = String(rawText || '').replace(/\s+/g, ' ').trim();
  if (!text || maxChars < 8 || text.length <= maxChars) return [text || ''];
  const sentences = (text.match(/[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$/g) || [text]).map((s) => s.trim()).filter(Boolean);
  const units: Array<{ text: string; joiner: string }> = [];
  for (const sent of sentences) {
    if (sent.length <= maxChars) {
      units.push({ text: sent, joiner: ' ' });
      continue;
    }
    const sepM = sent.match(/\s+([·•|/])\s+/);
    const listJoiner = sepM ? ` ${sepM[1]} ` : ' ';
    const clauses = sent.split(/(?<=[,;:])\s+|\s+[·•|/]\s+/).map((c) => c.trim()).filter(Boolean);
    clauses.forEach((cl, j) => {
      if (cl.length <= maxChars) {
        units.push({ text: cl, joiner: j > 0 ? listJoiner : ' ' });
      } else {
        const packed = packRnBalancedWords(cl.split(/\s+/).filter(Boolean), maxChars);
        packed.forEach((p, idxP) => units.push({ text: p, joiner: j > 0 && idxP === 0 ? listJoiner : ' ' }));
      }
    });
  }
  const out: string[] = [];
  let acc = '';
  for (const u of units) {
    const cand = acc ? `${acc}${u.joiner}${u.text}` : u.text;
    if (!acc || cand.length <= maxChars) acc = cand;
    else { out.push(acc); acc = u.text; }
  }
  if (acc) out.push(acc);
  return out.length ? out : [text];
}

const AdomaticFadeText: React.FC<{
  text: string;
  fontSize: number;
  lineHeight: number;
  startOffsetMs?: number;
  selectable?: boolean;
  containerStyle?: any;
  style?: any;
}> = ({ text, fontSize, lineHeight, startOffsetMs = 0, selectable = false, containerStyle, style }) => {
  const [availW, setAvailW] = useState<number>(0);
  const [chunkIdx, setChunkIdx] = useState<number>(0);
  const opacity = useRef(new Animated.Value(1)).current;

  const maxChars = availW > 20 ? Math.max(10, Math.floor((availW - 4) / (fontSize * 0.57))) : 36;
  const chunks = splitRnReadableChunks(text, maxChars);

  useEffect(() => {
    setChunkIdx(0);
    opacity.setValue(1);
    if (chunks.length <= 1) return;
    let alive = true;
    let tHold: ReturnType<typeof setTimeout> | null = null;
    let idx = 0;

    const schedule = (delayOv?: number) => {
      const cur = chunks[idx] || text;
      const holdMs = typeof delayOv === 'number' ? delayOv : Math.max(2300, Math.min(4000, 1350 + cur.length * 46));
      tHold = setTimeout(() => {
        if (!alive) return;
        Animated.timing(opacity, { toValue: 0, duration: 220, useNativeDriver: true }).start(() => {
          if (!alive) return;
          idx = (idx + 1) % chunks.length;
          setChunkIdx(idx);
          Animated.timing(opacity, { toValue: 1, duration: 220, useNativeDriver: true }).start(() => {
            if (alive) schedule();
          });
        });
      }, holdMs);
    };

    const firstHold = Math.max(2300, Math.min(4000, 1350 + (chunks[0] || text).length * 46)) + startOffsetMs;
    schedule(firstHold);
    return () => {
      alive = false;
      if (tHold) clearTimeout(tHold);
      opacity.stopAnimation();
    };
  }, [text, maxChars]);

  const shown = chunks[chunkIdx % chunks.length] || text;
  const effFontSize = shown.length > maxChars && maxChars >= 10
    ? Math.max(9.2, +(fontSize * (maxChars / shown.length)).toFixed(1))
    : fontSize;

  return (
    <View
      style={containerStyle || { alignSelf: 'stretch', minWidth: 0 }}
      onLayout={(e) => {
        const w = e.nativeEvent.layout.width;
        if (w > 20 && Math.abs(w - availW) >= 4) setAvailW(w);
      }}
    >
      <Animated.Text
        selectable={selectable}
        numberOfLines={1}
        adjustsFontSizeToFit
        minimumFontScale={0.82}
        style={[style, { fontSize: effFontSize, lineHeight, opacity }]}
      >
        {shown}
      </Animated.Text>
    </View>
  );
};
