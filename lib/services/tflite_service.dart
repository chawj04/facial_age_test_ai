import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'dart:math';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';

class TFLiteService {
  late Interpreter _interpreter;
  late List<String> _labels;
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  // 모델과 레이블 파일을 로드합니다.
  Future<String> loadModel(BuildContext context) async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite');
      _labels = await _loadLabels(context);
      _isModelLoaded = true;
      return "AI model is ready!";
    } catch (e) {
      _isModelLoaded = false;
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
    try {
      final inputTensor = await _preProcessImage(imageFile, context);

      final reshapedInput = inputTensor.reshape([1, 224, 224, 3]);

      final outputTensor = _interpreter.getOutputTensor(0);
      final outputShape = outputTensor.shape;
      final outputData = Float32List(outputShape[0] * outputShape[1]);

      final inputs = [reshapedInput];
      final outputs = {0: outputData.buffer};

      _interpreter.runForMultipleInputs(inputs, outputs);

      final List<double> output = outputData.buffer.asFloat32List();
      if (kDebugMode) {
        print("Model output: $output");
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
      // final randomDigit = random.nextInt(10);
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
    }
  }

  // 이미지를 모델이 요구하는 형식으로 전처리합니다.
  Future<Float32List> _preProcessImage(
    File imageFile,
    BuildContext context,
  ) async {
    img.Image? rawImage;
    try {
      rawImage = img.decodeImage(imageFile.readAsBytesSync());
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

  void dispose() {
    if (_isModelLoaded) {
      _interpreter.close();
    }
  }
}
