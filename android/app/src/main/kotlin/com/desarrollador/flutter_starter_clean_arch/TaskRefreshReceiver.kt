package com.desarrollador.flutter_starter_clean_arch

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class TaskRefreshReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_OPEN_TASK) handleOpenTask(context, intent)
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

    companion object {
        const val ACTION_OPEN_TASK = "com.desarrollador.flutter_starter_clean_arch.OPEN_TASK"
        const val EXTRA_URL        = "task_url"
        private val REFRESH_URI    = Uri.parse("taskwidget://refresh")
        private const val REFRESH_DELAY_MS = 2 * 60 * 1000L

        // El refresh corre en Dart (widgetRefreshCallback → mismo sync que WorkManager):
        // ahí viven la API key y el archivo de prefs que lee el widget
        fun refreshPendingIntent(context: Context): PendingIntent =
            HomeWidgetBackgroundIntent.getBroadcast(context, REFRESH_URI)

        // Programa (o reinicia) el alarm de 2 min
        fun scheduleRefresh(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = refreshPendingIntent(context)
            // cancel() + set() = reset del timer si ya existía
            alarmManager.cancel(pending)
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                System.currentTimeMillis() + REFRESH_DELAY_MS,
                pending,
            )
        }
    }
}
