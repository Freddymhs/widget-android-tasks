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

        // Datos guardados por home_widget desde Flutter
        val widgetData = HomeWidgetPlugin.getData(context)
        val tasksJson = widgetData.getString(WIDGET_DATA_KEY, null)

        if (tasksJson.isNullOrEmpty()) {
            views.setTextViewText(R.id.widget_title, TITLE_LOADING)
        } else {
            views.setTextViewText(R.id.widget_title, TITLE_TASKS)

            // Configurar el RemoteViewsService para el ListView
            val serviceIntent = Intent(context, TaskWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                putExtra(EXTRA_TASKS_JSON, tasksJson)
            }

            views.setRemoteAdapter(R.id.widget_list, serviceIntent)
            views.setEmptyView(R.id.widget_list, R.id.widget_title)
        }

        // Tap en el widget abre la app
        val launchIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)
        if (launchIntent != null) {
            val pendingIntent = PendingIntent.getActivity(
                context,
                REQUEST_CODE_LAUNCH,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_title, pendingIntent)
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    companion object {
        const val WIDGET_DATA_KEY = "tasks_data"
        const val EXTRA_TASKS_JSON = "tasks_json"
        private const val TITLE_TASKS = "Tareas"
        private const val TITLE_LOADING = "Cargando tareas..."
        private const val REQUEST_CODE_LAUNCH = 0
    }
}
