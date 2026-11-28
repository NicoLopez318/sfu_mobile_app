package com.example.sfu_mobile_app

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private var pendingPhoto: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sfu/photos")
            .setMethodCallHandler { call, result ->
                if (call.method != "pickProfilePhoto") {
                    result.notImplemented()
                } else if (pendingPhoto != null) {
                    result.error("BUSY", "Finish selecting your current photo first.", null)
                } else {
                    pendingPhoto = result
                    try {
                        @Suppress("DEPRECATION")
                        startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "image/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/jpeg", "image/png", "image/webp"))
                        }, 710)
                    } catch (error: Exception) {
                        pendingPhoto = null
                        result.error("UNAVAILABLE", "Unable to open the image picker.", null)
                    }
                }
            }
    }

    @Deprecated("Used for the system image picker result")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 710) return
        val result = pendingPhoto ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pendingPhoto = null
            result.success(null)
            return
        }
        // Read only the user-selected URI. No storage permission or server is needed.
        Thread {
            try {
                val bytes = contentResolver.openInputStream(uri)?.use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    var total = 0
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        total += count
                        require(total <= 10 * 1024 * 1024) { "Choose an image smaller than 10 MB." }
                        output.write(buffer, 0, count)
                    }
                    output.toByteArray()
                } ?: throw IllegalArgumentException("Unable to read this image. Try another photo.")
                val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
                require(options.outWidth > 0 && options.outHeight > 0) { "Choose a valid JPG, PNG, or WebP image." }
                var sample = 1
                while (options.outWidth / sample > 1024 || options.outHeight / sample > 1024) sample *= 2
                options.inJustDecodeBounds = false
                options.inSampleSize = sample
                val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
                    ?: throw IllegalArgumentException("Unable to decode this photo.")
                val photo = try {
                    ByteArrayOutputStream().use { output ->
                        check(bitmap.compress(Bitmap.CompressFormat.PNG, 100, output))
                        output.toByteArray()
                    }
                } finally { bitmap.recycle() }
                runOnUiThread {
                    pendingPhoto = null
                    result.success(photo)
                }
            } catch (error: Exception) {
                runOnUiThread {
                    pendingPhoto = null
                    result.error("PHOTO_ERROR", error.localizedMessage ?: "Unable to load this photo.", null)
                }
            }
        }.start()
    }
}
