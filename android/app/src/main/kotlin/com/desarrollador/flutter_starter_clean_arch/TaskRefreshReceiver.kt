package com.desarrollador.flutter_starter_clean_arch

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject
import java.net.URL

class TaskRefreshReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_OPEN_TASK -> handleOpenTask(context, intent)
            ACTION_REFRESH   -> handleRefresh(context)
        }
    }

    // Abre el link Y programa refresh en 2 min (timer se reinicia si ya había uno)
    private fun handleOpenTask(context: Context, intent: Intent) {
        val url = intent.getStringExtra(EXTRA_URL) ?: return

        context.startActivity(
            Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
        )

        scheduleRefresh(context)
    }

    // Fetch desde la API + actualiza el widget
    private fun handleRefresh(context: Context) {
        val pendingResult = goAsync()
        Thread {
            try {
                val json = URL(TASKS_URL).openConnection().apply {
                    connectTimeout = 8_000
                    readTimeout = 8_000
                }.getInputStream().bufferedReader().readText()

                val all = JSONArray(json)
                val pending = JSONArray()
                for (i in 0 until all.length()) {
                    val t = all.getJSONObject(i)
                    if (!t.optBoolean("completed", false)) {
                        pending.put(JSONObject().apply {
                            put("id", t.optString("id"))
                            put("title", t.optString("title"))
                            put("source", t.optString("source"))
                            put("completed", false)
                        })
                    }
                }

                context.getSharedPreferences(context.packageName, Context.MODE_PRIVATE)
                    .edit()
                    .putString(WIDGET_DATA_KEY, pending.toString())
                    .apply()

                val mgr = AppWidgetManager.getInstance(context)
                val ids = mgr.getAppWidgetIds(ComponentName(context, TaskWidgetProvider::class.java))
                context.sendBroadcast(Intent(context, TaskWidgetProvider::class.java).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                })
            } catch (_: Exception) {
            } finally {
                pendingResult.finish()
            }
        }.start()
    }

    companion object {
        const val ACTION_OPEN_TASK = "com.desarrollador.flutter_starter_clean_arch.OPEN_TASK"
        const val ACTION_REFRESH   = "com.desarrollador.flutter_starter_clean_arch.WIDGET_REFRESH"
        const val EXTRA_URL        = "task_url"
        private const val TASKS_URL       = "https://tasks.fmarcos.dev/api/v1/tasks"
        private const val WIDGET_DATA_KEY = "tasks_data"
        private const val REQUEST_SCHEDULED = 99

        // Programa (o reinicia) el alarm de 2 min
        fun scheduleRefresh(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = PendingIntent.getBroadcast(
                context,
                REQUEST_SCHEDULED,
                Intent(context, TaskRefreshReceiver::class.java).apply { action = ACTION_REFRESH },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            // cancel() + set() = reset del timer si ya existía
            alarmManager.cancel(pending)
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                System.currentTimeMillis() + 2 * 60 * 1000L,
                pending,
            )
        }
    }
}
