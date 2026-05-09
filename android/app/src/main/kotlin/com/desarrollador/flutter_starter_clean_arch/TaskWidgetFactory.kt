package com.desarrollador.flutter_starter_clean_arch

import android.content.Context
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray
import org.json.JSONException

class TaskWidgetFactory(
    private val context: Context,
    private val tasksJson: String,
) : RemoteViewsService.RemoteViewsFactory {

    private val taskTitles = mutableListOf<String>()

    override fun onCreate() {
        parseTasksJson()
    }

    override fun onDataSetChanged() {
        parseTasksJson()
    }

    override fun onDestroy() {
        taskTitles.clear()
    }

    override fun getCount(): Int = taskTitles.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.task_widget_item)
        if (position < taskTitles.size) {
            views.setTextViewText(R.id.widget_item_title, taskTitles[position])
        }
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = VIEW_TYPE_COUNT

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = true

    private fun parseTasksJson() {
        taskTitles.clear()
        if (tasksJson.isBlank()) return

        try {
            val jsonArray = JSONArray(tasksJson)
            for (i in 0 until jsonArray.length()) {
                val item = jsonArray.getJSONObject(i)
                val isCompleted = item.optBoolean(KEY_COMPLETED, false)
                if (!isCompleted) {
                    val title = item.optString(KEY_TITLE, "")
                    if (title.isNotBlank()) taskTitles.add(title)
                }
            }
        } catch (_: JSONException) {
            // JSON malformado — lista queda vacía
        }
    }

    companion object {
        private const val KEY_TITLE = "title"
        private const val KEY_COMPLETED = "completed"
        private const val VIEW_TYPE_COUNT = 1
    }
}
