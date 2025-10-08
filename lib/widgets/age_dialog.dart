import 'package:flutter/material.dart';
import 'package:facial_age_test_ai/util/lang/generated/l10n.dart';
import 'dart:math';

class AgeDialog {
  // _showAgeDialog 모달창
  static Future<void> showAgeDialog(
    BuildContext context,
    String agePopupText,
    int totalCount,
  ) async {
    if (agePopupText.isNotEmpty) {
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

      final size = MediaQuery.of(context).size;
      final aspectRatio = size.width / size.height;
      final isSquarish = aspectRatio > 0.56; // 반응형 구분

      final scaleFactor = isSquarish ? 0.8 : 1.0;

      // showDialog - 모달창 내부 영역
      await showDialog(
        context: context,
        builder: (BuildContext context) {
          final theme = Theme.of(context);
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Stack(
              children: [
                // 중앙: "추정 나이"
                Center(
                  child: Text(
                    S.of(context)!.estimatedAge,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 23 * scaleFactor,
                    ),
                  ),
                ),
                // 오른쪽 상단: 조회 횟수 배지
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10 * scaleFactor,
                      vertical: 6 * scaleFactor,
                    ),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 29, 10, 0),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 4 * scaleFactor),
                        Text(
                          'No. $totalCount',
                          style: TextStyle(
                            fontSize: 12 * scaleFactor,
                            fontWeight: FontWeight.bold,
                            color: const Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                      ],
                    ),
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
                    padding: EdgeInsets.all(20 * scaleFactor),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 81, 34, 13),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      agePopupText,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: const Color.fromARGB(255, 238, 238, 238),
                        fontWeight: FontWeight.bold,
                        fontSize: 28 * scaleFactor,
                      ),
                    ),
                  ),
                  SizedBox(height: 20 * scaleFactor),

                  // 명언 카드
                  Container(
                    padding: EdgeInsets.all(16 * scaleFactor),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer.withAlpha(50),
                      borderRadius: BorderRadius.circular(12),
                      // border: Border.all(
                      //   color: theme.colorScheme.outline.withAlpha(100),
                      // ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 8 * scaleFactor),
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
                      style: TextStyle(
                        fontSize: 15 * scaleFactor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
  }
}
