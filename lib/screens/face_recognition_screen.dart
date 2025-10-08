import 'package:facial_age_test_ai/admob.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'package:facial_age_test_ai/services/tflite_service.dart';
import 'package:facial_age_test_ai/services/image_service.dart';
import 'package:facial_age_test_ai/widgets/age_dialog.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FaceRecognitionScreen extends StatefulWidget {
  final bool showAdviceOnStart;

  const FaceRecognitionScreen({super.key, this.showAdviceOnStart = false});

  @override
  State<FaceRecognitionScreen> createState() => _FaceRecognitionScreenState();
}

class _FaceRecognitionScreenState extends State<FaceRecognitionScreen> {
  final TFLiteService _tfliteService = TFLiteService();
  File? _image;
  String _resultText = 'Loading model...';
  String? _agePopupText;
  bool _isLoading = false; // 로딩 상태를 관리하는 변수
  double _loadingProgress = 0.0; // 로딩 진행률을 관리하는 변수
  bool _isImageSelected = false; // 이미지 선택 상태를 관리하는 변수 추가
  bool _canShareScreenshot = false; // 스크린샷 공유 가능 여부를 관리하는 변수
  static int _imageProcessCount = 0; // 광고횟수 조절 +static(앱 전체 유지)
  static int _totalAnalysisCount = 0; // 총 조회 횟수 카운터 +static(앱 전체 유지)

  // 허용된 확장자를 정적 Set으로 정의 (성능 최적화)
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png'};

  // 스크린샷을 위한 GlobalKey 추가
  final GlobalKey _screenshotKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadModel();
    _loadAnalysisCount(); // 저장된 조회 횟수 불러오기

