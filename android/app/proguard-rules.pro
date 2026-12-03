# Flutter engine
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Drift / sqlite3
-keep class com.simolus3.** { *; }
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Equatable / bloc
-keep class * extends equatable.** { *; }
-dontwarn equatable.**