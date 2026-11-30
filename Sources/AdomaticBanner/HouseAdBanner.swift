import SwiftUI
import Foundation
#if canImport(StoreKit) && os(iOS)
import StoreKit
import UIKit
#endif

/// Ad-o-matic Zero-Dependency Single-File SwiftUI SDK (v5.9)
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
        fallbackAdmobUnitId: String? = nil,
        hasFallback: Bool = false,
        onFallbackStateChanged: ((Bool, String?) -> Void)? = nil
    ) {
        self.bannerText = bannerText.trimmingCharacters(in: .whitespacesAndNewlines)
        self.bannerImageUrl = bannerImageUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.targetAudience = targetAudience.trimmingCharacters(in: .whitespacesAndNewlines)
        self.developerId = developerId
        self.fallbackAdmobUnitId = fallbackAdmobUnitId?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.hasFallback = hasFallback || !(self.fallbackAdmobUnitId?.isEmpty ?? true)
        self.onFallbackStateChanged = onFallbackStateChanged
        self.bundleId = Bundle.main.bundleIdentifier ?? "com.adomatic.iosapp"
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
    }

    private func sendWithFailover(path: String, queryItems: [URLQueryItem]? = nil, method: String = "GET", jsonBody: [String: Any]? = nil) async -> Data? {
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
                    return code == 200 ? data : nil
                }
            } catch {
                continue
            }
        }
        return nil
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
            URLQueryItem(name: "appVersionCode", value: buildNumber),
            URLQueryItem(name: "isDebugBuild", value: isDebugBuild ? "1" : "0")
        ]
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
        if hasFallback {
            items.append(URLQueryItem(name: "hasFallback", value: "1"))
        }
        if let fbId = fallbackAdmobUnitId, !fbId.isEmpty {
            items.append(URLQueryItem(name: "fallbackAdmobUnitId", value: fbId))
        }

        guard let data = await sendWithFailover(path: "/api/v1/ad/request", queryItems: items),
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
            adBadge: (uiStrings?["adBadge"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "AD",
            installCta: (uiStrings?["installCta"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Install",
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
            uiConfig: uiConfig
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
        let payload: [String: Any] = [
            "apiKey": "auto",
            "nonce": n,
            "viewDurationSeconds": 2.2,
            "bannerSize": "320x50",
            "packageName": bundleId,
            "renderedWidthDp": 320,
            "renderedHeightDp": 58,
            "visibleRatio": 1.0
        ]
        _ = await sendWithFailover(path: "/api/v1/ad/verify", method: "POST", jsonBody: payload)
    }

    func recordClick() {
        guard let n = clickNonce else { return }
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

private func resolveLockedIosAppStoreURL(adAppId: String, rawStoreUrl: String) -> URL? {
    let trimmed = rawStoreUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if adAppId == "aom_founder_treasury" {
        if let comps = URLComponents(string: trimmed),
           comps.scheme?.lowercased() == "https",
           comps.host?.lowercased() == "apps.apple.com",
           comps.path.contains("/app/") {
            return URL(string: "https://apps.apple.com\(comps.path)")
        }
        return URL(string: "https://ad-o-matic.com/")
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
    private let bannerImageFit: String
    private let bannerHeight: CGFloat
    private let useStoreOverlay: Bool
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
        fallbackAdmobUnitId: String?,
        onFallbackStateChanged: ((Bool, String?) -> Void)?,
        resolvedFallbackContent: ((String?) -> FallbackContent)?
    ) {
        self.bannerImageFit = bannerImageFit
        self.bannerHeight = min(max(bannerHeight, 50), 120)
        self.useStoreOverlay = useStoreOverlay
        self.fallbackAdmobUnitId = fallbackAdmobUnitId
        self.fallbackContent = resolvedFallbackContent
        let cleanId = fallbackAdmobUnitId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        _vm = StateObject(wrappedValue: AdomaticBannerViewModel(
            bannerText: bannerText,
            bannerImageUrl: bannerImageUrl,
            targetAudience: targetAudience,
            developerId: developerId,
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
            fallbackAdmobUnitId: fallbackAdmobUnitId,
            onFallbackStateChanged: onFallbackStateChanged,
            resolvedFallbackContent: Optional.some(fallbackContent)
        )
    }

    private var isInFallback: Bool {
        !vm.ad.active || vm.ad.fallbackType == "CLEAN_UI_HIDE" || (vm.ad.fallbackType == "ADMOB_MEDIATION" && (vm.ad.capReached || fallbackContent != nil))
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
            let surfaceBg = palette.surfaceBg
            let borderCol = palette.borderCol
            let inkPrimary = palette.inkPrimary
            let inkSecondary = palette.inkSecondary
            let ctaBg = palette.ctaBg
            let hairlineColor = palette.hairlineColor

            VStack(spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    VStack(spacing: 0) {
                        if let customStr = vm.ad.customBannerUrl, let customURL = URL(string: customStr), customStr.hasPrefix("https") {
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
                        } else {
                            HStack(alignment: .center, spacing: 10) {
                                if let iconURL = URL(string: vm.ad.iconUrl), vm.ad.iconUrl.hasPrefix("https") {
                                    AsyncImage(url: iconURL) { img in
                                        img.resizable().scaledToFill()
                                    } placeholder: {
                                        Color.gray.opacity(0.16)
                                    }
                                    .frame(width: 40, height: 40)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    #if canImport(StoreKit) && os(iOS)
                                    if vm.ad.isSelfPreview, let localIcon = vm.hostIconImage {
                                        Image(uiImage: localIcon)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 40, height: 40)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    #endif
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 5) {
                                        Text(vm.ad.adBadge)
                                            .font(.system(size: 7.5, weight: .semibold))
                                            .tracking(0.4)
                                            .foregroundColor(inkSecondary.opacity(0.85))
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .background(inkSecondary.opacity(0.08))
                                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(inkSecondary.opacity(0.35), lineWidth: 0.6))
                                            .cornerRadius(3)

                                        Text(vm.ad.title)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(inkPrimary)
                                            .lineLimit(1)
                                    }
                                    .padding(.trailing, 14)

                                    if !vm.ad.description.isEmpty {
                                        Text(vm.ad.description)
                                            .font(.system(size: 10.5, weight: .regular))
                                            .foregroundColor(inkSecondary)
                                            .lineLimit(1)
                                    }
                                }

                                Text(vm.ad.installCta)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4.5)
                                    .background(ctaBg)
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, minHeight: 54)
                        }
                    }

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
                .contentShape(Rectangle())
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Sponsored app: \(vm.ad.title)")
                .onTapGesture {
                    if let target = resolveLockedIosAppStoreURL(adAppId: vm.ad.appId, rawStoreUrl: vm.ad.storeUrl) {
                        vm.recordClick()
                        if useStoreOverlay {
                            presentIosStoreOverlay(for: target) { fallbackUrl in openURL(fallbackUrl) }
                        } else {
                            openURL(target)
                        }
                    }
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
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(borderCol, lineWidth: 1))
            .alert(vm.ad.reportTitle, isPresented: $showReportAlert) {
                Button(vm.ad.reportLabel, role: .destructive) { vm.reportCurrentAd() }
                Button(vm.ad.cancelLabel, role: .cancel) {}
            } message: {
                Text(vm.ad.reportPrompt)
            }
            }
        }
        .task {
            while !Task.isCancelled {
                await vm.fetchAd()
                if isInFallback {
                    let secs = UInt64(min(max(vm.ad.recheckAfterSeconds, 15), 300))
                    try? await Task.sleep(nanoseconds: secs * 1_000_000_000)
                } else {
                    try? await Task.sleep(nanoseconds: 2_300_000_000)
                    if Task.isCancelled { break }
                    await vm.verifyImpression()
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
            fallbackAdmobUnitId: fallbackAdmobUnitId,
            onFallbackStateChanged: onFallbackStateChanged,
            resolvedFallbackContent: nil
        )
    }
}
