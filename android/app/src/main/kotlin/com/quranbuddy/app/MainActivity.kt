package com.quranbuddy.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * উইজেটের কাউন্টডাউন ব্যাকগ্রাউন্ডে তাজা করার রিসিভার।
 *
 * কেন AlarmManager (WorkManager নয়): WorkManager-এর জন্য
 * androidx.work:work-runtime আর্টিফ্যাক্ট ও তার নির্ভরতাগুলো
 * (room, sqlite ইত্যাদি) এই বিল্ড পরিবেশের ক্যাশে নেই — আনতে গেলে
 * বিল্ড ভেঙে যাওয়ার ঝুঁকি। AlarmManager অ্যান্ড্রয়েডের নিজের
 * API — কোনো নতুন আর্টিফ্যাক্ট লাগে না।
 *
 * কাজ: MainActivity উইজেট আপডেটের সময় ১৫ মিনিট পরপর অ্যালার্ম
 * বসায়। অ্যালার্ম বাজলে এই রিসিভার সংরক্ষিত পরের নামাজের সময়
 * (epoch millis) থেকে বাকি সময় হিসাব করে উইজেটের কাউন্টডাউন
 * তাজা করে। ফোন রিস্টার্ট হলে BOOT_COMPLETED-এ অ্যালার্ম আবার
 * বসানো হয়। নামাজের সময় পেরিয়ে গেলে "সময় হয়েছে" দেখায় —
 * পরের নামাজ দেখতে অ্যাপ একবার খুলতে হয়।
 */
class WidgetRefreshReceiver : BroadcastReceiver() {

    companion object {
        const val ACTION_REFRESH = "com.quranbuddy.app.WIDGET_REFRESH"
        const val REQUEST_CODE = 9001
        private const val INTERVAL_MILLIS = 15 * 60 * 1000L

        fun schedule(context: Context) {
            val manager =
                context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, WidgetRefreshReceiver::class.java).apply {
                action = ACTION_REFRESH
            }
            val pending = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            manager.setInexactRepeating(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                SystemClock.elapsedRealtime() + INTERVAL_MILLIS,
                INTERVAL_MILLIS,
                pending,
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            schedule(context)
            return
        }
        PrayerWidgetProvider.refreshCountdown(context)
    }
}

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // হোম-স্ক্রিন উইজেটের লেখা তাজা করা (কোনো প্লাগইন ছাড়া)।
        // Dart থেকে HomeWidgetService.update() এই চ্যানেল ডাকে।
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.quranbuddy.app/widget",
        ).setMethodCallHandler { call, result ->
            if (call.method == "updateWidget") {
                try {
                    val args = call.arguments as? Map<*, *>
                    val prefs = getSharedPreferences(
                        PrayerWidgetProvider.PREFS_NAME,
                        MODE_PRIVATE,
                    )
                    prefs.edit().apply {
                        putString(
                            PrayerWidgetProvider.KEY_NEXT_PRAYER,
                            args?.get("next_prayer") as? String,
                        )
                        putString(
                            PrayerWidgetProvider.KEY_NEXT_TIME,
                            args?.get("next_time") as? String,
                        )
                        putString(
                            PrayerWidgetProvider.KEY_COUNTDOWN,
                            args?.get("countdown") as? String,
                        )
                        putString(
                            PrayerWidgetProvider.KEY_CITY,
                            args?.get("city") as? String,
                        )
                        putString(
                            PrayerWidgetProvider.KEY_SABAQ,
                            args?.get("sabaq") as? String,
                        )
                        val epoch = args?.get("next_prayer_epoch")
                        if (epoch is Number) {
                            putLong(
                                PrayerWidgetProvider.KEY_NEXT_EPOCH,
                                epoch.toLong(),
                            )
                        }
                        apply()
                    }
                    PrayerWidgetProvider.updateAllWidgets(this)
                    // ব্যাকগ্রাউন্ডে কাউন্টডাউন তাজা করার অ্যালার্ম বসানো।
                    WidgetRefreshReceiver.schedule(this)
                    result.success(null)
                } catch (e: Exception) {
                    result.error("WIDGET_ERROR", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
