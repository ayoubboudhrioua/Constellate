# R8 rules for the release build (code shrinking).

# google_mlkit_text_recognition refers to the Chinese, Devanagari, Japanese and Korean recognizers,
# but Constellate only ships the Latin one (no extra ML Kit dependency). Those classes are never
# loaded at run time, so R8 may ignore that they are missing.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit finds its parts (CommonComponentRegistrar, VisionCommonRegistrar, TextRegistrar) through
# ComponentDiscovery, which creates each registrar by reflection with its no-argument constructor.
# With AGP 9's R8 those constructors were removed: every reading failed in release only
# (NoSuchMethodException ...Registrar.<init> [], then a NullPointerException in the text recognizer).
# Keep just those constructors.
-keep class * implements com.google.firebase.components.ComponentRegistrar { public <init>(); }

# flutter_local_notifications stores scheduled reminders with Gson, which needs generic type
# information at run time. Without these rules, scheduled reminders can fail in release builds only.
-keepattributes Signature
-keep class com.google.gson.reflect.TypeToken
-keep class * extends com.google.gson.reflect.TypeToken
