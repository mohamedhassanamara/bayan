package app.bayan.bayan

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.SystemClock
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequest
import androidx.work.WorkManager
import dev.fluttercommunity.workmanager.BackgroundWorker
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import org.json.JSONObject

private fun read(data: SharedPreferences): JSONObject? = data.getString("bayan", null)?.let { runCatching { JSONObject(it) }.getOrNull() }

/** Normal digits in both languages. */
private fun clock(context: Context, at: Long, zone: String, arabic: Boolean): String {
    val tz = TimeZone.getTimeZone(zone)
    val time = SimpleDateFormat(if (DateFormat.is24HourFormat(context)) "HH:mm" else "h:mm", Locale.US).apply { timeZone = tz }.format(Date(at))
    if (DateFormat.is24HourFormat(context)) return time
    val am = SimpleDateFormat("a", Locale.US).apply { timeZone = tz }.format(Date(at)).uppercase(Locale.US) == "AM"
    return "$time ${if (arabic) (if (am) "ص" else "م") else (if (am) "AM" else "PM")}"
}

class PrayerWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val j = read(widgetData)
        val now = System.currentTimeMillis()
        val all = j?.optJSONArray("prayers")
        val next = (0 until (all?.length() ?: 0)).map { all!!.getJSONObject(it) }.firstOrNull { it.getLong("t") > now }
        for (id in appWidgetIds) {
            val v = RemoteViews(context.packageName, R.layout.widget_prayer)
            val ar = j?.optBoolean("ar") ?: (Locale.getDefault().language == "ar")
            v.setInt(R.id.root, "setLayoutDirection", if (ar) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
            if (j == null || next == null) {
                v.setTextViewText(R.id.name, j?.getJSONObject("l")?.getString("none") ?: context.getString(R.string.widget_none))
                v.setViewVisibility(R.id.time, View.GONE)
                v.setViewVisibility(R.id.left, View.GONE)
                v.setTextViewText(R.id.label, "")
            } else {
                val at = next.getLong("t")
                v.setTextViewText(R.id.label, j.getJSONObject("l").getString("next"))
                v.setTextViewText(R.id.name, next.getString("n"))
                v.setTextViewText(R.id.time, clock(context, at, j.getString("zone"), ar))
                v.setViewVisibility(R.id.time, View.VISIBLE)
                v.setViewVisibility(R.id.left, View.VISIBLE)
                v.setChronometer(R.id.left, SystemClock.elapsedRealtime() + (at - now), null, true)
                v.setChronometerCountDown(R.id.left, true)
            }
            val path = if (next == null) "/prayer/place" else "/prayer"
            v.setOnClickPendingIntent(R.id.root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("bayan://open$path?homeWidget")))
            appWidgetManager.updateAppWidget(id, v)
        }
    }
}

class GoalWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val j = read(widgetData)
        for (id in appWidgetIds) {
            val v = RemoteViews(context.packageName, R.layout.widget_goal)
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val total = j?.optInt("total", 1) ?: 1
            val done = if (j != null && j.optString("day") == today) j.optInt("done") else 0
            val l = j?.getJSONObject("l")
            val ar = j?.optBoolean("ar") ?: (Locale.getDefault().language == "ar")
            v.setInt(R.id.root, "setLayoutDirection", if (ar) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
            v.setTextViewText(R.id.label, l?.getString("goal") ?: context.getString(R.string.widget_goal))
            v.setTextViewText(R.id.count, l?.getString("of")?.replace("{n}", "$done")?.replace("{m}", "$total") ?: "0 / $total")
            v.setTextViewText(R.id.next, if (l != null && done >= total) l.getString("done") else j?.optString("next") ?: "")
            v.setProgressBar(R.id.bar, total * 100, minOf(done, total) * 100, false)
            v.setOnClickPendingIntent(R.id.root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("bayan://open/home?homeWidget")))
            appWidgetManager.updateAppWidget(id, v)
        }
    }
}

/** A new time zone or clock moves every reminder, so plan again at once. */
class ZoneReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_TIMEZONE_CHANGED && intent.action != Intent.ACTION_TIME_CHANGED) return
        val task = "app.bayan.bayan.refresh"
        val work = OneTimeWorkRequest.Builder(BackgroundWorker::class.java).setInputData(Data.Builder().putString(BackgroundWorker.DART_TASK_KEY, task).build()).build()
        WorkManager.getInstance(context).enqueueUniqueWork("zone", ExistingWorkPolicy.REPLACE, work)
    }
}
