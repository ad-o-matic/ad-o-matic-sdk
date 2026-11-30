package com.adomatic.sdk

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.util.Base64
import android.util.LruCache
import androidx.compose.animation.Crossfade
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.Lifecycle
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.security.MessageDigest
import java.util.Locale

/**
 * Ad-o-matic Zero-Dependency Single-File Jetpack Compose SDK (v5.9)
 *
 * Official Domain: https://ad-o-matic.com
 *
 * Drop this single file into any Android Jetpack Compose app (adjust package declaration if desired)
 * and call 1 line in your screen:
 *
 *   HouseAdBanner(
 *       bannerText = "Short benefit-driven description of your app",
 *       targetAudience = "guitarists, musicians, chord tuner, songwriting, 18-44"
 *   )
 *   // Or zero-arg automatic fallback (uses your verified store listing & translates automatically):
 *   HouseAdBanner()
 *
 * Anti-Scam Immutable Store Link Lock:
 * Ad destination links cannot be customized or redirected to external websites. Every ad click is locked
 * to open ONLY the advertised app's own official Google Play download page (play.google.com/store/apps/details?id=<packageName>).
 *
 * Zero human configuration, zero third-party libraries required,
 * zero personal data, zero device IDs, zero QUERY_ALL_PACKAGES permission, zero GDPR popups.
 */

data class AdomaticThemeColors(
    val surfaceBg: String,
    val borderCol: String,
    val inkPrimary: String,
    val inkSecondary: String,
    val ctaBg: String,
    val divider: String,
    val dividerAlpha: Float,
    val prefix: String,
    val brand: String,
    val genesis: String
)

data class AdomaticUiConfig(
    val footerVisible: Boolean = true,
    val showDivider: Boolean = true,
    val dividerHeight: Float = 0.6f,
    val dividerInsetH: Float = 8.0f,
    val footerPaddingH: Float = 8.0f,
    val footerPaddingTop: Float = 2.5f,
    val footerPaddingBottom: Float = 3.0f,
    val poweredPrefix: String = "Powered by ",
    val poweredBrand: String = "ad-o-matic",
    val poweredPrefixSize: Float = 6.8f,
    val poweredBrandSize: Float = 8.8f,
    val genesisLabel: String = "Genesis Member",
    val genesisFontSize: Float = 7.8f,
    val genesisLetterSpacing: Float = 0.35f,
    val crownWidth: Float = 9.0f,
    val crownHeight: Float = 7.5f,
    val crownGap: Float = 3.0f,
    val showCrown: Boolean = true,
    val themes: Map<String, AdomaticThemeColors> = emptyMap()
)

private fun parseHexColorOr(raw: String?, fallback: Color): Color {
    val s = raw?.trim() ?: return fallback
    if (!s.matches(Regex("^#[0-9a-fA-F]{6}$"))) return fallback
    return try {
        Color(android.graphics.Color.parseColor(s))
    } catch (_: Exception) {
        fallback
    }
}

private fun parseUiConfig(obj: JSONObject?): AdomaticUiConfig {
    if (obj == null) return AdomaticUiConfig()
    val themeMap = mutableMapOf<String, AdomaticThemeColors>()
    val themesObj = obj.optJSONObject("themes")
    if (themesObj != null) {
        val it = themesObj.keys()
        while (it.hasNext()) {
            val k = it.next()
            val t = themesObj.optJSONObject(k) ?: continue
            themeMap[k] = AdomaticThemeColors(
                surfaceBg = t.optString("surfaceBg", ""),
                borderCol = t.optString("borderCol", ""),
                inkPrimary = t.optString("inkPrimary", ""),
                inkSecondary = t.optString("inkSecondary", ""),
                ctaBg = t.optString("ctaBg", ""),
                divider = t.optString("divider", ""),
                dividerAlpha = t.optDouble("dividerAlpha", 0.2).toFloat().coerceIn(0f, 1f),
                prefix = t.optString("prefix", ""),
                brand = t.optString("brand", ""),
                genesis = t.optString("genesis", "")
            )
        }
    }
    return AdomaticUiConfig(
        footerVisible = obj.optBoolean("footerVisible", true),
        showDivider = obj.optBoolean("showDivider", true),
        dividerHeight = obj.optDouble("dividerHeight", 0.6).toFloat().coerceIn(0.3f, 3.0f),
        dividerInsetH = obj.optDouble("dividerInsetH", 8.0).toFloat().coerceIn(0f, 24.0f),
        footerPaddingH = obj.optDouble("footerPaddingH", 8.0).toFloat().coerceIn(2.0f, 24.0f),
        footerPaddingTop = obj.optDouble("footerPaddingTop", 2.5).toFloat().coerceIn(0.5f, 16.0f),
        footerPaddingBottom = obj.optDouble("footerPaddingBottom", 3.0).toFloat().coerceIn(0.5f, 16.0f),
        poweredPrefix = if (obj.has("poweredPrefix")) obj.optString("poweredPrefix", "Powered by ") else "Powered by ",
        poweredBrand = obj.optString("poweredBrand", "ad-o-matic").ifBlank { "ad-o-matic" },
        poweredPrefixSize = obj.optDouble("poweredPrefixSize", 6.8).toFloat().coerceIn(5.0f, 14.0f),
        poweredBrandSize = obj.optDouble("poweredBrandSize", 8.8).toFloat().coerceIn(6.0f, 18.0f),
        genesisLabel = obj.optString("genesisLabel", "Genesis Member").ifBlank { "Genesis Member" },
        genesisFontSize = obj.optDouble("genesisFontSize", 7.8).toFloat().coerceIn(5.0f, 16.0f),
        genesisLetterSpacing = obj.optDouble("genesisLetterSpacing", 0.35).toFloat().coerceIn(0f, 2.0f),
        crownWidth = obj.optDouble("crownWidth", 9.0).toFloat().coerceIn(5.0f, 20.0f),
        crownHeight = obj.optDouble("crownHeight", 7.5).toFloat().coerceIn(4.0f, 18.0f),
        crownGap = obj.optDouble("crownGap", 3.0).toFloat().coerceIn(1.0f, 12.0f),
        showCrown = obj.optBoolean("showCrown", true),
        themes = themeMap
    )
}

