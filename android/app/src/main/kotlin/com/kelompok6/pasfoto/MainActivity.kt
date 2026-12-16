package com.kelompok6.pasfoto

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    companion object {
        private const val GALLERY_CHANNEL = "com.kelompok6.pasfoto/gallery"
        private const val STORAGE_PERMISSION_CODE = 4201
    }

    private var pendingArgs: Triple<String, String, String>? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, GALLERY_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "saveJpgToGallery") {
                    val filePath = call.argument<String>("filePath")
                    val fileName = call.argument<String>("fileName")
                    val albumName = call.argument<String>("albumName") ?: "Pas Foto"

                    if (filePath.isNullOrBlank() || fileName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Path atau nama file kosong.", null)
                        return@setMethodCallHandler
                    }

                    handleSaveToGallery(filePath, fileName, albumName, result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun handleSaveToGallery(
        filePath: String,
        fileName: String,
        albumName: String,
        result: MethodChannel.Result
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.WRITE_EXTERNAL_STORAGE
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                pendingArgs = Triple(filePath, fileName, albumName)
                pendingResult = result
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                    STORAGE_PERMISSION_CODE
                )
                return
            }
        }
        performSave(filePath, fileName, albumName, result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == STORAGE_PERMISSION_CODE && pendingResult != null) {
            val res = pendingResult!!
            val args = pendingArgs
            pendingResult = null
            pendingArgs = null
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED && args != null) {
                performSave(args.first, args.second, args.third, res)
            } else {
                res.error(
                    "PERMISSION_DENIED",
                    "Izin penyimpanan ditolak. Foto tidak dapat disimpan ke folder Galeri.",
                    null
                )
            }
        }
    }

    private fun performSave(
        filePath: String,
        fileName: String,
        albumName: String,
        result: MethodChannel.Result
    ) {
        val sourceFile = File(filePath)
        if (!sourceFile.exists() || sourceFile.length() == 0L) {
            result.error("FILE_MISSING", "File JPG sumber tidak ditemukan.", null)
            return
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val relativePath = "${Environment.DIRECTORY_PICTURES}/$albumName"
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
                    put(MediaStore.Images.Media.RELATIVE_PATH, relativePath)
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }

                val resolver = contentResolver
                val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                    ?: throw IOException("Gagal membuat entri MediaStore.")

                try {
                    resolver.openOutputStream(uri)?.use { out ->
                        sourceFile.inputStream().use { input ->
                            input.copyTo(out)
                        }
                    } ?: throw IOException("Gagal membuka OutputStream MediaStore.")

                    val completeValues = ContentValues().apply {
                        put(MediaStore.Images.Media.IS_PENDING, 0)
                    }
                    resolver.update(uri, completeValues, null, null)

                    result.success(
                        mapOf(
                            "uri" to uri.toString(),
                            "displayPath" to "$relativePath/$fileName"
                        )
                    )
                } catch (e: Exception) {
                    resolver.delete(uri, null, null)
                    throw e
                }
            } else {
                @Suppress("DEPRECATION")
                val picturesDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
                val albumDir = File(picturesDir, albumName)
                if (!albumDir.exists() && !albumDir.mkdirs()) {
                    throw IOException("Gagal membuat folder ${albumDir.absolutePath}")
                }
                val targetFile = File(albumDir, fileName)
                sourceFile.copyTo(targetFile, overwrite = true)
                MediaScannerConnection.scanFile(
                    this,
                    arrayOf(targetFile.absolutePath),
                    arrayOf("image/jpeg"),
                    null
                )
                result.success(
                    mapOf(
                        "uri" to targetFile.toURI().toString(),
                        "displayPath" to "Pictures/$albumName/$fileName"
                    )
                )
            }
        } catch (e: Exception) {
            result.error("SAVE_FAILED", e.message ?: "Gagal menyimpan ke Galeri HP.", null)
        }
    }
}
