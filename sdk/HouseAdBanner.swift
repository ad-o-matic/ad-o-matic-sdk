import SwiftUI
import Foundation
#if canImport(StoreKit) && os(iOS)
import StoreKit
import UIKit
#endif

/// Ad-o-matic Zero-Dependency Single-File SwiftUI SDK (v5.10)
///
/// Official HTTPS Endpoint: https://ad-o-matic.com
///
/// Drop this single file into any iOS SwiftUI target and add 1 line to your view:
///
///   HouseAdBanner(
///       bannerText: "Short benefit-driven description of your app",
///       targetAudience: "amateur astronomers, stargazing, telescope owners, astrophotography"
///   )
///   // Or zero-arg automatic fallback:
///   HouseAdBanner()
///
/// Anti-Scam Immutable Store Link Lock:
/// Ad destination links cannot be customized or redirected to external websites. Every ad click is locked
/// to open ONLY an official Apple App Store download page (https://apps.apple.com/.../app/...).
///
/// Zero human configuration, zero external Swift packages, zero IDFA, zero App Tracking Transparency popup required.

public struct AdomaticThemeColors: Equatable {
    public var surfaceBg: String = ""
    public var borderCol: String = ""
    public var inkPrimary: String = ""
    public var inkSecondary: String = ""
    public var ctaBg: String = ""
    public var divider: String = ""
    public var dividerAlpha: Double = 0.2
    public var prefix: String = ""
    public var brand: String = ""
    public var genesis: String = ""
}

public struct AdomaticUiConfig: Equatable {
    public var footerVisible: Bool = true
    public var showDivider: Bool = true
    public var dividerHeight: Double = 0.6
    public var dividerInsetH: Double = 8.0
    public var footerPaddingH: Double = 8.0
    public var footerPaddingTop: Double = 2.5
    public var footerPaddingBottom: Double = 3.0
    public var poweredPrefix: String = "Powered by "
    public var poweredBrand: String = "ad-o-matic"
    public var poweredPrefixSize: Double = 6.8
    public var poweredBrandSize: Double = 8.8
    public var genesisLabel: String = "Genesis Member"
    public var genesisFontSize: Double = 7.8
    public var genesisLetterSpacing: Double = 0.35
    public var crownWidth: Double = 9.0
    public var crownHeight: Double = 7.5
    public var crownGap: Double = 3.0
    public var showCrown: Bool = true
    public var themes: [String: AdomaticThemeColors] = [:]
}

private func parseHexColor(_ hex: String?, fallback: Color) -> Color {
    guard let raw = hex?.trimmingCharacters(in: .whitespacesAndNewlines),
          raw.hasPrefix("#"), raw.count == 7,
          let rgb = UInt64(raw.dropFirst(), radix: 16) else {
        return fallback
    }
    let r = Double((rgb >> 16) & 0xFF) / 255.0
    let g = Double((rgb >> 8) & 0xFF) / 255.0
    let b = Double(rgb & 0xFF) / 255.0
    return Color(red: r, green: g, blue: b)
}

private func parseUiConfig(_ dict: [String: Any]?) -> AdomaticUiConfig {
    guard let dict = dict else { return AdomaticUiConfig() }
    var themeMap: [String: AdomaticThemeColors] = [:]
    if let rawThemes = dict["themes"] as? [String: [String: Any]] {
        for (k, t) in rawThemes {
            themeMap[k] = AdomaticThemeColors(
                surfaceBg: (t["surfaceBg"] as? String) ?? "",
                borderCol: (t["borderCol"] as? String) ?? "",
                inkPrimary: (t["inkPrimary"] as? String) ?? "",
                inkSecondary: (t["inkSecondary"] as? String) ?? "",
                ctaBg: (t["ctaBg"] as? String) ?? "",
                divider: (t["divider"] as? String) ?? "",
                dividerAlpha: (t["dividerAlpha"] as? Double) ?? 0.2,
                prefix: (t["prefix"] as? String) ?? "",
                brand: (t["brand"] as? String) ?? "",
                genesis: (t["genesis"] as? String) ?? ""
            )
        }
    }
    func dbl(_ key: String, _ fb: Double, _ lo: Double, _ hi: Double) -> Double {
        guard let v = (dict[key] as? NSNumber)?.doubleValue else { return fb }
        return min(hi, max(lo, v))
    }
    let prefix = (dict["poweredPrefix"] as? String) ?? "Powered by "
    let brandRaw = ((dict["poweredBrand"] as? String) ?? "ad-o-matic").trimmingCharacters(in: .whitespacesAndNewlines)
    let genRaw = ((dict["genesisLabel"] as? String) ?? "Genesis Member").trimmingCharacters(in: .whitespacesAndNewlines)
    return AdomaticUiConfig(
        footerVisible: (dict["footerVisible"] as? Bool) ?? true,
        showDivider: (dict["showDivider"] as? Bool) ?? true,
        dividerHeight: dbl("dividerHeight", 0.6, 0.3, 3.0),
        dividerInsetH: dbl("dividerInsetH", 8.0, 0.0, 24.0),
        footerPaddingH: dbl("footerPaddingH", 8.0, 2.0, 24.0),
        footerPaddingTop: dbl("footerPaddingTop", 2.5, 0.5, 16.0),
        footerPaddingBottom: dbl("footerPaddingBottom", 3.0, 0.5, 16.0),
        poweredPrefix: prefix.count <= 32 ? prefix : "Powered by ",
        poweredBrand: brandRaw.isEmpty ? "ad-o-matic" : String(brandRaw.prefix(32)),
        poweredPrefixSize: dbl("poweredPrefixSize", 6.8, 5.0, 14.0),
        poweredBrandSize: dbl("poweredBrandSize", 8.8, 6.0, 18.0),
        genesisLabel: genRaw.isEmpty ? "Genesis Member" : String(genRaw.prefix(32)),
        genesisFontSize: dbl("genesisFontSize", 7.8, 5.0, 16.0),
        genesisLetterSpacing: dbl("genesisLetterSpacing", 0.35, 0.0, 2.0),
        crownWidth: dbl("crownWidth", 9.0, 5.0, 20.0),
        crownHeight: dbl("crownHeight", 7.5, 4.0, 18.0),
        crownGap: dbl("crownGap", 3.0, 1.0, 12.0),
        showCrown: (dict["showCrown"] as? Bool) ?? true,
        themes: themeMap
    )
}

public struct AdomaticPeerItem: Equatable {
    public var appId: String
    public var title: String
    public var url: String
    public var storeUrl: String

    public init(appId: String, title: String, url: String = "", storeUrl: String = "") {
        self.appId = appId
        self.title = title
        self.url = url
        self.storeUrl = storeUrl
    }
}

public struct AdomaticBannerModel: Equatable {
    public var campaignId: String?
    public var appId: String
    public var title: String
    public var description: String
    public var iconUrl: String
    public var customBannerUrl: String?
    public var storeUrl: String
    public var bannerTheme: String
    public var isGenesisMember: Bool
    public var appClass: String = "NETWORK_APP"
    public var approvedWebDomain: String? = nil
    public var adBadge: String
    public var installCta: String
    public var reportTitle: String
    public var reportPrompt: String
    public var cancelLabel: String
    public var reportLabel: String
    public var active: Bool
    public var fallbackType: String = "NONE"
    public var admobUnitId: String? = nil
    public var capReached: Bool = false
    public var recheckAfterSeconds: Int = 60
    public var isSelfPreview: Bool = false
    public var uiConfig: AdomaticUiConfig = AdomaticUiConfig()
    public var isKindergartenPeerPrompt: Bool = false
    public var kgSetupStage: String? = nil
    public var copyOnlyOnPress: Bool = false
    public var isErrorBanner: Bool = false
    public var errorCode: String? = nil
    public var bannerSize: String = "320x50"
    public var bannerType: String = "STRIP"
    public var stepBadge: String? = nil
    public var ctaLabel: String? = nil
    public var setupInstruction: String? = nil
    public var setupSteps: [String] = []
    public var copyToClipboard: String? = nil
    public var copyBadgeLabel: String = "Copy"
    public var copiedToastText: String = "Copied"
    public var missingPeers: [AdomaticPeerItem] = []
}

private func normalizeBannerSizeParam(_ raw: String?) -> (size: String, type: String) {
    let clean = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if clean == "BOX" || clean == "300X250" || clean == "MEDIUM_RECTANGLE" {
        return ("300x250", "BOX")
    }
    if clean == "320X100" || clean == "LARGE_BANNER" { return ("320x100", "STRIP") }
    if clean == "468X60" || clean == "FULL_BANNER" { return ("468x60", "STRIP") }
    if clean == "728X90" || clean == "LEADERBOARD" { return ("728x90", "STRIP") }
    return ("320x50", "STRIP")
}

private func isPlaceholderIosBundleId(_ bundleId: String) -> Bool {
    let lower = bundleId.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if lower.isEmpty { return true }
    let prefixes = [
        "com.example.", "org.example.", "net.example.", "io.example.",
        "com.company.", "com.yourcompany.", "com.yourdomain.", "com.demo.",
        "com.placeholder.", "com.sample.", "com.template.", "com.myorg.",
        "com.myapp.", "io.studio.", "com.adomaticapp."
    ]
    if prefixes.contains(where: { lower.hasPrefix($0) }) { return true }
    let exacts = [
        "com.example", "com.company.app", "com.yourbrand.app",
        "app.yourbrand", "com.exampleapp", "missing", "auto", "external_publisher"
    ]
    return exacts.contains(lower)
}