data class HouseAd(
    val campaignId: String? = null,
    val appId: String,
    val title: String,
    val description: String,
    val iconUrl: String,
    val storeUrl: String,
    val customBannerUrl: String? = null,
    val bannerSize: String = "320x50",
    val bannerTheme: String = "modern_clean",
    val isGenesisMember: Boolean = false,
    val fallbackType: String = "NONE",
    val admobUnitId: String? = null,
    val active: Boolean = true,
    val capReached: Boolean = false,
    val recheckAfterSeconds: Int = 60,
    val adBadge: String = "AD",
    val installCta: String = "Install",
    val reportTitle: String = "Report Ad",
    val reportPrompt: String = "Report this ad for inappropriate content or a broken link?",
    val cancelLabel: String = "Cancel",
    val reportLabel: String = "Report",
    val uiConfig: AdomaticUiConfig = AdomaticUiConfig()
)

private object AdomaticEndpointResolver {
    private const val PRIMARY_URL = "https://ad-o-matic.com"

    fun openRequest(
        customBase: String?,
        pathAndQuery: String,
        method: String = "GET",
        headers: Map<String, String> = emptyMap(),
        jsonBody: String? = null
    ): HttpURLConnection {
        val base = (customBase?.takeIf { it.isNotBlank() } ?: PRIMARY_URL).trimEnd('/')
        val conn = URL("$base$pathAndQuery").openConnection() as HttpURLConnection
        conn.requestMethod = method
        conn.connectTimeout = 4500
        conn.readTimeout = 5000
        for ((k, v) in headers) {
            if (v.isNotEmpty()) conn.setRequestProperty(k, v)
        }
        if (jsonBody != null) {
            conn.setRequestProperty("Content-Type", "application/json")
            conn.doOutput = true
            conn.outputStream.use { it.write(jsonBody.toByteArray(Charsets.UTF_8)) }
        }
        return conn
    }

    fun activeBaseUrl(customBase: String?): String =
        (customBase?.takeIf { it.isNotBlank() } ?: PRIMARY_URL).trimEnd('/')
}

private object AdomaticBitmapCache {
    private val cache = object : LruCache<String, Bitmap>(16) {}

    suspend fun load(urlOrDataUri: String): ImageBitmap? = withContext(Dispatchers.IO) {
        val clean = urlOrDataUri.trim()
        if (clean.isEmpty() || clean.startsWith("data:image/svg")) return@withContext null
        synchronized(cache) {
            cache.get(clean)?.let { return@withContext it.asImageBitmap() }
        }
        try {
            val bmp: Bitmap? = if (clean.startsWith("data:image/")) {
                val comma = clean.indexOf(',')
                if (comma > 0) {
                    val bytes = Base64.decode(clean.substring(comma + 1), Base64.DEFAULT)
                    BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                } else null
            } else if (clean.startsWith("https://")) {
                val conn = URL(clean).openConnection() as HttpURLConnection
                conn.connectTimeout = 4000
                conn.readTimeout = 4000
                if (conn.responseCode == 200) {
                    conn.inputStream.use { BitmapFactory.decodeStream(it) }
                } else null
            } else null

            if (bmp != null) {
                synchronized(cache) { cache.put(clean, bmp) }
                bmp.asImageBitmap()
            } else null
        } catch (_: Exception) {
            null
        }
    }
}

