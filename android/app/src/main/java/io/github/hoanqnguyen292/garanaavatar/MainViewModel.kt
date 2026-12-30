package io.github.hoanqnguyen292.garanaavatar

import android.app.Application
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.graphics.Paint
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.util.Base64
import androidx.annotation.RequiresApi
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.nio.ByteBuffer
import java.security.MessageDigest
import kotlin.math.max
import kotlin.math.roundToInt

data class CaptchaPrompt(
    val handle: Long,
    val image: ImageBitmap,
    val errorCode: String? = null,
)

data class HistoryItem(
    val id: String,
    val image: ImageBitmap,
)

data class CropSession(
    val bitmap: Bitmap,
    val image: ImageBitmap,
)

sealed interface UpdateStatus {
    data object Idle : UpdateStatus
    data object Checking : UpdateStatus
    data class UpToDate(val checkedAt: Long) : UpdateStatus
    data class Available(val release: ReleaseInfo) : UpdateStatus
    data object Failed : UpdateStatus
}

class MainViewModel(application: Application) : AndroidViewModel(application) {
    var username by mutableStateOf("")
        private set
    var password by mutableStateOf("")
        private set
    var previewImage by mutableStateOf<ImageBitmap?>(null)
        private set
    var imageReady by mutableStateOf(false)
        private set
    var imageBusy by mutableStateOf(false)
        private set
    var busy by mutableStateOf(false)
        private set
    var errorCode by mutableStateOf<String?>(null)
        private set
    var captcha by mutableStateOf<CaptchaPrompt?>(null)
        private set
    var captchaBusy by mutableStateOf(false)
        private set
    var successVisible by mutableStateOf(false)
        private set
    var stage by mutableStateOf(0)
        private set

    var cropSession by mutableStateOf<CropSession?>(null)
        private set
    var history by mutableStateOf<List<HistoryItem>>(emptyList())
        private set
    var savedAccounts by mutableStateOf<List<String>>(emptyList())
        private set
    var saveAccountsEnabled by mutableStateOf(false)
        private set

    var updateStatus by mutableStateOf<UpdateStatus>(UpdateStatus.Idle)
        private set
    var showUpdateDialog by mutableStateOf(false)
        private set
    var changelogVisible by mutableStateOf(false)
        private set

    private val prefs = application.getSharedPreferences(AppPreferences.NAME, android.content.Context.MODE_PRIVATE)
    private val historyDir = File(application.filesDir, "avatar_history")
    private var imageBytes: ByteArray? = null
    private var pendingHandle: Long = 0L
    private var progressJob: Job? = null

    init {
        saveAccountsEnabled = prefs.getBoolean(AppPreferences.KEY_SAVE_ACCOUNTS, false)
        savedAccounts = loadSavedAccounts()
        loadHistory()
        maybeShowChangelogAfterUpdate()
        maybeAutoCheckUpdates()
    }

    fun onUsernameChange(value: String) {
        if (busy) return
        username = value
        if (errorCode != null) errorCode = null
    }

    fun onPasswordChange(value: String) {
        if (busy) return
        password = value
        if (errorCode != null) errorCode = null
    }

    fun reportPickerError() {
        if (!busy) errorCode = "image_picker_unavailable"
    }

    fun selectSavedAccount(account: String) {
        if (busy) return
        username = account
        if (errorCode != null) errorCode = null
    }

    fun removeSavedAccount(account: String) {
        savedAccounts = savedAccounts.filterNot { it == account }
        persistSavedAccounts()
    }

    fun clearSavedAccounts() {
        savedAccounts = emptyList()
        persistSavedAccounts()
    }

    fun updateSaveAccountsEnabled(enabled: Boolean) {
        saveAccountsEnabled = enabled
        prefs.edit().putBoolean(AppPreferences.KEY_SAVE_ACCOUNTS, enabled).apply()
    }

    // ---- Update checking -------------------------------------------------

