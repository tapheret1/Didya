package com.peganyx.didya


import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.os.SystemClock
import android.widget.RemoteViews
import org.json.JSONObject
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*
import java.util.concurrent.Executors

/**
 * Medium Widget Provider — Original layout + drawable-based 8-theme backgrounds
 * Background comes from XML layer-list drawables, CTA button color per theme.
 */
class DidyaMediumWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateMediumWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "didya_widget_prefs"
        private const val PAYLOAD_KEY = "widget_payload"
        private const val THEME_KEY = "widget_theme"
        private val executor = Executors.newSingleThreadExecutor()

        /**
         * Theme index → background drawable
         * Matches Flutter _themes list:
         * 0=Didya Rose, 1=Retro, 2=Y2K,
         * 3=Tết, 4=Valentine, 5=Summer, 6=Streak, 7=Premium
         */
        private fun getBackgroundDrawable(themeIndex: Int): Int {
            return when (themeIndex) {
                0 -> R.drawable.widget_bg_didya_rose
                1 -> R.drawable.widget_bg_retro
                2 -> R.drawable.widget_bg_y2k
                3 -> R.drawable.widget_bg_tet
                4 -> R.drawable.widget_bg_valentine
                5 -> R.drawable.widget_bg_summer
                6 -> R.drawable.widget_bg_streak
                7 -> R.drawable.widget_bg_premium
                else -> R.drawable.widget_bg_didya_rose
            }
        }
        
        /**
         * CTA button background per theme
         */
        private fun getCtaDrawable(themeIndex: Int): Int {
            return when (themeIndex) {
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
        }

        /**
         * Text color per theme — matches Flutter _ThemeOption.text
         */
        private fun getTextColor(themeIndex: Int): Int {
            return when (themeIndex) {
                0 -> 0xFFFFFFFF.toInt()  // Didya Rose – white on dark
                1 -> 0xFF39FF14.toInt()  // Retro – neon green
                2 -> 0xFFEA80FC.toInt()  // Y2K – light purple
                3 -> 0xFFB71C1C.toInt()  // Tết – dark red
                4 -> 0xFFAD1457.toInt()  // Valentine – dark rose
                5 -> 0xFFE65100.toInt()  // Mùa hè – dark orange
                6 -> 0xFFFF6B35.toInt()  // Streak – warm orange
                7 -> 0xFFDAA520.toInt()  // Premium – gold
                else -> 0xFFFFFFFF.toInt()
            }
        }

        /**
         * Subtext color (lighter version) per theme
         */
        private fun getSubtextColor(themeIndex: Int): Int {
            return when (themeIndex) {
                0 -> 0x80FFFFFF.toInt()  // Didya Rose
                1 -> 0x8039FF14.toInt()  // Retro
                2 -> 0x80EA80FC.toInt()  // Y2K
                3 -> 0x80B71C1C.toInt()  // Tết
                4 -> 0x80AD1457.toInt()  // Valentine
                5 -> 0x80E65100.toInt()  // Mùa hè
                6 -> 0x80FF6B35.toInt()  // Streak
                7 -> 0x80DAA520.toInt()  // Premium
                else -> 0x80FFFFFF.toInt()
            }
        }

        /**
         * CTA button text color — white for all themes
         */
        private fun getCtaTextColor(themeIndex: Int): Int {
            return 0xFFFFFFFF.toInt() // white on colored button
        }

        /**
         * Card background — semi-transparent primary color per theme
         */
        private fun getCardBgColor(themeIndex: Int): Int {
            return when (themeIndex) {
                0 -> 0x20FF6B8A.toInt()  // Didya Rose – rose tint
                1 -> 0x2039FF14.toInt()  // Retro – neon green tint
                2 -> 0x20D500F9.toInt()  // Y2K – purple tint
                3 -> 0x20D32F2F.toInt()  // Tết – red tint
                4 -> 0x20EC407A.toInt()  // Valentine – rose tint
                5 -> 0x20FF8F00.toInt()  // Mùa hè – orange tint
                6 -> 0x20FF6B35.toInt()  // Streak – fire orange tint
                7 -> 0x20DAA520.toInt()  // Premium – gold tint
                else -> 0x20FF6B8A.toInt()
            }
        }


        fun updateMediumWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.widget_medium)
            
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val payloadJson = prefs.getString(PAYLOAD_KEY, null)
            val themeIndex = prefs.getInt(THEME_KEY, 0) // Default: Didya Rose
            
            // ── Set background from XML drawable ──
            views.setImageViewResource(R.id.widget_bg_image, getBackgroundDrawable(themeIndex))
            
            // ── Set CTA button background ──
            views.setInt(R.id.widget_cta, "setBackgroundResource", getCtaDrawable(themeIndex))
            
            // ── Set per-theme text colors ──
            val textColor = getTextColor(themeIndex)
            val subtextColor = getSubtextColor(themeIndex)
            val ctaTextColor = getCtaTextColor(themeIndex)
            views.setTextColor(R.id.widget_sender_name, textColor)
            views.setTextColor(R.id.widget_subtitle, subtextColor)
            views.setTextColor(R.id.widget_title, textColor)
            views.setTextColor(R.id.widget_countdown, textColor)
            views.setTextColor(R.id.widget_time_label, subtextColor)
            views.setTextColor(R.id.widget_cta, ctaTextColor)
            // Make card transparent — text sits directly on theme bg, like Flutter preview
            views.setInt(R.id.widget_content_card, "setBackgroundColor", 0x00000000)
            
            

            var avatarUrl: String? = null
            
            if (payloadJson != null) {
                try {
                    val payload = JSONObject(payloadJson)
                    val state = payload.optString("state", "idle")
                    val title = payload.optString("title", "Hết task rồi!")
                    val subtitle = payload.optString("subtitle", "")
                    val deadline = payload.optString("deadline", null)
                    val taskCount = payload.optInt("taskCount", 0)
                    val senderName = payload.optString("senderName", null)
                    avatarUrl = payload.optString("avatarUrl", null)
                    
                    // Badge — number in themed circle
                    val badgeText = when (state) {
                        "feedback" -> "✓"
                        "urgent" -> "$taskCount"
                        "active" -> "$taskCount"
                        else -> ""
                    }
                    views.setTextViewText(R.id.widget_state_badge, badgeText)
                    // Set circle bg color matching theme text color
                    views.setInt(R.id.widget_state_badge, "setBackgroundResource", R.drawable.badge_circle)
                    val badgeColorList = android.content.res.ColorStateList.valueOf(textColor)
                    views.setColorStateList(R.id.widget_state_badge, "setBackgroundTintList", badgeColorList)
                    views.setTextColor(R.id.widget_state_badge, 0xFFFFFFFF.toInt())
                    views.setViewVisibility(R.id.widget_state_badge, 
                        if (state != "idle") android.view.View.VISIBLE else android.view.View.GONE)
                    
                    // Sender name + subtitle with multi-task context
                    if (senderName != null && state != "idle") {
                        views.setTextViewText(R.id.widget_sender_name, senderName)
                        if (taskCount > 1) {
                            views.setTextViewText(R.id.widget_subtitle, "· +${taskCount - 1} task khác")
                        } else {
                            views.setTextViewText(R.id.widget_subtitle, "gửi cho bạn")
                        }
                    } else {
                        views.setTextViewText(R.id.widget_sender_name, "Didya")
                        views.setTextViewText(R.id.widget_subtitle, "")
                    }
                    
                    // Title
                    views.setTextViewText(R.id.widget_title, title)
                    
                    // Countdown
                    if (deadline != null && state != "idle" && state != "feedback") {
                        val remainingMs = calculateRemainingMs(deadline)
                        if (remainingMs > 0) {
                            val base = SystemClock.elapsedRealtime() + remainingMs
                            views.setChronometer(R.id.widget_countdown, base, null, true)
                            views.setBoolean(R.id.widget_countdown, "setCountDown", true)
                            
                            // Schedule widget refresh at deadline so it doesn't go negative
                            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as android.app.AlarmManager
                            val intent = android.content.Intent(context, DidyaMediumWidgetProvider::class.java).apply {
                                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(appWidgetId))
                            }
                            val pi = PendingIntent.getBroadcast(
                                context, appWidgetId + 9000, intent,
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                            )
                            alarmManager.set(
                                android.app.AlarmManager.ELAPSED_REALTIME,
                                base,
                                pi
                            )
                        } else {
                            views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
                            views.setTextViewText(R.id.widget_countdown, "Quá hạn!")
                        }
                        views.setViewVisibility(R.id.widget_countdown, android.view.View.VISIBLE)
                        views.setViewVisibility(R.id.widget_time_label, android.view.View.VISIBLE)
                    } else if (state == "feedback") {
                        views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
                        views.setTextViewText(R.id.widget_countdown, "✨")
                        views.setViewVisibility(R.id.widget_countdown, android.view.View.VISIBLE)
                        views.setViewVisibility(R.id.widget_time_label, android.view.View.GONE)
                    } else {
                        views.setViewVisibility(R.id.widget_countdown, android.view.View.GONE)
                        views.setViewVisibility(R.id.widget_time_label, android.view.View.GONE)
                    }
                    
                    // CTA
                    val ctaText = when (state) {
                        "feedback" -> "👀 Xem thành quả"
                        "urgent" -> if (taskCount > 1) "📸 Chụp · còn ${taskCount} task" else "📸 Chụp ngay!"
                        "active" -> if (taskCount > 1) "📸 Chụp · còn ${taskCount} task" else "📸 Chụp ngay"
                        else -> "⚡ Mở Didya"
                    }
                    views.setTextViewText(R.id.widget_cta, ctaText)
                    
                } catch (e: Exception) {
                    setIdleState(views)
                }
            } else {
                setIdleState(views)
            }
            
            // Click intent
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("from_widget", true)
            }
            val pendingIntent = PendingIntent.getActivity(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_medium_container, pendingIntent)
            views.setOnClickPendingIntent(R.id.widget_cta, pendingIntent)
            
            // Set avatar: app logo by default, then load sender avatar in background
            if (avatarUrl != null && avatarUrl.isNotEmpty() && avatarUrl != "null") {
                // Show app logo initially while avatar loads
                views.setImageViewResource(R.id.widget_sender_avatar, R.mipmap.ic_launcher)
            } else {
                // No avatar — show app logo
                views.setImageViewResource(R.id.widget_sender_avatar, R.mipmap.ic_launcher)
            }
            
            // Push UI immediately
            appWidgetManager.updateAppWidget(appWidgetId, views)
            
            // Load sender avatar on background thread (overwrites app logo)
            if (avatarUrl != null && avatarUrl.isNotEmpty() && avatarUrl != "null") {
                val ctx = context.applicationContext
                val widgetId = appWidgetId
                executor.execute {
                    try {
                        val bitmap = loadCircularBitmap(avatarUrl)
                        if (bitmap != null) {
                            val updatedViews = RemoteViews(ctx.packageName, R.layout.widget_medium)
                            updatedViews.setImageViewBitmap(R.id.widget_sender_avatar, bitmap)
                            appWidgetManager.partiallyUpdateAppWidget(widgetId, updatedViews)
                        }
                    } catch (e: Exception) {
                        // Silently fail — app logo stays
                    }
                }
            }
        }
        
        private fun setIdleState(views: RemoteViews) {
            views.setViewVisibility(R.id.widget_state_badge, android.view.View.GONE)
            views.setTextViewText(R.id.widget_sender_name, "Didya")
            views.setTextViewText(R.id.widget_subtitle, "")
            views.setTextViewText(R.id.widget_title, "Hết task rồi! 🎉")
            views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), null, false)
            views.setViewVisibility(R.id.widget_countdown, android.view.View.GONE)
            views.setViewVisibility(R.id.widget_time_label, android.view.View.GONE)
            views.setTextViewText(R.id.widget_cta, "⚡ Mở Didya")
            // Show app logo as avatar when idle
            views.setImageViewResource(R.id.widget_sender_avatar, R.mipmap.ic_launcher)
        }
        
        private fun calculateRemainingMs(deadlineIso: String): Long {
            return try {
                val format = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.getDefault())
                val deadline = format.parse(deadlineIso) ?: return 0
                deadline.time - Date().time
            } catch (e: Exception) {
                0
            }
        }
        
        private fun loadCircularBitmap(url: String): Bitmap? {
            return try {
                val connection = URL(url).openConnection()
                connection.connectTimeout = 5000
                connection.readTimeout = 5000
                val inputStream = connection.getInputStream()
                val original = BitmapFactory.decodeStream(inputStream)
                inputStream.close()
                if (original != null) getCircularBitmap(original, 96) else null
            } catch (e: Exception) {
                null
            }
        }
        
        private fun getCircularBitmap(bitmap: Bitmap, size: Int): Bitmap {
            val scaled = Bitmap.createScaledBitmap(bitmap, size, size, true)
            val output = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(output)
            val paint = Paint().apply {
                isAntiAlias = true
                isFilterBitmap = true
            }
            val rect = Rect(0, 0, size, size)
            canvas.drawCircle(size / 2f, size / 2f, size / 2f, paint)
            paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
            canvas.drawBitmap(scaled, rect, rect, paint)
            return output
        }
    }
}
