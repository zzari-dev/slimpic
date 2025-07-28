import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static const String _appId = 'ca-app-pub-7774988787541233~5816758210';
  static const String _bannerAdId = 'ca-app-pub-7774988787541233/1068161707';
  static const String _bottomBannerAdId = 'ca-app-pub-7774988787541233/5509969596';
  static const String _interstitialAdId = 'ca-app-pub-7774988787541233/1752340378';
  static const String _appOpenAdId = 'ca-app-pub-7774988787541233/1752340378';

  BannerAd? _bannerAd;
  BannerAd? _bottomBannerAd;
  InterstitialAd? _interstitialAd;
  AppOpenAd? _appOpenAd;
  
  bool _isInterstitialAdReady = false;
  bool _isAppOpenAdReady = false;
  bool _isShowingAppOpenAd = false;

  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _loadAllAds();
  }

  void _loadAllAds() {
    _loadBannerAd();
    _loadBottomBannerAd();
    _loadInterstitialAd();
    _loadAppOpenAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {},
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  void _loadBottomBannerAd() {
    _bottomBannerAd = BannerAd(
      adUnitId: _bottomBannerAdId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {},
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdReady = false;
        },
      ),
    );
  }

  void _loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: _appOpenAdId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _isAppOpenAdReady = true;
        },
        onAdFailedToLoad: (error) {
          _isAppOpenAdReady = false;
        },
      ),
    );
  }

  void showInterstitialAd() {
    if (_isInterstitialAdReady && _interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _isInterstitialAdReady = false;
      _loadInterstitialAd();
    }
  }

  void showAppOpenAd() {
    if (_isAppOpenAdReady && _appOpenAd != null && !_isShowingAppOpenAd) {
      _isShowingAppOpenAd = true;
      _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          _isShowingAppOpenAd = false;
          ad.dispose();
          _appOpenAd = null;
          _isAppOpenAdReady = false;
          _loadAppOpenAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          _isShowingAppOpenAd = false;
          ad.dispose();
          _appOpenAd = null;
          _isAppOpenAdReady = false;
          _loadAppOpenAd();
        },
      );
      _appOpenAd!.show();
    }
  }

  BannerAd? get bannerAd => _bannerAd;
  BannerAd? get bottomBannerAd => _bottomBannerAd;

  void dispose() {
    _bannerAd?.dispose();
    _bottomBannerAd?.dispose();
    _interstitialAd?.dispose();
    _appOpenAd?.dispose();
  }
}