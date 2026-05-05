package com.amirsotoudehnia.remindi

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "alarm_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->

               if (call.method == "scheduleAlarm") {


                    val timeMillis = call.argument<Long>("timeMillis")
                    val audioPath = call.argument<String>("audioPath")
                    val title = call.argument<String>("title") ?: "Reminder"
                    val repeat = call.argument<String>("repeat") ?: "none"

                    if (timeMillis == null || audioPath.isNullOrEmpty()) {
                        result.error("ARG_ERROR", "Missing arguments", null)
                        return@setMethodCallHandler
                    }

                    scheduleAlarm(timeMillis, audioPath, title, repeat)
                    result.success(null)

                } else {
                    result.notImplemented()
                }
            }
    }

    private fun scheduleAlarm(timeMillis: Long, audioPath: String, title: String, repeat: String) {
        val context = applicationContext
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("audioPath", audioPath)
            putExtra("title", title)
            putExtra("repeat", repeat)
        }
        
        val requestId = (System.currentTimeMillis() % Int.MAX_VALUE).toInt()
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
                    PendingIntent.FLAG_IMMUTABLE else 0

        val pendingIntent = PendingIntent.getBroadcast(context, requestId, intent, flags)

        when (repeat) {
            "daily" ->
                alarmManager.setRepeating(
                    AlarmManager.RTC_WAKEUP,
                    timeMillis,
                    AlarmManager.INTERVAL_DAY,
                    pendingIntent
                )

            "weekly" ->
                alarmManager.setRepeating(
                    AlarmManager.RTC_WAKEUP,
                    timeMillis,
                    AlarmManager.INTERVAL_DAY * 7,
                    pendingIntent
                )

            else ->alarmManager.setExactAndAllowWhileIdle(
    AlarmManager.RTC_WAKEUP,
    timeMillis,
    pendingIntent
)

        }
    }
}
