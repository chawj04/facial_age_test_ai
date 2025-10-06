# ProGuard 규칙 파일
# R8 코드 난독화 및 최적화 시 특정 클래스를 보호하는 규칙들

# ============================================
# TensorFlow Lite 관련 규칙 (필수)
# ============================================
# GPU 가속 사용 시 필요한 클래스가 리플렉션으로 호출되므로
# R8이 "사용 안 함"으로 판단하여 삭제하는 것을 방지

# GpuDelegateFactory 경고 무시 (빌드 실패 방지)
-dontwarn org.tensorflow.lite.gpu.GpuDelegateFactory$Options

# TensorFlow Lite 모든 클래스 보존 (AI 모델 실행에 필수)
-keep class org.tensorflow.lite.** { *; }

# TensorFlow Lite GPU 가속 관련 클래스 보존
-keep class org.tensorflow.lite.gpu.** { *; }

# ============================================
# Flutter 플러그인 관련 규칙 (권장)
# ============================================
# image_picker 등 네이티브 브릿지 사용하는 플러그인 보호
-keep class io.flutter.plugins.** { *; }

# ============================================
# Google Mobile Ads 관련 규칙 (권장)
# ============================================
# AdMob SDK 클래스 보존 (광고 정상 작동 보장)
-keep class com.google.android.gms.ads.** { *; }

# ============================================
# 추가 보안 규칙
# ============================================
# 앱 크래시 리포팅을 위한 스택 트레이스 보존
-keepattributes SourceFile,LineNumberTable

# 어노테이션 보존 (일부 라이브러리에서 필요)
-keepattributes *Annotation*
