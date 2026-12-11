import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:async';
import 'dart:async';

class AdMobHelper {
  // 🔹 Test IDs (Google official)
  static const String _testarticlesBanner1 =
      "ca-app-pub-3446887832160511/8685039995";
  static const String _testessntialBanner2 =
      "ca-app-pub-3446887832160511/9157551393";
  static const String _testastrosectionBanner3 =
      "ca-app-pub-3446887832160511/7328221136";
  static const String _testBanner4 = "ca-app-pub-3940256099942544/6300978111";
  static const String _testBanner3 = "ca-app-pub-3446887832160511/8685039995";

  static const String _testInterstitialastrosection =
      "ca-app-pub-3446887832160511/5635865516";
  // static const String _testInterstitialarticles =
  //     "ca-app-pub-3446887832160511/6434281172";
  static const String _testInterstitialarticles =
      "ca-app-pub-3446887832160511/6434281172";
  static const String _testRewarded = "ca-app-pub-3446887832160511/1281316409";

  static const String _listarticlesnativead =
      "ca-app-pub-3446887832160511/5069136721";

  // Premium users should not see ads anywhere.
  static bool isPremiumUser = false;

  static void updatePremiumStatus(bool value) {
    isPremiumUser = value;
    debugPrint('👑 AdMob Premium Status: $isPremiumUser');

    if (isPremiumUser) {
      disposeAllLoadedAds();
    }
  }

  static void disposeAllLoadedAds() {
    _interstitialAdarticlesection?.dispose();
    _interstitialAdarticlesection = null;

    _interstitialAdatrosection?.dispose();
    _interstitialAdatrosection = null;

    _articleAdTimeout?.cancel();
    _articleAdTimeout = null;

    // If navigation was waiting for an ad, continue navigation.
    if (_isArticleInterstitialFlowActive) {
      _finishArticleInterstitialFlow();
    }

    debugPrint('👑 Premium active: Loaded interstitial ads disposed');
  }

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
    if (isPremiumUser) {
      debugPrint('👑 Premium user: Astro interstitial loading skipped');
      return;
    }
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
    if (isPremiumUser) {
      debugPrint('👑 Premium user: Astro interstitial display skipped');
      return;
    }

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

  // // ✅ Interstitial astrosection
  // static InterstitialAd? _interstitialAdarticlesection;
  // static bool _isLoadingArticleInterstitial = false;

  // // static void loadInterstitialarticle() {
  // //   InterstitialAd.load(
  // //     adUnitId: _testInterstitialarticles,
  // //     request: const AdRequest(),
  // //     adLoadCallback: InterstitialAdLoadCallback(
  // //       onAdLoaded: (ad) => _interstitialAdarticlesection = ad,
  // //       onAdFailedToLoad: (error) {
  // //         _interstitialAdarticlesection = null;
  // //         debugPrint("Interstitial Failed: $error");
  // //       },
  // //     ),
  // //   );
  // // }

  // static void loadInterstitialarticle() {
  //   if (_isLoadingArticleInterstitial ||
  //       _interstitialAdarticlesection != null) {
  //     return;
  //   }

  //   _isLoadingArticleInterstitial = true;
  //   debugPrint("Loading Article Interstitial Ad...");

  //   InterstitialAd.load(
  //     adUnitId: _testInterstitialarticles,
  //     request: const AdRequest(),
  //     adLoadCallback: InterstitialAdLoadCallback(
  //       onAdLoaded: (ad) {
  //         _isLoadingArticleInterstitial = false;
  //         _interstitialAdarticlesection = ad;
  //         debugPrint("Article Interstitial Loaded Successfully!");
  //       },
  //       onAdFailedToLoad: (error) {
  //         _isLoadingArticleInterstitial = false;
  //         _interstitialAdarticlesection = null;
  //         debugPrint("Article Interstitial Failed: $error");
  //       },
  //     ),
  //   );
  // }

  // // static void showInterstitialarticlesection() {
  // //   if (_interstitialAdarticlesection != null) {
  // //     _interstitialAdarticlesection!.fullScreenContentCallback =
  // //         FullScreenContentCallback(
  // //       onAdDismissedFullScreenContent: (ad) {
  // //         ad.dispose();
  // //         loadInterstitialarticle(); // 🔄 Reload for next time
  // //       },
  // //       onAdFailedToShowFullScreenContent: (ad, error) {
  // //         ad.dispose();
  // //         loadInterstitialarticle();
  // //       },
  // //     );
  // //     _interstitialAdarticlesection!.show();
  // //     _interstitialAdarticlesection = null;
  // //   } else {
  // //     debugPrint("Interstitial not ready ❌");
  // //   }
  // // }

  // static void showInterstitialarticlesection({VoidCallback? onAdClosed}) {
  //   debugPrint("EXPLORE AD: Show method called");

  //   final ad = _interstitialAdarticlesection;

  //   if (ad == null) {
  //     debugPrint("EXPLORE AD: Ad not ready. Loading...");

  //     // Load an ad if one isn't already loading.
  //     loadInterstitialarticle();

