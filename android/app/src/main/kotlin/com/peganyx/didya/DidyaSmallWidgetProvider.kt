package com.peganyx.didya

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.*

/**
 * Small Widget Provider - Title + Live Countdown + CTA
 * Uses native Chronometer for second-by-second countdown
 */
class DidyaSmallWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSmallWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "didya_widget_prefs"
        private const val PAYLOAD_KEY = "widget_payload"
        private const val THEME_KEY = "widget_theme"

        fun updateSmallWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.widget_small)
            
            // Read payload and theme from SharedPreferences
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val payloadJson = prefs.getString(PAYLOAD_KEY, null)
            val themeIndex = prefs.getInt(THEME_KEY, 0) // Default: Didya Rose
            
            // Apply theme-based background (matches Flutter _themes order)
            val backgroundRes = when (themeIndex) {
                0 -> R.drawable.widget_bg_didya_rose   // Didya Rose ✨
                1 -> R.drawable.widget_bg_retro        // Retro
                2 -> R.drawable.widget_bg_y2k          // Y2K
                3 -> R.drawable.widget_bg_tet          // Tết
                4 -> R.drawable.widget_bg_valentine    // Valentine
                5 -> R.drawable.widget_bg_summer       // Mùa hè
                6 -> R.drawable.widget_bg_streak       // Streak Fire
                7 -> R.drawable.widget_bg_premium      // Premium Gold
                else -> R.drawable.widget_bg_didya_rose
            }
            views.setInt(R.id.widget_small_container, "setBackgroundResource", backgroundRes)
            
            // Apply theme-based CTA button background
            val ctaRes = when (themeIndex) {
                0 -> R.drawable.widget_cta_didya_rose
                1 -> R.drawable.widget_cta_retro
                2 -> R.drawable.widget_cta_y2k
                3 -> R.drawable.widget_cta_tet
                4 -> R.drawable.widget_cta_valentine
                5 -> R.drawable.widget_cta_summer
                6 -> R.drawable.widget_cta_streak
                7 -> R.drawable.widget_cta_premium
                else -> R.drawable.widget_cta_didya_rose
            }
            views.setInt(R.id.widget_cta, "setBackgroundResource", ctaRes)
            
            // Apply theme-based text colors
            val textColor = when (themeIndex) {
                0 -> 0xFFFFFFFF.toInt()  // Didya Rose – white
                1 -> 0xFF39FF14.toInt()  // Retro – neon green
                2 -> 0xFFEA80FC.toInt()  // Y2K – light purple
                3 -> 0xFFB71C1C.toInt()  // Tết – dark red
                4 -> 0xFFAD1457.toInt()  // Valentine – dark rose
                5 -> 0xFFE65100.toInt()  // Mùa hè – dark orange
                6 -> 0xFFFF6B35.toInt()  // Streak – warm orange
                7 -> 0xFFDAA520.toInt()  // Premium – gold
                else -> 0xFFFFFFFF.toInt()
            }
            views.setTextColor(R.id.widget_title, textColor)
            views.setTextColor(R.id.widget_countdown, textColor)
            views.setTextColor(R.id.widget_state_badge, textColor)
            
            if (payloadJson != null) {
                try {
                    val payload = JSONObject(payloadJson)
                    val state = payload.optString("state", "idle")
                    val title = payload.optString("title", "Hết task rồi!")
                    val deadline = payload.optString("deadline", null)
                    val taskCount = payload.optInt("taskCount", 0)
                    
                    // Update state badge
                    val (badgeText, badgeVisible) = when (state) {
                        "feedback" -> "✅ XONG" to true
                        "urgent" -> (if (taskCount > 1) "⚡ +${taskCount - 1} nữa" else "⚡ KHẨN") to true
                        "active" -> (if (taskCount > 1) "📋 +${taskCount - 1} task" else "") to (taskCount > 1)
                        else -> "" to false
                    }
                    views.setTextViewText(R.id.widget_state_badge, badgeText)
                    views.setViewVisibility(R.id.widget_state_badge, 
                        if (badgeVisible) android.view.View.VISIBLE else android.view.View.GONE)
                    
                    // Update title
                    views.setTextViewText(R.id.widget_title, title)
                    
                    // Update countdown — use Chronometer for live ticking
                    if (deadline != null && state != "idle" && state != "feedback") {
                        val remainingMs = calculateRemainingMs(deadline)
                        if (remainingMs > 0) {
                            // Set Chronometer base to elapsedRealtime + remaining
                            val base = SystemClock.elapsedRealtime() + remainingMs
                            views.setChronometer(R.id.widget_countdown, base, null, true)
                            views.setBoolean(R.id.widget_countdown, "setCountDown", true)
                        } else {
                            // Expired
                            views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
                            views.setTextViewText(R.id.widget_countdown, "Quá hạn!")
                        }
                        views.setViewVisibility(R.id.widget_countdown, android.view.View.VISIBLE)
                        views.setViewVisibility(R.id.widget_idle_emoji, android.view.View.GONE)
                    } else {
                        // Idle — hide chronometer, show emoji
                        views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
                        views.setViewVisibility(R.id.widget_countdown, android.view.View.GONE)
                        views.setViewVisibility(R.id.widget_idle_emoji, android.view.View.VISIBLE)
                    }
                    
                    // Update CTA
                    val ctaText = when (state) {
                        "feedback" -> "Xem thành quả 👀"
                        "urgent" -> "Chụp ngay! 📸"
                        "active" -> if (taskCount > 1) "📸 Chụp · còn ${taskCount} task" else "Chụp ngay 📸"
                        else -> "Mở Didya ⚡"
                    }
                    views.setTextViewText(R.id.widget_cta, ctaText)
                    
                } catch (e: Exception) {
                    setIdleState(views)
                }
            } else {
                setIdleState(views)
            }
            
            // Set click intent to open app
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("from_widget", true)
            }
            val pendingIntent = PendingIntent.getActivity(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_small_container, pendingIntent)
            views.setOnClickPendingIntent(R.id.widget_cta, pendingIntent)
            
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
        
        private fun setIdleState(views: RemoteViews) {
            views.setViewVisibility(R.id.widget_state_badge, android.view.View.GONE)
            views.setTextViewText(R.id.widget_title, "Hết task rồi!")
            views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
            views.setViewVisibility(R.id.widget_countdown, android.view.View.GONE)
            views.setViewVisibility(R.id.widget_idle_emoji, android.view.View.VISIBLE)
            views.setTextViewText(R.id.widget_cta, "Mở Didya ⚡")
        }
        
        private fun calculateRemainingMs(deadlineIso: String): Long {
            return try {
                val format = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.getDefault())
                val deadline = format.parse(deadlineIso) ?: return 0
                val now = Date()
                deadline.time - now.time
            } catch (e: Exception) {
                0
            }
        }
    }
}
