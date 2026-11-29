package com.kaungsatthein.takoplay

import android.content.Intent
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "yuuzpime/update").setMethodCallHandler { call, result ->
            if (call.method != "install") { result.notImplemented(); return@setMethodCallHandler }
            val path = call.argument<String>("path")
            val expected = call.argument<String>("sha256")
            if (path == null || expected == null || !Regex("^[a-f0-9]{64}$").matches(expected)) {
                result.error("INVALID", "Metadata update tidak valid.", null)
                return@setMethodCallHandler
            }
            Thread {
                try {
                    val root = File(cacheDir, "yuuz_updates").canonicalFile
                    val apk = File(path).canonicalFile
                    require(apk.parentFile == root && apk.isFile && apk.extension == "apk")
                    val digest = MessageDigest.getInstance("SHA-256")
                    apk.inputStream().use { input ->
                        val buffer = ByteArray(65536)
                        while (true) {
                            val count = input.read(buffer)
                            if (count < 0) break
                            digest.update(buffer, 0, count)
                        }
                    }
                    val actual = digest.digest().joinToString("") { "%02x".format(it.toInt() and 255) }
                    require(actual == expected) { "Checksum APK tidak sesuai." }
                    val info = packageManager.getPackageArchiveInfo(apk.path, 0)
                    require(info?.packageName == packageName) { "Paket APK tidak sesuai." }
                    runOnUiThread {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
                                result.error("PERMISSION", "Instalasi pembaruan belum diizinkan Android.", null)
                            } else {
                                val uri = FileProvider.getUriForFile(this, packageName + ".updates", apk)
                                startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
                                result.success(true)
                            }
                        } catch (e: Exception) { result.error("INSTALL", "Pemasang Android tidak dapat dibuka.", null) }
                    }
                } catch (e: Exception) {
                    runOnUiThread { result.error("VERIFY", e.message ?: "Verifikasi APK gagal.", null) }
                }
            }.start()
        }
    }
}