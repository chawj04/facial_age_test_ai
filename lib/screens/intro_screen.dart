import 'package:facial_age_test_ai/admob.dart';
import 'package:flutter/material.dart';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'package:facial_age_test_ai/screens/face_recognition_screen.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 메인 화면
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final aspectRatio = size.width / size.height;
    final isSquarish = aspectRatio > 0.56; // 반응형 구분

    final scaleFactor = isSquarish ? 0.8 : 1.0;
    // print(aspectRatio);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primaryContainer.withOpacity(0.3),
              theme.colorScheme.surface,
              theme.colorScheme.secondaryContainer.withOpacity(0.2),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0 * scaleFactor),
            child: Column(
              // mainAxisAlignment를 제거하거나 start로 변경하여 스크롤 뷰의 시작 부분에 맞춰 정렬합니다.
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 50 * scaleFactor), // 상단 여백 추가
                Container(
                  width: 150 * scaleFactor,
                  height: 150 * scaleFactor,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 25 * scaleFactor),

                // 제목
                Text(
                  // '내가 몇 살이더라?',
                  S.of(context)!.appTitle,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontSize: 30 * scaleFactor, // 원하는 폰트 크기로 변경
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20 * scaleFactor),

                // 설명 카드
                Card(
                  color: const Color.fromARGB(255, 255, 255, 248),
                  child: Padding(
                    padding: EdgeInsets.all(20.0 * scaleFactor),
                    child: Column(
                      children: [
                        Icon(
                          Icons.smart_toy,
                          size: 32 * scaleFactor,
                          color: const Color.fromARGB(255, 100, 64, 11),
                        ),
                        SizedBox(height: 16 * scaleFactor),
                        Text(
                          //"AI 기반 나이 추정 서비스",
                          S.of(context)!.subTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12 * scaleFactor),
                        Text(
                          //"결과는 참고용이며 실제와 차이가 있을 수 있습니다.\n\n*의료 목적으로 사용 불가"
                          S.of(context)!.dscriptCaution,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 15.0 * scaleFactor),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20 * scaleFactor),

                // 시작 버튼
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      HapticFeedback.lightImpact();

                      // 최초 실행 여부 확인
                      final prefs = await SharedPreferences.getInstance();
                      final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

                      if (!context.mounted) return;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FaceRecognitionScreen(
                            showAdviceOnStart: isFirstLaunch,
                          ),
                        ),
                      );

                      // 최초 실행 완료 표시
                      if (isFirstLaunch) {
                        await prefs.setBool('isFirstLaunch', false);
                      }
                    },
                    // icon: const Icon(Icons.camera_alt),
                    label: Text(
                      // '나의 외모 나이 알아보기!',
                      S.of(context)!.mainButton,
                      style: TextStyle(
                        fontSize: 18 * scaleFactor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 81, 34, 13),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 18 * scaleFactor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20 * scaleFactor),

                // 보안 안내
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 8 * scaleFactor),
                    Text(
                      //"사진은 기기에서만 처리되며 별도로 저장되지 않습니다.",
                      S.of(context)!.mainCaution,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color.fromARGB(255, 81, 34, 13),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                SizedBox(height: 35 * scaleFactor), // 하단 여백 추가
                // AdMob_배너_광고_추가
                AdmobHandler().getBannerAd(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
