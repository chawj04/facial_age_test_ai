import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:async';

class AdmobHandler {
  // 싱글톤 구현
  static final AdmobHandler _instance = AdmobHandler._internal();
  factory AdmobHandler() => _instance;
  AdmobHandler._internal();

  // 상태 업데이트 콜백
  void Function()? _onBannerStateChanged;

  // 광고 활성화 여부
  static bool isAdEnabled = true;

  // 광고 상태 관리
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  // 지원되는 플랫폼인지 확인
  bool get _isSupported {
    return Platform.isIOS || Platform.isAndroid;
  }

  // 광고 ID 가져오기
  String get _bannerAdUnitId {
    if (!_isSupported) {
      isAdEnabled = false;
      return '';
    }

    if (kDebugMode) {
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/9214589741';
      }
      if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/2435281174';
      }
    }

    if (Platform.isAndroid) {
      //테스트: 테스트_배너_광고단위_아이디      / ca-app-pub-3940256099942544/9214589741
      //배포:  실제_배너_광고단위_아이디        / ca-app-pub-6004614919746716/5019867970
      return 'ca-app-pub-3940256099942544/9214589741';
    }
    if (Platform.isIOS) {
      //테스트: 테스트 배너_광고 단위 ID 입력   /  ca-app-pub-3940256099942544/2435281174
      //배포: 실제 배너_광고 단위 ID 입력      /
      return 'ca-app-pub-6004614919746716/4606963721';
    }

    return '';
  }

  String get _interstitialAdUnitId {
    if (!_isSupported) {
      isAdEnabled = false;
      return '';
    }

    if (kDebugMode) {
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/1033173712';
      }
      if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/4411468910';
      }
    }

    if (Platform.isAndroid) {
      //테스트: 테스트_전면_광고단위_아이디      / ca-app-pub-3940256099942544/1033173712
      //배포:  실제_전면_광고단위_아이디        / ca-app-pub-6004614919746716/3179354457
      return 'ca-app-pub-3940256099942544/1033173712';
    }
    if (Platform.isIOS) {
      //테스트: 테스트 전면_광고 단위 ID 입력    / ca-app-pub-3940256099942544/4411468910
      //배포: 실제 전면_광고 단위 ID 입력      /
      return 'ca-app-pub-6004614919746716/3102310367';
    }

    return '';
  }

  // 초기화
  Future<void> initialize() async {
    if (!_isSupported) {
      isAdEnabled = false;
      return;
    }

    try {
      await MobileAds.instance.initialize();
      _loadBannerAd();
    } catch (e) {
      debugPrint('AdMob 초기화 실패: $e');
      isAdEnabled = false;
    }
  }

  // 상태 업데이트 콜백 설정
  void setBannerCallback(void Function() callback) {
    _onBannerStateChanged = callback;
  }

  // 상태 업데이트 알림
  void _notifyBannerStateChanged() {
    _onBannerStateChanged?.call();
  }

  // 배너 광고 위젯
  Widget getBannerAd() {
    if (!isAdEnabled || _bannerAd == null) {
      return const SizedBox(height: 50);
    }

    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  // 배너 광고 로드
  void _loadBannerAd() {
    // 이전 배너 광고가 있으면 정리
    if (_bannerAd != null) {
      _bannerAd?.dispose();
      _bannerAd = null;
    }
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: _bannerAdUnitId,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          // debugPrint('배너 광고 로드 완료');
          _notifyBannerStateChanged(); // 상태 변경 알림
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('배너 광고 로드 실패: $error');
          ad.dispose();
          _bannerAd = null;
          _notifyBannerStateChanged(); // 상태 변경 알림
        },
      ),
      request: const AdRequest(),
    );

    _bannerAd?.load();
  }

  // 전면 광고 로드
  Future<void> loadInterstitialAd() async {
    if (!isAdEnabled) return;

    // 이전 광고가 있으면 정리
    if (_interstitialAd != null) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
      _isInterstitialAdLoaded = false;
    }

    final completer = Completer<void>();

    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          completer.complete();
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdLoaded = false;
          completer.completeError(error);
        },
      ),
    );

    return completer.future;
  }

  // 다음 광고 미리 로드 (대기하지 않음)
  void preloadNextAd() {
    if (!isAdEnabled) return;

    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdLoaded = false;
          debugPrint('다음 광고 로드 실패: $error');
        },
      ),
    );
  }

  // 전면 광고 표시
  Future<void> showInterstitialAd() async {
    if (!isAdEnabled || !_isInterstitialAdLoaded) {
      return;
    }

    _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isInterstitialAdLoaded = false;
        // 참조 완전 제거
        _interstitialAd = null;
        // 메모리 정리 강화
        PaintingBinding.instance.imageCache.clear();

        // preloadNextAd(); // 다음 광고 미리 로드 (non-blocking)
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isInterstitialAdLoaded = false;
        // 참조 완전 제거
        _interstitialAd = null;
        // 메모리 정리 강화
        PaintingBinding.instance.imageCache.clear();

        // preloadNextAd(); // 실패해도 다음 광고 미리 로드
      },
    );

    await _interstitialAd?.show();
  }

  // 리소스 정리
  void dispose() {
    // _interstitialAd?.dispose();
    // _bannerAd?.dispose();

    // 전면 광고 정리
    if (_interstitialAd != null) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
    }
    _isInterstitialAdLoaded = false;

    // 배너 광고 정리
    if (_bannerAd != null) {
      _bannerAd?.dispose();
      _bannerAd = null;
    }

    // 콜백 정리
    _onBannerStateChanged = null;

    // 이미지 캐시 정리
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }
}