    private fun maybeAutoCheckUpdates() {
        val cached = ReleaseInfo.fromJson(prefs.getString(AppPreferences.KEY_LATEST_RELEASE, null))
        if (cached != null && UpdateChecker.isNewer(cached.version, BuildConfig.VERSION_NAME)) {
            updateStatus = UpdateStatus.Available(cached)
        }
        val lastCheck = prefs.getLong(AppPreferences.KEY_LAST_UPDATE_CHECK, 0L)
        if (System.currentTimeMillis() - lastCheck >= UPDATE_CHECK_INTERVAL_MS) {
            checkForUpdates(manual = false)
        }
    }

    fun checkForUpdates(manual: Boolean = true) {
        if (updateStatus is UpdateStatus.Checking) return
        val previous = updateStatus
        updateStatus = UpdateStatus.Checking
        viewModelScope.launch {
            val result = withContext(Dispatchers.IO) { UpdateChecker.fetchLatest() }
            when (result) {
                is UpdateFetchResult.Success -> {
                    val release = result.release
                    val now = System.currentTimeMillis()
                    prefs.edit()
                        .putLong(AppPreferences.KEY_LAST_UPDATE_CHECK, now)
                        .putString(AppPreferences.KEY_LATEST_RELEASE, release.toJson())
                        .apply()
                    if (UpdateChecker.isNewer(release.version, BuildConfig.VERSION_NAME)) {
                        updateStatus = UpdateStatus.Available(release)
                        val skipped = prefs.getString(AppPreferences.KEY_SKIPPED_VERSION, null)
                        if (release.version != skipped) {
                            showUpdateDialog = true
                        }
                    } else {
                        updateStatus = UpdateStatus.UpToDate(now)
                    }
                }
                UpdateFetchResult.Failure -> {
                    prefs.edit()
                        .putLong(AppPreferences.KEY_LAST_UPDATE_CHECK, System.currentTimeMillis())
                        .apply()
                    updateStatus = if (manual) {
                        UpdateStatus.Failed
                    } else {
                        previous as? UpdateStatus.Available ?: UpdateStatus.Idle
                    }
                }
            }
        }
    }

    fun dismissUpdateDialog() {
        showUpdateDialog = false
    }

    fun skipAvailableVersion() {
        val release = (updateStatus as? UpdateStatus.Available)?.release ?: return
        prefs.edit().putString(AppPreferences.KEY_SKIPPED_VERSION, release.version).apply()
        showUpdateDialog = false
    }

    fun isVersionSkipped(version: String): Boolean =
        prefs.getString(AppPreferences.KEY_SKIPPED_VERSION, null) == version

    private fun maybeShowChangelogAfterUpdate() {
        val lastSeen = prefs.getString(AppPreferences.KEY_LAST_SEEN_VERSION, null)
        if (lastSeen != null && lastSeen != BuildConfig.VERSION_NAME) {
            changelogVisible = true
        }
        prefs.edit().putString(AppPreferences.KEY_LAST_SEEN_VERSION, BuildConfig.VERSION_NAME).apply()
    }

    fun openChangelog() {
        changelogVisible = true
    }

    fun dismissChangelog() {
        changelogVisible = false
    }

    // ---- Saved account names (never passwords) ---------------------------

