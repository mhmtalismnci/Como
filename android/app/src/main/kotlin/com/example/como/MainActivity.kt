package com.example.como

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.annotation.NonNull
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.como/notch_animator"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkOverlayPermission" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "requestOverlayPermission" -> {
                    if (!Settings.canDrawOverlays(this)) {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        )
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(false)
                    } else {
                        result.success(true)
                    }
                }
                "startNotchService" -> {
                    if (Settings.canDrawOverlays(this)) {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            if (ContextCompat.checkSelfPermission(
                                    this,
                                    Manifest.permission.POST_NOTIFICATIONS
                                ) != PackageManager.PERMISSION_GRANTED
                            ) {
                                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 101)
                            }
                        }
                        
                        val intent = Intent(this, NotchOverlayService::class.java)
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "stopNotchService" -> {
                    val intent = Intent(this, NotchOverlayService::class.java)
                    val stopped = stopService(intent)
                    result.success(stopped)
                }
                "getAnimationsList" -> {
                    try {
                        val files = assets.list("ogeler")?.filter { it.endsWith(".json") } ?: emptyList()
                        result.success(files)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "getAnimationContent" -> {
                    val filename = call.argument<String>("name")
                    if (filename != null) {
                        try {
                            val path = if (filename == "notch_anim.json") "notch_anim.json" else "ogeler/$filename"
                            val content = assets.open(path).bufferedReader().use { it.readText() }
                            result.success(content)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    } else {
                        result.error("BAD_ARGS", "Missing name argument", null)
                    }
                }
                "setSelectedAnimation" -> {
                    val name = call.argument<String>("name")
                    val prefs = getSharedPreferences("como_prefs", Context.MODE_PRIVATE)
                    prefs.edit().putString("selected_animation", name).apply()
                    
                    // Notify service if running
                    val intent = Intent(this, NotchOverlayService::class.java).apply {
                        action = "UPDATE_ANIMATION"
                        putExtra("name", name)
                    }
                    if (Settings.canDrawOverlays(this)) {
                        try {
                            startService(intent)
                        } catch (e: Exception) {
                            // Ignored if service is not running or other errors
                        }
                    }
                    result.success(true)
                }
                "getSelectedAnimation" -> {
                    val prefs = getSharedPreferences("como_prefs", Context.MODE_PRIVATE)
                    val selected = prefs.getString("selected_animation", "notch_anim.json")
                    result.success(selected)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}

