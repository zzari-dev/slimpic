package co.zzari.slimpic

import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "co.zzari.slimpic/gallery"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "addToGallery" -> {
                    val path = call.argument<String>("path")
                    if (path != null) {
                        addToGallery(path)
                        result.success(null)
                    } else {
                        result.error("INVALID_PATH", "Path is null", null)
                    }
                }
                "convertHeic" -> {
                    val inputPath = call.argument<String>("inputPath")
                    val outputPath = call.argument<String>("outputPath")
                    val quality = call.argument<Int>("quality") ?: 80
                    if (inputPath != null && outputPath != null) {
                        val success = convertHeicToJpeg(inputPath, outputPath, quality)
                        result.success(success)
                    } else {
                        result.error("INVALID_PARAMS", "Parameters are null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun addToGallery(filePath: String) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Android 10+ MediaStore API 사용
                val file = File(filePath)
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, file.name)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
                    put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/SlimPic")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                
                val resolver = contentResolver
                val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                
                uri?.let {
                    resolver.openOutputStream(it)?.use { outputStream ->
                        file.inputStream().use { inputStream ->
                            inputStream.copyTo(outputStream)
                        }
                    }
                    
                    values.clear()
                    values.put(MediaStore.Images.Media.IS_PENDING, 0)
                    resolver.update(it, values, null, null)
                }
            } else {
                // Android 9 이하 기존 방식
                MediaScannerConnection.scanFile(
                    this,
                    arrayOf(filePath),
                    arrayOf("image/jpeg")
                ) { _, _ -> }
                
                val mediaScanIntent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
                mediaScanIntent.data = android.net.Uri.fromFile(File(filePath))
                sendBroadcast(mediaScanIntent)
            }
        } catch (e: Exception) {
            e.printStackTrace()
            // 실패 시 기존 방식으로 fallback
            MediaScannerConnection.scanFile(
                this,
                arrayOf(filePath),
                arrayOf("image/jpeg")
            ) { _, _ -> }
        }
    }

    private fun convertHeicToJpeg(inputPath: String, outputPath: String, quality: Int): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val source = ImageDecoder.createSource(File(inputPath))
                val bitmap = ImageDecoder.decodeBitmap(source)
                
                val outputFile = File(outputPath)
                val outputStream = FileOutputStream(outputFile)
                
                bitmap.compress(Bitmap.CompressFormat.JPEG, quality, outputStream)
                outputStream.close()
                bitmap.recycle()
                
                true
            } else {
                false
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
}
