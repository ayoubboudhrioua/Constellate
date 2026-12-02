package tn.supcom.constellate

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The home-screen widget « À revoir en priorité ».
 *
 * It only draws texts that the Flutter app saved (see
 * lib/features/home_widget/): the most urgent concept, its course, how many are
 * due. A tap anywhere opens the app on the review session (constellate://review).
 */
class PriorityWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val openReview = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("constellate://review"),
        )
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.priority_widget).apply {
                // Before the app has run once, the widget invites to open it.
                setTextViewText(R.id.widget_title, widgetData.getString("title", null) ?: "Constellate")
                setTextViewText(
                    R.id.widget_subtitle,
                    widgetData.getString("subtitle", null) ?: "Ouvre l'app pour voir quoi revoir.",
                )
                setTextViewText(R.id.widget_count, widgetData.getString("count", null) ?: "")
                setTextViewText(R.id.widget_button, widgetData.getString("button", null) ?: "Ouvrir")
                setOnClickPendingIntent(R.id.widget_root, openReview)
                setOnClickPendingIntent(R.id.widget_button, openReview)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
