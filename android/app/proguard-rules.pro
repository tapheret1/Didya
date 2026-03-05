# ── Firebase ──
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class io.flutter.plugins.firebase.** { *; }

# ── Firestore ──
-keep class com.google.cloud.firestore.** { *; }
-dontwarn com.google.cloud.firestore.**

# ── Firebase Auth ──
-keep class com.google.firebase.auth.** { *; }

# ── Google Play Services (reCAPTCHA / SafetyNet for Phone Auth) ──
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# ── Play Core (Play Integrity for Phone Auth in release) ──
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# ── Firebase Auth internals (RecaptchaActivity, Phone verification) ──
-keep class com.google.firebase.auth.internal.** { *; }

# ── reCAPTCHA Enterprise ──
-keep class com.google.android.recaptcha.** { *; }
-dontwarn com.google.android.recaptcha.**

# ── Firebase Messaging ──
-keep class com.google.firebase.messaging.** { *; }

# ── Firebase Storage ──
-keep class com.google.firebase.storage.** { *; }

# ── Cloud Functions ──
-keep class com.google.firebase.functions.** { *; }

# ── In-App Purchase ──
-keep class com.android.vending.billing.** { *; }

# ── Flutter ──
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# ── General ──
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception

# ── OkHttp (used by Firebase internally) ──
-dontwarn okhttp3.**
-dontwarn okio.**

# ── Gson ──
-keep class com.google.gson.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
