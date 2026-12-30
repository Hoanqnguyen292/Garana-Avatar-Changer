// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

package io.github.hoanqnguyen292.garanaavatar

import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

data class ReleaseInfo(
    val tagName: String,
    val version: String,
    val releaseUrl: String,
    val notes: String,
    val apkUrl: String?,
    val ipaUrl: String?,
    val publishedAt: String?,
) {
    fun toJson(): String = JSONObject().apply {
        put("tag_name", tagName)
        put("version", version)
        put("release_url", releaseUrl)
        put("notes", notes)
        put("apk_url", apkUrl ?: JSONObject.NULL)
        put("ipa_url", ipaUrl ?: JSONObject.NULL)
        put("published_at", publishedAt ?: JSONObject.NULL)
    }.toString()

    companion object {
        fun fromJson(text: String?): ReleaseInfo? {
            if (text.isNullOrBlank()) return null
            return try {
                val obj = JSONObject(text)
                val version = obj.optString("version", "")
                    .ifBlank { UpdateChecker.stripVersionPrefix(obj.optString("tag_name")) }
                if (version.isBlank()) return null
                ReleaseInfo(
                    tagName = obj.optString("tag_name", "v$version"),
                    version = version,
                    releaseUrl = obj.optString("release_url", ""),
                    notes = obj.optString("notes", ""),
                    apkUrl = obj.optString("apk_url").takeIf { it.isNotBlank() && !obj.isNull("apk_url") },
                    ipaUrl = obj.optString("ipa_url").takeIf { it.isNotBlank() && !obj.isNull("ipa_url") },
                    publishedAt = obj.optString("published_at")
                        .takeIf { it.isNotBlank() && !obj.isNull("published_at") },
                )
            } catch (_: Exception) {
                null
            }
        }
    }
}

sealed interface UpdateFetchResult {
    data class Success(val release: ReleaseInfo) : UpdateFetchResult
    data object Failure : UpdateFetchResult
}

/** Queries the public GitHub Releases API without any account or token. */
object UpdateChecker {
    private const val LATEST_RELEASE_URL =
        "https://api.github.com/repos/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest"

    fun fetchLatest(): UpdateFetchResult {
        var connection: HttpURLConnection? = null
        return try {
            val url = URL(LATEST_RELEASE_URL)
            connection = (url.openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 10_000
                setRequestProperty("Accept", "application/vnd.github+json")
                setRequestProperty("User-Agent", "GaranaAvatarChanger/${BuildConfig.VERSION_NAME}")
            }
            if (connection.responseCode != 200) return UpdateFetchResult.Failure
            val body = connection.inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }
            val obj = JSONObject(body)
            val tagName = obj.optString("tag_name").trim()
            val version = stripVersionPrefix(tagName)
            if (version.isBlank()) return UpdateFetchResult.Failure

            var apkUrl: String? = null
            var ipaUrl: String? = null
            val assets = obj.optJSONArray("assets")
            if (assets != null) {
                for (index in 0 until assets.length()) {
                    val asset = assets.optJSONObject(index) ?: continue
                    val name = asset.optString("name")
                    val download = asset.optString("browser_download_url")
                    if (name.endsWith(".apk", ignoreCase = true)) {
                        apkUrl = download
                    } else if (name.endsWith(".ipa", ignoreCase = true)) {
                        ipaUrl = download
                    }
                }
            }
            UpdateFetchResult.Success(
                ReleaseInfo(
                    tagName = tagName,
                    version = version,
                    releaseUrl = obj.optString("html_url"),
                    notes = obj.optString("body").trim(),
                    apkUrl = apkUrl?.takeIf { it.isNotBlank() },
                    ipaUrl = ipaUrl?.takeIf { it.isNotBlank() },
                    publishedAt = obj.optString("published_at").takeIf { it.isNotBlank() },
                ),
            )
        } catch (_: Exception) {
            UpdateFetchResult.Failure
        } finally {
            connection?.disconnect()
        }
    }

    fun stripVersionPrefix(value: String): String =
        value.trim().removePrefix("v").removePrefix("V").trim()

    fun isNewer(latest: String, current: String): Boolean {
        val left = parseVersion(latest)
        val right = parseVersion(current)
        val size = maxOf(left.size, right.size)
        for (index in 0 until size) {
            val a = left.getOrElse(index) { 0 }
            val b = right.getOrElse(index) { 0 }
            if (a != b) return a > b
        }
        // Same numeric version: a stable release is newer than a prerelease.
        val latestPre = stripVersionPrefix(latest).contains('-')
        val currentPre = stripVersionPrefix(current).contains('-')
        return !latestPre && currentPre
    }

    private fun parseVersion(value: String): List<Int> {
        val core = stripVersionPrefix(value).substringBefore('-').substringBefore('+')
        return core.split('.').map { part ->
            part.takeWhile { it.isDigit() }.toIntOrNull() ?: 0
        }
    }
}