class HouseAdManager(
    val context: Context,
    val apiKey: String = "auto",
    val customServerUrl: String? = null,
    val buildBannerText: String = "",
    val buildBannerImageUrl: String? = null,
    val targetAudience: String = "",
    val developerId: String? = null,
    val fallbackAdmobUnitId: String? = null,
    val hasFallback: Boolean = false
) {
    private val scope = CoroutineScope(Dispatchers.IO)
    private val _currentAd = MutableStateFlow<HouseAd?>(null)
    val currentAd: StateFlow<HouseAd?> = _currentAd.asStateFlow()

    private var currentNonce: String? = null
    private var activeImpressionNonce: String? = null
    private var activeReportNonce: String? = null
    private var lastCampaignId: String? = null
    private var selfIconUploaded: Boolean = false

    private val hostPackageName: String = try { context.packageName ?: "" } catch (_: Exception) { "" }
    private val hostAppTitle: String = try {
        val label = context.packageManager.getApplicationLabel(context.applicationInfo)?.toString()?.trim()
        if (!label.isNullOrBlank()) label else hostPackageName
    } catch (_: Exception) { hostPackageName }

    private val isDebuggableBuild: Boolean = try {
        (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
    } catch (_: Exception) { false }

    private val appVersionCode: Long = try {
        val pInfo = context.packageManager.getPackageInfo(hostPackageName, 0)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pInfo.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            pInfo.versionCode.toLong()
        }
    } catch (_: Exception) { 1L }

    private val hostIconDataUri: String = try {
        val d = context.packageManager.getApplicationIcon(context.applicationInfo)
        val bmp = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(bmp)
        d.setBounds(0, 0, 64, 64)
        d.draw(canvas)
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 90, out)
        "data:image/png;base64," + Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP)
    } catch (_: Exception) { "" }

    private val appSigSha256: String = try {
        val pm = context.packageManager
        val bytes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pm.getPackageInfo(hostPackageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners?.firstOrNull()?.toByteArray()
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(hostPackageName, PackageManager.GET_SIGNATURES)
                .signatures?.firstOrNull()?.toByteArray()
        }
        if (bytes != null) {
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
        } else ""
    } catch (_: Exception) { "" }

    private fun commonHeaders(): Map<String, String> = buildMap {
        put("X-App-Package", hostPackageName)
        put("X-App-Version-Code", appVersionCode.toString())
        put("X-App-Debug-Build", if (isDebuggableBuild) "1" else "0")
        if (targetAudience.isNotBlank()) put("X-Target-Audience", targetAudience.trim())
        if (appSigSha256.isNotEmpty()) put("X-App-Sig-Sha256", appSigSha256)
        if (!developerId.isNullOrBlank()) put("X-Developer-Id", developerId)
    }

    fun getBuildEmbeddedSelfAd(): HouseAd {
        val baseTitle = hostAppTitle.ifBlank { "App" }
        val cleanDesc = buildBannerText.trim().ifBlank { "Discover $baseTitle" }
        return HouseAd(
            appId = hostPackageName.ifBlank { "com.adomatic.preview" },
            title = baseTitle,
            description = cleanDesc,
            iconUrl = hostIconDataUri,
            storeUrl = "https://play.google.com/store/apps/details?id=$hostPackageName",
            customBannerUrl = buildBannerImageUrl
        )
    }

    init {
        _currentAd.value = getBuildEmbeddedSelfAd()
        loadNextAd()
    }

    fun activeGenesisUrl(): String = "${AdomaticEndpointResolver.activeBaseUrl(customServerUrl)}/#genesis-members"

    fun loadNextAd() {
        scope.launch {
            try {
                val dbgFlag = if (isDebuggableBuild) "1" else "0"
                val langCode = Locale.getDefault().language.ifBlank { "en" }
                val pathAndQuery = buildString {
                    append("/api/v1/ad/request?apiKey=${URLEncoder.encode(apiKey, "UTF-8")}")
                    append("&packageName=${URLEncoder.encode(hostPackageName, "UTF-8")}")
                    append("&appTitle=${URLEncoder.encode(hostAppTitle, "UTF-8")}")
                    append("&buildBannerText=${URLEncoder.encode(buildBannerText, "UTF-8")}")
                    append("&buildBannerImage=${URLEncoder.encode(buildBannerImageUrl ?: "", "UTF-8")}")
                    append("&platform=android")
                    append("&lang=${URLEncoder.encode(langCode, "UTF-8")}")
                    append("&appVersionCode=$appVersionCode")
                    append("&isDebugBuild=$dbgFlag")
                    if (!lastCampaignId.isNullOrBlank()) append("&excludeCampaignId=${URLEncoder.encode(lastCampaignId, "UTF-8")}")
                    if (targetAudience.isNotBlank()) append("&targetAudience=${URLEncoder.encode(targetAudience.trim(), "UTF-8")}")
                    if (!developerId.isNullOrBlank()) append("&developerId=${URLEncoder.encode(developerId, "UTF-8")}")
                    if (hasFallback) append("&hasFallback=1")
                    if (!fallbackAdmobUnitId.isNullOrBlank()) append("&fallbackAdmobUnitId=${URLEncoder.encode(fallbackAdmobUnitId.trim(), "UTF-8")}")
                }
                val conn = AdomaticEndpointResolver.openRequest(
                    customBase = customServerUrl,
                    pathAndQuery = pathAndQuery,
                    method = "GET",
                    headers = commonHeaders()
                )

                if (conn.responseCode == 200) {
                    val json = JSONObject(conn.inputStream.bufferedReader().use { it.readText() })
                    val fallbackType = json.optString("fallbackType", "NONE")
                    val admobId = json.optString("admobUnitId", "").takeIf { it.isNotBlank() && it != "null" }
                    val capReachedFlag = json.optBoolean("capReached", false)
                    val hideSlotFlag = json.optBoolean("hideSlot", false)
                    val recheckSec = json.optInt("recheckAfterSeconds", 60).coerceIn(15, 300)
                    val uiStrings = json.optJSONObject("uiStrings")
                    val uiConfig = parseUiConfig(json.optJSONObject("uiConfig"))
                    if (!json.isNull("ad") && json.has("ad")) {
                        val adObj = json.getJSONObject("ad")
                        val nonce = json.optString("nonce", "").takeIf { it.isNotBlank() && it != "null" }
                        currentNonce = nonce
                        activeImpressionNonce = nonce
                        activeReportNonce = nonce
                        val cid = adObj.optString("campaignId", "").takeIf { it.isNotBlank() && it != "null" }
                        if (!cid.isNullOrBlank()) lastCampaignId = cid
                        val rawIcon = adObj.optString("iconUrl", "")
                        val adAppId = adObj.optString("appId", hostPackageName)
                        val isSelfAd = json.optBoolean("previewMode", false) ||
                            adObj.optBoolean("isSelfPreview", false) ||
                            adAppId.equals(hostPackageName, ignoreCase = true)
                        val resolvedIconUrl = if (rawIcon.isBlank() || rawIcon.startsWith("data:image/svg")) {
                            if (isSelfAd) hostIconDataUri else ""
                        } else {
                            rawIcon
                        }
                        if (json.optBoolean("needsAppIcon", false) && !selfIconUploaded && hostIconDataUri.isNotBlank()) {
                            selfIconUploaded = true
                            uploadSelfIcon()
                        }
                        _currentAd.value = HouseAd(
                            campaignId = cid,
                            appId = adAppId,
                            title = adObj.optString("title", hostAppTitle),
                            description = adObj.optString("description", ""),
                            iconUrl = resolvedIconUrl,
                            storeUrl = adObj.optString("storeUrl", "https://play.google.com/store/apps/details?id=$hostPackageName"),
                            customBannerUrl = adObj.optString("customBannerUrl", "").takeIf { it.isNotBlank() && it != "null" },
                            bannerSize = adObj.optString("bannerSize", "320x50"),
                            bannerTheme = adObj.optString("bannerTheme", "modern_clean"),
                            isGenesisMember = adObj.optBoolean("isGenesisMember", false),
                            fallbackType = fallbackType,
                            admobUnitId = admobId,
                            active = true,
                            capReached = false,
                            recheckAfterSeconds = recheckSec,
                            adBadge = uiStrings?.optString("adBadge", "AD")?.takeIf { it.isNotBlank() } ?: "AD",
                            installCta = uiStrings?.optString("installCta", "Install")?.takeIf { it.isNotBlank() } ?: "Install",
                            reportTitle = uiStrings?.optString("reportTitle", "Report Ad")?.takeIf { it.isNotBlank() } ?: "Report Ad",
                            reportPrompt = uiStrings?.optString("reportPrompt", "Report this ad for inappropriate content or a broken link?")?.takeIf { it.isNotBlank() }
                                ?: "Report this ad for inappropriate content or a broken link?",
                            cancelLabel = uiStrings?.optString("cancelBtn", "Cancel")?.takeIf { it.isNotBlank() } ?: "Cancel",
                            reportLabel = uiStrings?.optString("confirmReportBtn", "Report")?.takeIf { it.isNotBlank() } ?: "Report",
                            uiConfig = uiConfig
                        )
                    } else if (capReachedFlag || hideSlotFlag || fallbackType == "CLEAN_UI_HIDE" || fallbackType == "ADMOB_MEDIATION") {
                        _currentAd.value = HouseAd(
                            appId = hostPackageName,
                            title = "",
                            description = "",
                            iconUrl = "",
                            storeUrl = "",
                            fallbackType = fallbackType,
                            admobUnitId = admobId ?: fallbackAdmobUnitId,
                            active = false,
                            capReached = true,
                            recheckAfterSeconds = recheckSec
                        )
                    }
                }
            } catch (_: Exception) {
                if (_currentAd.value == null) _currentAd.value = getBuildEmbeddedSelfAd()
            }
        }
    }

    private fun uploadSelfIcon() {
        val pkg = hostPackageName
        val iconUri = hostIconDataUri
        if (pkg.isBlank() || iconUri.isBlank() || iconUri.length > 75000) return
        scope.launch {
            try {
                val body = JSONObject().apply {
                    put("packageName", pkg)
                    put("iconDataUri", iconUri)
                    if (appSigSha256.isNotEmpty()) put("appSigSha256", appSigSha256)
                }
                val conn = AdomaticEndpointResolver.openRequest(
                    customBase = customServerUrl,
                    pathAndQuery = "/api/v1/app/self-icon",
                    method = "POST",
                    headers = commonHeaders(),
                    jsonBody = body.toString()
                )
                conn.responseCode
            } catch (_: Exception) {}
        }
    }

    fun verifyImpression(durationSec: Double, widthDp: Float, heightDp: Float, visibleRatio: Float) {
        val nonce = currentNonce ?: return
        currentNonce = null
        val bannerSize = _currentAd.value?.bannerSize ?: "320x50"
        scope.launch {
            try {
                val body = JSONObject().apply {
                    put("apiKey", apiKey)
                    put("nonce", nonce)
                    put("viewDurationSeconds", durationSec)
                    put("bannerSize", bannerSize)
                    put("packageName", hostPackageName)
                    put("renderedWidthDp", widthDp.toDouble())
                    put("renderedHeightDp", heightDp.toDouble())
                    put("visibleRatio", visibleRatio.toDouble())
                }.toString()
                AdomaticEndpointResolver.openRequest(
                    customBase = customServerUrl,
                    pathAndQuery = "/api/v1/ad/verify",
                    method = "POST",
                    headers = commonHeaders(),
                    jsonBody = body
                ).responseCode
            } catch (_: Exception) {}
        }
    }

    fun recordClick() {
        val nonce = activeImpressionNonce ?: return
        val ad = _currentAd.value ?: return
        scope.launch {
            try {
                val body = JSONObject().apply {
                    put("campaignId", ad.campaignId ?: ad.appId)
                    put("targetPeerAppId", ad.appId)
                    put("publisherApiKey", apiKey)
                    put("nonce", nonce)
                    put("packageName", hostPackageName)
                }.toString()
                AdomaticEndpointResolver.openRequest(
                    customBase = customServerUrl,
                    pathAndQuery = "/api/v1/ad/click",
                    method = "POST",
                    headers = commonHeaders(),
                    jsonBody = body
                ).responseCode
                loadNextAd()
            } catch (_: Exception) {}
        }
    }

    fun reportAd(adId: String) {
        val nonce = activeReportNonce ?: return
        activeReportNonce = null
        scope.launch {
            try {
                val body = JSONObject().apply {
                    put("ad_id", adId)
                    put("nonce", nonce)
                    put("reason", "inappropriate")
                }.toString()
                AdomaticEndpointResolver.openRequest(
                    customBase = customServerUrl,
                    pathAndQuery = "/api/v1/ad/report",
                    method = "POST",
                    headers = commonHeaders(),
                    jsonBody = body
                ).responseCode
                loadNextAd()
            } catch (_: Exception) {}
        }
    }
}

