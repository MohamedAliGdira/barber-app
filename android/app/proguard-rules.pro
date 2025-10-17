# Keep Google Mobile Ads SDK classes
-keep class com.google.android.gms.ads.** { *; }
-keep interface com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }
-keep interface com.google.ads.** { *; }

# Prevent obfuscation of mediation adapters (if any)
-keep class com.google.ads.mediation.** { *; }
-keep interface com.google.ads.mediation.** { *; }

# Optional: Firebase (if you use it)
-keep class com.google.firebase.** { *; }
-keepnames class com.google.firebase.** { *; }

# Keep Application and Activities
-keep class com.bundlehub.aiimagebeta.** { *; }  # Replace with your actual package
