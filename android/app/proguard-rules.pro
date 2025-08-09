# Flutter 관련 규칙
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# 이미지 처리 라이브러리
-keep class android.graphics.** { *; }
-keep class android.media.** { *; }

# 광고 관련
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }

# 보안 - 난독화에서 제외할 클래스들
-keep class co.zzari.slimpic.MainActivity { *; }

# 일반적인 최적화 규칙
-dontwarn java.lang.invoke.**
-dontwarn **$$serializer
-keepclassmembers class **$WhenMappings {
    <fields>;
}

# Play Core 관련 (누락된 클래스 처리)
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Flutter 엔진 관련
-keep class io.flutter.embedding.engine.** { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# 크래시 방지
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception