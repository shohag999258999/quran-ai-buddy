package com.quranbuddy.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * হোম-স্ক্রিন উইজেট (পরের নামাজের সময় + আজকের সবক) — কোনো
 * প্লাগইন ছাড়া, শুধু অ্যান্ড্রয়েডের নিজের AppWidget API দিয়ে।
 *
 * কেন প্লাগইন নয়: home_widget প্লাগইন (WorkManager + Glance) নতুন
 * Maven আর্টিফ্যাক্ট চায়, আর এই পরিবেশে egress প্রক্সি Gradle-এর
 * ডাউনলোডের সংযোগ রিসেট করে দেয় — বিল্ড ভেঙে যায়। তাই উইজেটের
 * লেখা Dart থেকে MethodChannel দিয়ে এই ফাইলের পছন্দের
 * SharedPreferences-এ লেখা হয়, আর এই Provider সেখান থেকে পড়ে।
 *
 * ব্যাকগ্রাউন্ডে তাজা করা (ধাপ ২ ব্যাচ ২): WidgetRefreshReceiver
 * (AlarmManager, ১৫ মিনিট পরপর) সংরক্ষিত পরের নামাজের সময় থেকে
 * বাকি সময় হিসাব করে কাউন্টডাউন তাজা করে — refreshCountdown()।
 * নামাজের সময় পেরিয়ে গেলে "সময় হয়েছে" দেখায়; পরের নামাজ
 * দেখতে অ্যাপ একবার খুলতে হয়।
 */
class PrayerWidgetProvider : android.appwidget.AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "prayer_widget"
        const val KEY_NEXT_PRAYER = "next_prayer"
        const val KEY_NEXT_TIME = "next_time"
        const val KEY_COUNTDOWN = "countdown"
        const val KEY_CITY = "city"
        const val KEY_SABAQ = "sabaq"
        const val KEY_NEXT_EPOCH = "next_prayer_epoch"

        /** সব উইজেট-ইনস্ট্যান্সের লেখা তাজা করা (MainActivity থেকেও ডাকা হয়)। */
        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, PrayerWidgetProvider::class.java),
            )
            ids.forEach { id -> updateAppWidget(context, manager, id) }
        }

        /** শুধু কাউন্টডাউনের লেখা তাজা করা (অ্যালার্ম থেকে ডাকা হয়)। */
        fun refreshCountdown(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val epoch = prefs.getLong(KEY_NEXT_EPOCH, 0L)
            if (epoch <= 0L) return
            val remaining = epoch - System.currentTimeMillis()
            // শুধু সময়টুকু সংরক্ষণ করা হয় ("০২:১৫:৩৩") — "বাকি:" উপসর্গ
            // updateAppWidget-এ যোগ হয়। সময় পেরিয়ে গেলে পুরো বার্তা।
            val text = if (remaining <= 0L) {
                "সময় হয়েছে — অ্যাপ খুলে তাজা করুন"
            } else {
                formatRemaining(remaining)
            }
            prefs.edit().putString(KEY_COUNTDOWN, text).apply()
            updateAllWidgets(context)
        }

        /** মিলিসেকেন্ড -> "০২:১৫:৩৩" (বাংলা সংখ্যা)। */
        fun formatRemaining(millis: Long): String {
            val totalSeconds = millis / 1000
            val hh = (totalSeconds / 3600).toString().padStart(2, '0')
            val mm = ((totalSeconds % 3600) / 60).toString().padStart(2, '0')
            val ss = (totalSeconds % 60).toString().padStart(2, '0')
            return toBnDigits("$hh:$mm:$ss")
        }

        fun toBnDigits(s: String): String {
            val bn = charArrayOf('০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯')
            val out = StringBuilder()
            for (c in s) {
                if (c in '0'..'9') out.append(bn[c - '0']) else out.append(c)
            }
            return out.toString()
        }

        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.prayer_widget).apply {
                val nextPrayer = prefs.getString(KEY_NEXT_PRAYER, null)
                val nextTime = prefs.getString(KEY_NEXT_TIME, null)
                val countdown = prefs.getString(KEY_COUNTDOWN, null)
                val city = prefs.getString(KEY_CITY, null)
                val sabaq = prefs.getString(KEY_SABAQ, null)
                if (nextPrayer != null) {
                    setTextViewText(R.id.widget_next_prayer, "পরের নামাজ: $nextPrayer")
                }
                if (nextTime != null) {
                    setTextViewText(R.id.widget_next_time, nextTime)
                }
                if (countdown != null) {
                    // Dart থেকে আসা কাউন্টডাউন শুধু সময় ("০২:১৫:৩৩") —
                    // এখানে "বাকি:" যোগ হয়। "সময় হয়েছে…" বার্তা
                    // হুবহু দেখানো হয়।
                    val text = if (countdown.startsWith("সময় হয়েছে")) {
                        countdown
                    } else {
                        "বাকি: $countdown"
                    }
                    setTextViewText(R.id.widget_countdown, text)
                }
                if (city != null) {
                    setTextViewText(R.id.widget_city, city)
                }
                if (sabaq != null) {
                    setTextViewText(R.id.widget_sabaq, sabaq)
                }
                // উইজেটে ট্যাপ করলে অ্যাপ খুলবে।
                val intent = Intent(context, MainActivity::class.java)
                val pendingIntent = android.app.PendingIntent.getActivity(
                    context,
                    0,
                    intent,
                    android.app.PendingIntent.FLAG_UPDATE_CURRENT or
                        android.app.PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        appWidgetIds.forEach { id ->
            updateAppWidget(context, appWidgetManager, id)
        }
    }
}