    private fun loadSavedAccounts(): List<String> {
        return try {
            val raw = prefs.getString(AppPreferences.KEY_SAVED_ACCOUNTS, null)
            if (raw.isNullOrBlank()) {
                emptyList()
            } else {
                val array = JSONArray(raw)
                buildList {
                    for (index in 0 until array.length()) {
                        val value = array.optString(index).trim()
                        if (value.isNotEmpty() && none { it.equals(value, ignoreCase = true) }) {
                            add(value)
                        }
                    }
                }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun persistSavedAccounts() {
        val array = JSONArray()
        savedAccounts.forEach { array.put(it) }
        prefs.edit().putString(AppPreferences.KEY_SAVED_ACCOUNTS, array.toString()).apply()
    }

    private fun rememberAccount(account: String) {
        if (!saveAccountsEnabled) return
        val trimmed = account.trim()
        if (trimmed.isEmpty()) return
        savedAccounts = (listOf(trimmed) + savedAccounts.filterNot {
            it.equals(trimmed, ignoreCase = true)
        }).take(MAX_SAVED_ACCOUNTS)
        persistSavedAccounts()
    }

    // ---- Image history ---------------------------------------------------

    private fun loadHistory() {
        viewModelScope.launch {
            val items = withContext(Dispatchers.IO) { readHistoryFiles() }
            history = items
        }
    }

    private fun readHistoryFiles(): List<HistoryItem> {
        if (!historyDir.isDirectory) return emptyList()
        val files = historyDir.listFiles { file -> file.isFile && file.name.endsWith(".img") }
            ?.sortedByDescending { it.lastModified() }
            ?: return emptyList()
        val result = mutableListOf<HistoryItem>()
        for (file in files.take(MAX_HISTORY)) {
            val bytes = try {
                file.readBytes()
            } catch (_: Exception) {
                continue
            }
            val bitmap = try {
                BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
            } catch (_: Throwable) {
                null
            } ?: continue
            result += HistoryItem(file.name, bitmap.asImageBitmap())
        }
        return result
    }

    private fun rememberHistoryImage(bytes: ByteArray) {
        viewModelScope.launch {
            val items = withContext(Dispatchers.IO) { writeHistoryFile(bytes) }
            if (items != null) history = items
        }
    }

    private fun writeHistoryFile(bytes: ByteArray): List<HistoryItem>? {
        return try {
            if (!historyDir.isDirectory && !historyDir.mkdirs()) return null
            val name = sha256(bytes).take(24) + ".img"
            val file = File(historyDir, name)
            if (file.isFile) {
                file.setLastModified(System.currentTimeMillis())
            } else {
                file.writeBytes(bytes)
                val others = historyDir.listFiles { entry ->
                    entry.isFile && entry.name.endsWith(".img") && entry.name != name
                }?.sortedByDescending { it.lastModified() } ?: emptyList()
                others.drop(MAX_HISTORY - 1).forEach { it.delete() }
            }
            readHistoryFiles()
        } catch (_: Exception) {
            null
        }
    }

    fun useHistoryImage(id: String) {
        if (busy || imageBusy) return
        viewModelScope.launch {
            val result = withContext(Dispatchers.IO) {
                try {
                    val safeName = File(id).name
                    val file = File(historyDir, safeName)
                    if (safeName != id || !safeName.endsWith(".img") || !file.isFile) {
                        UseHistoryResult.Failed
                    } else {
                        val bytes = file.readBytes()
                        val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                        if (bitmap == null) {
                            UseHistoryResult.Failed
                        } else {
                            file.setLastModified(System.currentTimeMillis())
                            UseHistoryResult.Ready(bytes, bitmap, readHistoryFiles())
                        }
                    }
                } catch (_: Exception) {
                    UseHistoryResult.Failed
                }
            }
            when (result) {
                is UseHistoryResult.Ready -> {
                    imageBytes = result.bytes
                    previewImage = result.bitmap.asImageBitmap()
                    imageReady = true
                    cropSession = null
                    errorCode = null
                    history = result.items
                }
                UseHistoryResult.Failed -> errorCode = "image_unreadable"
            }
        }
    }

    fun clearHistory() {
        history = emptyList()
        viewModelScope.launch {
            withContext(Dispatchers.IO) {
                try {
                    historyDir.listFiles()?.forEach { it.delete() }
                } catch (_: Exception) {
                    // Nothing else to clear.
                }
            }
        }
    }

    // ---- Image picking + manual cropper ----------------------------------

    fun onImagePicked(uri: Uri) {
        if (busy || imageBusy) return
        imageBusy = true
        errorCode = null
        viewModelScope.launch {
            val result = withContext(Dispatchers.IO) {
                try {
                    val raw = readImageBytes(uri)
                    val bitmap = decodeEditorBitmap(raw)
                    if (bitmap == null) {
                        ImagePickResult.Failed("image_loading")
                    } else {
                        ImagePickResult.Ready(bitmap)
                    }
                } catch (_: ImageTooLargeException) {
                    ImagePickResult.Failed("image_too_large")
                } catch (_: IOException) {
                    ImagePickResult.Failed("image_unreadable")
                } catch (_: SecurityException) {
                    ImagePickResult.Failed("image_unreadable")
                } catch (_: OutOfMemoryError) {
                    ImagePickResult.Failed("image_too_large")
                } catch (_: Exception) {
                    ImagePickResult.Failed("image_unreadable")
                }
            }
            when (result) {
                is ImagePickResult.Ready -> {
                    cropSession = CropSession(result.bitmap, result.bitmap.asImageBitmap())
                    errorCode = null
                }
                is ImagePickResult.Failed -> errorCode = result.code
            }
            imageBusy = false
        }
    }

    fun cancelCrop() {
        if (imageBusy) return
        cropSession = null
        errorCode = null
    }

    fun confirmCrop(zoom: Float, offsetXNorm: Float, offsetYNorm: Float, rotationDegrees: Int) {
        val session = cropSession ?: return
        if (busy || imageBusy) return
        imageBusy = true
        errorCode = null
        viewModelScope.launch {
            val result = withContext(Dispatchers.IO) {
                renderCroppedAvatar(session.bitmap, zoom, offsetXNorm, offsetYNorm, rotationDegrees)
            }
            if (result != null) {
                val preview = try {
                    BitmapFactory.decodeByteArray(result, 0, result.size)
                } catch (_: Throwable) {
                    null
                }
                if (preview != null) {
                    imageBytes = result
                    previewImage = preview.asImageBitmap()
                    imageReady = true
                    cropSession = null
                    errorCode = null
                } else {
                    errorCode = "image_loading"
                }
            } else {
                errorCode = "image_loading"
            }
            imageBusy = false
        }
    }

    private fun decodeEditorBitmap(raw: ByteArray): Bitmap? {
        if (raw.isEmpty()) return null
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                decodeWithImageDecoder(raw)
            } else {
                decodeLegacy(raw)
            }
        } catch (_: OutOfMemoryError) {
            null
        } catch (_: Exception) {
            null
        }
    }

    @RequiresApi(Build.VERSION_CODES.P)
    private fun decodeWithImageDecoder(raw: ByteArray): Bitmap? {
        val source = ImageDecoder.createSource(ByteBuffer.wrap(raw))
        return ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
            val width = info.size.width
            val height = info.size.height
            val largest = max(width, height)
            if (width > 0 && height > 0 && largest > MAX_EDITOR_EDGE) {
                val scale = MAX_EDITOR_EDGE.toFloat() / largest
                decoder.setTargetSize(
                    max(1, (width * scale).roundToInt()),
                    max(1, (height * scale).roundToInt()),
                )
            }
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            decoder.memorySizePolicy = ImageDecoder.MEMORY_POLICY_LOW_RAM
        }
    }

