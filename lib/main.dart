import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'dart:math';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
// import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:flutter/services.dart';
// import 'package:flutter/material.dart';
// import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';

void main() {
  runApp(const MyApp());
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // 세로 방향으로 고정
  ]);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // 다국어 설정
      localizationsDelegates: const [
        S.delegate, // S.delegate를 통해 .arb 파일의 현지화된 문자열에 접근.
        GlobalMaterialLocalizations.delegate, // Material Design 위젯들의 현지화를 지원.
        GlobalWidgetsLocalizations.delegate, // 위젯들의 기본 텍스트 방향 등을 지원.
        GlobalCupertinoLocalizations.delegate, // iOS 스타일 위젯들의 현지화를 지원.
      ],
      supportedLocales: [Locale('en'), Locale('ko'), Locale('ja')],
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

// 메인 화면
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              // mainAxisAlignment를 제거하거나 start로 변경하여 스크롤 뷰의 시작 부분에 맞춰 정렬합니다.
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 40), // 상단 여백 추가
                Container(
                  width: 180,
                  height: 180,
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
                const SizedBox(height: 32),

                // 제목
                Text(
                  // '내가 몇 살이더라?',
                  S.of(context)!.appTitle,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // 설명 카드
                Card(
                  color: const Color.fromARGB(255, 255, 255, 248),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.psychology,
                          size: 32,
                          color: const Color.fromARGB(255, 100, 64, 11),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          //"AI 기반 나이 추정 서비스",
                          S.of(context)!.subTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          //"결과는 참고용이며 실제와 차이가 있을 수 있습니다.\n\n*의료 목적으로 사용 불가"
                          S.of(context)!.dscriptCaution,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // 시작 버튼
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FaceRecognitionApp(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: Text(
                      // '나의 외모 나이 알아보기!',
                      S.of(context)!.mainButton,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 81, 34, 13),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 보안 안내
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.security,
                      size: 16,
                      color: const Color.fromARGB(255, 81, 34, 13),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      //"사진은 기기에서만 처리되며 별도로 저장되지 않습니다.",
                      S.of(context)!.mainCaution,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color.fromARGB(255, 81, 34, 13),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40), // 하단 여백 추가
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FaceRecognitionApp extends StatefulWidget {
  const FaceRecognitionApp({super.key});

  @override
  State<FaceRecognitionApp> createState() => _FaceRecognitionAppState();
}

class _FaceRecognitionAppState extends State<FaceRecognitionApp> {
  late Interpreter _interpreter;
  late List<String> _labels;
  File? _image;
  String _resultText = 'Loading model...';
  String? _agePopupText;
  bool _isModelLoaded = false;
  bool _isLoading = false; // 로딩 상태를 관리하는 변수
  double _loadingProgress = 0.0; // 로딩 진행률을 관리하는 변수
  bool _isImageSelected = false; // 이미지 선택 상태를 관리하는 변수 추가
  bool _canShareScreenshot = false; // 스크린샷 공유 가능 여부를 관리하는 변수
  bool _hasViewedAge = false;

  // 스크린샷을 위한 GlobalKey 추가
  final GlobalKey _screenshotKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  // 모델과 레이블 파일을 로드합니다.
  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite');
      _labels = await _loadLabels();
      setState(() {
        _resultText = "AI model is ready!";
        _isModelLoaded = true;
      });
    } catch (e) {
      setState(() {
        _resultText = "Failed to load model: $e";
        _isModelLoaded = false;
      });
      print("Failed to load model: $e");
    }
  }

  // 레이블 파일을 읽어와 리스트로 반환합니다.
  Future<List<String>> _loadLabels() async {
    final labelsData = await DefaultAssetBundle.of(
      context,
    ).loadString('assets/labels.txt');
    return labelsData
        .split('\n')
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();
  }

  Future<void> _pickImageAndRunInference() async {
    if (!_isModelLoaded || _isLoading) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() {
      _image = File(pickedFile.path);
      _resultText = 'Recognizing...';
      _isLoading = true; // 로딩 시작
      _loadingProgress = 0.0;
      _isImageSelected = true;
      _agePopupText = null; // 새로운 이미지 선택 시 팝업 텍스트 초기화
      _canShareScreenshot = false; // 새로운 이미지 선택 시 스크린샷 공유 불가능으로 설정
      _hasViewedAge = false; // 새 이미지 선택 시 초기화
    });

    // 로딩 진행률을 0.2초마다 5%씩 업데이트하여 100%까지 채웁니다.
    for (int i = 1; i <= 20; i++) {
      await Future.delayed(const Duration(milliseconds: 230));
      if (!mounted) return;
      setState(() {
        _loadingProgress = i / 20.0;
      });
    }

    try {
      final inputTensor = await _preProcessImage(_image!);

      final reshapedInput = inputTensor.reshape([1, 224, 224, 3]);

      final outputTensor = _interpreter.getOutputTensor(0);
      final outputShape = outputTensor.shape;
      final outputData = Float32List(outputShape[0] * outputShape[1]);

      final inputs = [reshapedInput];
      final outputs = {0: outputData.buffer};

      _interpreter.runForMultipleInputs(inputs, outputs);

      final List<double> output = outputData.buffer.asFloat32List();
      print("Model output: $output");

      final int maxIndex = output.indexOf(
        output.reduce((a, b) => a > b ? a : b),
      );
      final double confidence = output[maxIndex];

      final List<String> ageGroups = [
        'Exception',
        '10',
        '20',
        '30',
        '40',
        '50',
        '60',
        '70',
        'Childhood',
      ];

      final random = Random();
      // final randomDigit = random.nextInt(10);
      final randomDigit = (random.nextInt(10) < 2)
          ? random.nextInt(2) + 8
          : random.nextInt(6) + 2;

      setState(() {
        _isLoading = false; // 로딩 종료

        if (maxIndex >= 0 && maxIndex < ageGroups.length) {
          if (maxIndex == 0) {
            _resultText =
                "${S.of(context)!.plsAnotherPicForNature}"; //동물_자연-사진을 다시 선택해주세요!
            _agePopupText = null;
          } else if (maxIndex == 8) {
            _resultText =
                "${S.of(context)!.plsAnotherPicForBaby}"; //영유아-사진을 다시 선택해주세요!
            _agePopupText = null;
          } else if (confidence > 0.4) {
            final decade = int.parse(ageGroups[maxIndex].substring(0, 2));
            final estimatedAge = decade + randomDigit;
            _resultText =
                "${ageGroups[maxIndex]}${S.of(context)!.predictAgeRange}"; //"대로 추정됩니다.",
            _agePopupText = "$estimatedAge${S.of(context)!.age}"; //"살"
          } else {
            _resultText =
                "${S.of(context)!.plsAnotherPicForEtc}"; //etc-사진을 다시 선택해주세요!
            _agePopupText = null;
          }
        } else {
          _resultText = "Recognition error: The predicted index is invalid.";
          _agePopupText = null;
        }
      });
    } catch (e) {
      setState(() {
        _resultText = "Recognition error: $e";
        _isLoading = false;
      });
      print("Recognition error: $e");
    }
  }

  // _showAgeDialog 모달창
  Future<void> _showAgeDialog(BuildContext context) async {
    if (_agePopupText != null) {
      // 10개의 명언 리스트를 정의합니다.
      final List<String> ageQuotes = [
        "${S.of(context)!.wiseSaying_1}",
        "${S.of(context)!.wiseSaying_2}",
        "${S.of(context)!.wiseSaying_3}",
        "${S.of(context)!.wiseSaying_4}",
        "${S.of(context)!.wiseSaying_5}",
        "${S.of(context)!.wiseSaying_6}",
        "${S.of(context)!.wiseSaying_7}",
        "${S.of(context)!.wiseSaying_8}",
        "${S.of(context)!.wiseSaying_9}",
        "${S.of(context)!.wiseSaying_10}",
        "${S.of(context)!.wiseSaying_11}",
        "${S.of(context)!.wiseSaying_12}",
        "${S.of(context)!.wiseSaying_13}",
        "${S.of(context)!.wiseSaying_14}",
        "${S.of(context)!.wiseSaying_15}",
        "${S.of(context)!.wiseSaying_16}",
        "${S.of(context)!.wiseSaying_17}",
        "${S.of(context)!.wiseSaying_18}",
        "${S.of(context)!.wiseSaying_19}",
        "${S.of(context)!.wiseSaying_20}",
        "${S.of(context)!.wiseSaying_21}",
        "${S.of(context)!.wiseSaying_22}",
        "${S.of(context)!.wiseSaying_23}",
        "${S.of(context)!.wiseSaying_24}",
        "${S.of(context)!.wiseSaying_25}",
        "${S.of(context)!.wiseSaying_26}",
        "${S.of(context)!.wiseSaying_27}",
        "${S.of(context)!.wiseSaying_28}",
        "${S.of(context)!.wiseSaying_29}",
        "${S.of(context)!.wiseSaying_30}",
      ];

      // 명언 리스트에서 무작위로 하나를 선택합니다.
      final random = Random();
      final randomQuote = ageQuotes[random.nextInt(ageQuotes.length)];

      // showDialog - 모달창 내부 영역
      await showDialog(
        context: context,
        builder: (BuildContext context) {
          final theme = Theme.of(context);
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon(Icons.cake, color: theme.colorScheme.shadow, size: 24),
                Text(
                  S.of(context)!.estimatedAge,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 나이 표시 카드
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 81, 34, 13),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _agePopupText!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: const Color.fromARGB(255, 238, 238, 238),
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 명언 카드
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer.withAlpha(50),
                      borderRadius: BorderRadius.circular(12),
                      // border: Border.all(
                      //   color: theme.colorScheme.outline.withAlpha(100),
                      // ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          randomQuote,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: theme.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.check),
                    label: Text(
                      S.of(context)!.confirm, //확인
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 255, 232, 24),
                      foregroundColor: const Color.fromARGB(255, 81, 34, 13),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );

      // 모달창이 닫힌 후, _resultText를 구체적인 나이로 업데이트하고 스크린샷 공유 가능으로 설정
      setState(() {
        _resultText = '${S.of(context)!.estimatedAge}: $_agePopupText';
        _canShareScreenshot = true; // 모달창이 닫힌 후 스크린샷 공유 가능
        // _agePopupText = null; // 버튼이 다시 나타나지 않도록 초기화
        _hasViewedAge = true; // 나이를 봤다고 표시
      });
    }
  }

  // 스크린샷을 찍고 갤러리에 저장하는 함수
  Future<void> _takeScreenshotAndSave() async {
    try {
      RenderRepaintBoundary boundary =
          _screenshotKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        Uint8List pngBytes = byteData.buffer.asUint8List();

        // 갤러리에 저장
        final result = await ImageGallerySaver.saveImage(pngBytes);

        if (result['isSuccess'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  S.of(context)!.savePicMsg, // "갤러리에 저장되었습니다.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                backgroundColor: Color.fromARGB(255, 118, 67, 4),
              ),
            );
          }
        } else {
          throw Exception('Failed to save to gallery.');
        }
      }
    } catch (e) {
      print('Screenshot save error.: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Screenshot save error.: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 이미지를 모델이 요구하는 형식으로 전처리합니다.
  Future<Float32List> _preProcessImage(File imageFile) async {
    final rawImage = img.decodeImage(imageFile.readAsBytesSync());
    if (rawImage == null) throw Exception("Failed to decode image.");

    final resizedImage = img.copyResize(rawImage, width: 224, height: 224);

    final convertedBytes = Float32List(1 * 224 * 224 * 3);
    int pixelIndex = 0;

    final floatMean = 127.5;
    final floatStd = 127.5;

    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = resizedImage.getPixel(x, y);
        convertedBytes[pixelIndex++] = (pixel.r - floatMean) / floatStd;
        convertedBytes[pixelIndex++] = (pixel.g - floatMean) / floatStd;
        convertedBytes[pixelIndex++] = (pixel.b - floatMean) / floatStd;
      }
    }

    return convertedBytes;
  }

  @override
  void dispose() {
    _interpreter.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          // "내가 몇 살이더라?"
          S.of(context)!.appTitle,
          style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255)),
        ),
        centerTitle: true,
        // elevation: 0,
        backgroundColor: const Color.fromARGB(255, 81, 34, 13),
        surfaceTintColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Color.fromARGB(255, 255, 255, 255), // 원하는 색상으로 변경
        ),
      ),
      body: Column(
        children: [
          // 스크린샷 영역 - Expanded로 유연하게 조정
          Expanded(
            child: RepaintBoundary(
              key: _screenshotKey,
              child: Container(
                color: theme.colorScheme.surface,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  // 전체 영역을 스크롤 가능하게
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 이미지 카드
                      if (_image != null)
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            constraints: const BoxConstraints(
                              maxHeight: 250, // 이미지 크기 줄임
                              maxWidth: 250,
                            ),
                            child: Image.file(_image!, fit: BoxFit.cover),
                          ),
                        )
                      else
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _isModelLoaded && !_isLoading
                                ? _pickImageAndRunInference
                                : null,
                            child: Container(
                              height: 180, // 높이 줄임
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 255, 255, 255),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate,
                                    size: 40, // 아이콘 크기 줄임
                                    color: const Color.fromARGB(
                                      255,
                                      81,
                                      34,
                                      13,
                                    ),
                                  ),
                                  const SizedBox(height: 12), // 간격 줄임
                                  Text(
                                    // "사진을 선택해주세요.",
                                    S.of(context)!.selectPicture,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: const Color.fromARGB(
                                        255,
                                        73,
                                        25,
                                        4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6), // 간격 줄임
                                  Text(
                                    // "(터치하여 선택)",
                                    S.of(context)!.selectPictureDesc,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: const Color.fromARGB(
                                        255,
                                        33,
                                        19,
                                        4,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 18, // 폰트 크기 줄임
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16), // 간격 줄임
                      // 로딩 또는 결과 표시
                      if (_isLoading)
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            maxHeight: 150, // 로딩 카드 높이 제한
                          ),
                          child: Card(
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(20.0), // 패딩 줄임
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      value: _loadingProgress,
                                      strokeWidth: 5, // 두께 줄임
                                      backgroundColor: const Color.fromARGB(
                                        255,
                                        255,
                                        238,
                                        3,
                                      ),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Color.fromARGB(255, 37, 13, 3),
                                          ),
                                    ),
                                    const SizedBox(height: 12), // 간격 줄임
                                    Text(
                                      //"AI가 외모를 분석 중입니다...",
                                      S.of(context)!.aiProcessingMsg,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            // 💡여기에 색상 속성을 추가합니다.
                                            color: const Color.fromARGB(
                                              255,
                                              81,
                                              34,
                                              13,
                                            ),
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 6), // 간격 줄임
                                    Text(
                                      '${(_loadingProgress * 100).toInt()}%',
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: const Color.fromARGB(
                                              255,
                                              81,
                                              34,
                                              13,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      else if (_resultText != "AI model is ready!" &&
                          _resultText != "Loading model...")
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            maxHeight: 180, // 결과 카드 높이 제한
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Card(
                            child: SingleChildScrollView(
                              // 결과 카드에 스크롤 추가
                              padding: const EdgeInsets.all(16.0), // 패딩 줄임
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.analytics,
                                    size: 28, // 아이콘 크기 줄임
                                    color: const Color.fromARGB(
                                      255,
                                      81,
                                      34,
                                      13,
                                    ),
                                  ),
                                  const SizedBox(height: 12), // 간격 줄임
                                  Text(
                                    _resultText,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          // titleLarge에서 변경
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: const Color.fromARGB(
                                            255,
                                            81,
                                            75,
                                            13,
                                          ),
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (_agePopupText != null) ...[
                                    const SizedBox(height: 12),
                                    FilledButton.tonalIcon(
                                      onPressed: () => _showAgeDialog(context),
                                      icon: Icon(
                                        _hasViewedAge
                                            ? Icons.visibility
                                            : Icons.visibility,
                                        size: 15,
                                        color: const Color.fromARGB(
                                          255,
                                          71,
                                          38,
                                          22,
                                        ),
                                      ),
                                      label: Text(
                                        _hasViewedAge
                                            ? S
                                                  .of(context)!
                                                  .wiseSayingButton //"시간과 관련된 명언 보기"
                                            : S
                                                  .of(context)!
                                                  .specificAgeButton, //"구체적인 나이를 알고 싶으신가요?"
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color.fromARGB(
                                            255,
                                            71,
                                            38,
                                            22,
                                          ),
                                        ),
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color.fromARGB(
                                          255,
                                          255,
                                          232,
                                          24,
                                        ),

                                        // Padding, shape 등 다른 스타일도 여기서 설정할 수 있습니다.
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 하단 버튼 영역 - 높이 최적화
          Container(
            width: double.infinity,
            // 하단 색상
            // color: const Color.fromARGB(255, 230, 230, 230),
            padding: EdgeInsets.fromLTRB(
              30.0,
              20.0, // 상단 패딩 줄임
              30.0,
              MediaQuery.of(context).padding.bottom + 15.0, // 하단 패딩 줄임
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // 최소 크기로 설정
              children: [
                if (_isImageSelected) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isModelLoaded && !_isLoading
                          ? _pickImageAndRunInference
                          : null,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        // '사진 다시 선택하기',
                        S.of(context)!.selectAgainPic,
                        style: TextStyle(
                          fontSize: 15, // 폰트 크기 줄임
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        // ✅ 여기에서 배경색을 설정합니다.
                        backgroundColor: const Color.fromARGB(255, 71, 38, 22),

                        // Padding, shape 등 다른 스타일도 여기서 설정할 수 있습니다.
                      ),
                    ),
                  ),
                ],

                // 저장 버튼 (조건부 표시)
                if (_canShareScreenshot) ...[
                  const SizedBox(height: 10), // 간격 줄임
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _takeScreenshotAndSave,
                      icon: const Icon(Icons.save_alt),
                      label: Text(
                        // '결과 이미지 저장',
                        S.of(context)!.savePic,
                        style: TextStyle(
                          fontSize: 15, // 폰트 크기 줄임
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 255, 230, 7),
                        foregroundColor: const Color.fromARGB(255, 81, 34, 13),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 12), // 간격 줄임
                // 하단 안내 문구
                Text(
                  //"*최종 학습된 AI 모델을 사용하므로 사진은 저장되지 않습니다."
                  S.of(context)!.bottomCaution,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color.fromARGB(255, 81, 34, 13),
                    fontSize: 13, // 폰트 크기 줄임
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
