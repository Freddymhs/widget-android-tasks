package com.desarrollador.flutter_starter_clean_arch

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class TaskWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        val views = RemoteViews(context.packageName, R.layout.task_widget)

        val widgetData = HomeWidgetPlugin.getData(context)
        val tasksJson = widgetData.getString(WIDGET_DATA_KEY, null)

        if (tasksJson.isNullOrEmpty()) {
            views.setTextViewText(R.id.widget_title, TITLE_LOADING)
        } else {
            views.setTextViewText(R.id.widget_title, TITLE_TASKS)

            val serviceIntent = Intent(context, TaskWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                putExtra(EXTRA_TASKS_JSON, tasksJson)
            }
            views.setRemoteAdapter(R.id.widget_list, serviceIntent)
            views.setEmptyView(R.id.widget_list, R.id.widget_title)

            // Template: pasa por el receiver para abrir el link + programar refresh
            val openTemplate = Intent(context, TaskRefreshReceiver::class.java).apply {
                action = TaskRefreshReceiver.ACTION_OPEN_TASK
            }
            val openPendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE_ITEM,
                openTemplate,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
            )
            views.setPendingIntentTemplate(R.id.widget_list, openPendingIntent)
        }

        // Tap en título → refresh inmediato
        val refreshIntent = Intent(context, TaskRefreshReceiver::class.java).apply {
            action = TaskRefreshReceiver.ACTION_REFRESH
        }
        val refreshPendingIntent = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE_REFRESH,
            refreshIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_title, refreshPendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    companion object {
        const val WIDGET_DATA_KEY = "tasks_data"
        const val EXTRA_TASKS_JSON = "tasks_json"
        private const val TITLE_TASKS = "Tareas"
        private const val TITLE_LOADING = "Cargando tareas..."
        private const val REQUEST_CODE_ITEM = 1
        private const val REQUEST_CODE_REFRESH = 2
    }
}