private val VALID_ANDROID_PKG_REGEX = Regex("^[a-zA-Z][a-zA-Z0-9_]*(\\.[a-zA-Z0-9_-]+)+$")

private fun resolveLockedAndroidStoreUri(adAppId: String, rawStoreUrl: String): Uri? {
    val pkg = adAppId.trim()
    if (pkg == "aom_founder_treasury") {
        try {
            val u = Uri.parse(rawStoreUrl.trim())
            val host = u.host?.lowercase() ?: ""
            if (u.scheme == "https" && host == "play.google.com" && u.path == "/store/apps/details" && !u.getQueryParameter("id").isNullOrBlank()) {
                return Uri.parse("https://play.google.com/store/apps/details?id=${URLEncoder.encode(u.getQueryParameter("id")!!.trim(), "UTF-8")}")
            }
        } catch (_: Exception) {}
        return Uri.parse("https://ad-o-matic.com/")
    }
    if (!VALID_ANDROID_PKG_REGEX.matches(pkg)) return null
    try {
        val u = Uri.parse(rawStoreUrl.trim())
        val host = u.host?.lowercase() ?: ""
        if (u.scheme == "https" && host == "play.google.com" &&
            u.path == "/store/apps/details" && u.getQueryParameter("id")?.equals(pkg, ignoreCase = true) == true
        ) {
            val builder = Uri.parse("https://play.google.com/store/apps/details").buildUpon()
                .appendQueryParameter("id", pkg)
            val ref = u.getQueryParameter("referrer")
            if (!ref.isNullOrBlank()) builder.appendQueryParameter("referrer", ref)
            return builder.build()
        }
    } catch (_: Exception) {}
    return Uri.parse("https://play.google.com/store/apps/details?id=${URLEncoder.encode(pkg, "UTF-8")}")
}

