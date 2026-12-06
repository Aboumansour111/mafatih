# Data is parsed with android.util.JsonReader / org.json (no reflection).
-dontwarn org.jetbrains.annotations.**
-assumenosideeffects class android.util.Log { public static int v(...); public static int d(...); }
