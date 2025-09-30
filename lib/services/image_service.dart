import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'package:permission_handler/permission_handler.dart';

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

      final size = MediaQuery.of(context).size;
      final aspectRatio = size.width / size.height;
      final isSquarish = aspectRatio > 0.56; // 반응형 구분

      final scaleFactor = isSquarish ? 0.8 : 1.0;

      if (byteData != null) {
        Uint8List pngBytes = byteData.buffer.asUint8List();

        // 갤러리에 저장
        final result = await ImageGallerySaver.saveImage(pngBytes);

        if (result['isSuccess'] == true) {
          if (context.mounted) {
            // iOS 제한된 접근 상태 체크
            if (Platform.isIOS) {
              var status = await Permission.photos.status;
              if (status.isLimited) {
                // 제한된 접근용 메시지
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      S.of(context)!.savePicMsg,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11 * scaleFactor,
                      ),
                    ),
                    backgroundColor: Color.fromARGB(255, 255, 165, 0), // 주황색
                    duration: Duration(seconds: 4),
                  ),
                );
                return;
              }
            }

            // 기존 성공 메시지 (승인됨 상태)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  S.of(context)!.savePicMsg, // "갤러리에 저장되었습니다.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18 * scaleFactor,
                  ),
                ),
                backgroundColor: Color.fromARGB(255, 81, 34, 13),
              ),
            );
          }
        } else {
          throw Exception(
            Text(S.of(context)!.permitMsg, style: TextStyle(fontSize: 12)),
          );
        }
      }
    } catch (e) {
      // print('Screenshot save error.: $e');
      if (context.mounted) {
        final size = MediaQuery.of(context).size;
        final aspectRatio = size.width / size.height;
        final isSquarish = aspectRatio > 0.56; // 반응형 구분

        final scaleFactor = isSquarish ? 0.8 : 1.0;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center, // 가로 중앙 정렬
              children: [
                SizedBox(width: 30 * scaleFactor),
                Text(
                  S.of(context)!.permitMsg, //갤러리에 이미지를 저장하려면 권한이 필요합니다
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14 * scaleFactor,
                  ),
                ),
                SizedBox(width: 10 * scaleFactor), // 텍스트와 버튼 사이에 여백 추가
                ElevatedButton(
                  onPressed: () => openAppSettings(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.5 * scaleFactor,
                      vertical: 6 * scaleFactor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    S.of(context)!.openSetting,
                    style: TextStyle(fontSize: 12 * scaleFactor),
                  ), // 설정 열기
                ),
              ],
            ),
            backgroundColor: const Color.fromARGB(255, 235, 128, 14),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}
