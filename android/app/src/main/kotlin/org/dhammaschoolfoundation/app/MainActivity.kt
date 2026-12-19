package org.dhammaschoolfoundation.app

import android.Manifest
import android.content.ContentValues
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingGalleryWrite: (() -> Unit)? = null
    private var pendingGalleryResult: MethodChannel.Result? = null
    private val galleryPermissionRequest = 8041

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FirebaseGoogleSignIn.register(flutterEngine)
        // Hot restart keeps the engine and this channel alive.
        var dartStarted = false
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.dsf.mobile/launch")
            .setMethodCallHandler { call, result ->
                if (call.method != "getLaunchInfo") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    @Suppress("DEPRECATION")
                    val packageInfo = packageManager.getPackageInfo(packageName, 0)
                    @Suppress("DEPRECATION")
                    val build = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        packageInfo.longVersionCode
                    } else {
                        packageInfo.versionCode.toLong()
                    }
                    val debug = (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
                    val restart = debug && dartStarted
                    if (debug) dartStarted = true
                    result.success(mapOf(
                        "version" to packageInfo.versionName,
                        "build" to build.toString(),
                        "debugRestart" to restart
                    ))
                } catch (error: Exception) {
                    result.error("launch_info_failed", error.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.dsf.mobile/gallery")
            .setMethodCallHandler { call, result ->
                if (call.method != "saveJpeg") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bytes = call.argument<ByteArray>("bytes")
                val filename = call.argument<String>("filename")
                if (bytes == null || bytes.size < 3 || bytes[0] != 0xff.toByte() ||
                    bytes[1] != 0xd8.toByte() || filename.isNullOrBlank()) {
                    result.error("invalid_image", "Invalid JPEG", null)
                    return@setMethodCallHandler
                }
                val write = { writeJpeg(bytes, filename, result) }
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                    checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
                    if (pendingGalleryWrite != null) {
                        result.error("busy", "A gallery request is already active", null)
                        return@setMethodCallHandler
                    }
                    pendingGalleryWrite = write
                    pendingGalleryResult = result
                    requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), galleryPermissionRequest)
                } else {
                    write()
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != galleryPermissionRequest) return
        val write = pendingGalleryWrite
        val result = pendingGalleryResult
        pendingGalleryWrite = null
        pendingGalleryResult = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            write?.invoke()
        } else {
            result?.error("permission_denied", "Gallery permission denied", null)
        }
    }

    private fun writeJpeg(bytes: ByteArray, filename: String, result: MethodChannel.Result) {
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, filename.substringAfterLast('/'))
            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/DSF")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }
        val resolver = contentResolver
        var imageUri: android.net.Uri? = null
        try {
            val createdUri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Unable to create gallery image")
            imageUri = createdUri
            val stream = resolver.openOutputStream(createdUri)
                ?: throw IllegalStateException("Unable to open gallery image")
            stream.use { it.write(bytes) }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val complete = ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }
                resolver.update(createdUri, complete, null, null)
            }
            result.success(null)
        } catch (error: Exception) {
            imageUri?.let { runCatching { resolver.delete(it, null, null) } }
            result.error("save_failed", error.message, null)
        }
    }
}
