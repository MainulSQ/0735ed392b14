package com.example.flutter_app
import kotlin.math.roundToInt
import android.app.ActivityManager
import android.content.Context
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class MainActivity : FlutterActivity() {
  private val channelName = "device_vitals"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
      .setMethodCallHandler { call, result ->
        if (call.method == "getVitals") {
          try {
            result.success(buildVitalsPayload())
          } catch (exception: Exception) {
            result.error("UNAVAILABLE", exception.message, null)
          }
        } else {
          result.notImplemented()
        }
      }
  }

  private fun buildVitalsPayload(): Map<String, Any> {
    val deviceId = Settings.Secure.getString(
      applicationContext.contentResolver,
      Settings.Secure.ANDROID_ID
    ) ?: ""
    if (deviceId.isBlank()) {
      throw IllegalStateException("Device ID unavailable")
    }

    val batteryManager =
      applicationContext.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
    var batteryLevel =
      batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    batteryLevel = batteryLevel.coerceIn(0, 100)

    val powerManager =
      applicationContext.getSystemService(Context.POWER_SERVICE) as PowerManager
    val thermalValue = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      when (powerManager.currentThermalStatus) {
        PowerManager.THERMAL_STATUS_NONE -> 0
        PowerManager.THERMAL_STATUS_LIGHT -> 1
        PowerManager.THERMAL_STATUS_MODERATE -> 2
        PowerManager.THERMAL_STATUS_SEVERE -> 3
        PowerManager.THERMAL_STATUS_CRITICAL -> 3
        PowerManager.THERMAL_STATUS_EMERGENCY -> 3
        PowerManager.THERMAL_STATUS_SHUTDOWN -> 3
        else -> 3
      }
    } else {
      // API < 29 does not support thermal status; safe fallback.
      0
    }

    val activityManager =
      applicationContext.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
    val memoryInfo = ActivityManager.MemoryInfo()
    activityManager.getMemoryInfo(memoryInfo)
    val totalMem = memoryInfo.totalMem.toDouble()
    val availMem = memoryInfo.availMem.toDouble()
    val usedPercent = if (totalMem > 0) {
      ((totalMem - availMem) / totalMem) * 100.0
    } else {
      0.0
    }
    val memoryUsage = usedPercent.coerceIn(0.0, 100.0).roundToInt()

    val timestamp = isoTimestamp()

    return mapOf(
      "device_id" to deviceId,
      "thermal_value" to thermalValue,
      "battery_level" to batteryLevel,
      "memory_usage" to memoryUsage,
      "timestamp" to timestamp,
    )
  }

  private fun isoTimestamp(): String {
    val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
    formatter.timeZone = TimeZone.getTimeZone("UTC")
    return formatter.format(Date())
  }
}
