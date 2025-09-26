import 'package:facial_age_test_ai/main.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'dart:math';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';

class TFLiteService with WidgetsBindingObserver {
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isModelLoaded = false;
  bool _hasLoadError = false;

  bool get isModelLoaded => _isModelLoaded;

  //
  // void checkMemory(String operation) {
  //   if (kDebugMode) {
  //     Future.delayed(Duration(milliseconds: 100), () {
  //       final rss = ProcessInfo.currentRss;
  //       print('$operation: ${(rss / 1024 / 1024).toStringAsFixed(2)} MB');
  //     });
  //   }
  // }
  //

  TFLiteService() {
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // debugPrint('AppLifecycleState: $state');

    if (_hasLoadError && state == AppLifecycleState.resumed) {
      final currentRoute = MyApp.navigatorKey.currentState?.overlay?.context;

      if (currentRoute != null) {
        MyApp.navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    }

    // 에러시 화면이동 확인_로직
    // if (state == AppLifecycleState.resumed) {
    //   final currentRoute = MyApp.navigatorKey.currentState?.overlay?.context;
    //   if (currentRoute != null) {
    //     MyApp.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    //   }
    // }

    if (state == AppLifecycleState.detached) {
      dispose(); // 메모리 해제
    }
  }

  // 모델과 레이블 파일을 로드합니다.
  Future<String> loadModel(BuildContext context, {int retryCount = 0}) async {
    // if (_isModelLoaded) {
    //   _interpreter?.close();
    //   _isModelLoaded = false;
    // }
    if (_interpreter != null) {
      _interpreter?.close();
      _interpreter = null;
    }
    try {
      // _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite');
      final options = InterpreterOptions()..threads = 1;
      _interpreter = await Interpreter.fromAsset(
        'assets/model_unquant.tflite',
        options: options,
      );

      _labels = await _loadLabels(context);
      _isModelLoaded = true;
      _hasLoadError = false;
      //
      // checkMemory("model");
      //
      return "AI model is ready!";
    } catch (e) {
      _isModelLoaded = false;
      _hasLoadError = true;

      if (kDebugMode) {
        print("Failed to load model: $e");
      }
      return S.of(context)!.errorModelLoad;
    }
  }

  // 레이블 파일을 읽어와 리스트로 반환합니다.
  Future<List<String>> _loadLabels(BuildContext context) async {
    final labelsData = await DefaultAssetBundle.of(
      context,
    ).loadString('assets/labels.txt');
    return labelsData
        .split('\n')
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();
  }

  // 이미지 추론을 실행합니다.
  Future<Map<String, dynamic>> runInference(
    File imageFile,
    BuildContext context,
  ) async {
    Float32List? inputTensor; // 변수 선언 추가
    Float32List? outputData; // 변수 선언 추가
    try {
      // 1. 이미지 전처리
      inputTensor = await _preProcessImage(imageFile, context);
      // 2. 텐서 reshape
      final reshapedInput = inputTensor.reshape([1, 224, 224, 3]);
      final outputTensor = _interpreter?.getOutputTensor(0);
      final outputShape = outputTensor!.shape;

      // 3. 출력 버퍼 생성
      outputData = Float32List(outputShape[0] * outputShape[1]);

      final inputs = [reshapedInput];
      final outputs = {0: outputData.buffer};

      _interpreter?.runForMultipleInputs(inputs, outputs);

      final List<double> output = outputData.buffer.asFloat32List();
      if (kDebugMode) {
        // print("Model output: $output");
      }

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
      final randomDigit = (random.nextInt(10) < 2)
          ? random.nextInt(2) + 8
          : random.nextInt(6) + 2;

      return {
        'maxIndex': maxIndex,
        'confidence': confidence,
        'ageGroups': ageGroups,
        'randomDigit': randomDigit,
      };
    } catch (e) {
      if (kDebugMode) {
        print("Recognition error: $e");
      }
      throw Exception(S.of(context)!.errorImageAnalysis);
    } finally {
      // 메모리 즉시 해제
      inputTensor = null;
      outputData = null;
      //
      // checkMemory("image");
      //
    }
  }

  // 이미지를 모델이 요구하는 형식으로 전처리합니다.
  Future<Float32List> _preProcessImage(
    File imageFile,
    BuildContext context,
  ) async {
    img.Image? rawImage;
    try {
      final imageBytes = await imageFile.readAsBytes();
      rawImage = img.decodeImage(imageBytes);
      if (rawImage == null) throw Exception(S.of(context)!.invalidImageFormat);
    } catch (e) {
      throw Exception(S.of(context)!.invalidImageFormat);
    }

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

  // 기존 dispose 메서드 수정
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    if (_isModelLoaded) {
      _interpreter?.close();
      _isModelLoaded = false; // 상태 업데이트
      _labels?.clear();
      _interpreter = null;
      _labels = null;
    }
    //
    // checkMemory("dispose");
    //
  }
}