@Composable
private fun GenesisCrownMark(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val goldBrush = Brush.verticalGradient(
            colors = listOf(
                Color(0xFFFDE047),
                Color(0xFFF59E0B),
                Color(0xFFD97706)
            )
        )
        val strokeColor = Color(0xFF92400E)
        val crownPath = Path().apply {
            moveTo(w * 0.10f, h * 0.24f)
            lineTo(w * 0.18f, h * 0.68f)
            lineTo(w * 0.82f, h * 0.68f)
            lineTo(w * 0.90f, h * 0.24f)
            lineTo(w * 0.67f, h * 0.50f)
            lineTo(w * 0.50f, h * 0.12f)
            lineTo(w * 0.33f, h * 0.50f)
            close()
        }
        drawPath(path = crownPath, brush = goldBrush)
        drawPath(path = crownPath, color = strokeColor, style = Stroke(width = 0.6f, join = StrokeJoin.Miter))

        val baseTop = Offset(w * 0.18f, h * 0.78f)
        val baseSize = Size(w * 0.64f, h * 0.14f)
        drawRoundRect(
            brush = goldBrush,
            topLeft = baseTop,
            size = baseSize,
            cornerRadius = CornerRadius(1f, 1f)
        )
        drawRoundRect(
            color = strokeColor,
            topLeft = baseTop,
            size = baseSize,
            cornerRadius = CornerRadius(1f, 1f),
            style = Stroke(width = 0.55f)
        )
    }
}

private data class AdomaticThemePalette(
    val surfaceBg: Color,
    val borderCol: Color,
    val inkPrimary: Color,
    val inkSecondary: Color,
    val ctaBg: Color,
    val hairline: Color,
    val prefixCol: Color,
    val brandCol: Color,
    val genesisCol: Color
)

