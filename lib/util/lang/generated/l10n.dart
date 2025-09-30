// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `How old am I?`
  String get appTitle {
    return Intl.message('How old am I?', name: 'appTitle', desc: '', args: []);
  }

  /// `*Your facial photo is processed on your device only \nand is not stored separately.`
  String get mainCaution {
    return Intl.message(
      '*Your facial photo is processed on your device only \nand is not stored separately.',
      name: 'mainCaution',
      desc: '',
      args: [],
    );
  }

  /// `*Your facial photo is processed on your device only. \nIt is not saved or sent to any server.`
  String get bottomCaution {
    return Intl.message(
      '*Your facial photo is processed on your device only. \nIt is not saved or sent to any server.',
      name: 'bottomCaution',
      desc: '',
      args: [],
    );
  }

  /// `Results are for reference only, \nand may differ from reality. \n\n(Not for medical use)`
  String get dscriptCaution {
    return Intl.message(
      'Results are for reference only, \nand may differ from reality. \n\n(Not for medical use)',
      name: 'dscriptCaution',
      desc: '',
      args: [],
    );
  }

  /// `AI-Based Age Estimation Service.`
  String get subTitle {
    return Intl.message(
      'AI-Based Age Estimation Service.',
      name: 'subTitle',
      desc: '',
      args: [],
    );
  }

  /// `Analyze My Facial Age`
  String get mainButton {
    return Intl.message(
      'Analyze My Facial Age',
      name: 'mainButton',
      desc: '',
      args: [],
    );
  }

  /// `Please select a photo.`
  String get selectPicture {
    return Intl.message(
      'Please select a photo.',
      name: 'selectPicture',
      desc: '',
      args: [],
    );
  }

  /// `(Tap to select)`
  String get selectPictureDesc {
    return Intl.message(
      '(Tap to select)',
      name: 'selectPictureDesc',
      desc: '',
      args: [],
    );
  }

  /// `AI is analyzing your face...`
  String get aiProcessingMsg {
    return Intl.message(
      'AI is analyzing your face...',
      name: 'aiProcessingMsg',
      desc: '',
      args: [],
    );
  }

  /// `s - Estimated Age`
  String get predictAgeRange {
    return Intl.message(
      's - Estimated Age',
      name: 'predictAgeRange',
      desc: '',
      args: [],
    );
  }

  /// ` years old.`
  String get age {
    return Intl.message(' years old.', name: 'age', desc: '', args: []);
  }

  /// `Learn More`
  String get specificAgeButton {
    return Intl.message(
      'Learn More',
      name: 'specificAgeButton',
      desc: '',
      args: [],
    );
  }

  /// `Select another photo`
  String get selectAgainPic {
    return Intl.message(
      'Select another photo',
      name: 'selectAgainPic',
      desc: '',
      args: [],
    );
  }

  /// `Save image`
  String get savePic {
    return Intl.message('Save image', name: 'savePic', desc: '', args: []);
  }

  /// `The analysis result image \nhas been saved to your gallery.`
  String get savePicMsg {
    return Intl.message(
      'The analysis result image \nhas been saved to your gallery.',
      name: 'savePicMsg',
      desc: '',
      args: [],
    );
  }

  /// `Estimated Age`
  String get estimatedAge {
    return Intl.message(
      'Estimated Age',
      name: 'estimatedAge',
      desc: '',
      args: [],
    );
  }

  /// `Please select another photo. \n\nThe provided image is not suitable for analysis.`
  String get plsAnotherPicForNature {
    return Intl.message(
      'Please select another photo. \n\nThe provided image is not suitable for analysis.',
      name: 'plsAnotherPicForNature',
      desc: '',
      args: [],
    );
  }

  /// `Please select a different photo. \n\nInfant and toddler ages are not estimated.`
  String get plsAnotherPicForBaby {
    return Intl.message(
      'Please select a different photo. \n\nInfant and toddler ages are not estimated.',
      name: 'plsAnotherPicForBaby',
      desc: '',
      args: [],
    );
  }

  /// `It's difficult to analyze the face. \nPlease select a bright and clear frontal photo.`
  String get plsAnotherPicForEtc {
    return Intl.message(
      'It\'s difficult to analyze the face. \nPlease select a bright and clear frontal photo.',
      name: 'plsAnotherPicForEtc',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Settings`
  String get openSetting {
    return Intl.message('Settings', name: 'openSetting', desc: '', args: []);
  }

  /// `To save the age analysis \nresult screen to your gallery, \nphoto saving permission is required.`
  String get permitMsg {
    return Intl.message(
      'To save the age analysis \nresult screen to your gallery, \nphoto saving permission is required.',
      name: 'permitMsg',
      desc: '',
      args: [],
    );
  }

  /// `This app does not analyze inappropriate content (e.g., adult, violent, or hateful) for user safety. `
  String get warning {
    return Intl.message(
      'This app does not analyze inappropriate content (e.g., adult, violent, or hateful) for user safety. ',
      name: 'warning',
      desc: '',
      args: [],
    );
  }

  /// `For a more accurate age estimate, please crop or zoom in on the face in your photo.`
  String get adviceMsg {
    return Intl.message(
      'For a more accurate age estimate, please crop or zoom in on the face in your photo.',
      name: 'adviceMsg',
      desc: '',
      args: [],
    );
  }

  /// `We do not grow old. We grow riper.`
  String get wiseSaying_1 {
    return Intl.message(
      'We do not grow old. We grow riper.',
      name: 'wiseSaying_1',
      desc: '',
      args: [],
    );
  }

  /// `Growing old is mandatory, but growing up is optional.`
  String get wiseSaying_2 {
    return Intl.message(
      'Growing old is mandatory, but growing up is optional.',
      name: 'wiseSaying_2',
      desc: '',
      args: [],
    );
  }

  /// `Dost thou love life? Then do not squander time, for that's the stuff life is made of.`
  String get wiseSaying_3 {
    return Intl.message(
      'Dost thou love life? Then do not squander time, for that\'s the stuff life is made of.',
      name: 'wiseSaying_3',
      desc: '',
      args: [],
    );
  }

  /// `Age is a case of mind over matter. If you don't mind, it doesn't matter.`
  String get wiseSaying_4 {
    return Intl.message(
      'Age is a case of mind over matter. If you don\'t mind, it doesn\'t matter.',
      name: 'wiseSaying_4',
      desc: '',
      args: [],
    );
  }

  /// `As we get older, we don't lose things, we gain more. Wisdom, experience, and peace.`
  String get wiseSaying_5 {
    return Intl.message(
      'As we get older, we don\'t lose things, we gain more. Wisdom, experience, and peace.',
      name: 'wiseSaying_5',
      desc: '',
      args: [],
    );
  }

  /// `He that is a prodigal of his time will be a prodigal of his other possessions.`
  String get wiseSaying_6 {
    return Intl.message(
      'He that is a prodigal of his time will be a prodigal of his other possessions.',
      name: 'wiseSaying_6',
      desc: '',
      args: [],
    );
  }

  /// `Learn in your youth, understand in your old age.`
  String get wiseSaying_7 {
    return Intl.message(
      'Learn in your youth, understand in your old age.',
      name: 'wiseSaying_7',
      desc: '',
      args: [],
    );
  }

  /// `The most important thing is to decide how to use your time.`
  String get wiseSaying_8 {
    return Intl.message(
      'The most important thing is to decide how to use your time.',
      name: 'wiseSaying_8',
      desc: '',
      args: [],
    );
  }

  /// `The world begins to look more mysterious and beautiful as we get older.`
  String get wiseSaying_9 {
    return Intl.message(
      'The world begins to look more mysterious and beautiful as we get older.',
      name: 'wiseSaying_9',
      desc: '',
      args: [],
    );
  }

  /// `We measure the length of life not by the number of years, but by the moments we live.`
  String get wiseSaying_10 {
    return Intl.message(
      'We measure the length of life not by the number of years, but by the moments we live.',
      name: 'wiseSaying_10',
      desc: '',
      args: [],
    );
  }

  /// `When one page of life ends, another begins. Growing old is starting a new chapter.`
  String get wiseSaying_11 {
    return Intl.message(
      'When one page of life ends, another begins. Growing old is starting a new chapter.',
      name: 'wiseSaying_11',
      desc: '',
      args: [],
    );
  }

  /// `Age is an issue of mind over matter. If you don't mind, it doesn't matter.`
  String get wiseSaying_12 {
    return Intl.message(
      'Age is an issue of mind over matter. If you don\'t mind, it doesn\'t matter.',
      name: 'wiseSaying_12',
      desc: '',
      args: [],
    );
  }

  /// `Youth is a gift of nature, but age is a work of art.`
  String get wiseSaying_13 {
    return Intl.message(
      'Youth is a gift of nature, but age is a work of art.',
      name: 'wiseSaying_13',
      desc: '',
      args: [],
    );
  }

  /// `Time is originally long, but the busy shorten it themselves. Heaven and earth are originally wide, but the vulgar narrow it themselves.`
  String get wiseSaying_14 {
    return Intl.message(
      'Time is originally long, but the busy shorten it themselves. Heaven and earth are originally wide, but the vulgar narrow it themselves.',
      name: 'wiseSaying_14',
      desc: '',
      args: [],
    );
  }

  /// `Every person's future is determined by how they use the time given to them.`
  String get wiseSaying_15 {
    return Intl.message(
      'Every person\'s future is determined by how they use the time given to them.',
      name: 'wiseSaying_15',
      desc: '',
      args: [],
    );
  }

  /// `Trust no future, however pleasant! Let the dead past bury its dead! Act, act in the living present!`
  String get wiseSaying_16 {
    return Intl.message(
      'Trust no future, however pleasant! Let the dead past bury its dead! Act, act in the living present!',
      name: 'wiseSaying_16',
      desc: '',
      args: [],
    );
  }

  /// `People value money more than time, but the time lost cannot be bought with money.`
  String get wiseSaying_17 {
    return Intl.message(
      'People value money more than time, but the time lost cannot be bought with money.',
      name: 'wiseSaying_17',
      desc: '',
      args: [],
    );
  }

  /// `The time you enjoy wasting is not wasted time.`
  String get wiseSaying_18 {
    return Intl.message(
      'The time you enjoy wasting is not wasted time.',
      name: 'wiseSaying_18',
      desc: '',
      args: [],
    );
  }

  /// `There is no time so far away as a minute ago.`
  String get wiseSaying_19 {
    return Intl.message(
      'There is no time so far away as a minute ago.',
      name: 'wiseSaying_19',
      desc: '',
      args: [],
    );
  }

  /// `A person who can control time can control life.`
  String get wiseSaying_20 {
    return Intl.message(
      'A person who can control time can control life.',
      name: 'wiseSaying_20',
      desc: '',
      args: [],
    );
  }

  /// `The busiest man has the most leisure. A man who works hard in the end gets a great reward.`
  String get wiseSaying_21 {
    return Intl.message(
      'The busiest man has the most leisure. A man who works hard in the end gets a great reward.',
      name: 'wiseSaying_21',
      desc: '',
      args: [],
    );
  }

  /// `Time is a capital given to everyone equally. The one who uses this capital well will be victorious.`
  String get wiseSaying_22 {
    return Intl.message(
      'Time is a capital given to everyone equally. The one who uses this capital well will be victorious.',
      name: 'wiseSaying_22',
      desc: '',
      args: [],
    );
  }

  /// `Time does not change us. It just unfolds us.`
  String get wiseSaying_23 {
    return Intl.message(
      'Time does not change us. It just unfolds us.',
      name: 'wiseSaying_23',
      desc: '',
      args: [],
    );
  }

  /// `A man who is 40 years old is responsible for his own face.`
  String get wiseSaying_24 {
    return Intl.message(
      'A man who is 40 years old is responsible for his own face.',
      name: 'wiseSaying_24',
      desc: '',
      args: [],
    );
  }

  /// `As one gets older, joy decreases but interest increases.`
  String get wiseSaying_25 {
    return Intl.message(
      'As one gets older, joy decreases but interest increases.',
      name: 'wiseSaying_25',
      desc: '',
      args: [],
    );
  }

  /// `We do not stop playing because we grow old; we grow old because we stop playing.`
  String get wiseSaying_26 {
    return Intl.message(
      'We do not stop playing because we grow old; we grow old because we stop playing.',
      name: 'wiseSaying_26',
      desc: '',
      args: [],
    );
  }

  /// `Just because you're getting older doesn't mean you're getting wiser. You just get more cautious.`
  String get wiseSaying_27 {
    return Intl.message(
      'Just because you\'re getting older doesn\'t mean you\'re getting wiser. You just get more cautious.',
      name: 'wiseSaying_27',
      desc: '',
      args: [],
    );
  }

  /// `Youth is a gift of nature, but age is a work of art.`
  String get wiseSaying_28 {
    return Intl.message(
      'Youth is a gift of nature, but age is a work of art.',
      name: 'wiseSaying_28',
      desc: '',
      args: [],
    );
  }

  /// `Wrinkles should merely indicate where smiles have been.`
  String get wiseSaying_29 {
    return Intl.message(
      'Wrinkles should merely indicate where smiles have been.',
      name: 'wiseSaying_29',
      desc: '',
      args: [],
    );
  }

  /// `The best thing about getting older is that you don't lose all the other ages you've been.`
  String get wiseSaying_30 {
    return Intl.message(
      'The best thing about getting older is that you don\'t lose all the other ages you\'ve been.',
      name: 'wiseSaying_30',
      desc: '',
      args: [],
    );
  }

  /// `Only JPG, JPEG, and PNG files are allowed.`
  String get allowFiles {
    return Intl.message(
      'Only JPG, JPEG, and PNG files are allowed.',
      name: 'allowFiles',
      desc: '',
      args: [],
    );
  }

  /// `The maximum file size has been exceeded. \nPlease select a new image.`
  String get allowFileSize {
    return Intl.message(
      'The maximum file size has been exceeded. \nPlease select a new image.',
      name: 'allowFileSize',
      desc: '',
      args: [],
    );
  }

  /// `Invalid image file.`
  String get invalidFile {
    return Intl.message(
      'Invalid image file.',
      name: 'invalidFile',
      desc: '',
      args: [],
    );
  }

  /// `Invalid image format. \nPlease select a valid JPG or PNG file.`
  String get invalidImageFormat {
    return Intl.message(
      'Invalid image format. \nPlease select a valid JPG or PNG file.',
      name: 'invalidImageFormat',
      desc: '',
      args: [],
    );
  }

  /// `Memory is running low. \nPlease close other apps and try again.`
  String get errorModelLoad {
    return Intl.message(
      'Memory is running low. \nPlease close other apps and try again.',
      name: 'errorModelLoad',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during image analysis. \nPlease select another image.`
  String get errorImageAnalysis {
    return Intl.message(
      'An error occurred during image analysis. \nPlease select another image.',
      name: 'errorImageAnalysis',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Notice`
  String get privacyNoticeTitle {
    return Intl.message(
      'Privacy Notice',
      name: 'privacyNoticeTitle',
      desc: '',
      args: [],
    );
  }

  /// `The facial photo used for analysis was immediately deleted from memory. For your convenience, the facial photo and results are displayed on your device screen only.`
  String get privacyNoticeContent {
    return Intl.message(
      'The facial photo used for analysis was immediately deleted from memory. For your convenience, the facial photo and results are displayed on your device screen only.',
      name: 'privacyNoticeContent',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'vi'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
