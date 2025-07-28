package co.zzari.slimpic

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.media.MediaScannerConnection
import android.os.Build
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
        MediaScannerConnection.scanFile(
            this,
            arrayOf(filePath),
            null
        ) { _, _ -> }
        
        val mediaScanIntent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
        mediaScanIntent.data = android.net.Uri.fromFile(java.io.File(filePath))
        sendBroadcast(mediaScanIntent)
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