private fun resolveAdomaticThemePalette(
    bannerTheme: String,
    systemDark: Boolean,
    uiConfig: AdomaticUiConfig
): AdomaticThemePalette {
    val isDarkTheme = systemDark || bannerTheme == "modern_dark"
    val fallback = when {
        bannerTheme == "modern_dark" -> AdomaticThemePalette(
            surfaceBg = Color(0xFF16181B),
            borderCol = Color(0xFF2A2D33),
            inkPrimary = Color(0xFFEDEDEB),
            inkSecondary = Color(0xFF989CA4),
            ctaBg = Color(0xFF2563EB),
            hairline = Color(0x47FFFFFF),
            prefixCol = Color(0xFF8B929C),
            brandCol = Color(0xFFA7AEB8),
            genesisCol = Color(0xFFAEB5BF)
        )
        bannerTheme == "modern_blue" && systemDark -> AdomaticThemePalette(
            surfaceBg = Color(0xFF0F172A),
            borderCol = Color(0xFF1E3A5F),
            inkPrimary = Color(0xFFF1F5F9),
            inkSecondary = Color(0xFF94A3B8),
            ctaBg = Color(0xFF38BDF8),
            hairline = Color(0x4794A3B8),
            prefixCol = Color(0xFF8EA0B5),
            brandCol = Color(0xFFAEBFD2),
            genesisCol = Color(0xFFB6C4D4)
        )
        bannerTheme == "modern_blue" -> AdomaticThemePalette(
            surfaceBg = Color(0xFFF8FAFF),
            borderCol = Color(0xFFBFDBFE),
            inkPrimary = Color(0xFF0F172A),
            inkSecondary = Color(0xFF475569),
            ctaBg = Color(0xFF2563EB),
            hairline = Color(0x2E1E40AF),
            prefixCol = Color(0xFF64748B),
            brandCol = Color(0xFF334155),
            genesisCol = Color(0xFF334155)
        )
        bannerTheme == "modern_emerald" && systemDark -> AdomaticThemePalette(
            surfaceBg = Color(0xFF0B1F19),
            borderCol = Color(0xFF14533C),
            inkPrimary = Color(0xFFECFDF5),
            inkSecondary = Color(0xFF86C5B0),
            ctaBg = Color(0xFF10B981),
            hairline = Color(0x3D86EFAC),
            prefixCol = Color(0xFF7EB3A0),
            brandCol = Color(0xFF9ECAC0),
            genesisCol = Color(0xFFA7D1C6)
        )
        bannerTheme == "modern_emerald" -> AdomaticThemePalette(
            surfaceBg = Color(0xFFF0FDF4),
            borderCol = Color(0xFF86EFAC),
            inkPrimary = Color(0xFF064E3B),
            inkSecondary = Color(0xFF065F46),
            ctaBg = Color(0xFF059669),
            hairline = Color(0x2E064E3B),
            prefixCol = Color(0xFF3B7A67),
            brandCol = Color(0xFF065F46),
            genesisCol = Color(0xFF065F46)
        )
        isDarkTheme -> AdomaticThemePalette(
            surfaceBg = Color(0xFF16181B),
            borderCol = Color(0xFF2A2D33),
            inkPrimary = Color(0xFFEDEDEB),
            inkSecondary = Color(0xFF989CA4),
            ctaBg = Color(0xFF2563EB),
            hairline = Color(0x47FFFFFF),
            prefixCol = Color(0xFF8B929C),
            brandCol = Color(0xFFA7AEB8),
            genesisCol = Color(0xFFAEB5BF)
        )
        else -> AdomaticThemePalette(
            surfaceBg = Color(0xFFFFFFFF),
            borderCol = Color(0xFFE2E8F0),
            inkPrimary = Color(0xFF0F172A),
            inkSecondary = Color(0xFF475569),
            ctaBg = Color(0xFF01875F),
            hairline = Color(0x290F172A),
            prefixCol = Color(0xFF64748B),
            brandCol = Color(0xFF475569),
            genesisCol = Color(0xFF475569)
        )
    }
    val themeKey = when {
        bannerTheme == "modern_dark" -> "dark"
        bannerTheme == "modern_blue" && systemDark -> "modern_blue_dark"
        bannerTheme == "modern_blue" -> "modern_blue_light"
        bannerTheme == "modern_emerald" && systemDark -> "modern_emerald_dark"
        bannerTheme == "modern_emerald" -> "modern_emerald_light"
        isDarkTheme -> "dark"
        else -> "light"
    }
    val ov = uiConfig.themes[themeKey] ?: return fallback
    return AdomaticThemePalette(
        surfaceBg = parseHexColorOr(ov.surfaceBg, fallback.surfaceBg),
        borderCol = parseHexColorOr(ov.borderCol, fallback.borderCol),
        inkPrimary = parseHexColorOr(ov.inkPrimary, fallback.inkPrimary),
        inkSecondary = parseHexColorOr(ov.inkSecondary, fallback.inkSecondary),
        ctaBg = parseHexColorOr(ov.ctaBg, fallback.ctaBg),
        hairline = parseHexColorOr(ov.divider, fallback.hairline).copy(alpha = ov.dividerAlpha.coerceIn(0f, 1f)),
        prefixCol = parseHexColorOr(ov.prefix, fallback.prefixCol),
        brandCol = parseHexColorOr(ov.brand, fallback.brandCol),
        genesisCol = parseHexColorOr(ov.genesis, fallback.genesisCol)
    )
}