    // 최초 실행 시 advice dialog 표시
    if (widget.showAdviceOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showInfoDialog(context);
      });
    }
  }

  // 저장된 조회 횟수 불러오기
  Future<void> _loadAnalysisCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalAnalysisCount = prefs.getInt('totalAnalysisCount') ?? 0;
    });
  }

  // 조회 횟수 증가 및 저장
  Future<void> _incrementAndSaveCount() async {
    _totalAnalysisCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalAnalysisCount', _totalAnalysisCount);
  }

  // 모델 로딩
  Future<void> _loadModel() async {
    final result = await _tfliteService.loadModel(context);
    setState(() {
      // "AI model is already ready!" 메시지는 사용자에게 표시하지 않음
      if (result == "AI model is already ready!") {
        _resultText = "";
      } else {
        _resultText = result;
      }
    });
  }

  Future<void> _pickImageAndRunInference() async {
    if (!_tfliteService.isModelLoaded || _isLoading) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 320, // 최대 가로 320px
      maxHeight: 320, // 최대 세로 320px
      imageQuality: 80, // JPEG 품질 80% (크기 vs 품질 균형)
    );
    if (pickedFile == null) return;

    // 1. 파일 확장자 검증 (최고 성능 최적화)
    final pickedPath = pickedFile.path.toLowerCase();

    // endsWith()로 직접 비교 (substring 생성 없음, 가장 일반적인 순서)
    if (!(pickedPath.endsWith('.jpg') ||
        pickedPath.endsWith('.png') ||
        pickedPath.endsWith('.jpeg'))) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.of(context)!.allowFiles,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // 이미지 보안 검증 (확장자 검증 통과 후 File 객체 생성)
    final imageFile = File(pickedFile.path);

    // 2. 파일 헤더 검증 우선 (보안 강화 - 8바이트만 읽어서 빠른 검증)
    List<int> bytes;
    try {
      bytes = await imageFile.openRead(0, 8).first;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.of(context)!.invalidFile,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    if (bytes.length < 8) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.of(context)!.invalidFile,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // PNG 헤더 검증 (89 50 4E 47)
    bool isValidPNG =
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    // JPEG 헤더 검증 (FF D8 FF)
    bool isValidJPEG = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;

    if (!isValidPNG && !isValidJPEG) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.of(context)!.invalidImageFormat,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // 3. 파일 크기 검증 (헤더 검증 통과 후)
    final fileSize = await imageFile.length();
    const maxSize = 2.5 * 1024 * 1024; // 2.5MB
    if (fileSize > maxSize) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.of(context)!.allowFileSize,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    // 이전 이미지가 있으면 메모리에서 정리
    if (_image != null) {
      _image = null;
      // 이미지 캐시 정리
      PaintingBinding.instance.imageCache.clearLiveImages();
    }
    setState(() {
      _image = imageFile;
      _resultText = 'Recognizing...';
      _isLoading = true; // 로딩 시작
      _loadingProgress = 0.0;
      _isImageSelected = true;
      _agePopupText = null; // 새로운 이미지 선택 시 팝업 텍스트 초기화
      _canShareScreenshot = false; // 새로운 이미지 선택 시 스크린샷 공유 불가능으로 설정
    });

    // 잠깐 로딩 시작하는 모습 보여주기
    for (int i = 1; i <= 4; i++) {
      await Future.delayed(Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _loadingProgress = i / 60;
      });
    }
    //전면광고 사진선택 -> 분석 로딩바 -> 광고 -> 다시 분석 로딩바
    //광고는 분석 3회당 1회
    _imageProcessCount++;
    if (_imageProcessCount % 3 == 0) {
      final admobHandler = AdmobHandler();
      try {
        await admobHandler.loadInterstitialAd();
        await admobHandler.showInterstitialAd();
      } catch (e) {
        debugPrint('광고 로드 실패: $e');
      }
      _imageProcessCount = 0;
    }

    // 광고 후 추가 메모리 정리
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    // 로딩 진행률을 0.45초마다 2~3%씩 업데이트하여 100%까지 채웁니다.
    for (int i = 4; i <= 40; i++) {
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() {
        _loadingProgress = i / 40.0;
      });
    }

    try {
      final result = await _tfliteService.runInference(_image!, context);

      final int maxIndex = result['maxIndex'];
      final double confidence = result['confidence'];
      final List<String> ageGroups = result['ageGroups'];
      final int randomDigit = result['randomDigit'];

      setState(() {
        _isLoading = false; // 로딩 종료
        HapticFeedback.mediumImpact(); // 햅틱추가

        if (maxIndex >= 0 && maxIndex < ageGroups.length) {
          if (maxIndex == 0) {
            _resultText =
                "${S.of(context)!.plsAnotherPicForNature}"; //부적절한 이미지는 분석할 수 없습니다.
            _agePopupText = null;
          } else if (maxIndex == 8) {
            _resultText =
                "${S.of(context)!.plsAnotherPicForBaby}"; //영유아-사진을 다시 선택해주세요!
            _agePopupText = null;
          } else if (confidence > 0.4) {
            final decade = int.parse(ageGroups[maxIndex].substring(0, 2));
            final estimatedAge = decade + randomDigit;
            // _resultText ="${ageGroups[maxIndex]}${S.of(context)!.predictAgeRange}"; //"대로 추정됩니다.",
            _resultText =
                "${getLocalizedAgeGroup(maxIndex, ageGroups, context)}${S.of(context)!.predictAgeRange}";
            _agePopupText = "$estimatedAge${S.of(context)!.age}"; //"살"

            // 성공한 분석만 카운트 증가 및 저장
            _incrementAndSaveCount();

            // 분석 완료 후 개인정보 안내 모달만 표시
            Future.delayed(Duration(milliseconds: 300), () {
              if (mounted) {
                _showPrivacyNoticeDialog(context);
              }
            });
          } else {
            _resultText =
                "${S.of(context)!.plsAnotherPicForEtc}"; //etc-사진을 다시 선택해주세요!
            _agePopupText = null;
          }
        } else {
          _resultText = "${S.of(context)!.errorImageAnalysis}";
          _agePopupText = null;
        }
      });
    } catch (e) {
      setState(() {
        _resultText = "${S.of(context)!.errorImageAnalysis}";

        _isLoading = false;
      });
    }
  }

  String getLocalizedAgeGroup(
    int maxIndex,
    List<String> ageGroups,
    BuildContext context,
  ) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    // 언어 확인!
    // print(currentLocale);

    // 언어별 연령대 그룹 정의
    final Map<String, List<String>> localizedAgeGroups = {
      'vi': [
        'Exception', // Exception (0)
        'Tuổi ước tính: tuổi vị thành niên', // 10s (1)
        'Tuổi ước tính: độ tuổi 20', // 20s (2)
        'Tuổi ước tính: độ tuổi 30', // 30s (3)
        'Tuổi ước tính: độ tuổi 40', // 40s (4)
        'Tuổi ước tính: độ tuổi 50', // 50s (5)
        'Tuổi ước tính: độ tuổi 60', // 60s (6)
        'Tuổi ước tính: độ tuổi 70', // 70s (7)
        'Childhood', // Childhood (8)
      ],
      'zh': [
        'Exception', // Exception (0)
        "預估年齡：十幾歲", // 10s (1)
        "預估年齡：二十幾歲", // 20s (2)
        "預估年齡：三十幾歲", // 30s (3)
        "預估年齡：四十幾歲", // 40s (4)
        "預估年齡：五十幾歲", // 50s (5)
        "預估年齡：六十幾歲", // 60s (6)
        "預估年齡：七十幾歲", // 70s (7)
        'Childhood', // Childhood (8)
      ],
    };

    // 현재 언어의 번역이 있으면 사용, 없으면 기본값(영어) 사용
    return localizedAgeGroups[currentLocale]?[maxIndex] ?? ageGroups[maxIndex];
  }

  // 개인정보 처리 안내 모달 표시
  Future<void> _showPrivacyNoticeDialog(BuildContext context) async {
    final size = MediaQuery.of(context).size;
    final aspectRatio = size.width / size.height;
    final isSquarish = aspectRatio > 0.56;
    final scaleFactor = isSquarish ? 0.8 : 1.0;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            S.of(context)!.privacyNoticeTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22 * scaleFactor,
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 81, 34, 13),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.privacy_tip_outlined,
                size: 40 * scaleFactor,
                color: const Color.fromARGB(255, 81, 34, 13),
              ),
              SizedBox(height: 15 * scaleFactor),
              Text(
                S.of(context)!.privacyNoticeContent,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16 * scaleFactor, height: 1.5),
              ),
            ],
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  child: Text(
                    S.of(context)!.confirm,
                    style: TextStyle(
                      fontSize: 14 * scaleFactor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 244, 222, 22),
                    foregroundColor: const Color.fromARGB(255, 81, 34, 13),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // 나이 다이얼로그 표시
  Future<void> _showAgeDialog(BuildContext context) async {
    if (_agePopupText != null) {
      await AgeDialog.showAgeDialog(context, _agePopupText!, _totalAnalysisCount);

      // 모달창이 닫힌 후, _resultText를 구체적인 나이로 업데이트하고 스크린샷 공유 가능으로 설정
      setState(() {
        _resultText = '${S.of(context)!.estimatedAge}: $_agePopupText';
        _canShareScreenshot = true; // 모달창이 닫힌 후 스크린샷 공유 가능
        // _agePopupText = null; // 버튼이 다시 나타나지 않도록 초기화
      });
    }
  }

  // 스크린샷 저장
  Future<void> _takeScreenshotAndSave() async {
    await ImageService.takeScreenshotAndSave(_screenshotKey, context);
  }

  // 정보 다이얼로그 표시
  void _showInfoDialog(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final aspectRatio = size.width / size.height;
    final isSquarish = aspectRatio > 0.56; // 반응형 구분

    final scaleFactor = isSquarish ? 0.8 : 1.0;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tips_and_updates_outlined,
                size: 40 * scaleFactor,
                color: const Color.fromARGB(255, 81, 34, 13),
              ),
              SizedBox(height: 20 * scaleFactor),
              Text(
                S.of(context)!.adviceMsg,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  child: Text(
                    S.of(context)!.confirm,
                    style: TextStyle(
                      fontSize: 14 * scaleFactor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 244, 222, 22),
                    foregroundColor: const Color.fromARGB(255, 81, 34, 13),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    // _tfliteService.dispose();
    // super.dispose();

    // 이미지 파일 참조 정리
    _image = null;

    // 텍스트 데이터 정리
    _resultText = '';
    _agePopupText = null;

    // 이미지 캐시 정리
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    _tfliteService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final aspectRatio = size.width / size.height;
    final isSquarish = aspectRatio > 0.56; // 반응형 구분

    final scaleFactor = isSquarish ? 0.8 : 1.0;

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
        actions: [
          IconButton(
            icon: const Icon(
              Icons.info_outline,
              color: Color.fromARGB(255, 255, 255, 255),
            ),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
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
                padding: EdgeInsets.all(16 * scaleFactor),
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
                            constraints: BoxConstraints(
                              maxHeight: 230 * scaleFactor, // 이미지 크기 줄임
                              maxWidth: 230 * scaleFactor,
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
                            onTap: _tfliteService.isModelLoaded && !_isLoading
                                ? () {
                                    HapticFeedback.selectionClick();
                                    _pickImageAndRunInference();
                                  }
                                : null,
                            child: Container(
                              height: 180 * scaleFactor, // 높이 줄임
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 255, 255, 255),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate,
                                    size: 40 * scaleFactor, // 아이콘 크기 줄임
                                    color: const Color.fromARGB(
                                      255,
                                      81,
                                      34,
                                      13,
                                    ),
                                  ),
                                  SizedBox(height: 12 * scaleFactor), // 간격 줄임
                                  Text(
                                    // "사진을 선택해주세요.",
                                    S.of(context)!.selectPicture,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontSize: 25 * scaleFactor,
                                      color: const Color.fromARGB(
                                        255,
                                        73,
                                        25,
                                        4,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 6 * scaleFactor), // 간격 줄임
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
                                      fontSize: 18 * scaleFactor, // 폰트 크기 줄임
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 16 * scaleFactor), // 간격 줄임
                      // 로딩 또는 결과 표시
                      if (_isLoading)
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxHeight: 150 * scaleFactor, // 로딩 카드 높이 제한
                          ),
                          child: Card(
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: EdgeInsets.all(
                                  18.0 * scaleFactor,
                                ), // 패딩 줄임
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      value: _loadingProgress,
                                      strokeWidth: 6 * scaleFactor, // 두께 줄임
                                      backgroundColor: const Color.fromARGB(
                                        255,
                                        244,
                                        222,
                                        22,
                                      ),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Color.fromARGB(255, 37, 13, 3),
                                          ),
                                    ),
                                    SizedBox(height: 12 * scaleFactor), // 간격 줄임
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
                                            fontSize: 21 * scaleFactor,
                                          ),
                                    ),
                                    SizedBox(height: 6 * scaleFactor), // 간격 줄임
                                    Text(
                                      '${(_loadingProgress * 100).toInt()}%',
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: const Color.fromARGB(
                                              255,
                                              102,
                                              42,
                                              14,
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
                          _resultText != "Loading model..." &&
                          _resultText.isNotEmpty)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 240 * scaleFactor, // 결과 카드 높이 제한 추가 증가
                          ),
                          child: Card(
                            child: SingleChildScrollView(
                              // 결과 카드에 스크롤 추가
                              padding: EdgeInsets.all(
                                20.0 * scaleFactor,
                              ), // 패딩 줄임
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.insights,
                                    size: 28 * scaleFactor, // 아이콘 크기 줄임
                                    color: const Color.fromARGB(
                                      255,
                                      81,
                                      34,
                                      13,
                                    ),
                                  ),
                                  SizedBox(height: 12 * scaleFactor), // 간격 줄임
                                  Text(
                                    _resultText,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      // titleLarge에서 변경
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18 * scaleFactor,
                                      color: const Color.fromARGB(
                                        255,
                                        81,
                                        34,
                                        13,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (_agePopupText != null) ...[
                                    SizedBox(height: 12 * scaleFactor),
                                    Container(
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 20.0 * scaleFactor,
                                      ), // 양옆 마진
                                      child: FilledButton.tonalIcon(
                                        icon: Icon(
                                          Icons.manage_search,
                                          size: 25 * scaleFactor,
                                          color: Color.fromARGB(
                                            255,
                                            71,
                                            38,
                                            22,
                                          ),
                                        ),
                                        onPressed: () {
                                          HapticFeedback.lightImpact();
                                          _showAgeDialog(context);
                                        },
                                        label: Text(
                                          S
                                              .of(context)!
                                              .specificAgeButton, //"자세히 보기"
                                          style: TextStyle(
                                            fontSize: 16 * scaleFactor,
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
                                          elevation: 5.0, // 기본 음영
                                          shadowColor: Colors.black.withOpacity(
                                            0.3,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 50.0 * scaleFactor,
                                            vertical: 8.0 * scaleFactor,
                                          ), // 음영 색상
                                        ),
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

          // 경고문
          Card(
            color: const Color.fromARGB(255, 255, 255, 255),
            margin: EdgeInsets.symmetric(
              horizontal: 2.0 * scaleFactor,
              vertical: 1.0 * scaleFactor,
            ),
            elevation: 4, // 그림자 깊이
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: 31.0 * scaleFactor, // 왼쪽
                right: 31.0 * scaleFactor, // 오른쪽
                top: 5.0 * scaleFactor, // 위쪽
                bottom: 10.0 * scaleFactor, // 아래쪽
              ),
              child: Text(
                //  "warning": "성인, 폭력, 혐오성 콘텐츠는 분석하지 않습니다.",
                S.of(context)!.warning,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * scaleFactor,
                  color: const Color.fromARGB(223, 139, 137, 137),
                  fontWeight: FontWeight.bold,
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
              30.0 * scaleFactor,
              20.0 * scaleFactor, // 상단 패딩 줄임
              30.0 * scaleFactor,
              MediaQuery.of(context).padding.bottom + 15.0, // 하단 패딩 줄임
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // 최소 크기로 설정
              children: [
                if (_isImageSelected) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _tfliteService.isModelLoaded && !_isLoading
                          ? () {
                              HapticFeedback.lightImpact(); // ← 햅틱 추가!
                              _pickImageAndRunInference();
                            }
                          : null,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        // '사진 다시 선택하기',
                        S.of(context)!.selectAgainPic,
                        style: TextStyle(
                          fontSize: 15 * scaleFactor, // 폰트 크기 줄임
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 71, 38, 22),
                      ),
                    ),
                  ),
                ],

                // 저장 버튼 (조건부 표시)
                if (_canShareScreenshot) ...[
                  SizedBox(height: 9 * scaleFactor), // 간격 줄임
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _takeScreenshotAndSave,
                      icon: const Icon(Icons.save_alt),
                      label: Text(
                        // '결과 이미지 저장',
                        S.of(context)!.savePic,
                        style: TextStyle(
                          fontSize: 15 * scaleFactor, // 폰트 크기 줄임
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

                SizedBox(height: 10 * scaleFactor), // 간격 줄임
                // 하단 안내 문구
                Text(
                  //"*최종 학습된 AI 모델을 사용하므로 사진은 저장되지 않습니다."
                  S.of(context)!.bottomCaution,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color.fromARGB(255, 81, 34, 13),
                    fontSize: 12 * scaleFactor, // 폰트 크기 줄임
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