@discardableResult
private func copyTextToClipboard(_ text: String?) -> Bool {
    let clean = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    guard !clean.isEmpty else { return false }
    #if canImport(StoreKit) && os(iOS)
    UIPasteboard.general.string = clean
    return true
    #else
    return false
    #endif
}

#if canImport(StoreKit) && os(iOS)
private func extractHostAppIconAndDataUri() -> (UIImage?, String) {
    guard let iconsDict = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
          let primary = iconsDict["CFBundlePrimaryIcon"] as? [String: Any],
          let files = primary["CFBundleIconFiles"] as? [String] else {
        return (nil, "")
    }
    var foundImg: UIImage? = nil
    for name in files.reversed() {
        if let img = UIImage(named: name) {
            foundImg = img
            break
        }
    }
    guard let srcImg = foundImg else { return (nil, "") }
    let targetSize = CGSize(width: 64, height: 64)
    let renderer = UIGraphicsImageRenderer(size: targetSize)
    let scaled = renderer.image { _ in
        srcImg.draw(in: CGRect(origin: .zero, size: targetSize))
    }
    guard let png = scaled.pngData() else { return (srcImg, "") }
    let uri = "data:image/png;base64," + png.base64EncodedString()
    return (srcImg, uri.count <= 75000 ? uri : "")
}
#endif

@MainActor
final class AdomaticBannerViewModel: ObservableObject {
    @Published var ad: AdomaticBannerModel
    private var nonce: String?
    private var clickNonce: String?
    private var reportNonce: String?
    private var lastCampaignId: String?
    private var wasInFallback = false
    private var selfIconUploaded = false
    private let hostIconDataUri: String
    #if canImport(StoreKit) && os(iOS)
    let hostIconImage: UIImage?
    #endif

    let bannerText: String
    let bannerImageUrl: String?
    let targetAudience: String
    let developerId: String?
    let crossPromoMode: String?
    let kindergarten: Bool
    let joinBetaPool: Bool
    let continueTesting: Bool
    let bannerSizeParam: String
    let bannerTypeParam: String
    let fallbackAdmobUnitId: String?
    let hasFallback: Bool
    let onFallbackStateChanged: ((Bool, String?) -> Void)?
    let bundleId: String
    let appName: String
    let buildNumber: String
    let isDebugBuild: Bool

