package com.bhumijo.facilityapp

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
  private val channel = "com.bhumijo.facilityapp/app_update"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "installApk" -> {
            val filePath = call.argument<String>("filePath")
            if (filePath != null) {
              installApk(filePath)
              result.success(true)
            } else {
              result.error("INVALID_ARGS", "filePath is null", null)
            }
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun installApk(filePath: String) {
    try {
      val apkFile = File(filePath)
      if (!apkFile.exists()) {
        return
      }

      val intent = Intent(Intent.ACTION_INSTALL_PACKAGE).apply {
        val apkUri = FileProvider.getUriForFile(
          this@MainActivity,
          "com.bhumijo.facilityapp.fileprovider",
          apkFile
        )
        setDataAndType(apkUri, "application/vnd.android.package-archive")
        flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK
      }
      startActivity(intent)
    } catch (e: Exception) {
      e.printStackTrace()
    }
  }
}
