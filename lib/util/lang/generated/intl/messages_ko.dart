// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ko locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ko';

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "cancel": MessageLookupByLibrary.simpleMessage("취소"),
    "dark": MessageLookupByLibrary.simpleMessage("다크"),
    "delete": MessageLookupByLibrary.simpleMessage("삭제"),
    "deleteDialogDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 {텍스트에 외부변수 넣고 싶을떄}을 삭제할까요??",
    ),
    "deleteDialogSuccessToast": MessageLookupByLibrary.simpleMessage(
      "성공적으로 구매되었어요.",
    ),
    "en": MessageLookupByLibrary.simpleMessage("영어"),
    "ko": MessageLookupByLibrary.simpleMessage("한국어"),
    "language": MessageLookupByLibrary.simpleMessage("언어"),
    "light": MessageLookupByLibrary.simpleMessage("라이트"),
    "theme": MessageLookupByLibrary.simpleMessage("테마"),
  };
}
