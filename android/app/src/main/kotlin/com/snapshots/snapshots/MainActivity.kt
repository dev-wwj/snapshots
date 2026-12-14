package com.snapshots.snapshots

import android.content.ClipData
import android.content.ComponentName
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.BitmapFactory
import android.graphics.drawable.Drawable
import android.net.Uri
import androidx.core.content.FileProvider
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "snapshots/text")
            .setMethodCallHandler { call, result ->
                if (call.method != "recognize") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bytes = call.arguments as? ByteArray
                if (bytes == null) {
                    result.error("ocr", "missing image", null)
                    return@setMethodCallHandler
                }
                try {
                    val file = File(cacheDir, "snapshots-ocr.jpg")
                    file.writeBytes(bytes)
                    val image = InputImage.fromFilePath(this, Uri.fromFile(file))
                    val bounds = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                    val imageWidth = (bounds?.width ?: 1).toFloat()
                    val imageHeight = (bounds?.height ?: 1).toFloat()
                    bounds?.recycle()
                    val recognizer =
                        TextRecognition.getClient(ChineseTextRecognizerOptions.Builder().build())
                    recognizer.process(image)
                        .addOnSuccessListener { visionText ->
                            val lines = visionText.textBlocks.flatMap { block ->
                                block.lines.map { line ->
                                    val box = line.boundingBox
                                    mapOf(
                                        "text" to line.text,
                                        "left" to (box?.left ?: 0).toFloat() / imageWidth,
                                        "top" to (box?.top ?: 0).toFloat() / imageHeight,
                                        "width" to (box?.width() ?: 0).toFloat() / imageWidth,
                                        "height" to (box?.height() ?: 0).toFloat() / imageHeight,
                                    )
                                }
                            }
                            result.success(lines)
                            recognizer.close()
                        }
                        .addOnFailureListener { error ->
                            result.error("unavailable", error.message, null)
                            recognizer.close()
                        }
                } catch (error: Exception) {
                    result.error("unavailable", error.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "snapshots/share")
            .setMethodCallHandler { call, result ->
                val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                when (call.method) {
                    "list" -> result.success(listShareTargets(args))
                    "share" -> result.success(openShareTarget(args))
                    else -> result.notImplemented()
                }
            }
    }

    private fun sharePaths(args: Map<*, *>): List<String> {
        val paths = args["paths"] as? List<*> ?: return emptyList()
        return paths.mapNotNull { it as? String }.filter { File(it).exists() }
    }

    private fun shareText(args: Map<*, *>): String {
        return (args["text"] as? String)?.trim().orEmpty()
    }

    private fun listShareTargets(args: Map<*, *>): List<Map<String, Any>> {
        val image = sharePaths(args).firstOrNull()
        val text = shareText(args)
        if (image == null && text.isEmpty()) return emptyList()
        val probe = Intent(Intent.ACTION_SEND)
        probe.type = if (image != null) "image/*" else "text/plain"
        val seen = mutableSetOf<String>()
        return packageManager.queryIntentActivities(probe, 0).mapNotNull { info ->
            val activity = info.activityInfo ?: return@mapNotNull null
            if (activity.packageName == packageName) return@mapNotNull null
            if (!seen.add(activity.packageName)) return@mapNotNull null
            val title = info.loadLabel(packageManager)?.toString()?.trim().orEmpty()
            if (title.isEmpty()) return@mapNotNull null
            val entry = mutableMapOf<String, Any>(
                "id" to "${activity.packageName}/${activity.name}",
                "title" to title,
            )
            drawablePng(info.loadIcon(packageManager))?.let { entry["icon"] = it }
            entry
        }
    }

    private fun openShareTarget(args: Map<*, *>): Boolean {
        val id = args["id"] as? String ?: return false
        val parts = id.split("/", limit = 2)
        if (parts.size != 2) return false
        val image = sharePaths(args).firstOrNull()
        val text = shareText(args)
        val send = Intent(Intent.ACTION_SEND)
        if (text.isNotEmpty()) send.putExtra(Intent.EXTRA_TEXT, text)
        if (image != null) {
            val cached = File(cacheDir, "share/${File(image).name}")
            cached.parentFile?.mkdirs()
            File(image).copyTo(cached, overwrite = true)
            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                cached,
            )
            send.type = "image/*"
            send.putExtra(Intent.EXTRA_STREAM, uri)
            send.clipData = ClipData.newUri(contentResolver, "snapshot", uri)
            send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        } else {
            send.type = "text/plain"
        }
        send.component = ComponentName(parts[0], parts[1])
        return try {
            startActivity(send)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun drawablePng(drawable: Drawable?): ByteArray? {
        if (drawable == null) return null
        val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else 96
        val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else 96
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, width, height)
        drawable.draw(canvas)
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        bitmap.recycle()
        return stream.toByteArray()
    }
}
