# keep flutter_local_notifications classes and members
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepclassmembers class com.dexterous.flutterlocalnotifications.** { *; }

# Keep Gson and generic signature information so TypeToken works
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# Keep model classes if you serialize/deserialize app-side (optional but safe)
# -keep class your.package.name.** { *; }

# Hive rules
-dontwarn org.slf4j.**
-keep class dev.hive.** { *; }
-keepclassmembers class ** {
    @dev.hive.NoArgsConstructor <init>();
}
-keepclassmembers,includedescriptorclasses class ** {
    @dev.hive.Type *;
}
-keepclassmembers class * extends dev.hive.HiveObject {
    *;
}
-keepclassmembers enum * {
    *;
}

# Keep your specific models (adjust package)
-keep class joints_doctor.core.models.** { *; }