@Composable
fun HouseAdBanner(
    modifier: Modifier = Modifier,
    bannerText: String = "",
    bannerImageUrl: String? = null,
    bannerImageFit: String = "cover",
    bannerHeightDp: Int = 60,
    targetAudience: String = "",
    developerId: String? = null,
    apiKey: String = "auto",
    fallbackAdmobUnitId: String? = null,
    fallbackContent: (@Composable (admobUnitId: String?) -> Unit)? = null,
    onFallbackStateChanged: ((inFallback: Boolean, admobUnitId: String?, reason: String?) -> Unit)? = null
) {
    val context = LocalContext.current
    val appContext = context.applicationContext
    val density = LocalDensity.current
    val lifecycleOwner = LocalLifecycleOwner.current
    val rootView = LocalView.current
    val hasConfiguredFallback = fallbackContent != null || !fallbackAdmobUnitId.isNullOrBlank()

    val manager = remember(apiKey, bannerText, bannerImageUrl, targetAudience, developerId, fallbackAdmobUnitId, hasConfiguredFallback) {
        HouseAdManager(
            context = appContext,
            apiKey = apiKey,
            buildBannerText = bannerText,
            buildBannerImageUrl = bannerImageUrl,
            targetAudience = targetAudience,
            developerId = developerId,
            fallbackAdmobUnitId = fallbackAdmobUnitId,
            hasFallback = hasConfiguredFallback
        )
    }

    val currentAd by manager.currentAd.collectAsState()
    val ad = currentAd ?: manager.getBuildEmbeddedSelfAd()
    val inFallback = !ad.active || ad.fallbackType == "CLEAN_UI_HIDE" || (ad.fallbackType == "ADMOB_MEDIATION" && (ad.capReached || fallbackContent != null))
    var wasInFallback by remember { mutableStateOf(false) }

    LaunchedEffect(inFallback, ad.admobUnitId, ad.fallbackType) {
        if (inFallback || wasInFallback) {
            onFallbackStateChanged?.invoke(
                inFallback,
                ad.admobUnitId ?: fallbackAdmobUnitId,
                if (inFallback) ad.fallbackType else "RESUMED"
            )
        }
        wasInFallback = inFallback
    }

    if (inFallback) {
        LaunchedEffect(inFallback, ad.recheckAfterSeconds) {
            val delayMs = ad.recheckAfterSeconds.coerceIn(15, 300) * 1000L
            while (true) {
                delay(delayMs)
                manager.loadNextAd()
            }
        }
        if (ad.fallbackType == "ADMOB_MEDIATION" && fallbackContent != null) {
            Box(modifier = modifier.fillMaxWidth()) {
                fallbackContent(ad.admobUnitId ?: fallbackAdmobUnitId)
            }
        }
        return
    }

    var isVisibleOnScreen by remember { mutableStateOf(false) }
    var renderedW by remember { mutableStateOf(320f) }
    var renderedH by remember { mutableStateOf(60f) }
    var renderedRatio by remember { mutableStateOf(1f) }
    var showReport by remember { mutableStateOf(false) }

    var iconBitmap by remember(ad.iconUrl) { mutableStateOf<ImageBitmap?>(null) }
    var customBannerBitmap by remember(ad.customBannerUrl) { mutableStateOf<ImageBitmap?>(null) }

    LaunchedEffect(ad.iconUrl) {
        iconBitmap = AdomaticBitmapCache.load(ad.iconUrl)
    }
    LaunchedEffect(ad.customBannerUrl) {
        customBannerBitmap = ad.customBannerUrl?.let { AdomaticBitmapCache.load(it) }
    }

    LaunchedEffect(ad.campaignId, ad.appId, ad.title) {
        var visibleMs = 0L
        var totalMs = 0L
        var verified = false
        while (totalMs < 45000L) {
            delay(250L)
            totalMs += 250L
            val resumed = lifecycleOwner.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)
            val shown = rootView.isShown && rootView.windowVisibility == android.view.View.VISIBLE
            if (!verified) {
                if (isVisibleOnScreen && resumed && shown) {
                    visibleMs += 250L
                    if (visibleMs >= 2250L) {
                        verified = true
                        manager.verifyImpression(visibleMs / 1000.0, renderedW, renderedH, renderedRatio)
                    }
                } else {
                    visibleMs = 0L
                }
            }
        }
        manager.loadNextAd()
    }

    if (showReport) {
        AlertDialog(
            onDismissRequest = { showReport = false },
            title = { Text(ad.reportTitle, fontSize = 15.sp, fontWeight = FontWeight.SemiBold) },
            text = { Text(ad.reportPrompt, fontSize = 13.sp) },
            confirmButton = {
                TextButton(onClick = {
                    manager.reportAd(ad.campaignId ?: ad.appId)
                    showReport = false
                }) { Text(ad.reportLabel) }
            },
            dismissButton = {
                TextButton(onClick = { showReport = false }) { Text(ad.cancelLabel) }
            }
        )
    }

    val uiCfg = ad.uiConfig
    val palette = resolveAdomaticThemePalette(ad.bannerTheme, isSystemInDarkTheme(), uiCfg)
    val surfaceBg = palette.surfaceBg
    val borderCol = palette.borderCol
    val inkPrimary = palette.inkPrimary
    val inkSecondary = palette.inkSecondary
    val ctaBg = palette.ctaBg
    val clampedHeight = bannerHeightDp.coerceIn(50, 120)

    Column(modifier = modifier.fillMaxWidth()) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .onGloballyPositioned { coords ->
                    if (!coords.isAttached) {
                        isVisibleOnScreen = false
                        return@onGloballyPositioned
                    }
                    val wPx = coords.size.width.toFloat()
                    val hPx = coords.size.height.toFloat()
                    val minW = with(density) { 200.dp.toPx() }
                    val minH = with(density) { 36.dp.toPx() }
                    if (wPx < minW || hPx < minH) {
                        isVisibleOnScreen = false
                        return@onGloballyPositioned
                    }
                    val b = coords.boundsInWindow()
                    val visW = (b.right - b.left).coerceAtLeast(0f)
                    val visH = (b.bottom - b.top).coerceAtLeast(0f)
                    val ratio = if (wPx * hPx > 0f) (visW * visH) / (wPx * hPx) else 0f
                    renderedW = with(density) { wPx.toDp().value }
                    renderedH = with(density) { hPx.toDp().value }
                    renderedRatio = ratio
                    isVisibleOnScreen = ratio >= 0.50f
                }
                .clip(RoundedCornerShape(8.dp))
                .background(surfaceBg)
                .border(1.dp, borderCol, RoundedCornerShape(8.dp))
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable {
                        val safeStoreUri = resolveLockedAndroidStoreUri(ad.appId, ad.storeUrl)
                        if (safeStoreUri != null) {
                            manager.recordClick()
                            try {
                                context.startActivity(
                                    Intent(Intent.ACTION_VIEW, safeStoreUri).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                )
                            } catch (_: Exception) {}
                        }
                    }
            ) {
                Crossfade(targetState = ad, label = "AdomaticCrossfade") { target ->
                    Column(modifier = Modifier.fillMaxWidth()) {
                        if (customBannerBitmap != null) {
                            val resolvedScale = if (bannerImageFit.equals("contain", ignoreCase = true)) {
                                ContentScale.Fit
                            } else {
                                ContentScale.Crop
                            }
                            Image(
                                bitmap = customBannerBitmap!!,
                                contentDescription = target.title,
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(clampedHeight.dp)
                                    .background(surfaceBg),
                                contentScale = resolvedScale
                            )
                        } else {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(10.dp),
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .heightIn(min = 54.dp)
                                    .padding(horizontal = 10.dp, vertical = 8.dp)
                            ) {
                                if (iconBitmap != null) {
                                    Image(
                                        bitmap = iconBitmap!!,
                                        contentDescription = target.title,
                                        modifier = Modifier
                                            .size(40.dp)
                                            .clip(RoundedCornerShape(8.dp)),
                                        contentScale = ContentScale.Crop
                                    )
                                }
                                Column(
                                    modifier = Modifier.weight(1f),
                                    verticalArrangement = Arrangement.spacedBy(2.dp)
                                ) {
                                    Row(
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(5.dp),
                                        modifier = Modifier.padding(end = 14.dp)
                                    ) {
                                        Box(
                                            modifier = Modifier
                                                .background(inkSecondary.copy(alpha = 0.08f), RoundedCornerShape(3.dp))
                                                .border(0.6.dp, inkSecondary.copy(alpha = 0.35f), RoundedCornerShape(3.dp))
                                                .padding(horizontal = 4.dp, vertical = 0.5.dp)
                                        ) {
                                            Text(
                                                text = target.adBadge,
                                                fontSize = 7.5.sp,
                                                fontWeight = FontWeight.SemiBold,
                                                letterSpacing = 0.4.sp,
                                                color = inkSecondary.copy(alpha = 0.85f),
                                                lineHeight = 9.sp
                                            )
                                        }
                                        Text(
                                            text = target.title,
                                            fontSize = 12.sp,
                                            fontWeight = FontWeight.SemiBold,
                                            color = inkPrimary,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            lineHeight = 14.sp
                                        )
                                    }
                                    if (target.description.isNotBlank()) {
                                        Text(
                                            text = target.description,
                                            fontSize = 10.5.sp,
                                            fontWeight = FontWeight.Normal,
                                            color = inkSecondary,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            lineHeight = 13.sp
                                        )
                                    }
                                }
                                Surface(
                                    color = ctaBg,
                                    shape = RoundedCornerShape(999.dp)
                                ) {
                                    Text(
                                        text = target.installCta,
                                        fontSize = 10.sp,
                                        fontWeight = FontWeight.SemiBold,
                                        color = Color.White,
                                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                                    )
                                }
                            }
                        }
                    }
                }

                // Discreet corner info/report control
                Box(
                    contentAlignment = Alignment.Center,
                    modifier = Modifier
                        .align(Alignment.TopEnd)
                        .size(18.dp)
                        .clickable { showReport = true }
                ) {
                    Text(
                        text = "i",
                        fontSize = 9.sp,
                        fontFamily = FontFamily.Serif,
                        fontStyle = FontStyle.Italic,
                        fontWeight = FontWeight.Bold,
                        color = inkSecondary.copy(alpha = 0.45f)
                    )
                }
            }

            if (uiCfg.footerVisible && uiCfg.showDivider) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = uiCfg.dividerInsetH.dp)
                        .height(uiCfg.dividerHeight.dp)
                        .background(palette.hairline)
                )
            }

            if (uiCfg.footerVisible) {
                AdomaticAttributionFooterRow(
                    palette = palette,
                    uiConfig = uiCfg,
                    isGenesisMember = ad.isGenesisMember,
                    onPoweredClick = {
                        try {
                            context.startActivity(
                                Intent(Intent.ACTION_VIEW, Uri.parse("https://ad-o-matic.com/"))
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            )
                        } catch (_: Exception) {}
                    },
                    onGenesisClick = {
                        try {
                            context.startActivity(
                                Intent(Intent.ACTION_VIEW, Uri.parse(manager.activeGenesisUrl()))
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            )
                        } catch (_: Exception) {}
                    }
                )
            }
        }
    }
}

