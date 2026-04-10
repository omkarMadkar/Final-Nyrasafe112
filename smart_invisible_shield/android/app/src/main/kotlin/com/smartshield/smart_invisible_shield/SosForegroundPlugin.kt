package com.smartshield.smart_invisible_shield

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * SosForegroundPlugin
 * 
 * This plugin is automatically registered with EVERY FlutterEngine initialized in the app,
 * including the background service engine. This allows the background isolate to call
 * native code directly to bring the app to the foreground.
 */
class SosForegroundPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "com.smartshield/sos")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "bringToForeground") {
            try {
                val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
                if (intent != null) {
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or 
                                   Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or 
                                   Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    context.startActivity(intent)
                    result.success(true)
                } else {
                    result.error("FAILED", "Could not find launch intent for package", null)
                }
            } catch (e: Exception) {
                result.error("ERROR", "Failed to launch app: ${e.message}", null)
            }
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
