package com.example.athar

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.util.Base64
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray

abstract class BaseWidget(private val kind: String, private val title: String) : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        val p = HomeWidgetPlugin.getData(c)
        val list = JSONArray(p.getString("list_$kind", "[]"))
        val v = RemoteViews(c.packageName, R.layout.athar_widget)
        val name = p.getString("name", "") ?: ""
        v.setTextViewText(R.id.title, if (kind == "dua" && name.isNotEmpty()) name else title)
        v.setTextViewText(R.id.body,
            if (list.length() == 0) "افتح التطبيق أولاً"
            else list.getString(p.getInt("idx_$kind", 0) % list.length()))
        val photo = p.getString("photo", null)
        if (kind == "dua" && photo != null) {
            val b = Base64.decode(photo, Base64.DEFAULT)
            v.setImageViewBitmap(R.id.photo, BitmapFactory.decodeByteArray(b, 0, b.size))
            v.setViewVisibility(R.id.photo, View.VISIBLE)
        }
        val next = Intent(c, javaClass).setAction("NEXT")
        v.setOnClickPendingIntent(R.id.next, PendingIntent.getBroadcast(
            c, 0, next, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
        ids.forEach { m.updateAppWidget(it, v) }
    }

    override fun onReceive(c: Context, i: Intent) {
        super.onReceive(c, i)
        if (i.action != "NEXT") return
        val p = HomeWidgetPlugin.getData(c)
        p.edit().putInt("idx_$kind", p.getInt("idx_$kind", 0) + 1).commit()
        val m = AppWidgetManager.getInstance(c)
        onUpdate(c, m, m.getAppWidgetIds(ComponentName(c, javaClass)))
    }
}

class AyahWidget : BaseWidget("ayah", "آية")
class DhikrWidget : BaseWidget("dhikr", "ذكر")
class DuaWidget : BaseWidget("dua", "دعاء")