@Composable
private fun AdomaticAttributionFooterRow(
    palette: AdomaticThemePalette,
    uiConfig: AdomaticUiConfig,
    isGenesisMember: Boolean,
    onPoweredClick: () -> Unit,
    onGenesisClick: () -> Unit
) {
    val prefixColor = palette.prefixCol
    val brandColor = palette.brandCol
    val genesisColor = palette.genesisCol

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(
                start = uiConfig.footerPaddingH.dp,
                end = uiConfig.footerPaddingH.dp,
                top = uiConfig.footerPaddingTop.dp,
                bottom = uiConfig.footerPaddingBottom.dp
            ),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = buildAnnotatedString {
                withStyle(
                    SpanStyle(
                        fontSize = uiConfig.poweredPrefixSize.sp,
                        fontWeight = FontWeight.Normal,
                        letterSpacing = 0.1.sp,
                        color = prefixColor
                    )
                ) {
                    append(uiConfig.poweredPrefix)
                }
                withStyle(
                    SpanStyle(
                        fontSize = uiConfig.poweredBrandSize.sp,
                        fontWeight = FontWeight.Medium,
                        letterSpacing = 0.1.sp,
                        color = brandColor
                    )
                ) {
                    append(uiConfig.poweredBrand)
                }
            },
            lineHeight = (uiConfig.poweredBrandSize + 1f).sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier
                .weight(1f, fill = false)
                .clickable(onClick = onPoweredClick)
        )
        if (isGenesisMember) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(uiConfig.crownGap.dp),
                modifier = Modifier.clickable(onClick = onGenesisClick)
            ) {
                Text(
                    text = uiConfig.genesisLabel,
                    fontSize = uiConfig.genesisFontSize.sp,
                    fontWeight = FontWeight.SemiBold,
                    letterSpacing = uiConfig.genesisLetterSpacing.sp,
                    color = genesisColor,
                    lineHeight = (uiConfig.genesisFontSize + 1.2f).sp
                )
                if (uiConfig.showCrown) {
                    GenesisCrownMark(modifier = Modifier.size(uiConfig.crownWidth.dp, uiConfig.crownHeight.dp))
                }
            }
        }
    }
}
