package com.wallet.wallet

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.content.Intent
import android.provider.Settings
import android.os.Build
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.net.Uri

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.wallet.wallet/notification_settings"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openNotificationSettings" -> {
                    try {
                        openNotificationSettings()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", "无法打开通知设置", e.message)
                    }
                }
                "checkNotificationPermission" -> {
                    try {
                        val isEnabled = isNotificationEnabled()
                        result.success(isEnabled)
                    } catch (e: Exception) {
                        result.error("ERROR", "无法检查通知权限状态", e.message)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    private fun openNotificationSettings() {
        val intent = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> {
                // Android 13+, 使用新的API直接打开应用通知设置
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                }
            }
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O -> {
                // Android 8.0+, 打开通知设置
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                }
            }
            else -> {
                // 旧版Android
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            }
        }
        
        // 确保新的Activity在当前任务中启动，而不是创建新任务
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }
    
    private fun isNotificationEnabled(): Boolean {
        return NotificationManagerCompat.from(this).areNotificationsEnabled()
    }
} 