    private fun decodeLegacy(raw: ByteArray): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(raw, 0, raw.size, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        var sample = 1
        while (max(bounds.outWidth / sample, bounds.outHeight / sample) > MAX_EDITOR_EDGE) {
            sample *= 2
        }
        val options = BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        val bitmap = BitmapFactory.decodeByteArray(raw, 0, raw.size, options) ?: return null
        return applyLegacyExif(raw, bitmap)
    }

    private fun applyLegacyExif(raw: ByteArray, bitmap: Bitmap): Bitmap {
        val orientation = try {
            ExifInterface(ByteArrayInputStream(raw)).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        } catch (_: Exception) {
            ExifInterface.ORIENTATION_NORMAL
        }
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.setRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.setRotate(-90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.setRotate(-90f)
            else -> return bitmap
        }
        return try {
            val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
            if (rotated !== bitmap) bitmap.recycle()
            rotated
        } catch (_: OutOfMemoryError) {
            bitmap
        }
    }

    private fun renderCroppedAvatar(
        source: Bitmap,
        zoom: Float,
        offsetXNorm: Float,
        offsetYNorm: Float,
        rotationDegrees: Int,
    ): ByteArray? {
        return try {
            val width = source.width.toFloat()
            val height = source.height.toFloat()
            if (width <= 0f || height <= 0f) return null
            val outputSize = TARGET_AVATAR_SIZE.toFloat()
            val fit = max(outputSize / width, outputSize / height)
            val scale = fit * zoom.coerceIn(MIN_CROP_ZOOM, MAX_CROP_ZOOM)
            val matrix = Matrix()
            matrix.postTranslate(-width / 2f, -height / 2f)
            matrix.postScale(scale, scale)
            matrix.postRotate(rotationDegrees.toFloat())
            matrix.postTranslate(
                outputSize / 2f + offsetXNorm * outputSize,
                outputSize / 2f + offsetYNorm * outputSize,
            )
            val output = Bitmap.createBitmap(
                TARGET_AVATAR_SIZE,
                TARGET_AVATAR_SIZE,
                Bitmap.Config.ARGB_8888,
            )
            val canvas = Canvas(output)
            canvas.drawBitmap(
                source,
                matrix,
                Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG),
            )
            val stream = ByteArrayOutputStream()
            val compressed = output.compress(Bitmap.CompressFormat.PNG, 100, stream)
            output.recycle()
            if (!compressed) return null
            Native.prepareImage(stream.toByteArray())
        } catch (_: OutOfMemoryError) {
            null
        } catch (_: RuntimeException) {
            null
        }
    }

    // ---- Change avatar flow ----------------------------------------------

    fun submit() {
        if (busy || imageBusy) return
        val account = username.trim()
        val pass = password
        val image = imageBytes
        if (account.isEmpty()) {
            errorCode = "missing_username"
            return
        }
        if (pass.isEmpty()) {
            errorCode = "missing_password"
            return
        }
        if (image == null || !imageReady) {
            errorCode = "missing_image"
            return
        }

        errorCode = null
        busy = true
        stage = 0
        startProgressPolling()
        viewModelScope.launch {
            val json = withContext(Dispatchers.IO) {
                safeNativeCall {
                    Native.changeAvatar(account, pass, image, Build.MODEL.ifBlank { "Android" })
                }
            }
            handleResponse(json, fromCaptcha = false)
        }
    }

    fun submitCaptcha(answer: String) {
        val prompt = captcha ?: return
        if (captchaBusy) return
        val trimmed = answer.trim()
        if (trimmed.isEmpty()) {
            captcha = prompt.copy(errorCode = "captcha_empty")
            return
        }
        captchaBusy = true
        stage = 0
        captcha = prompt.copy(errorCode = null)
        startProgressPolling()
        viewModelScope.launch {
            val json = withContext(Dispatchers.IO) {
                safeNativeCall { Native.continueCaptcha(prompt.handle, trimmed) }
            }
            captchaBusy = false
            handleResponse(json, fromCaptcha = true)
        }
    }

    private fun startProgressPolling() {
        progressJob?.cancel()
        progressJob = viewModelScope.launch {
            while (isActive) {
                if (!busy && !captchaBusy) break
                val current = runCatching { Native.progress() }.getOrDefault(0)
                if (current in 1..4) stage = current
                delay(120)
            }
        }
    }

    fun clearCaptchaInputError() {
        val prompt = captcha ?: return
        if (prompt.errorCode == "captcha_empty") {
            captcha = prompt.copy(errorCode = null)
        }
    }

    fun cancelCaptcha() {
        if (captchaBusy) return
        val handle = captcha?.handle ?: pendingHandle
        captcha = null
        pendingHandle = 0L
        busy = false
        captchaBusy = false
        stage = 0
        errorCode = null
        progressJob?.cancel()
        progressJob = null
        if (handle > 0L) {
            viewModelScope.launch(Dispatchers.IO) {
                runCatching { Native.cancel(handle) }
            }
        }
    }

    fun dismissSuccess() {
        successVisible = false
        if (stage == STAGE_DONE) stage = STAGE_IDLE
    }

    private fun handleResponse(json: String, fromCaptcha: Boolean) {
        progressJob?.cancel()
        progressJob = null
        val parsed = parseResponse(json)
        if (parsed.ok) {
            captcha = null
            pendingHandle = 0L
            busy = false
            captchaBusy = false
            errorCode = null
            password = ""
            stage = STAGE_DONE
            rememberAccount(username)
            imageBytes?.let { rememberHistoryImage(it) }
            successVisible = true
            return
        }

        if (parsed.code == "captcha_required" && parsed.handle > 0L && parsed.captchaBase64 != null) {
            val captchaBitmap = decodeBase64Bitmap(parsed.captchaBase64)
            if (captchaBitmap != null) {
                pendingHandle = parsed.handle
                busy = true
                stage = STAGE_IDLE
                captcha = CaptchaPrompt(
                    handle = parsed.handle,
                    image = captchaBitmap.asImageBitmap(),
                    errorCode = if (fromCaptcha) "captcha_wrong" else null,
                )
                return
            }
        }

        pendingHandle = 0L
        captcha = null
        busy = false
        captchaBusy = false
        stage = STAGE_IDLE
        errorCode = if (parsed.code == "captcha_required" && parsed.captchaBase64 != null) {
            "captcha_fetch_failed"
        } else {
            parsed.code.ifBlank { "internal_error" }
        }
    }

    override fun onCleared() {
        progressJob?.cancel()
        val handle = captcha?.handle ?: pendingHandle
        if (handle > 0L) runCatching { Native.cancel(handle) }
        super.onCleared()
    }

    fun buildDiagnostics(code: String, message: String): String {
        val coreVersion = runCatching { Native.version() }.getOrDefault("unknown")
        return buildString {
            appendLine("Garana Avatar Changer diagnostics")
            appendLine(
                "App: ${BuildConfig.VERSION_NAME} " +
                    "(Android ${Build.VERSION.RELEASE}, API ${Build.VERSION.SDK_INT})",
            )
            appendLine("Core: $coreVersion")
            appendLine("Error: $code")
            append("Message: $message")
        }
    }

    private fun readImageBytes(uri: Uri): ByteArray {
        val resolver = getApplication<Application>().contentResolver
        val input = resolver.openInputStream(uri) ?: throw IOException("empty stream")
        input.use { stream ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(16 * 1024)
            var total = 0
            while (true) {
                val read = stream.read(buffer)
                if (read < 0) break
                total += read
                if (total > MAX_IMAGE_BYTES) throw ImageTooLargeException()
                output.write(buffer, 0, read)
            }
            if (total == 0) throw IOException("empty image")
            return output.toByteArray()
        }
    }

    private fun parseResponse(json: String): ParsedResponse {
        return try {
            val obj = JSONObject(json)
            ParsedResponse(
                ok = obj.optBoolean("ok", false),
                code = obj.optString("code", "internal_error"),
                handle = obj.optLong("handle", 0L),
                captchaBase64 = if (obj.has("captcha_image")) obj.optString("captcha_image") else null,
            )
        } catch (_: Exception) {
            ParsedResponse(ok = false, code = "internal_error", handle = 0L, captchaBase64 = null)
        }
    }

    private fun decodeBase64Bitmap(value: String): Bitmap? {
        return try {
            val bytes = Base64.decode(value, Base64.DEFAULT)
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        } catch (_: Exception) {
            null
        }
    }

    private fun safeNativeCall(block: () -> String?): String {
        return try {
            block() ?: INTERNAL_ERROR_JSON
        } catch (_: Throwable) {
            INTERNAL_ERROR_JSON
        }
    }

    private fun sha256(bytes: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    private data class ParsedResponse(
        val ok: Boolean,
        val code: String,
        val handle: Long,
        val captchaBase64: String?,
    )

    private sealed interface ImagePickResult {
        data class Ready(val bitmap: Bitmap) : ImagePickResult
        data class Failed(val code: String) : ImagePickResult
    }

    private sealed interface UseHistoryResult {
        data class Ready(
            val bytes: ByteArray,
            val bitmap: Bitmap,
            val items: List<HistoryItem>,
        ) : UseHistoryResult
        data object Failed : UseHistoryResult
    }

    private class ImageTooLargeException : Exception()

    companion object {
        const val STAGE_IDLE = 0
        const val STAGE_LOGIN = 1
        const val STAGE_SIGNING = 2
        const val STAGE_UPLOADING = 3
        const val STAGE_DONE = 4

        private const val MAX_IMAGE_BYTES = 32 * 1024 * 1024
        private const val MAX_HISTORY = 8
        private const val MAX_SAVED_ACCOUNTS = 10
        private const val MAX_EDITOR_EDGE = 2048
        private const val TARGET_AVATAR_SIZE = 512
        private const val MIN_CROP_ZOOM = 1f
        private const val MAX_CROP_ZOOM = 5f
        private const val UPDATE_CHECK_INTERVAL_MS = 24L * 60 * 60 * 1000
        private const val INTERNAL_ERROR_JSON = "{\"ok\":false,\"code\":\"internal_error\"}"
    }
}
