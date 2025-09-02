package co.zzari.slimpic

import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.os.Handler
import android.os.Looper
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
                "saveToMediaStore" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName")
                    val format = call.argument<String>("format")
                    if (bytes != null && fileName != null && format != null) {
                        val savedPath = saveToMediaStore(bytes, fileName, format)
                        if (savedPath != null) {
                            result.success(savedPath)
                        } else {
                            result.error("SAVE_FAILED", "Failed to save to MediaStore", null)
                        }
                    } else {
                        result.error("INVALID_PARAMS", "Parameters are null", null)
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
                "getHeicMetadata" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath != null) {
                        val metadata = getHeicImageMetadata(filePath)
                        result.success(metadata)
                    } else {
                        result.error("INVALID_PATH", "File path is null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isValidImageFile(filePath: String): Boolean {
        val allowedExtensions = listOf(
            "jpg", "jpeg", "jpe", "jfif",
            "png",
            "webp",
            "heic", "heif",
            "bmp", "dib",
            "tiff", "tif",
            "gif",
            "ico",
            "raw", "cr2", "nef", "arw", "dng"
        )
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
            // 성능 최적화: 전체 파일이 아닌 헤더만 읽기
            val headerSize = 16
            val bytes = file.inputStream().use { it.readNBytes(headerSize) }
            
            when (extension) {
                "jpg", "jpeg", "jpe", "jfif" -> bytes.size >= 3 && bytes[0] == 0xFF.toByte() && bytes[1] == 0xD8.toByte() && bytes[2] == 0xFF.toByte()
                "png" -> bytes.size >= 8 && bytes.sliceArray(0..7).contentEquals(byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A))
                "webp" -> bytes.size >= 12 && bytes.sliceArray(0..3).contentEquals("RIFF".toByteArray()) && bytes.sliceArray(8..11).contentEquals("WEBP".toByteArray())
                "heic", "heif" -> {
                    if (bytes.size < 12) false
                    else {
                        val ftyp = bytes.sliceArray(4..7).contentEquals("ftyp".toByteArray())
                        val heic = bytes.sliceArray(8..11).contentEquals("heic".toByteArray()) ||
                                  bytes.sliceArray(8..11).contentEquals("mif1".toByteArray()) ||
                                  bytes.sliceArray(8..11).contentEquals("msf1".toByteArray())
                        ftyp && heic
                    }
                }
                "bmp", "dib" -> bytes.size >= 2 && bytes[0] == 0x42.toByte() && bytes[1] == 0x4D.toByte()
                "tiff", "tif" -> bytes.size >= 4 && ((bytes[0] == 0x49.toByte() && bytes[1] == 0x49.toByte()) || (bytes[0] == 0x4D.toByte() && bytes[1] == 0x4D.toByte()))
                "gif" -> bytes.size >= 6 && (bytes.sliceArray(0..5).contentEquals("GIF87a".toByteArray()) || bytes.sliceArray(0..5).contentEquals("GIF89a".toByteArray()))
                "ico" -> bytes.size >= 4 && bytes[0] == 0x00.toByte() && bytes[1] == 0x00.toByte() && bytes[2] == 0x01.toByte() && bytes[3] == 0x00.toByte()
                "raw", "cr2", "nef", "arw", "dng" -> true // RAW 파일은 다양한 시그니처를 가지므로 일단 허용
                else -> false
            }
        } catch (e: Exception) {
            android.util.Log.e("SlimPic", "File signature validation failed", e)
            false
        }
    }

    private fun addToGallery(filePath: String) {
        if (!isValidImageFile(filePath)) {
            android.util.Log.e("SlimPic", "Invalid image file detected")
            return
        }
        
        val file = File(filePath)
        val mimeType = getMimeType(file.extension.lowercase())
        
        android.util.Log.d("SlimPic", "Adding to gallery: ${file.name}, MIME: $mimeType")
        
        try {
            // 1. MediaScannerConnection 사용
            MediaScannerConnection.scanFile(
                this,
                arrayOf(filePath),
                arrayOf(mimeType)
            ) { path, uri ->
                if (uri != null) {
                    android.util.Log.d("SlimPic", "MediaScanner success")
                } else {
                    android.util.Log.w("SlimPic", "MediaScanner failed")
                    // 2. 브로드캐스트로 재시도
                    try {
                        val mediaScanIntent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
                        mediaScanIntent.data = android.net.Uri.fromFile(file)
                        sendBroadcast(mediaScanIntent)
                        android.util.Log.d("SlimPic", "Broadcast sent")
                    } catch (e: Exception) {
                        android.util.Log.e("SlimPic", "Broadcast failed")
                    }
                }
            }
            

            
        } catch (e: Exception) {
            android.util.Log.e("SlimPic", "Gallery registration failed: ${e.message}")
        }
    }
    
    private fun saveToMediaStore(bytes: ByteArray, fileName: String, format: String): String? {
        return try {
            val mimeType = getMimeType(format)
            
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                put(MediaStore.Images.Media.MIME_TYPE, mimeType)
                put(MediaStore.Images.Media.RELATIVE_PATH, "DCIM/SlimPic")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
            
            val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            
            uri?.let {
                contentResolver.openOutputStream(it)?.use { outputStream ->
                    outputStream.write(bytes)
                }
                
                // IS_PENDING 제거하여 갤러리에 표시
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                contentResolver.update(it, values, null, null)
                
                // 실제 파일 경로 반환
                val cursor = contentResolver.query(it, arrayOf(MediaStore.Images.Media.DATA), null, null, null)
                cursor?.use { c ->
                    if (c.moveToFirst()) {
                        val columnIndex = c.getColumnIndex(MediaStore.Images.Media.DATA)
                        if (columnIndex >= 0) {
                            return c.getString(columnIndex)
                        }
                    }
                }
                
                // DATA 컶럼이 없으면 URI를 문자열로 반환
                it.toString()
            }
        } catch (e: Exception) {
            android.util.Log.e("SlimPic", "MediaStore save failed: ${e.message}")
            null
        }
    }
    
    private fun getMimeType(extension: String): String {
        return when (extension) {
            "jpg", "jpeg", "jpe", "jfif" -> "image/jpeg"
            "png" -> "image/png"
            "webp" -> "image/webp"
            "heic", "heif" -> "image/jpeg"
            "bmp", "dib" -> "image/bmp"
            "tiff", "tif" -> "image/tiff"
            "gif" -> "image/gif"
            "ico" -> "image/x-icon"
            "raw", "cr2", "nef", "arw", "dng" -> "image/jpeg" // RAW는 JPEG로 변환
            else -> "image/jpeg"
        }
    }

    private fun getHeicImageMetadata(filePath: String): Map<String, Any>? {
        if (!isValidImageFile(filePath)) {
            android.util.Log.e("SlimPic", "Invalid HEIC file rejected")
            return null
        }
        
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val source = ImageDecoder.createSource(File(filePath))
                val bitmap = ImageDecoder.decodeBitmap(source)
                val result = mapOf(
                    "width" to bitmap.width,
                    "height" to bitmap.height
                )
                bitmap.recycle()
                result
            } else {
                null
            }
        } catch (e: Exception) {
            android.util.Log.e("SlimPic", "HEIC metadata extraction failed", e)
            null
        }
    }

    private fun convertHeicToJpeg(inputPath: String, outputPath: String, quality: Int): Boolean {
        // 입력 파일 검증
        if (!isValidImageFile(inputPath)) {
            android.util.Log.e("SlimPic", "Invalid input file rejected")
            return false
        }
        
        // 출력 경로 검증
        val outputFile = File(outputPath)
        val outputExtension = outputFile.extension.lowercase()
        if (outputExtension != "jpg" && outputExtension != "jpeg") {
            android.util.Log.e("SlimPic", "Invalid output format: $outputExtension")
            return false
        }
        
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val source = ImageDecoder.createSource(File(inputPath))
                val bitmap = ImageDecoder.decodeBitmap(source)
                
                // 출력 디렉토리 생성 및 검증
                outputFile.parentFile?.let { parent ->
                    if (!parent.exists() && !parent.mkdirs()) {
                        android.util.Log.e("SlimPic", "Failed to create output directory")
                        return false
                    }
                }
                
                FileOutputStream(outputFile).use { outputStream ->
                    bitmap.compress(Bitmap.CompressFormat.JPEG, quality, outputStream)
                }
                bitmap.recycle()
                
                true
            } else {
                false
            }
        } catch (e: Exception) {
            android.util.Log.e("SlimPic", "HEIC conversion failed", e)
            false
        }
    }
}
