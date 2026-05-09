package com.desarrollador.flutter_starter_clean_arch

import android.content.Context
import android.graphics.Color
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray
import org.json.JSONException

class TaskWidgetFactory(
    private val context: Context,
    private val tasksJson: String,
) : RemoteViewsService.RemoteViewsFactory {

    private data class TaskItem(val title: String, val source: String)

    private val tasks = mutableListOf<TaskItem>()

    override fun onCreate() { parseTasksJson() }
    override fun onDataSetChanged() { parseTasksJson() }
    override fun onDestroy() { tasks.clear() }
    override fun getCount(): Int = tasks.size
    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 1
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.task_widget_item)
        if (position < tasks.size) {
            val task = tasks[position]
            views.setTextViewText(R.id.widget_item_title, task.title)
            views.setTextColor(R.id.widget_item_title, sourceColor(task.source))
        }
        return views
    }

    private fun sourceColor(source: String): Int = when (source) {
        "todoist"   -> Color.parseColor("#FF6B6B")  // rojo suave
        "reminders" -> Color.parseColor("#74B9FF")  // azul suave
        else        -> Color.WHITE
    }

    private fun parseTasksJson() {
        tasks.clear()
        if (tasksJson.isBlank()) return
        try {
            val array = JSONArray(tasksJson)
            for (i in 0 until array.length()) {
                val item = array.getJSONObject(i)
                if (!item.optBoolean("completed", false)) {
                    val title = item.optString("title", "")
                    val source = item.optString("source", "")
                    if (title.isNotBlank()) tasks.add(TaskItem(title, source))
                }
            }
        } catch (_: JSONException) {}
    }
}
