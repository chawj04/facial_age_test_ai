import 'package:facial_age_test_ai/admob.dart';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:facial_age_test_ai/screens/intro_screen.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  //splash 유지
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // 세로 방향으로 고정
  ]);

  try {
    final AdmobHandler admobHandler = AdmobHandler();
    await admobHandler.initialize();
  } catch (e) {
    // AdMob 초기화 실패해도 앱은 계속 실행
    debugPrint('AdMob 초기화 실패: $e');
  }

  runApp(const MyApp());

  //app 정상 호출 후 splash 삭제
  FlutterNativeSplash.remove();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestTrackingPermission();
    });
  }

  Future<void> _requestTrackingPermission() async {
    final TrackingStatus status =
        await AppTrackingTransparency.trackingAuthorizationStatus;
    // iOS 14.5+ 에서만 notDetermined 상태가 됨
    if (status == TrackingStatus.notDetermined) {
      // 이 부분은 iOS 14.5+ 에서만 실행됨
      final TrackingStatus requestStatus =
          await AppTrackingTransparency.requestTrackingAuthorization();
      // print('ATT 권한 상태: $requestStatus');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      //naviatorKey
      navigatorKey: MyApp.navigatorKey,
      //debug_Mode_check
      debugShowCheckedModeBanner: false,
      // 다국어 설정
      localizationsDelegates: const [
        S.delegate, // S.delegate를 통해 .arb 파일의 현지화된 문자열에 접근.
        GlobalMaterialLocalizations.delegate, // Material Design 위젯들의 현지화를 지원.
        GlobalWidgetsLocalizations.delegate, // 위젯들의 기본 텍스트 방향 등을 지원.
        GlobalCupertinoLocalizations.delegate, // iOS 스타일 위젯들의 현지화를 지원.
      ],
      supportedLocales: [
        Locale('en'),
        Locale('ko'),
        Locale('ja'),
        Locale('vi'),
        // 대만(번체 중국어) 추가
        const Locale('zh', 'Hant'),
      ],
      title: 'How old am I?', // 앱내부 식별용도
      theme: ThemeData(
        useMaterial3: true,
        // 전체 색상
        // colorScheme: ColorScheme.fromSeed(
        //   seedColor: const Color.fromARGB(255, 102, 72, 21),
        //   brightness: Brightness.light,
        // ),
        fontFamily: 'NotoSansKR',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 3,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 4,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      home: const IntroScreen(),
    );
  }
}
