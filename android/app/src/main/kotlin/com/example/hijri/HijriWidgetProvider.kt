package com.example.hijri // تأكد أن هذا السطر يطابق تماماً أول سطر في ملف MainActivity.kt لديك

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class HijriWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.hijri_widget_layout)
            
            // جلب النص المرسل من فلاتر
            val hijriDate = widgetData.getString("hijri_date_key", "افتح التطبيق للتحديث")
            
            views.setTextViewText(R.id.widget_hijri_text, hijriDate)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}