package com.fingrow.fingrow

import android.content.Intent
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.provider.OpenableColumns
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.PBEKeySpec
import androidx.core.app.NotificationManagerCompat
import com.fingrow.fingrow.notifications.FinGrowNotificationListener
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val METHOD_CHANNEL = "com.fingrow.app/notification_service"
    private val EVENT_CHANNEL = "com.fingrow.app/notifications_stream"
    private val BACKUP_CHANNEL = "com.fingrow.app/vault_backup"
    private val BIOMETRICS_CHANNEL = "com.fingrow.app/biometrics"
    private val CRYPTO_CHANNEL = "com.fingrow.app/crypto"
    private val LINKS_CHANNEL = "com.fingrow.app/links"
    private val KEYSTORE_PROVIDER = "AndroidKeyStore"
    private fun bioKeyAlias(profileId: String): String {
        val safe = profileId.replace(Regex("[^A-Za-z0-9_-]"), "_")
        return "fingrow_bio_v1_$safe"
    }
    private val DOCUMENT_PICK_REQUEST = 7021
    private val BACKUP_SAVE_REQUEST = 7022
    private val BACKUP_PICK_REQUEST = 7023
    private val MAX_DOCUMENT_BYTES = 10L * 1024L * 1024L
    private val MAX_BACKUP_BYTES = 100L * 1024L * 1024L
    private var sharedText: String? = null
    private var pendingDocumentResult: MethodChannel.Result? = null
    private var pendingBackupSaveResult: MethodChannel.Result? = null
    private var pendingBackupPickResult: MethodChannel.Result? = null
    private var pendingBackupContent: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_SEND && intent.type == "text/plain") {
            sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)


        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isNotificationAccessGranted" -> {
                    val enabledPackages = NotificationManagerCompat.getEnabledListenerPackages(this)
                    val isGranted = enabledPackages.contains(packageName)
                    result.success(isGranted)
                }
                "openNotificationAccessSettings" -> {
                    val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                }
                "getSharedText" -> {
                    val text = sharedText
                    sharedText = null
                    result.success(text)
                }
                "pickDocument" -> {
                    if (pendingDocumentResult != null) {
                        result.error("picker_busy", "A document picker is already open.", null)
                        return@setMethodCallHandler
                    }
                    pendingDocumentResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/pdf", "image/*"))
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    try {
                        startActivityForResult(intent, DOCUMENT_PICK_REQUEST)
                    } catch (error: Exception) {
                        pendingDocumentResult = null
                        result.error("picker_unavailable", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveBackup" -> {
                    if (pendingBackupSaveResult != null || pendingBackupPickResult != null) {
                        result.error("picker_busy", "A file picker is already open.", null)
                        return@setMethodCallHandler
                    }
                    val content = call.argument<String>("content")
                    val fileName = call.argument<String>("fileName")
                    if (content.isNullOrEmpty() || fileName.isNullOrEmpty()) {
                        result.error("invalid_backup", "Backup content is missing.", null)
                        return@setMethodCallHandler
                    }
                    pendingBackupContent = content
                    pendingBackupSaveResult = result
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/octet-stream"
                        putExtra(Intent.EXTRA_TITLE, fileName)
                    }
                    try {
                        startActivityForResult(intent, BACKUP_SAVE_REQUEST)
                    } catch (error: Exception) {
                        pendingBackupSaveResult = null
                        pendingBackupContent = null
                        result.error("backup_save_unavailable", error.message, null)
                    }
                }
                "pickBackup" -> {
                    if (pendingBackupSaveResult != null || pendingBackupPickResult != null) {
                        result.error("picker_busy", "A file picker is already open.", null)
                        return@setMethodCallHandler
                    }
                    pendingBackupPickResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(
                            Intent.EXTRA_MIME_TYPES,
                            arrayOf("application/json", "text/plain", "application/octet-stream"),
                        )
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    try {
                        startActivityForResult(intent, BACKUP_PICK_REQUEST)
                    } catch (error: Exception) {
                        pendingBackupPickResult = null
                        result.error("backup_pick_unavailable", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BIOMETRICS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isFingerprintAvailable" -> {
                    val hasFingerprint = packageManager.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
                    val bm = BiometricManager.from(this)
                    val status = bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                    result.success(hasFingerprint && status == BiometricManager.BIOMETRIC_SUCCESS)
                }
                "enrollProfileBiometric" -> {
                    val profileId = call.argument<String>("profileId") ?: ""
                    val secretBase64 = call.argument<String>("secretBase64") ?: ""
                    if (profileId.isEmpty() || secretBase64.isEmpty()) {
                        result.error("invalid_args", "Profile ID and secret material are required.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val bm = BiometricManager.from(this)
                        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT) ||
                            bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) != BiometricManager.BIOMETRIC_SUCCESS) {
                            result.error("biometric_unavailable", "Strong fingerprint hardware is unavailable.", null)
                            return@setMethodCallHandler
                        }
                        val key = getOrCreateBiometricKey(bioKeyAlias(profileId), forceNew = true)
                        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                        cipher.init(Cipher.ENCRYPT_MODE, key)
                        val prompt = BiometricPrompt(
                            this,
                            ContextCompat.getMainExecutor(this),
                            object : BiometricPrompt.AuthenticationCallback() {
                                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                                    try {
                                        val authedCipher = authResult.cryptoObject?.cipher ?: cipher
                                        val clear = Base64.decode(secretBase64, Base64.NO_WRAP)
                                        val encrypted = authedCipher.doFinal(clear)
                                        result.success(mapOf(
                                            "iv" to Base64.encodeToString(authedCipher.iv, Base64.NO_WRAP),
                                            "ciphertext" to Base64.encodeToString(encrypted, Base64.NO_WRAP),
                                        ))
                                    } catch (e: Exception) {
                                        result.error("biometric_encrypt_failed", e.message, null)
                                    }
                                }
                                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                                    result.error("biometric_error", errString.toString(), errorCode)
                                }
                                override fun onAuthenticationFailed() {

                                }
                            },
                        )
                        val info = BiometricPrompt.PromptInfo.Builder()
                            .setTitle("Enable Fingerprint Unlock")
                            .setSubtitle("Bind hardware fingerprint key to this profile")
                            .setNegativeButtonText("Use master password")
                            .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                            .setConfirmationRequired(true)
                            .build()
                        prompt.authenticate(info, BiometricPrompt.CryptoObject(cipher))
                    } catch (e: Exception) {
                        result.error("biometric_unavailable", e.message, null)
                    }
                }
                "authenticateProfileBiometric" -> {
                    val profileId = call.argument<String>("profileId") ?: ""
                    val ivBase64 = call.argument<String>("ivBase64") ?: ""
                    val ciphertextBase64 = call.argument<String>("ciphertextBase64") ?: ""
                    if (profileId.isEmpty() || ivBase64.isEmpty() || ciphertextBase64.isEmpty()) {
                        result.error("invalid_args", "Missing encrypted key material.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val ks = KeyStore.getInstance(KEYSTORE_PROVIDER).apply { load(null) }
                        val key = ks.getKey(bioKeyAlias(profileId), null) as? SecretKey
                        if (key == null) {
                            result.error("biometric_not_enrolled", "Fingerprint key not found for this profile.", null)
                            return@setMethodCallHandler
                        }
                        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                        cipher.init(
                            Cipher.DECRYPT_MODE,
                            key,
                            GCMParameterSpec(128, Base64.decode(ivBase64, Base64.NO_WRAP)),
                        )
                        val prompt = BiometricPrompt(
                            this,
                            ContextCompat.getMainExecutor(this),
                            object : BiometricPrompt.AuthenticationCallback() {
                                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                                    try {
                                        val authedCipher = authResult.cryptoObject?.cipher ?: cipher
                                        val clear = authedCipher.doFinal(Base64.decode(ciphertextBase64, Base64.NO_WRAP))
                                        result.success(Base64.encodeToString(clear, Base64.NO_WRAP))
                                    } catch (e: Exception) {
                                        result.error("biometric_decrypt_failed", e.message, null)
                                    }
                                }
                                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                                    result.error("biometric_error", errString.toString(), errorCode)
                                }
                            },
                        )
                        val info = BiometricPrompt.PromptInfo.Builder()
                            .setTitle("Unlock FinGrow Vault")
                            .setSubtitle("Verify fingerprint to unlock profile")
                            .setNegativeButtonText("Use master password")
                            .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                            .setConfirmationRequired(true)
                            .build()
                        prompt.authenticate(info, BiometricPrompt.CryptoObject(cipher))
                    } catch (e: Exception) {
                        result.error("biometric_unavailable", e.message, null)
                    }
                }
                "clearProfileBiometric" -> {
                    val profileId = call.argument<String>("profileId") ?: ""
                    if (profileId.isNotEmpty()) {
                        try {
                            val ks = KeyStore.getInstance(KEYSTORE_PROVIDER).apply { load(null) }
                            val alias = bioKeyAlias(profileId)
                            if (ks.containsAlias(alias)) ks.deleteEntry(alias)
                        } catch (_: Exception) {}
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }


        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CRYPTO_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "pbkdf2Sha256" -> {
                    val password = call.argument<String>("password")
                    val saltBase64 = call.argument<String>("salt")
                    val iterations = call.argument<Int>("iterations") ?: 0
                    val bits = call.argument<Int>("bits") ?: 256
                    if (password == null || saltBase64 == null || iterations < 1 || bits != 256) {
                        result.error("invalid_args", "PBKDF2 arguments are invalid.", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        var spec: PBEKeySpec? = null
                        try {
                            spec = PBEKeySpec(
                                password.toCharArray(),
                                Base64.decode(saltBase64, Base64.NO_WRAP),
                                iterations,
                                bits,
                            )
                            val factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                            val encoded = factory.generateSecret(spec).encoded
                            runOnUiThread { result.success(Base64.encodeToString(encoded, Base64.NO_WRAP)) }
                        } catch (error: Exception) {
                            runOnUiThread { result.error("pbkdf2_failed", error.message, null) }
                        } finally {
                            spec?.clearPassword()
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }


        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINKS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.error("invalid_args", "A URL is required.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } catch (error: Exception) {
                        result.error("open_url_failed", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }


        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var listenerCallback: ((Map<String, Any?>) -> Unit)? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    listenerCallback = { payload ->
                        runOnUiThread {
                            events?.success(payload)
                        }
                    }
                    FinGrowNotificationListener.listeners.add(listenerCallback!!)
                }

                override fun onCancel(arguments: Any?) {
                    listenerCallback?.let {
                        FinGrowNotificationListener.listeners.remove(it)
                    }
                    listenerCallback = null
                }
            }
        )
    }

    @Deprecated("Deprecated in Android, retained for the document picker callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == BACKUP_SAVE_REQUEST) {
            val result = pendingBackupSaveResult ?: return
            val content = pendingBackupContent
            pendingBackupSaveResult = null
            pendingBackupContent = null
            if (resultCode != RESULT_OK || data?.data == null) {
                result.success(null)
                return
            }
            try {
                val uri = data.data!!
                val bytes = content?.toByteArray(Charsets.UTF_8)
                    ?: throw IOException("The encrypted backup is no longer available.")
                contentResolver.openOutputStream(uri, "wt")?.use { output ->
                    output.write(bytes)
                    output.flush()
                } ?: throw IOException("The selected destination could not be opened.")
                result.success(queryDisplayName(uri) ?: "FinGrow backup.fgvault")
            } catch (error: Exception) {
                result.error("backup_write_failed", error.message, null)
            }
            return
        }
        if (requestCode == BACKUP_PICK_REQUEST) {
            val result = pendingBackupPickResult ?: return
            pendingBackupPickResult = null
            if (resultCode != RESULT_OK || data?.data == null) {
                result.success(null)
                return
            }
            try {
                val uri = data.data!!
                val output = ByteArrayOutputStream()
                contentResolver.openInputStream(uri)?.use { input ->
                    val buffer = ByteArray(16 * 1024)
                    var total = 0L
                    while (true) {
                        val read = input.read(buffer)
                        if (read < 0) break
                        total += read
                        if (total > MAX_BACKUP_BYTES) {
                            throw IOException("Backup files must be smaller than 100 MB.")
                        }
                        output.write(buffer, 0, read)
                    }
                } ?: throw IOException("The selected backup could not be opened.")
                result.success(mapOf(
                    "name" to (queryDisplayName(uri) ?: "FinGrow backup.fgvault"),
                    "content" to output.toString(Charsets.UTF_8.name()),
                ))
            } catch (error: Exception) {
                result.error("backup_read_failed", error.message, null)
            }
            return
        }
        if (requestCode != DOCUMENT_PICK_REQUEST) return

        val result = pendingDocumentResult ?: return
        pendingDocumentResult = null
        if (resultCode != RESULT_OK || data?.data == null) {
            result.success(null)
            return
        }

        val uri = data.data!!
        try {
            val mimeType = contentResolver.getType(uri) ?: "application/octet-stream"
            if (mimeType != "application/pdf" && !mimeType.startsWith("image/")) {
                result.error("unsupported_document", "Choose a PDF or image file.", null)
                return
            }

            val displayName = contentResolver.query(uri, null, null, null, null)?.use { cursor: Cursor ->
                val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (cursor.moveToFirst() && nameIndex >= 0) cursor.getString(nameIndex) else null
            } ?: "document"

            val output = ByteArrayOutputStream()
            contentResolver.openInputStream(uri)?.use { input ->
                val buffer = ByteArray(8192)
                var total = 0L
                while (true) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    total += read
                    if (total > MAX_DOCUMENT_BYTES) {
                        throw IOException("Documents must be smaller than 10 MB.")
                    }
                    output.write(buffer, 0, read)
                }
            } ?: throw IOException("The selected document could not be opened.")

            result.success(mapOf(
                "name" to displayName,
                "mimeType" to mimeType,
                "bytes" to output.toByteArray(),
            ))
        } catch (error: Exception) {
            result.error("document_read_failed", error.message, null)
        }
    }

    private fun getOrCreateBiometricKey(alias: String, forceNew: Boolean = false): SecretKey {
        val ks = KeyStore.getInstance(KEYSTORE_PROVIDER).apply { load(null) }
        if (forceNew && ks.containsAlias(alias)) {
            ks.deleteEntry(alias)
        }
        val existing = ks.getKey(alias, null) as? SecretKey
        if (existing != null) return existing
        val keyGenerator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE_PROVIDER)
        val builder = KeyGenParameterSpec.Builder(
            alias,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            builder.setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
        }
        keyGenerator.init(builder.build())
        return keyGenerator.generateKey()
    }

    private fun queryDisplayName(uri: android.net.Uri): String? {
        return contentResolver.query(uri, null, null, null, null)?.use { cursor: Cursor ->
            val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (cursor.moveToFirst() && nameIndex >= 0) cursor.getString(nameIndex) else null
        }
    }
}
