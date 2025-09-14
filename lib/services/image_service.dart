import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';

class ImageService {
  // 스크린샷을 찍고 갤러리에 저장하는 함수
  static Future<void> takeScreenshotAndSave(
    GlobalKey screenshotKey,
    BuildContext context,
  ) async {
    try {
      RenderRepaintBoundary boundary =
          screenshotKey.currentContext!.findRenderObject()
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
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  S.of(context)!.savePicMsg, // "갤러리에 저장되었습니다.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                backgroundColor: Color.fromARGB(255, 81, 34, 13),
              ),
            );
          }
        } else {
          throw Exception('Failed to save to gallery.');
        }
      }
    } catch (e) {
      print('Screenshot save error.: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Screenshot save error.: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