  //     // Wait until loading completes before continuing.
  //     // A failed load should also allow navigation.
  //     _waitForArticleInterstitial(onAdClosed);
  //     return;
  //   }

  //   _showArticleInterstitial(ad, onAdClosed);
  // }

  // static void _waitForArticleInterstitial(VoidCallback? onAdClosed) {
  //   // Poll the loading result without starting duplicate requests.
  //   Future.doWhile(() async {
  //     await Future.delayed(const Duration(milliseconds: 300));

  //     if (_interstitialAdarticlesection != null) {
  //       final ad = _interstitialAdarticlesection!;
  //       _showArticleInterstitial(ad, onAdClosed);
  //       return false;
  //     }

  //     if (!_isLoadingArticleInterstitial) {
  //       debugPrint("EXPLORE AD: Loading failed. Continue to Explore.");
  //       onAdClosed?.call();
  //       return false;
  //     }

  //     return true;
  //   });
  // }

  // static void _showArticleInterstitial(
  //   InterstitialAd ad,
  //   VoidCallback? onAdClosed,
  // ) {
  //   _interstitialAdarticlesection = null;

  //   ad.fullScreenContentCallback = FullScreenContentCallback(
  //     onAdDismissedFullScreenContent: (ad) {
  //       debugPrint("EXPLORE AD: Ad dismissed");
  //       ad.dispose();
  //       loadInterstitialarticle();
  //       onAdClosed?.call();
  //     },
  //     onAdFailedToShowFullScreenContent: (ad, error) {
  //       debugPrint("EXPLORE AD: Failed to show: $error");
  //       ad.dispose();
  //       loadInterstitialarticle();
  //       onAdClosed?.call();
  //     },
  //   );

  //   debugPrint("EXPLORE AD: Showing interstitial");
  //   ad.show();
  // }

  // EXPLORE INTERSTITIAL AD

  static InterstitialAd? _interstitialAdarticlesection;
  static bool _isLoadingArticleInterstitial = false;
  static bool _isArticleInterstitialFlowActive = false;

  static VoidCallback? _pendingArticleCallback;
  static Timer? _articleAdTimeout;

  static void loadInterstitialarticle() {
    if (_isLoadingArticleInterstitial ||
        _interstitialAdarticlesection != null) {
      return;
    }

    _isLoadingArticleInterstitial = true;
    debugPrint("EXPLORE AD: Loading interstitial...");

    InterstitialAd.load(
      adUnitId: _testInterstitialarticles,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingArticleInterstitial = false;
          _interstitialAdarticlesection = ad;

          debugPrint("EXPLORE AD: Interstitial loaded successfully");

          // If the user is waiting, show the ad now.
          if (_isArticleInterstitialFlowActive) {
            _showArticleInterstitial(ad);
          }
        },
        onAdFailedToLoad: (error) {
          _isLoadingArticleInterstitial = false;
          _interstitialAdarticlesection = null;

          debugPrint("EXPLORE AD: Load failed: $error");

          if (_isArticleInterstitialFlowActive) {
            _finishArticleInterstitialFlow();
          }
        },
      ),
    );
  }

  static void showInterstitialarticlesection({VoidCallback? onAdClosed}) {
    if (isPremiumUser) {
      debugPrint('👑 Premium user: Article interstitial skipped');
      onAdClosed?.call();
      return;
    }
    debugPrint("EXPLORE AD: Show method called");

    // Prevent multiple taps from starting multiple ad flows.
    if (_isArticleInterstitialFlowActive) {
      debugPrint("EXPLORE AD: Already in progress");
      return;
    }

    _isArticleInterstitialFlowActive = true;
    _pendingArticleCallback = onAdClosed;

    final ad = _interstitialAdarticlesection;

    if (ad != null) {
      _showArticleInterstitial(ad);
      return;
    }

    debugPrint("EXPLORE AD: Ad not ready. Waiting for load...");

    loadInterstitialarticle();

    // Fallback: don't leave the user stuck if loading takes too long.
    _articleAdTimeout?.cancel();
    _articleAdTimeout = Timer(const Duration(seconds: 10), () {
      if (_isArticleInterstitialFlowActive) {
        debugPrint("EXPLORE AD: Timeout. Continuing to Explore.");
        _finishArticleInterstitialFlow();
      }
    });
  }

  static void _showArticleInterstitial(InterstitialAd ad) {
    if (!_isArticleInterstitialFlowActive) return;

    _articleAdTimeout?.cancel();
    _interstitialAdarticlesection = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        debugPrint("EXPLORE AD: Ad dismissed");

        ad.dispose();
        _finishArticleInterstitialFlow();
        loadInterstitialarticle();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint("EXPLORE AD: Failed to show: $error");

        ad.dispose();
        _finishArticleInterstitialFlow();
        loadInterstitialarticle();
      },
    );

    debugPrint("EXPLORE AD: Showing interstitial");

    ad.show();
  }

  static void _finishArticleInterstitialFlow() {
    _articleAdTimeout?.cancel();
    _articleAdTimeout = null;

    _isArticleInterstitialFlowActive = false;

    final callback = _pendingArticleCallback;
    _pendingArticleCallback = null;

    callback?.call();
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
