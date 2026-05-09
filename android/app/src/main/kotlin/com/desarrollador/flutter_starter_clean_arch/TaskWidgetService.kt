package com.desarrollador.flutter_starter_clean_arch

import android.content.Intent
import android.widget.RemoteViewsService

class TaskWidgetService : RemoteViewsService() {

    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        val tasksJson = intent.getStringExtra(TaskWidgetProvider.EXTRA_TASKS_JSON) ?: ""
        return TaskWidgetFactory(applicationContext, tasksJson)
    }
}
