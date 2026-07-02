import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobHelper {
  // 🔹 Test IDs (Google official)
  static const String _testarticlesBanner1 =
      "ca-app-pub-3446887832160511/8685039995";
  static const String _testessntialBanner2 =
      "ca-app-pub-3446887832160511/9157551393";
  static const String _testastrosectionBanner3 =
      "ca-app-pub-3446887832160511/7328221136";
  static const String _testBanner4 = "ca-app-pub-3940256099942544/6300978111";
  static const String _testBanner3 = "ca-app-pub-3940256099942544/6300978111";

  static const String _testInterstitialastrosection =
      "ca-app-pub-3446887832160511/5635865516";
  static const String _testInterstitialarticles =
      "ca-app-pub-3446887832160511/6434281172";
  static const String _testRewarded = "ca-app-pub-3940256099942544/5224354917";

  static const String _listarticlesnativead =
      "ca-app-pub-3940256099942544/2247696110";

  static BannerAd createBannerAd({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: _testarticlesBanner1,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
  }

  static BannerAd createBannerAdastrosection({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: _testastrosectionBanner3,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
  }

  static BannerAd createBannerAd3({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: _testBanner3,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
  }

  static BannerAd createBannerAd4({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: _testBanner4,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
  }

  static BannerAd createBannerAdDailyessential({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: _testessntialBanner2,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
  }

  // ✅ Interstitialastrosection
  static InterstitialAd? _interstitialAdatrosection;

  static void loadInterstitialastrosection() {
    InterstitialAd.load(
      adUnitId: _testInterstitialastrosection,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAdatrosection = ad,
        onAdFailedToLoad: (error) {
          _interstitialAdatrosection = null;
          debugPrint("Interstitial Failed: $error");
        },
      ),
    );
  }

  static void showInterstitialastrosection() {
    if (_interstitialAdatrosection != null) {
      _interstitialAdatrosection!.fullScreenContentCallback =
          FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadInterstitialastrosection(); // 🔄 Reload for next time
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          loadInterstitialastrosection();
        },
      );
      _interstitialAdatrosection!.show();
      _interstitialAdatrosection = null;
    } else {
      debugPrint("Interstitial not ready ❌");
    }
  }

  // ✅ Interstitial astrosection
  static InterstitialAd? _interstitialAdarticlesection;

  static void loadInterstitialarticle() {
    InterstitialAd.load(
      adUnitId: _testInterstitialarticles,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAdarticlesection = ad,
        onAdFailedToLoad: (error) {
          _interstitialAdarticlesection = null;
          debugPrint("Interstitial Failed: $error");
        },
      ),
    );
  }

  static void showInterstitialarticlesection() {
    if (_interstitialAdarticlesection != null) {
      _interstitialAdarticlesection!.fullScreenContentCallback =
          FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadInterstitialarticle(); // 🔄 Reload for next time
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          loadInterstitialarticle();
        },
      );
      _interstitialAdarticlesection!.show();
      _interstitialAdarticlesection = null;
    } else {
      debugPrint("Interstitial not ready ❌");
    }
  }

  // ✅ Rewarded
  static RewardedAd? _rewardedAd;

  static void loadRewarded() {
    RewardedAd.load(
      adUnitId: _testRewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          debugPrint("Rewarded Failed: $error");
        },
      ),
    );
  }

  static void showRewarded(Function(int) onRewardEarned) {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadRewarded(); // 🔄 Reload after showing
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          loadRewarded();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          debugPrint("Reward earned: ${reward.amount}");
          onRewardEarned(reward.amount.toInt());
        },
      );
      _rewardedAd = null;
    } else {
      debugPrint("Rewarded not ready ❌");
    }
  }
}
