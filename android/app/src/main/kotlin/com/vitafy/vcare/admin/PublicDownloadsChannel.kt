package com.vitafy.vcare.admin

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

/** Saves files into the public Downloads folder and opens them with the system viewer. */
object PublicDownloadsChannel {
    private const val CHANNEL = "com.vitafy.vcare.admin/public_downloads"

    fun register(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> {
                    val name = call.argument<String>("name")
                    val bytes = call.argument<ByteArray>("bytes")
                    val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                    if (name.isNullOrBlank() || bytes == null) {
                        result.error("bad_args", "name and bytes are required", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val saved = save(activity, name, bytes, mimeType)
                            activity.runOnUiThread { result.success(saved) }
                        } catch (e: Exception) {
                            activity.runOnUiThread {
                                result.error("save_failed", e.message ?: e.toString(), null)
                            }
                        }
                    }.start()
                }

                "open" -> {
                    val uri = call.argument<String>("uri")
                    val mimeType = call.argument<String>("mimeType") ?: "*/*"
                    if (uri.isNullOrBlank()) {
                        result.error("bad_args", "uri is required", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(Uri.parse(uri), mimeType)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        activity.startActivity(intent)
                        result.success("done")
                    } catch (e: ActivityNotFoundException) {
                        result.success("noApp")
                    } catch (e: Exception) {
                        result.error("open_failed", e.message ?: e.toString(), null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun save(
        activity: Activity,
        name: String,
        bytes: ByteArray,
        mimeType: String,
    ): Map<String, String?> {
        val downloadsDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = activity.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IOException("Could not create file in Downloads")
            try {
                resolver.openOutputStream(uri)?.use { it.write(bytes) }
                    ?: throw IOException("Could not open Downloads file for writing")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }

            // MediaStore may rename duplicates (e.g. "file (1).pdf").
            var savedName = name
            resolver.query(
                uri,
                arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    savedName = cursor.getString(0) ?: name
                }
            }
            return mapOf(
                "path" to File(downloadsDir, savedName).absolutePath,
                "uri" to uri.toString(),
            )
        }

        if (!downloadsDir.exists()) downloadsDir.mkdirs()
        val file = uniqueFile(downloadsDir, name)
        file.writeBytes(bytes)
        MediaScannerConnection.scanFile(activity, arrayOf(file.absolutePath), arrayOf(mimeType), null)
        return mapOf("path" to file.absolutePath, "uri" to null)
    }

    private fun uniqueFile(dir: File, name: String): File {
        var candidate = File(dir, name)
        if (!candidate.exists()) return candidate
        val base = name.substringBeforeLast('.', name)
        val ext = if (name.contains('.')) "." + name.substringAfterLast('.') else ""
        var counter = 1
        while (candidate.exists()) {
            candidate = File(dir, "$base ($counter)$ext")
            counter++
        }
        return candidate
    }
}
