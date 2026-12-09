package com.smartshield.sos_native_bridge

import android.app.Activity
import android.app.Application
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.telephony.SmsManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Registers com.smartshield/sos and com.smartshield/sms with every FlutterEngine
 * initialized by the app, including FlutterBackgroundService's background engine.
 * Tracks UI activity lifecycle natively so the background isolate never gets stuck
 * with stale foreground state after the UI is swiped away or screen-locked.
 */
class SosNativeBridgePlugin : FlutterPlugin {
    private lateinit var sosChannel: MethodChannel
    private lateinit var smsChannel: MethodChannel
    private lateinit var context: Context

    companion object {
        private val callbacksRegistered = AtomicBoolean(false)
        private val resumedActivities: MutableSet<Int> = ConcurrentHashMap.newKeySet()

        private fun ensureLifecycleTracking(appContext: Context) {
            if (!callbacksRegistered.compareAndSet(false, true)) return
            val application = appContext.applicationContext as? Application ?: return
            application.registerActivityLifecycleCallbacks(object : Application.ActivityLifecycleCallbacks {
                override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
                override fun onActivityStarted(activity: Activity) {}
                override fun onActivityResumed(activity: Activity) {
                    resumedActivities.add(System.identityHashCode(activity))
                }
                override fun onActivityPaused(activity: Activity) {
                    resumedActivities.remove(System.identityHashCode(activity))
                }
                override fun onActivityStopped(activity: Activity) {
                    resumedActivities.remove(System.identityHashCode(activity))
                }
                override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
                override fun onActivityDestroyed(activity: Activity) {
                    resumedActivities.remove(System.identityHashCode(activity))
                }
            })
        }

        private fun isAppActivelyInForeground(context: Context): Boolean {
            if (resumedActivities.isEmpty()) return false
            val powerManager = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
            val isScreenOn = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT_WATCH) {
                powerManager?.isInteractive ?: true
            } else {
                @Suppress("DEPRECATION")
                powerManager?.isScreenOn ?: true
            }
            if (!isScreenOn) return false

            val keyguardManager = context.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
            val isLocked = keyguardManager?.isKeyguardLocked ?: false
            return !isLocked
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        ensureLifecycleTracking(context)

        sosChannel = MethodChannel(binding.binaryMessenger, "com.smartshield/sos")
        sosChannel.setMethodCallHandler { call, result ->
            handleSosCall(call, result)
        }

        smsChannel = MethodChannel(binding.binaryMessenger, "com.smartshield/sms")
        smsChannel.setMethodCallHandler { call, result ->
            handleSmsCall(call, result)
        }
    }

    private fun handleSosCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isAppInForeground" -> {
                result.success(isAppActivelyInForeground(context))
            }
            "bringToForeground" -> {
                try {
                    val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
                    if (intent != null) {
                        intent.addFlags(
                            Intent.FLAG_ACTIVITY_NEW_TASK or
                                Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                                Intent.FLAG_ACTIVITY_SINGLE_TOP
                        )
                        intent.putExtra("sos_triggered", true)
                        context.startActivity(intent)
                        result.success(true)
                    } else {
                        result.error("FAILED", "Could not find launch intent for package", null)
                    }
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to launch app: ${e.message}", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleSmsCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "sendSMS") {
            val phone: String? = call.argument("phone")
            val message: String? = call.argument("message")
            if (phone != null && message != null) {
                try {
                    val smsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        context.getSystemService(SmsManager::class.java)
                    } else {
                        @Suppress("DEPRECATION")
                        SmsManager.getDefault()
                    }
                    val parts = smsManager.divideMessage(message)
                    smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
                    result.success("SMS Sent")
                } catch (e: Exception) {
                    result.error("FAILED", "Failed to send SMS: ${e.message}", null)
                }
            } else {
                result.error("INVALID_ARGS", "Phone number or message is missing", null)
            }
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        sosChannel.setMethodCallHandler(null)
        smsChannel.setMethodCallHandler(null)
    }
}
