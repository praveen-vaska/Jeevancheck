# Keep ML Kit Text Recognition & Firebase classes during R8 minification
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
