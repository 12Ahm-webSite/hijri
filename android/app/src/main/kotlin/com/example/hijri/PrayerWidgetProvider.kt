package com.example.hijri

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class PrayerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget_layout)
            
            // جلب القيم المرسلة من فلاتر
            val locationName = widgetData.getString("location_name_key", "جاري التحديد...")
            val hijriDate = widgetData.getString("prayer_hijri_date_key", "")
            val nextName = widgetData.getString("prayer_next_name_key", "--")
            val nextTime = widgetData.getString("prayer_next_time_key", "--:--")
            
            val fajr = widgetData.getString("prayer_fajr_key", "00:00")
            val dhuhr = widgetData.getString("prayer_dhuhr_key", "00:00")
            val asr = widgetData.getString("prayer_asr_key", "00:00")
            val maghrib = widgetData.getString("prayer_maghrib_key", "00:00")
            val isha = widgetData.getString("prayer_isha_key", "00:00")
            
            views.setTextViewText(R.id.widget_prayer_location, locationName)
            views.setTextViewText(R.id.widget_prayer_hijri_date, hijriDate)
            views.setTextViewText(R.id.widget_prayer_next_name, nextName)
            views.setTextViewText(R.id.widget_prayer_next_time, nextTime)
            
            views.setTextViewText(R.id.widget_prayer_fajr, fajr)
            views.setTextViewText(R.id.widget_prayer_dhuhr, dhuhr)
            views.setTextViewText(R.id.widget_prayer_asr, asr)
            views.setTextViewText(R.id.widget_prayer_maghrib, maghrib)
            views.setTextViewText(R.id.widget_prayer_isha, isha)
            
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
