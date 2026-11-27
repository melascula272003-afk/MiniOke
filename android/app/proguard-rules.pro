# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# MiniOke app classes
-keep class com.minioke.app.** { *; }

# Supabase
-keep class io.supabase.** { *; }
-keep class kotlinx.coroutines.** { *; }
-keep class kotlinx.serialization.** { *; }

# HTTP client
-keep class org.apache.http.** { *; }
-keep class okhttp3.** { *; }
-keep class retrofit2.** { *; }

# Google services / Play Integrity
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.** { *; }

# Platform channel classes
-keep class com.minioke.app.audio.** { *; }

# Keep annotations
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Don't warn about Flutter embedding
-dontwarn io.flutter.embedding.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Optimize
-optimizationpasses 5
-allowaccessmodification
-mergeinterfacesaggressively
-overloadaggressively