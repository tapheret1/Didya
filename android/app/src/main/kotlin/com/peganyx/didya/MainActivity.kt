package com.peganyx.didya

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.peganyx.didya/widget"
    private val PREFS_NAME = "didya_widget_prefs"
    private val PAYLOAD_KEY = "widget_payload"
    private val THEME_KEY = "widget_theme"

    // ALL launcher aliases (including default)
    private val allAliases = listOf(
        ".MainActivityDefault",
        ".MainActivityValentine",
        ".MainActivityTet",
        ".MainActivitySummer",
        ".MainActivityChristmas",
        ".MainActivityHalloween",
        ".MainActivityEaster"
    )

    // Map season name to alias component
    private val seasonToAlias = mapOf(
        "default" to ".MainActivityDefault",
        "valentine" to ".MainActivityValentine",
        "tet" to ".MainActivityTet",
        "summer" to ".MainActivitySummer",
        "christmas" to ".MainActivityChristmas",
        "halloween" to ".MainActivityHalloween",
        "easter" to ".MainActivityEaster"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "savePayload" -> {
                        val payload = call.argument<String>("payload")
                        if (payload != null) {
                            savePayloadAndUpdate(payload)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGUMENT", "Payload is null", null)
                        }
                    }
                    "requestUpdate" -> {
                        triggerWidgetUpdate()
                        result.success(true)
                    }
                    "saveTheme" -> {
                        val themeIndex = call.argument<Int>("themeIndex") ?: 0
                        saveThemeAndUpdate(themeIndex)
                        result.success(true)
                    }
                    "updateWidgets" -> {
                        triggerWidgetUpdate()
                        result.success(true)
                    }
                    "requestPinWidget" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val appWidgetManager = AppWidgetManager.getInstance(this)
                            if (appWidgetManager.isRequestPinAppWidgetSupported) {
                                val provider = ComponentName(this, DidyaMediumWidgetProvider::class.java)
                                appWidgetManager.requestPinAppWidget(provider, null, null)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } else {
                            result.success(false)
                        }
                    }
                    "setSeasonalIcon" -> {
                        val season = call.argument<String>("season") ?: "default"
                        switchIcon(season)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
    
    /**
     * Switch the launcher icon by toggling aliases.
     * .MainActivity never has LAUNCHER — aliases handle it.
     * Exactly one alias is enabled at any time.
     */
    private fun switchIcon(season: String) {
        val pm = packageManager
        val targetAlias = seasonToAlias[season] ?: ".MainActivityDefault"
        
        for (alias in allAliases) {
            val cn = ComponentName(this, "com.peganyx.didya$alias")
            val state = if (alias == targetAlias) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            setComponentSafe(pm, cn, state)
        }
    }
    
    private fun setComponentSafe(pm: PackageManager, cn: ComponentName, newState: Int) {
        val currentState = pm.getComponentEnabledSetting(cn)
        if (currentState != newState) {
            pm.setComponentEnabledSetting(cn, newState, PackageManager.DONT_KILL_APP)
        }
    }
    
    private fun saveThemeAndUpdate(themeIndex: Int) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putInt(THEME_KEY, themeIndex).apply()
        triggerWidgetUpdate()
    }

    private fun savePayloadAndUpdate(payload: String) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString(PAYLOAD_KEY, payload).apply()
        triggerWidgetUpdate()
    }

    private fun triggerWidgetUpdate() {
        val appWidgetManager = AppWidgetManager.getInstance(this)
        
        val mediumWidgetIds = appWidgetManager.getAppWidgetIds(
            ComponentName(this, DidyaMediumWidgetProvider::class.java)
        )
        for (widgetId in mediumWidgetIds) {
            DidyaMediumWidgetProvider.updateMediumWidget(this, appWidgetManager, widgetId)
        }
        
        val smallWidgetIds = appWidgetManager.getAppWidgetIds(
            ComponentName(this, DidyaSmallWidgetProvider::class.java)
        )
        for (widgetId in smallWidgetIds) {
            DidyaSmallWidgetProvider.updateSmallWidget(this, appWidgetManager, widgetId)
        }
    }
}
