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

    private fun isValidImageFile(filePath: String): Boolean {
        val allowedExtensions = listOf("jpg", "jpeg", "png", "heic", "webp")
        val file = File(filePath)
        
        if (!file.exists() || file.length() <= 0 || file.length() > 50 * 1024 * 1024) {
            return false
        }
        
        val extension = file.extension.lowercase()
        if (!allowedExtensions.contains(extension)) {
            return false
        }
        
        // 파일 시그니처 검증
        return validateFileSignature(file, extension)
    }
    
    private fun validateFileSignature(file: File, extension: String): Boolean {
        return try {
            val bytes = file.readBytes()
            when (extension) {
                "jpg", "jpeg" -> bytes.size >= 3 && bytes[0] == 0xFF.toByte() && bytes[1] == 0xD8.toByte() && bytes[2] == 0xFF.toByte()
                "png" -> bytes.size >= 8 && bytes.sliceArray(0..7).contentEquals(byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A))
                "webp" -> bytes.size >= 12 && bytes.sliceArray(0..3).contentEquals("RIFF".toByteArray()) && bytes.sliceArray(8..11).contentEquals("WEBP".toByteArray())
                "heic" -> bytes.size >= 12 && bytes.sliceArray(4..11).contentEquals("ftypheic".toByteArray())
                else -> false
            }
        } catch (e: Exception) {
            false
        }
    }

    private fun addToGallery(filePath: String) {
        if (!isValidImageFile(filePath)) {
            throw SecurityException("Invalid or unsafe file: $filePath")
        }
        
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
        if (!isValidImageFile(inputPath)) {
            return false
        }
        
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val source = ImageDecoder.createSource(File(inputPath))
                val bitmap = ImageDecoder.decodeBitmap(source)
                
                val outputFile = File(outputPath)
                FileOutputStream(outputFile).use { outputStream ->
                    bitmap.compress(Bitmap.CompressFormat.JPEG, quality, outputStream)
                }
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