    init(
        bannerText: String = "",
        bannerImageUrl: String? = nil,
        targetAudience: String = "",
        developerId: String? = nil,
        crossPromoMode: String? = nil,
        kindergarten: Bool = true,
        joinBetaPool: Bool = true,
        continueTesting: Bool = false,
        bannerSize: String = "320x50",
        fallbackAdmobUnitId: String? = nil,
        hasFallback: Bool = false,
        onFallbackStateChanged: ((Bool, String?) -> Void)? = nil
    ) {
        self.bannerText = bannerText.trimmingCharacters(in: .whitespacesAndNewlines)
        self.bannerImageUrl = bannerImageUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.targetAudience = targetAudience.trimmingCharacters(in: .whitespacesAndNewlines)
        self.developerId = developerId
        self.crossPromoMode = crossPromoMode?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.kindergarten = kindergarten
        self.joinBetaPool = joinBetaPool
        self.continueTesting = continueTesting
        let normSize = normalizeBannerSizeParam(bannerSize)
        self.bannerSizeParam = normSize.size
        self.bannerTypeParam = normSize.type
        self.fallbackAdmobUnitId = fallbackAdmobUnitId?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.hasFallback = hasFallback || !(self.fallbackAdmobUnitId?.isEmpty ?? true)
        self.onFallbackStateChanged = onFallbackStateChanged
        self.bundleId = (Bundle.main.bundleIdentifier ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        self.appName = (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
            ?? (Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String)
            ?? "App"
        let rawVer = (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "1"
        let digits = rawVer.filter { $0.isNumber }
        self.buildNumber = digits.isEmpty ? "1" : digits
        #if DEBUG
        self.isDebugBuild = true
        #else
        self.isDebugBuild = false
        #endif

        let defaultDesc = self.bannerText.isEmpty ? "Discover \(self.appName)" : self.bannerText
        #if canImport(StoreKit) && os(iOS)
        let (extractedImg, extractedUri) = extractHostAppIconAndDataUri()
        self.hostIconImage = extractedImg
        self.hostIconDataUri = extractedUri
        #else
        self.hostIconDataUri = ""
        #endif

        self.ad = AdomaticBannerModel(
            campaignId: nil,
            appId: self.bundleId,
            title: self.appName,
            description: defaultDesc,
            iconUrl: "",
            customBannerUrl: self.bannerImageUrl,
            storeUrl: "https://apps.apple.com",
            bannerTheme: "modern_clean",
            isGenesisMember: false,
            adBadge: "AD",
            installCta: "Install",
            reportTitle: "Report Ad",
            reportPrompt: "Report this ad for inappropriate content or a broken link?",
            cancelLabel: "Cancel",
            reportLabel: "Report",
            active: true,
            isSelfPreview: true
        )
    }

    private func candidateBases() -> [String] {
        return ["https://ad-o-matic.com"]
    }

    private func applyHeaders(_ req: inout URLRequest) {
        req.setValue(bundleId, forHTTPHeaderField: "X-App-Package")
        req.setValue(buildNumber, forHTTPHeaderField: "X-App-Version-Code")
        req.setValue(isDebugBuild ? "1" : "0", forHTTPHeaderField: "X-App-Debug-Build")
        if !targetAudience.isEmpty {
            req.setValue(targetAudience, forHTTPHeaderField: "X-Target-Audience")
        }
        if let dev = developerId, !dev.isEmpty {
            req.setValue(dev, forHTTPHeaderField: "X-Developer-Id")
        }
        if let mode = crossPromoMode, !mode.isEmpty {
            req.setValue(mode, forHTTPHeaderField: "X-Cross-Promo-Mode")
        }
    }

    private func sendWithFailover(path: String, queryItems: [URLQueryItem]? = nil, method: String = "GET", jsonBody: [String: Any]? = nil) async -> (Int, Data?) {
        for base in candidateBases() {
            guard var comps = URLComponents(string: "\(base)\(path)") else { continue }
            if let q = queryItems { comps.queryItems = q }
            guard let url = comps.url else { continue }
            var req = URLRequest(url: url)
            req.httpMethod = method
            req.timeoutInterval = 5.0
            applyHeaders(&req)
            if let body = jsonBody {
                req.setValue("application/json", forHTTPHeaderField: "Content-Type")
                req.httpBody = try? JSONSerialization.data(withJSONObject: body)
            }
            do {
                let (data, resp) = try await URLSession.shared.data(for: req)
                if let code = (resp as? HTTPURLResponse)?.statusCode, (200...499).contains(code) {
                    return (code, data)
                }
            } catch {
                continue
            }
        }
        return (0, nil)
    }

    func fetchAd() async {
        let langCode = Locale.current.languageCode ?? "en"
        var items = [
            URLQueryItem(name: "apiKey", value: "auto"),
            URLQueryItem(name: "packageName", value: bundleId),
            URLQueryItem(name: "appTitle", value: appName),
            URLQueryItem(name: "buildBannerText", value: bannerText),
            URLQueryItem(name: "platform", value: "ios"),
            URLQueryItem(name: "lang", value: langCode),
            URLQueryItem(name: "bannerSize", value: bannerSizeParam),
            URLQueryItem(name: "appVersionCode", value: buildNumber),
            URLQueryItem(name: "isDebugBuild", value: isDebugBuild ? "1" : "0"),
            URLQueryItem(name: "kindergarten", value: (kindergarten && joinBetaPool) ? "1" : "0")
        ]
        if continueTesting {
            items.append(URLQueryItem(name: "continueTesting", value: "1"))
        }
        if let cid = lastCampaignId, !cid.isEmpty {
            items.append(URLQueryItem(name: "excludeCampaignId", value: cid))
        }
        if let img = bannerImageUrl, !img.isEmpty {
            items.append(URLQueryItem(name: "buildBannerImage", value: img))
        }
        if !targetAudience.isEmpty {
            items.append(URLQueryItem(name: "targetAudience", value: targetAudience))
        }
        if let dev = developerId, !dev.isEmpty {
            items.append(URLQueryItem(name: "developerId", value: dev))
        }
        if let mode = crossPromoMode, !mode.isEmpty {
            items.append(URLQueryItem(name: "crossPromoMode", value: mode))
        }
        if hasFallback {
            items.append(URLQueryItem(name: "hasFallback", value: "1"))
        }
        if let fbId = fallbackAdmobUnitId, !fbId.isEmpty {
            items.append(URLQueryItem(name: "fallbackAdmobUnitId", value: fbId))
        }

        let (statusCode, rawData) = await sendWithFailover(path: "/api/v1/ad/request", queryItems: items)
        guard let data = rawData,
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }

        let fallbackType = (root["fallbackType"] as? String) ?? "NONE"
        let admobId = (root["admobUnitId"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let capReachedFlag = (root["capReached"] as? Bool) ?? false
        let hideSlotFlag = (root["hideSlot"] as? Bool) ?? false
        let rawRecheck = (root["recheckAfterSeconds"] as? Int) ?? 60
        let recheckSec = min(max(rawRecheck, 15), 300)

        let notifyFallbackTransition = { (nowInFallback: Bool, resolvedAdmobId: String?) in
            if nowInFallback != self.wasInFallback {
                self.wasInFallback = nowInFallback
                self.onFallbackStateChanged?(nowInFallback, resolvedAdmobId ?? self.fallbackAdmobUnitId)
            }
        }

        let rootEligible = (root["eligible"] as? Bool) ?? true
        let isErrorPayload = (statusCode >= 400 && statusCode <= 499)
            || ((root["isErrorBanner"] as? Bool) == true)
            || !rootEligible
            || (root["errorCode"] as? String)?.isEmpty == false

        if isErrorPayload {
            let isPlaceholderPkg = isPlaceholderIosBundleId(bundleId)
            let devVisible = isDebugBuild || isPlaceholderPkg
            let uiStrings = root["uiStrings"] as? [String: Any]
            let uiConfig = parseUiConfig(root["uiConfig"] as? [String: Any])
            if devVisible {
                let errAd = root["ad"] as? [String: Any]
                let errCode = (root["errorCode"] as? String) ?? (errAd?["errorCode"] as? String)
                let rejReason = (root["rejectionReason"] as? String) ?? (root["error"] as? String) ?? ""
                let remediation = (root["remediation"] as? String) ?? ""
                let title = ((errAd?["title"] as? String)?.isEmpty == false ? errAd?["title"] as? String : nil)
                    ?? (errCode ?? "Ad-o-matic Setup Notice")
                let desc = ((errAd?["description"] as? String)?.isEmpty == false ? errAd?["description"] as? String : nil)
                    ?? (!rejReason.isEmpty ? rejReason : "App is not eligible for live rotation yet.")
                let instr = ((errAd?["setupInstruction"] as? String) ?? (root["setupInstruction"] as? String))?.trimmingCharacters(in: .whitespacesAndNewlines)
                    ?? (!remediation.isEmpty ? remediation : nil)
                let rawSteps = (errAd?["setupSteps"] as? [String]) ?? (root["setupSteps"] as? [String]) ?? (!remediation.isEmpty ? [remediation] : [])
                let badge = (errAd?["stepBadge"] as? String) ?? (root["stepBadge"] as? String)
                    ?? (uiStrings?["errorBadge"] as? String) ?? "ERR"
                let ctaText = (errAd?["ctaLabel"] as? String) ?? (root["ctaLabel"] as? String)
                    ?? (uiStrings?["fixErrorCta"] as? String) ?? "Docs"
                let clipText = ((errAd?["copyToClipboard"] as? String) ?? (root["copyToClipboard"] as? String))?.trimmingCharacters(in: .whitespacesAndNewlines)
                self.nonce = nil
                self.clickNonce = nil
                self.reportNonce = nil
                self.ad = AdomaticBannerModel(
                    campaignId: nil,
                    appId: bundleId.isEmpty ? "missing" : bundleId,
                    title: title,
                    description: desc,
                    iconUrl: "",
                    customBannerUrl: nil,
                    storeUrl: (errAd?["storeUrl"] as? String) ?? "https://ad-o-matic.com/llms.txt",
                    bannerTheme: "modern_clean",
                    isGenesisMember: false,
                    adBadge: (uiStrings?["errorBadge"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "ERR",
                    installCta: ctaText,
                    reportTitle: (uiStrings?["reportTitle"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report Ad",
                    reportPrompt: (uiStrings?["reportPrompt"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report this notice?",
                    cancelLabel: (uiStrings?["cancelBtn"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Cancel",
                    reportLabel: (uiStrings?["confirmReportBtn"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report",
                    active: true,
                    fallbackType: "NONE",
                    admobUnitId: admobId ?? self.fallbackAdmobUnitId,
                    capReached: false,
                    recheckAfterSeconds: recheckSec,
                    isSelfPreview: true,
                    uiConfig: uiConfig,
                    isKindergartenPeerPrompt: false,
                    isErrorBanner: true,
                    errorCode: errCode,
                    bannerSize: (errAd?["bannerSize"] as? String) ?? (root["bannerSize"] as? String) ?? bannerSizeParam,
                    bannerType: (errAd?["bannerType"] as? String) ?? (root["bannerType"] as? String) ?? bannerTypeParam,
                    stepBadge: badge,
                    ctaLabel: ctaText,
                    setupInstruction: instr,
                    setupSteps: rawSteps.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty },
                    copyToClipboard: (clipText?.isEmpty == false) ? clipText : nil,
                    copyBadgeLabel: (errAd?["copyBadgeLabel"] as? String) ?? (root["copyBadgeLabel"] as? String)
                        ?? (uiStrings?["copyGroupBtn"] as? String) ?? "Copy",
                    copiedToastText: (errAd?["copiedToastText"] as? String) ?? (root["copiedToastText"] as? String)
                        ?? (uiStrings?["copiedToast"] as? String) ?? "Copied",
                    missingPeers: []
                )
            } else {
                self.ad.active = false
                self.ad.fallbackType = hasFallback && !(fallbackAdmobUnitId ?? "").isEmpty ? "ADMOB_MEDIATION" : "CLEAN_UI_HIDE"
                self.ad.admobUnitId = admobId ?? self.fallbackAdmobUnitId
                self.ad.recheckAfterSeconds = recheckSec
                notifyFallbackTransition(true, self.ad.admobUnitId)
            }
            return
        }

        if statusCode != 200 { return }

        if capReachedFlag || hideSlotFlag || ((root["ad"] as? [String: Any]) == nil && (fallbackType == "CLEAN_UI_HIDE" || fallbackType == "ADMOB_MEDIATION")) {
            self.ad.active = false
            self.ad.fallbackType = fallbackType
            self.ad.admobUnitId = admobId ?? self.fallbackAdmobUnitId
            self.ad.capReached = true
            self.ad.recheckAfterSeconds = recheckSec
            notifyFallbackTransition(true, self.ad.admobUnitId)
            return
        }
        guard let adObj = root["ad"] as? [String: Any] else { return }

        let issuedNonce = root["nonce"] as? String
        self.nonce = issuedNonce
        self.clickNonce = issuedNonce
        self.reportNonce = issuedNonce
        let cid = adObj["campaignId"] as? String
        if let c = cid, !c.isEmpty { self.lastCampaignId = c }

        let uiStrings = root["uiStrings"] as? [String: Any]
        let uiConfig = parseUiConfig(root["uiConfig"] as? [String: Any])
        let rawCustomImg = (adObj["customBannerUrl"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawIcon = ((adObj["iconUrl"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let adAppId = (adObj["appId"] as? String) ?? bundleId
        let isPreview = ((adObj["isSelfPreview"] as? Bool) ?? (root["previewMode"] as? Bool) ?? false) || adAppId.caseInsensitiveCompare(bundleId) == .orderedSame
        let resolvedIcon = rawIcon.hasPrefix("https") ? rawIcon : ""
        let needsIcon = (root["needsAppIcon"] as? Bool) ?? false
        if needsIcon && !selfIconUploaded && !hostIconDataUri.isEmpty {
            selfIconUploaded = true
            Task { [weak self] in
                await self?.uploadSelfIcon()
            }
        }

        let setupInstr = ((adObj["setupInstruction"] as? String) ?? (root["setupInstruction"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanSetupInstr = (setupInstr?.isEmpty == false) ? setupInstr : nil
        let rawSteps = (adObj["setupSteps"] as? [String]) ?? (root["setupSteps"] as? [String]) ?? []
        let cleanSteps = rawSteps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let rawStepBadge = ((adObj["stepBadge"] as? String) ?? (root["stepBadge"] as? String))?.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawCtaLabel = ((adObj["ctaLabel"] as? String) ?? (root["ctaLabel"] as? String))?.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawClip = ((adObj["copyToClipboard"] as? String) ?? (root["copyToClipboard"] as? String) ?? (root["clipboardText"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rawKgStage = ((adObj["kgSetupStage"] as? String) ?? (root["kgSetupStage"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rawCopyOnlyOnPress = (adObj["copyOnlyOnPress"] as? Bool) ?? (root["copyOnlyOnPress"] as? Bool) ?? false
        let rawCopyBtn = ((adObj["copyBadgeLabel"] as? String) ?? (root["copyBadgeLabel"] as? String) ?? (uiStrings?["copyGroupBtn"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rawCopiedToast = ((adObj["copiedToastText"] as? String) ?? (root["copiedToastText"] as? String) ?? (uiStrings?["copiedToast"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rawPeers = (adObj["missingPeers"] as? [[String: Any]]) ?? (root["missingPeers"] as? [[String: Any]]) ?? []
        let parsedPeers: [AdomaticPeerItem] = rawPeers.compactMap { item in
            guard let pid = (item["appId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !pid.isEmpty else {
                return nil
            }
            return AdomaticPeerItem(
                appId: pid,
                title: (item["title"] as? String) ?? pid,
                url: (item["url"] as? String) ?? "",
                storeUrl: (item["storeUrl"] as? String) ?? ""
            )
        }
        let isKgPrompt = ((adObj["isKindergartenPeerPrompt"] as? Bool) ?? (root["kindergartenPeerPrompt"] as? Bool) ?? false) || !parsedPeers.isEmpty

        self.ad = AdomaticBannerModel(
            campaignId: cid,
            appId: adAppId,
            title: (adObj["title"] as? String) ?? appName,
            description: (adObj["description"] as? String) ?? "",
            iconUrl: resolvedIcon,
            customBannerUrl: (rawCustomImg?.isEmpty == false) ? rawCustomImg : nil,
            storeUrl: (adObj["storeUrl"] as? String) ?? "https://apps.apple.com",
            bannerTheme: (adObj["bannerTheme"] as? String) ?? "modern_clean",
            isGenesisMember: (adObj["isGenesisMember"] as? Bool) ?? false,
            appClass: (adObj["appClass"] as? String) ?? "NETWORK_APP",
            approvedWebDomain: (adObj["approvedWebDomain"] as? String).flatMap { $0.isEmpty ? nil : $0 },
            adBadge: (uiStrings?["adBadge"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "AD",
            installCta: (rawCtaLabel?.isEmpty == false ? rawCtaLabel : nil)
                ?? (uiStrings?["installCta"] as? String).flatMap { $0.isEmpty ? nil : $0 }
                ?? "Install",
            reportTitle: (uiStrings?["reportTitle"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report Ad",
            reportPrompt: (uiStrings?["reportPrompt"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report this ad for inappropriate content or a broken link?",
            cancelLabel: (uiStrings?["cancelBtn"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Cancel",
            reportLabel: (uiStrings?["confirmReportBtn"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Report",
            active: true,
            fallbackType: fallbackType,
            admobUnitId: admobId ?? self.fallbackAdmobUnitId,
            capReached: false,
            recheckAfterSeconds: recheckSec,
            isSelfPreview: isPreview,
            uiConfig: uiConfig,
            isKindergartenPeerPrompt: isKgPrompt,
            kgSetupStage: (rawKgStage?.isEmpty == false) ? rawKgStage : nil,
            copyOnlyOnPress: rawCopyOnlyOnPress,
            isErrorBanner: (adObj["isErrorBanner"] as? Bool) ?? false,
            errorCode: (adObj["errorCode"] as? String),
            bannerSize: (adObj["bannerSize"] as? String) ?? (root["bannerSize"] as? String) ?? bannerSizeParam,
            bannerType: (adObj["bannerType"] as? String) ?? (root["bannerType"] as? String) ?? bannerTypeParam,
            stepBadge: (rawStepBadge?.isEmpty == false) ? rawStepBadge : nil,
            ctaLabel: (rawCtaLabel?.isEmpty == false) ? rawCtaLabel : nil,
            setupInstruction: cleanSetupInstr,
            setupSteps: cleanSteps,
            copyToClipboard: (rawClip?.isEmpty == false) ? rawClip : nil,
            copyBadgeLabel: (rawCopyBtn?.isEmpty == false) ? (rawCopyBtn ?? "Copy") : "Copy",
            copiedToastText: (rawCopiedToast?.isEmpty == false) ? (rawCopiedToast ?? "Copied") : "Copied",
            missingPeers: parsedPeers
        )
        let nowInFallback = (fallbackType == "ADMOB_MEDIATION" && hasFallback)
        notifyFallbackTransition(nowInFallback, self.ad.admobUnitId)
    }

    private func uploadSelfIcon() async {
        guard !bundleId.isEmpty, !hostIconDataUri.isEmpty, hostIconDataUri.count <= 75000 else { return }
        _ = await sendWithFailover(
            path: "/api/v1/app/self-icon",
            method: "POST",
            jsonBody: [
                "packageName": bundleId,
                "iconDataUri": hostIconDataUri
            ]
        )
    }

    func verifyImpression() async {
        guard let n = nonce else { return }
        nonce = nil
        let isBox = bannerTypeParam == "BOX"
        let payload: [String: Any] = [
            "apiKey": "auto",
            "nonce": n,
            "viewDurationSeconds": 2.2,
            "bannerSize": bannerSizeParam,
            "packageName": bundleId,
            "renderedWidthDp": isBox ? 300 : 320,
            "renderedHeightDp": isBox ? 250 : 58,
            "visibleRatio": 1.0
        ]
        _ = await sendWithFailover(path: "/api/v1/ad/verify", method: "POST", jsonBody: payload)
    }

    func recordClick(refreshDelaySeconds: UInt64 = 0) {
        guard let n = clickNonce else { return }
        clickNonce = nil
        let targetId = ad.campaignId ?? ad.appId
        let peerId = ad.appId
        Task {
            let payload: [String: Any] = [
                "campaignId": targetId,
                "targetPeerAppId": peerId,
                "publisherApiKey": "auto",
                "nonce": n,
                "packageName": bundleId
            ]
            _ = await sendWithFailover(path: "/api/v1/ad/click", method: "POST", jsonBody: payload)
            if refreshDelaySeconds > 0 {
                try? await Task.sleep(nanoseconds: refreshDelaySeconds * 1_000_000_000)
            }
            await fetchAd()
        }
    }

    func reportCurrentAd() {
        guard let n = reportNonce else { return }
        reportNonce = nil
        let targetId = ad.campaignId ?? ad.appId
        Task {
            let payload: [String: Any] = [
                "ad_id": targetId,
                "nonce": n,
                "reason": "inappropriate"
            ]
            _ = await sendWithFailover(path: "/api/v1/ad/report", method: "POST", jsonBody: payload)
            await fetchAd()
        }
    }
}

private func resolveLockedIosAppStoreURL(
    adAppId: String,
    rawStoreUrl: String,
    isErrorBanner: Bool = false,
    appClass: String = "NETWORK_APP",
    approvedWebDomain: String? = nil
) -> URL? {
    let trimmed = rawStoreUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if isErrorBanner {
        if let comps = URLComponents(string: trimmed),
           comps.scheme?.lowercased() == "https",
           let host = comps.host?.lowercased(),
           (host == "ad-o-matic.com" || host == "apps.apple.com") {
            return comps.url
        }
        return URL(string: "https://ad-o-matic.com/llms.txt")
    }
    if adAppId == "aom_founder_treasury" {
        if let comps = URLComponents(string: trimmed),
           comps.scheme?.lowercased() == "https",
           let host = comps.host?.lowercased() {
            if host == "apps.apple.com", comps.path.contains("/app/") {
                return URL(string: "https://apps.apple.com\(comps.path)")
            }
            if host == "ad-o-matic.com" || host == "www.ad-o-matic.com" || host == "page-o-matic.com" || host == "www.page-o-matic.com" {
                return comps.url
            }
        }
        return URL(string: "https://ad-o-matic.com/")
    }
    if appClass.uppercased() == "WEB_SITE", let rawDom = approvedWebDomain?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !rawDom.isEmpty {
        let cleanDom = rawDom.hasPrefix("www.") ? String(rawDom.dropFirst(4)) : rawDom
        if cleanDom.range(of: #"^[a-z0-9.-]+\.[a-z]{2,}$"#, options: .regularExpression) != nil {
            if let comps = URLComponents(string: trimmed),
               comps.scheme?.lowercased() == "https",
               let rawHost = comps.host?.lowercased() {
                let host = rawHost.hasPrefix("www.") ? String(rawHost.dropFirst(4)) : rawHost
                if host == cleanDom || host.hasSuffix(".\(cleanDom)") {
                    return comps.url
                }
            }
            return URL(string: "https://\(cleanDom)/")
        }
    }
    if let comps = URLComponents(string: trimmed),
       comps.scheme?.lowercased() == "https",
       let host = comps.host?.lowercased(),
       (host == "ad-o-matic.com" || host == "www.ad-o-matic.com"),
       (comps.path == "/play-console-setup" || comps.path == "/google-group-setup") {
        return comps.url
    }
    guard let comps = URLComponents(string: trimmed),
          comps.scheme?.lowercased() == "https",
          comps.host?.lowercased() == "apps.apple.com",
          comps.path.range(of: #"^/([a-z]{2}/)?app/([a-zA-Z0-9-]+/)?(id\d{6,15}|[a-zA-Z0-9._-]+)$"#, options: .regularExpression) != nil else {
        return nil
    }
    return URL(string: "https://apps.apple.com\(comps.path)")
}

private func presentIosStoreOverlay(for storeURL: URL, fallbackOpen: (URL) -> Void) {
    #if canImport(StoreKit) && os(iOS)
    if #available(iOS 14.0, *),
       let match = storeURL.path.range(of: #"id(\d{6,15})"#, options: .regularExpression) {
        let trackId = String(storeURL.path[match].dropFirst(2))
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {
            let config = SKOverlay.AppConfiguration(appIdentifier: trackId, position: .bottom)
            let overlay = SKOverlay(configuration: config)
            overlay.present(in: scene)
            return
        }
    }
    #endif
    fallbackOpen(storeURL)
}

private struct GenesisCrownBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.10, y: h * 0.24))
        p.addLine(to: CGPoint(x: w * 0.18, y: h * 0.68))
        p.addLine(to: CGPoint(x: w * 0.82, y: h * 0.68))
        p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.24))
        p.addLine(to: CGPoint(x: w * 0.67, y: h * 0.50))
        p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.12))
        p.addLine(to: CGPoint(x: w * 0.33, y: h * 0.50))
        p.closeSubpath()
        return p
    }
}

private struct GenesisCrownView: View {
    var width: CGFloat = 9.0
    var height: CGFloat = 7.5

    var body: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { geo in
                let goldGradient = LinearGradient(
                    colors: [
                        Color(red: 0.99, green: 0.88, blue: 0.28),
                        Color(red: 0.96, green: 0.62, blue: 0.04),
                        Color(red: 0.85, green: 0.47, blue: 0.02)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                let strokeCol = Color(red: 0.57, green: 0.25, blue: 0.05)

                GenesisCrownBodyShape()
                    .fill(goldGradient)
                    .overlay(GenesisCrownBodyShape().stroke(strokeCol, lineWidth: 0.5))

                RoundedRectangle(cornerRadius: 0.5)
                    .fill(goldGradient)
                    .overlay(RoundedRectangle(cornerRadius: 0.5).stroke(strokeCol, lineWidth: 0.45))
                    .frame(width: geo.size.width * 0.64, height: geo.size.height * 0.14)
                    .position(x: geo.size.width * 0.50, y: geo.size.height * 0.85)
            }
        }
        .frame(width: width, height: height)
    }
}

private struct AdomaticThemePalette {
    let surfaceBg: Color
    let borderCol: Color
    let inkPrimary: Color
    let inkSecondary: Color
    let ctaBg: Color
    let hairlineColor: Color
    let prefixColor: Color
    let brandColor: Color
    let genesisColor: Color
}

private func resolveThemePalette(theme: String, systemDark: Bool, uiConfig: AdomaticUiConfig) -> AdomaticThemePalette {
    let isDarkTheme = systemDark || theme == "modern_dark"
    var base: AdomaticThemePalette
    if theme == "modern_dark" {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.086, green: 0.094, blue: 0.106),
            borderCol: Color(red: 0.165, green: 0.176, blue: 0.200),
            inkPrimary: Color(red: 0.929, green: 0.929, blue: 0.922),
            inkSecondary: Color(red: 0.596, green: 0.612, blue: 0.643),
            ctaBg: Color(red: 0.145, green: 0.388, blue: 0.922),
            hairlineColor: Color.white.opacity(0.28),
            prefixColor: Color(red: 0.545, green: 0.573, blue: 0.612),
            brandColor: Color(red: 0.655, green: 0.682, blue: 0.722),
            genesisColor: Color(red: 0.682, green: 0.710, blue: 0.749)
        )
    } else if theme == "modern_blue" && systemDark {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.059, green: 0.090, blue: 0.165),
            borderCol: Color(red: 0.118, green: 0.227, blue: 0.373),
            inkPrimary: Color(red: 0.945, green: 0.961, blue: 0.976),
            inkSecondary: Color(red: 0.580, green: 0.639, blue: 0.722),
            ctaBg: Color(red: 0.220, green: 0.741, blue: 0.973),
            hairlineColor: Color(red: 0.580, green: 0.639, blue: 0.722).opacity(0.28),
            prefixColor: Color(red: 0.557, green: 0.627, blue: 0.710),
            brandColor: Color(red: 0.682, green: 0.749, blue: 0.824),
            genesisColor: Color(red: 0.714, green: 0.769, blue: 0.831)
        )
    } else if theme == "modern_blue" {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.973, green: 0.980, blue: 1.000),
            borderCol: Color(red: 0.749, green: 0.859, blue: 0.996),
            inkPrimary: Color(red: 0.059, green: 0.090, blue: 0.165),
            inkSecondary: Color(red: 0.278, green: 0.333, blue: 0.412),
            ctaBg: Color(red: 0.145, green: 0.388, blue: 0.922),
            hairlineColor: Color(red: 0.118, green: 0.251, blue: 0.686).opacity(0.18),
            prefixColor: Color(red: 0.392, green: 0.455, blue: 0.545),
            brandColor: Color(red: 0.200, green: 0.255, blue: 0.333),
            genesisColor: Color(red: 0.200, green: 0.255, blue: 0.333)
        )
    } else if theme == "modern_emerald" && systemDark {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.043, green: 0.122, blue: 0.098),
            borderCol: Color(red: 0.078, green: 0.325, blue: 0.235),
            inkPrimary: Color(red: 0.925, green: 0.992, blue: 0.961),
            inkSecondary: Color(red: 0.525, green: 0.773, blue: 0.690),
            ctaBg: Color(red: 0.063, green: 0.725, blue: 0.506),
            hairlineColor: Color(red: 0.525, green: 0.937, blue: 0.675).opacity(0.24),
            prefixColor: Color(red: 0.494, green: 0.702, blue: 0.627),
            brandColor: Color(red: 0.620, green: 0.792, blue: 0.753),
            genesisColor: Color(red: 0.655, green: 0.820, blue: 0.776)
        )
    } else if theme == "modern_emerald" {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.941, green: 0.992, blue: 0.957),
            borderCol: Color(red: 0.525, green: 0.937, blue: 0.675),
            inkPrimary: Color(red: 0.024, green: 0.306, blue: 0.231),
            inkSecondary: Color(red: 0.024, green: 0.373, blue: 0.275),
            ctaBg: Color(red: 0.020, green: 0.588, blue: 0.412),
            hairlineColor: Color(red: 0.024, green: 0.306, blue: 0.231).opacity(0.18),
            prefixColor: Color(red: 0.231, green: 0.478, blue: 0.404),
            brandColor: Color(red: 0.024, green: 0.373, blue: 0.275),
            genesisColor: Color(red: 0.024, green: 0.373, blue: 0.275)
        )
    } else if isDarkTheme {
        base = AdomaticThemePalette(
            surfaceBg: Color(red: 0.086, green: 0.094, blue: 0.106),
            borderCol: Color(red: 0.165, green: 0.176, blue: 0.200),
            inkPrimary: Color(red: 0.929, green: 0.929, blue: 0.922),
            inkSecondary: Color(red: 0.596, green: 0.612, blue: 0.643),
            ctaBg: Color(red: 0.145, green: 0.388, blue: 0.922),
            hairlineColor: Color.white.opacity(0.28),
            prefixColor: Color(red: 0.545, green: 0.573, blue: 0.612),
            brandColor: Color(red: 0.655, green: 0.682, blue: 0.722),
            genesisColor: Color(red: 0.682, green: 0.710, blue: 0.749)
        )
    } else {
        base = AdomaticThemePalette(
            surfaceBg: Color.white,
            borderCol: Color(red: 0.886, green: 0.910, blue: 0.941),
            inkPrimary: Color(red: 0.059, green: 0.090, blue: 0.165),
            inkSecondary: Color(red: 0.278, green: 0.333, blue: 0.412),
            ctaBg: Color(red: 0.004, green: 0.529, blue: 0.373),
            hairlineColor: Color(red: 0.059, green: 0.090, blue: 0.165).opacity(0.16),
            prefixColor: Color(red: 0.392, green: 0.455, blue: 0.545),
            brandColor: Color(red: 0.278, green: 0.333, blue: 0.412),
            genesisColor: Color(red: 0.278, green: 0.333, blue: 0.412)
        )
    }
    let themeKey: String
    if theme == "modern_dark" {
        themeKey = "dark"
    } else if theme == "modern_blue" {
        themeKey = systemDark ? "modern_blue_dark" : "modern_blue_light"
    } else if theme == "modern_emerald" {
        themeKey = systemDark ? "modern_emerald_dark" : "modern_emerald_light"
    } else {
        themeKey = isDarkTheme ? "dark" : "light"
    }
    guard let ov = uiConfig.themes[themeKey] else { return base }
    return AdomaticThemePalette(
        surfaceBg: parseHexColor(ov.surfaceBg, fallback: base.surfaceBg),
        borderCol: parseHexColor(ov.borderCol, fallback: base.borderCol),
        inkPrimary: parseHexColor(ov.inkPrimary, fallback: base.inkPrimary),
        inkSecondary: parseHexColor(ov.inkSecondary, fallback: base.inkSecondary),
        ctaBg: parseHexColor(ov.ctaBg, fallback: base.ctaBg),
        hairlineColor: parseHexColor(ov.divider, fallback: base.hairlineColor).opacity(min(1.0, max(0.0, ov.dividerAlpha))),
        prefixColor: parseHexColor(ov.prefix, fallback: base.prefixColor),
        brandColor: parseHexColor(ov.brand, fallback: base.brandColor),
        genesisColor: parseHexColor(ov.genesis, fallback: base.genesisColor)
    )
}

public struct HouseAdBanner<FallbackContent: View>: View {
    @StateObject private var vm: AdomaticBannerViewModel
    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @State private var showReportAlert = false
    @State private var copiedRecently = false
    private let bannerImageFit: String
    private let bannerHeight: CGFloat
    private let useStoreOverlay: Bool
    private let bannerSize: String
    private let fallbackAdmobUnitId: String?
    private let fallbackContent: ((String?) -> FallbackContent)?

    private init(
        bannerText: String,
        bannerImageUrl: String?,
        bannerImageFit: String,
        bannerHeight: CGFloat,
        useStoreOverlay: Bool,
        targetAudience: String,
        developerId: String?,
        crossPromoMode: String?,
        kindergarten: Bool,
        joinBetaPool: Bool,
        continueTesting: Bool,
        bannerSize: String,
        fallbackAdmobUnitId: String?,
        onFallbackStateChanged: ((Bool, String?) -> Void)?,
        resolvedFallbackContent: ((String?) -> FallbackContent)?
    ) {
        self.bannerImageFit = bannerImageFit
        self.bannerHeight = min(max(bannerHeight, 50), 120)
        self.useStoreOverlay = useStoreOverlay
        self.bannerSize = normalizeBannerSizeParam(bannerSize).size
        self.fallbackAdmobUnitId = fallbackAdmobUnitId
        self.fallbackContent = resolvedFallbackContent
        let cleanId = fallbackAdmobUnitId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        _vm = StateObject(wrappedValue: AdomaticBannerViewModel(
            bannerText: bannerText,
            bannerImageUrl: bannerImageUrl,
            targetAudience: targetAudience,
            developerId: developerId,
            crossPromoMode: crossPromoMode,
            kindergarten: kindergarten,
            joinBetaPool: joinBetaPool,
            continueTesting: continueTesting,
            bannerSize: bannerSize,
            fallbackAdmobUnitId: fallbackAdmobUnitId,
            hasFallback: (resolvedFallbackContent != nil) || !cleanId.isEmpty,
            onFallbackStateChanged: onFallbackStateChanged
        ))
    }

    public init(
        bannerText: String = "",
        bannerImageUrl: String? = nil,
        bannerImageFit: String = "cover",
        bannerHeight: CGFloat = 60,
        useStoreOverlay: Bool = true,
        targetAudience: String = "",
        developerId: String? = nil,
        crossPromoMode: String? = nil,
        kindergarten: Bool = true,
        joinBetaPool: Bool = true,
        continueTesting: Bool = false,
        bannerSize: String = "320x50",
        fallbackAdmobUnitId: String? = nil,
        onFallbackStateChanged: ((Bool, String?) -> Void)? = nil,
        @ViewBuilder fallbackContent: @escaping (String?) -> FallbackContent
    ) {
        self.init(
            bannerText: bannerText,
            bannerImageUrl: bannerImageUrl,
            bannerImageFit: bannerImageFit,
            bannerHeight: bannerHeight,
            useStoreOverlay: useStoreOverlay,
            targetAudience: targetAudience,
            developerId: developerId,
            crossPromoMode: crossPromoMode,
            kindergarten: kindergarten,
            joinBetaPool: joinBetaPool,
            continueTesting: continueTesting,
            bannerSize: bannerSize,
            fallbackAdmobUnitId: fallbackAdmobUnitId,
            onFallbackStateChanged: onFallbackStateChanged,
            resolvedFallbackContent: Optional.some(fallbackContent)
        )
    }

    private var isInFallback: Bool {
        !vm.ad.active || vm.ad.fallbackType == "CLEAN_UI_HIDE" || (vm.ad.fallbackType == "ADMOB_MEDIATION" && (vm.ad.capReached || fallbackContent != nil))
    }

    private var isCopyOnlyStage: Bool {
        vm.ad.copyOnlyOnPress ||
        vm.ad.kgSetupStage == "ADD_PLAY_CONSOLE_GROUP" ||
        vm.ad.kgSetupStage == "BETA_ACCESS_UNREACHABLE"
    }

    private func triggerClipboardCopyIfAvailable() {
        guard let clip = vm.ad.copyToClipboard, !clip.isEmpty else { return }
        if copyTextToClipboard(clip) {
            copiedRecently = true
            Task {
                try? await Task.sleep(nanoseconds: 3_500_000_000)
                await MainActor.run { copiedRecently = false }
            }
        }
    }

    private func handleCopyInBannerTap() {
        triggerClipboardCopyIfAvailable()
        if isCopyOnlyStage && !vm.ad.isErrorBanner {
            vm.recordClick(refreshDelaySeconds: 3)
        }
    }

    private func handleBannerTap() {
        if isCopyOnlyStage {
            handleCopyInBannerTap()
            return
        }
        triggerClipboardCopyIfAvailable()
        if let target = resolveLockedIosAppStoreURL(
            adAppId: vm.ad.appId,
            rawStoreUrl: vm.ad.storeUrl,
            isErrorBanner: vm.ad.isErrorBanner,
            appClass: vm.ad.appClass,
            approvedWebDomain: vm.ad.approvedWebDomain
        ) {
            if !vm.ad.isErrorBanner {
                vm.recordClick()
            }
            if useStoreOverlay && !vm.ad.isErrorBanner && vm.ad.appClass.uppercased() != "WEB_SITE" {
                presentIosStoreOverlay(for: target) { fallbackUrl in openURL(fallbackUrl) }
            } else {
                openURL(target)
            }
        }
    }

    @ViewBuilder
    private func copyChipView(ctaColor: Color, inkPrimary: Color) -> some View {
        if let clip = vm.ad.copyToClipboard, !clip.isEmpty {
            Button {
                handleCopyInBannerTap()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: copiedRecently ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundColor(copiedRecently ? Color(red: 0.08, green: 0.56, blue: 0.34) : ctaColor)
                    Text(clip)
                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                        .foregroundColor(inkPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer(minLength: 4)
                    Text(copiedRecently ? vm.ad.copiedToastText : vm.ad.copyBadgeLabel)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(copiedRecently ? Color(red: 0.08, green: 0.56, blue: 0.34) : ctaColor)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(ctaColor.opacity(0.09))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(ctaColor.opacity(0.35), lineWidth: 0.8))
                .cornerRadius(7)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func setupStepsView(steps: [String], ctaColor: Color, inkPrimary: Color, compact: Bool) -> some View {
        if !steps.isEmpty {
            VStack(alignment: .leading, spacing: compact ? 3.5 : 5) {
                ForEach(Array(steps.prefix(compact ? 3 : 4).enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 6) {
                        Text("\(idx + 1)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 15, height: 15)
                            .background(ctaColor)
                            .clipShape(Circle())
                        Text(step)
                            .font(.system(size: compact ? 9.5 : 10, weight: .medium))
                            .foregroundColor(inkPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.vertical, compact ? 5 : 7)
            .background(ctaColor.opacity(0.07))
            .overlay(RoundedRectangle(cornerRadius: 7).stroke(ctaColor.opacity(0.22), lineWidth: 0.7))
            .cornerRadius(7)
        }
    }

    public var body: some View {
        ZStack {
            Color.clear.frame(width: 0, height: 0)
            if isInFallback {
                if vm.ad.fallbackType == "ADMOB_MEDIATION", let renderFallback = fallbackContent {
                    renderFallback(vm.ad.admobUnitId ?? fallbackAdmobUnitId)
                }
            } else {
            let uiCfg = vm.ad.uiConfig
            let palette = resolveThemePalette(theme: vm.ad.bannerTheme, systemDark: colorScheme == .dark, uiConfig: uiCfg)
            let isErr = vm.ad.isErrorBanner
            let isDark = colorScheme == .dark
            let surfaceBg = isErr
                ? (isDark ? Color(red: 0.16, green: 0.07, blue: 0.08) : Color(red: 0.996, green: 0.949, blue: 0.949))
                : palette.surfaceBg
            let borderCol = isErr
                ? (isDark ? Color(red: 0.937, green: 0.267, blue: 0.267) : Color(red: 0.863, green: 0.149, blue: 0.149))
                : palette.borderCol
            let inkPrimary = isErr
                ? (isDark ? Color(red: 0.996, green: 0.886, blue: 0.886) : Color(red: 0.498, green: 0.114, blue: 0.114))
                : palette.inkPrimary
            let inkSecondary = isErr
                ? (isDark ? Color(red: 0.988, green: 0.647, blue: 0.647) : Color(red: 0.60, green: 0.106, blue: 0.106))
                : palette.inkSecondary
            let ctaBg = isErr
                ? (isDark ? Color(red: 0.937, green: 0.267, blue: 0.267) : Color(red: 0.863, green: 0.149, blue: 0.149))
                : palette.ctaBg
            let hairlineColor = isErr ? borderCol.opacity(0.28) : palette.hairlineColor
            let isBoxMode = (vm.ad.bannerType.uppercased() == "BOX") || (bannerSize == "300x250")
            let copiedShort = "✓ " + (vm.ad.copiedToastText.split(separator: ":").first?.split(separator: " ").first.map(String.init) ?? "OK")
            let primaryCtaLabel = (isCopyOnlyStage && copiedRecently)
                ? copiedShort
                : ((vm.ad.ctaLabel?.isEmpty == false) ? (vm.ad.ctaLabel ?? vm.ad.installCta) : vm.ad.installCta)
            let effectiveCtaBg = (isCopyOnlyStage && copiedRecently) ? Color(red: 0.02, green: 0.59, blue: 0.41) : ctaBg

            VStack(spacing: 0) {
                if isBoxMode {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .center, spacing: 6) {
                            Text(vm.ad.adBadge)
                                .font(.system(size: 8, weight: .bold))
                                .tracking(0.4)
                                .foregroundColor(isErr ? .white : inkSecondary.opacity(0.9))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(isErr ? ctaBg : inkSecondary.opacity(0.1))
                                .cornerRadius(4)

                            if let sBadge = vm.ad.stepBadge, !sBadge.isEmpty {
                                Text(sBadge)
                                    .font(.system(size: 8, weight: .bold))
                                    .tracking(0.35)
                                    .foregroundColor(ctaBg)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(ctaBg.opacity(0.12))
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(ctaBg.opacity(0.35), lineWidth: 0.6))
                                    .cornerRadius(4)
                            }

                            Spacer()

                            if !isErr {
                                Button {
                                    showReportAlert = true
                                } label: {
                                    Image(systemName: "info.circle")
                                        .font(.system(size: 11))
                                        .foregroundColor(inkSecondary.opacity(0.5))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(vm.ad.reportTitle)
                            }
                        }

                        if let customStr = vm.ad.customBannerUrl, let customURL = URL(string: customStr), customStr.hasPrefix("https") && !isErr && !vm.ad.isKindergartenPeerPrompt {
                            AsyncImage(url: customURL) { img in
                                img.resizable().scaledToFill()
                            } placeholder: {
                                Color.gray.opacity(0.12)
                            }
                            .frame(maxWidth: .infinity, height: 112)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                        }

                        HStack(alignment: .top, spacing: 10) {
                            if let iconURL = URL(string: vm.ad.iconUrl), vm.ad.iconUrl.hasPrefix("https") && !isErr {
                                AsyncImage(url: iconURL) { img in
                                    img.resizable().scaledToFill()
                                } placeholder: {
                                    Color.gray.opacity(0.16)
                                }
                                .frame(width: 44, height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 9))
                            } else {
                                #if canImport(StoreKit) && os(iOS)
                                if !isErr && vm.ad.isSelfPreview, let localIcon = vm.hostIconImage {
                                    Image(uiImage: localIcon)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 44, height: 44)
                                        .clipShape(RoundedRectangle(cornerRadius: 9))
                                } else if isErr {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(ctaBg)
                                        .frame(width: 36, height: 36)
                                }
                                #endif
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(vm.ad.title)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)

                                if !vm.ad.description.isEmpty {
                                    Text(vm.ad.description)
                                        .font(.system(size: 10.5, weight: .regular))
                                        .foregroundColor(inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }

                        if !vm.ad.setupSteps.isEmpty {
                            setupStepsView(steps: vm.ad.setupSteps, ctaColor: ctaBg, inkPrimary: inkPrimary, compact: false)
                        } else if let setupInstr = vm.ad.setupInstruction, !setupInstr.isEmpty {
                            Text(setupInstr)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(7)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(ctaBg.opacity(0.08))
                                .cornerRadius(7)
                        }

                        copyChipView(ctaColor: ctaBg, inkPrimary: inkPrimary)

                        Button {
                            handleBannerTap()
                        } label: {
                            Text(primaryCtaLabel)
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(effectiveCtaBg)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
                } else {
                    ZStack(alignment: .topTrailing) {
                        VStack(spacing: 0) {
                            if let customStr = vm.ad.customBannerUrl, let customURL = URL(string: customStr), customStr.hasPrefix("https") && !isErr {
                                AsyncImage(url: customURL) { img in
                                    if bannerImageFit.lowercased() == "contain" {
                                        img.resizable().scaledToFit()
                                    } else {
                                        img.resizable().scaledToFill()
                                    }
                                } placeholder: {
                                    Color.gray.opacity(0.12).frame(height: bannerHeight)
                                }
                                .frame(maxWidth: .infinity, height: bannerHeight)
                                .background(surfaceBg)
                                .clipped()
                            }
                            if (vm.ad.customBannerUrl ?? "").isEmpty || !(vm.ad.customBannerUrl ?? "").hasPrefix("https") || vm.ad.isKindergartenPeerPrompt || isErr {
                                HStack(alignment: .center, spacing: 10) {
                                    if let iconURL = URL(string: vm.ad.iconUrl), vm.ad.iconUrl.hasPrefix("https") && !isErr {
                                        AsyncImage(url: iconURL) { img in
                                            img.resizable().scaledToFill()
                                        } placeholder: {
                                            Color.gray.opacity(0.16)
                                        }
                                        .frame(width: 40, height: 40)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    } else {
                                        #if canImport(StoreKit) && os(iOS)
                                        if !isErr && vm.ad.isSelfPreview, let localIcon = vm.hostIconImage {
                                            Image(uiImage: localIcon)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 40, height: 40)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                        } else if isErr {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .font(.system(size: 18))
                                                .foregroundColor(ctaBg)
                                                .frame(width: 30, height: 30)
                                        }
                                        #endif
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(alignment: .center, spacing: 5) {
                                            Text(vm.ad.adBadge)
                                                .font(.system(size: 7.5, weight: .semibold))
                                                .tracking(0.4)
                                                .foregroundColor(isErr ? .white : inkSecondary.opacity(0.85))
                                                .padding(.horizontal, 4)
                                                .padding(.vertical, 1)
                                                .background(isErr ? ctaBg : inkSecondary.opacity(0.08))
                                                .overlay(RoundedRectangle(cornerRadius: 3).stroke((isErr ? ctaBg : inkSecondary).opacity(0.35), lineWidth: 0.6))
                                                .cornerRadius(3)

                                            if let sBadge = vm.ad.stepBadge, !sBadge.isEmpty {
                                                Text(sBadge)
                                                    .font(.system(size: 7.5, weight: .bold))
                                                    .foregroundColor(ctaBg)
                                                    .padding(.horizontal, 4)
                                                    .padding(.vertical, 1)
                                                    .background(ctaBg.opacity(0.12))
                                                    .cornerRadius(3)
                                            }

                                            AdomaticFadeText(
                                                text: vm.ad.title,
                                                fontSize: 12,
                                                weight: .semibold,
                                                color: inkPrimary,
                                                startOffsetMs: 0
                                            )
                                        }
                                        .padding(.trailing, 14)

                                        if !vm.ad.description.isEmpty {
                                            AdomaticFadeText(
                                                text: vm.ad.description,
                                                fontSize: 10.6,
                                                weight: .regular,
                                                color: inkSecondary,
                                                startOffsetMs: 500
                                            )
                                        }
                                    }

                                    Spacer(minLength: 4)

                                    Text(primaryCtaLabel)
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4.5)
                                        .background(effectiveCtaBg)
                                        .clipShape(Capsule())
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, minHeight: 54)
                            }
                        }

                        if !isErr {
                            Button {
                                showReportAlert = true
                            } label: {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 10))
                                    .foregroundColor(inkSecondary.opacity(0.42))
                                    .padding(5)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(vm.ad.reportTitle)
                        }
                    }
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Sponsored app: \(vm.ad.title)")
                    .onTapGesture {
                        handleBannerTap()
                    }
                }

                if !isBoxMode && (!vm.ad.setupSteps.isEmpty || (vm.ad.copyToClipboard?.isEmpty == false) || (vm.ad.setupInstruction?.isEmpty == false) || !vm.ad.missingPeers.isEmpty) {
                    VStack(alignment: .leading, spacing: 5) {
                        if !vm.ad.setupSteps.isEmpty {
                            setupStepsView(steps: vm.ad.setupSteps, ctaColor: ctaBg, inkPrimary: inkPrimary, compact: true)
                        } else if let setupInstr = vm.ad.setupInstruction, !setupInstr.isEmpty {
                            Text(setupInstr)
                                .font(.system(size: 9.8, weight: .medium))
                                .foregroundColor(inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        copyChipView(ctaColor: ctaBg, inkPrimary: inkPrimary)
                        ForEach(Array(vm.ad.missingPeers.prefix(4).enumerated()), id: \.offset) { _, peer in
                            if let peerTarget = resolveLockedIosAppStoreURL(adAppId: peer.appId, rawStoreUrl: peer.url.isEmpty ? peer.storeUrl : peer.url) {
                                Button {
                                    vm.recordClick()
                                    if useStoreOverlay {
                                        presentIosStoreOverlay(for: peerTarget) { fallbackUrl in openURL(fallbackUrl) }
                                    } else {
                                        openURL(peerTarget)
                                    }
                                } label: {
                                    HStack {
                                        Text(peer.title.isEmpty ? peer.appId : peer.title)
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundColor(inkPrimary)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                        Text(vm.ad.installCta)
                                            .font(.system(size: 9.5, weight: .bold))
                                            .foregroundColor(ctaBg)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(ctaBg.opacity(0.12))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(ctaBg.opacity(0.45), lineWidth: 0.7))
                                    .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 7)
                }

                if uiCfg.footerVisible && uiCfg.showDivider {
                    Rectangle()
                        .fill(hairlineColor)
                        .frame(height: uiCfg.dividerHeight)
                        .padding(.horizontal, uiCfg.dividerInsetH)
                }

                if uiCfg.footerVisible {
                    attributionFooterRow(palette: palette, uiCfg: uiCfg)
                }
            }
            .background(surfaceBg)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(borderCol, lineWidth: isErr ? 1.4 : 1))
            .alert(vm.ad.reportTitle, isPresented: $showReportAlert) {
                Button(vm.ad.reportLabel, role: .destructive) { vm.reportCurrentAd() }
                Button(vm.ad.cancelLabel, role: .cancel) {}
            } message: {
                Text(vm.ad.reportPrompt)
            }
            }
        }
        #if canImport(StoreKit) && os(iOS)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            Task { await vm.fetchAd() }
        }
        #endif
        .task {
            while !Task.isCancelled {
                await vm.fetchAd()
                if isInFallback {
                    let secs = UInt64(min(max(vm.ad.recheckAfterSeconds, 15), 300))
                    try? await Task.sleep(nanoseconds: secs * 1_000_000_000)
                } else {
                    try? await Task.sleep(nanoseconds: 2_300_000_000)
                    if Task.isCancelled { break }
                    if !vm.ad.isErrorBanner {
                        await vm.verifyImpression()
                    }
                    try? await Task.sleep(nanoseconds: 42_700_000_000)
                }
            }
        }
    }

    @ViewBuilder
    private func attributionFooterRow(palette: AdomaticThemePalette, uiCfg: AdomaticUiConfig) -> some View {
        let prefixColor = palette.prefixColor
        let brandColor = palette.brandColor
        let silverGenesisInk = palette.genesisColor

        HStack(alignment: .center) {
            Button {
                if let url = URL(string: "https://ad-o-matic.com/") {
                    openURL(url)
                }
            } label: {
                (
                    Text(uiCfg.poweredPrefix)
                        .font(.system(size: uiCfg.poweredPrefixSize, weight: .regular))
                        .foregroundColor(prefixColor)
                    +
                    Text(uiCfg.poweredBrand)
                        .font(.system(size: uiCfg.poweredBrandSize, weight: .medium))
                        .foregroundColor(brandColor)
                )
                .tracking(0.1)
                .lineLimit(1)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            if vm.ad.isGenesisMember {
                Button {
                    if let url = URL(string: "https://ad-o-matic.com/#genesis-members") {
                        openURL(url)
                    }
                } label: {
                    HStack(spacing: uiCfg.crownGap) {
                        Text(uiCfg.genesisLabel)
                            .font(.system(size: uiCfg.genesisFontSize, weight: .semibold))
                            .tracking(uiCfg.genesisLetterSpacing)
                            .foregroundColor(silverGenesisInk)
                        if uiCfg.showCrown {
                            GenesisCrownView(width: uiCfg.crownWidth, height: uiCfg.crownHeight)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, uiCfg.footerPaddingH)
        .padding(.top, uiCfg.footerPaddingTop)
        .padding(.bottom, uiCfg.footerPaddingBottom)
    }
}

public extension HouseAdBanner where FallbackContent == EmptyView {
    init(
        bannerText: String = "",
        bannerImageUrl: String? = nil,
        bannerImageFit: String = "cover",
        bannerHeight: CGFloat = 60,
        useStoreOverlay: Bool = true,
        targetAudience: String = "",
        developerId: String? = nil,
        crossPromoMode: String? = nil,
        kindergarten: Bool = true,
        joinBetaPool: Bool = true,
        continueTesting: Bool = false,
        bannerSize: String = "320x50",
        fallbackAdmobUnitId: String? = nil,
        onFallbackStateChanged: ((Bool, String?) -> Void)? = nil
    ) {
        self.init(
            bannerText: bannerText,
            bannerImageUrl: bannerImageUrl,
            bannerImageFit: bannerImageFit,
            bannerHeight: bannerHeight,
            useStoreOverlay: useStoreOverlay,
            targetAudience: targetAudience,
            developerId: developerId,
            crossPromoMode: crossPromoMode,
            kindergarten: kindergarten,
            joinBetaPool: joinBetaPool,
            continueTesting: continueTesting,
            bannerSize: bannerSize,
            fallbackAdmobUnitId: fallbackAdmobUnitId,
            onFallbackStateChanged: onFallbackStateChanged,
            resolvedFallbackContent: nil
        )
    }
}

private let adomaticDanglingWords: Set<String> = [
    "ja", "tai", "sekä", "eli", "mutta", "kun",
    "and", "or", "for", "with", "of", "in", "on", "to", "the", "a", "an"
]

private func adomaticPackBalancedWords(_ words: [String], maxChars: Int) -> [String] {
    guard !words.isEmpty else { return [] }
    var greedy: [String] = []
    var cur = ""
    for w in words {
        let cand = cur.isEmpty ? w : "\(cur) \(w)"
        if cur.isEmpty || cand.count <= maxChars {
            cur = cand
        } else {
            greedy.append(cur)
            cur = w
        }
    }
    if !cur.isEmpty { greedy.append(cur) }
    let k = greedy.count
    if k <= 1 { return greedy }

    let n = words.count
    let totalLen = Double(words.joined(separator: " ").count)
    let target = totalLen / Double(k)
    let inf = 1e15
    var dp = Array(repeating: Array(repeating: inf, count: n + 1), count: k + 1)
    var parent = Array(repeating: Array(repeating: -1, count: n + 1), count: k + 1)
    dp[0][0] = 0.0

    for c in 1...k {
        let maxEnd = n - (k - c)
        if c > maxEnd { continue }
        for end in c...maxEnd {
            for start in (c - 1)..<end {
                if dp[c - 1][start] >= inf { continue }
                let seg = words[start..<end].joined(separator: " ")
                if seg.count > maxChars && (end - start) > 1 { continue }
                let diff = Double(seg.count) - target
                let orphanPen = (end - start == 1 && n >= k + 2) ? (target * target * 0.35) : 0.0
                let lw = words[end - 1].lowercased().filter { $0.isLetter }
                let dangPen = (end < n && adomaticDanglingWords.contains(lw)) ? (target * target * 0.45) : 0.0
                let cost = dp[c - 1][start] + diff * diff + orphanPen + dangPen
                if cost < dp[c][end] {
                    dp[c][end] = cost
                    parent[c][end] = start
                }
            }
        }
    }
    if dp[k][n] >= inf { return greedy }
    var res: [String] = []
    var idx = n
    for c in stride(from: k, through: 1, by: -1) {
        let st = parent[c][idx]
        if st < 0 { return greedy }
        res.insert(words[st..<idx].joined(separator: " "), at: 0)
        idx = st
    }
    return res
}

private func adomaticSplitReadableChunks(_ rawText: String, maxChars: Int) -> [String] {
    let text = rawText.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
    if text.isEmpty || maxChars < 8 || text.count <= maxChars { return [text] }

    var sentences: [String] = []
    if let re = try? NSRegularExpression(pattern: "[^.!?]+[.!?]+(?:\\s+|$)|[^.!?]+$") {
        let ns = text as NSString
        for m in re.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            let s = ns.substring(with: m.range).trimmingCharacters(in: .whitespacesAndNewlines)
            if !s.isEmpty { sentences.append(s) }
        }
    }
    if sentences.isEmpty { sentences = [text] }

    var units: [(String, String)] = []
    for sent in sentences {
        if sent.count <= maxChars {
            units.append((sent, " "))
            continue
        }
        var listJoiner = " "
        for sep in [" · ", " • ", " | ", " / "] {
            if sent.contains(sep) { listJoiner = sep; break }
        }
        let normalizedClauses = sent
            .replacingOccurrences(of: "([,;:])\\s+", with: "$1\u{0000}", options: .regularExpression)
            .replacingOccurrences(of: "\\s+[·•|/]\\s+", with: "\u{0000}", options: .regularExpression)
        let clauses = normalizedClauses.components(separatedBy: "\u{0000}").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        for (j, cl) in clauses.enumerated() {
            if cl.count <= maxChars {
                units.append((cl, j > 0 ? listJoiner : " "))
            } else {
                let words = cl.split(separator: " ").map(String.init)
                let packed = adomaticPackBalancedWords(words, maxChars: maxChars)
                for (idxP, p) in packed.enumerated() {
                    units.append((p, (j > 0 && idxP == 0) ? listJoiner : " "))
                }
            }
        }
    }

    var out: [String] = []
    var acc = ""
    for (u, joiner) in units {
        let cand = acc.isEmpty ? u : "\(acc)\(joiner)\(u)"
        if acc.isEmpty || cand.count <= maxChars {
            acc = cand
        } else {
            out.append(acc)
            acc = u
        }
    }
    if !acc.isEmpty { out.append(acc) }
    return out.isEmpty ? [text] : out
}

private struct AdomaticFadeText: View {
    let text: String
    let fontSize: CGFloat
    let weight: Font.Weight
    let color: Color
    var startOffsetMs: UInt64 = 0

    @State private var availWidth: CGFloat = 0
    @State private var chunkIdx: Int = 0
    @State private var opacity: Double = 1.0

    private var maxChars: Int {
        guard availWidth > 20 else { return 36 }
        return max(10, Int(availWidth / (fontSize * 0.57)))
    }

    private var chunks: [String] {
        adomaticSplitReadableChunks(text, maxChars: maxChars)
    }

    var body: some View {
        let current = chunks.isEmpty ? text : chunks[chunkIdx % chunks.count]
        Text(current)
            .font(.system(size: fontSize, weight: weight))
            .foregroundColor(color)
            .lineLimit(1)
            .minimumScaleFactor(0.82)
            .opacity(opacity)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear { availWidth = geo.size.width }
                        .onChange(of: geo.size.width) { newW in availWidth = newW }
                }
            )
            .task(id: "\(text)|\(maxChars)") {
                chunkIdx = 0
                opacity = 1.0
                let list = chunks
                guard list.count > 1 else { return }
                if startOffsetMs > 0 {
                    try? await Task.sleep(nanoseconds: startOffsetMs * 1_000_000)
                }
                while !Task.isCancelled {
                    let cur = list[chunkIdx % list.count]
                    let holdMs = min(UInt64(4000), max(UInt64(2300), UInt64(1350 + cur.count * 46)))
                    try? await Task.sleep(nanoseconds: holdMs * 1_000_000)
                    if Task.isCancelled { break }
                    withAnimation(.easeInOut(duration: 0.22)) { opacity = 0.0 }
                    try? await Task.sleep(nanoseconds: 230_000_000)
                    if Task.isCancelled { break }
                    chunkIdx = (chunkIdx + 1) % list.count
                    withAnimation(.easeInOut(duration: 0.22)) { opacity = 1.0 }
                }
            }
    }
}
