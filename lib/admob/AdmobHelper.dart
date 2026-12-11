// // import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import 'package:provider/provider.dart';
// import 'package:makkalcalendar/Providers/PremiumProvider.dart';
// import 'package:flutter/material.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';

// class NativeAdExample extends StatefulWidget {
//   const NativeAdExample({Key? key}) : super(key: key);

//   @override
//   State<NativeAdExample> createState() => _NativeAdExampleState();
// }

// class _NativeAdExampleState extends State<NativeAdExample> {
//   NativeAd? _nativeAd;
//   bool _isLoading = true;

//   // // Test Ad Unit IDs
//   // final String _adUnitId = Platform.isAndroid
//   //     ? 'ca-app-pub-3940256099942544/2247696110' // Android test ID
//   //     : 'ca-app-pub-3940256099942544/3986624511'; // iOS test ID

//   // Lookit Production Native Ad Unit ID
//   final String _adUnitId = 'ca-app-pub-3446887832160511/5069136721';

//   @override
//   void initState() {
//     super.initState();
//     _loadAd();
//   }

//   void _loadAd() {
//     _nativeAd = NativeAd(
//       adUnitId: _adUnitId,
//       listener: NativeAdListener(
//         onAdLoaded: (Ad ad) {
//           print('Native ad loaded successfully.');
//           setState(() {
//             _isLoading = false;
//           });
//         },
//         onAdFailedToLoad: (Ad ad, LoadAdError error) {
//           print('Native ad failed to load: $error');
//           ad.dispose();
//           setState(() {
//             _isLoading = false;
//           });
//         },
//         onAdClicked: (Ad ad) => print('Native ad clicked.'),
//         onAdImpression: (Ad ad) => print('Native ad impression.'),
//       ),
//       request: const AdRequest(),
//       // Native Ad Configuration
//       nativeTemplateStyle: NativeTemplateStyle(
//         templateType: TemplateType.medium,
//         cornerRadius: 12.0,
//         callToActionTextStyle: NativeTemplateTextStyle(
//           textColor: Colors.white,
//           backgroundColor: Colors.blue,
//           style: NativeTemplateFontStyle.monospace,
//           size: 16.0,
//         ),
//         primaryTextStyle: NativeTemplateTextStyle(
//           textColor: Colors.black,
//           backgroundColor: Colors.transparent,
//           style: NativeTemplateFontStyle.normal,
//           size: 18.0,
//         ),
//         secondaryTextStyle: NativeTemplateTextStyle(
//           textColor: Colors.grey,
//           backgroundColor: Colors.transparent,
//           style: NativeTemplateFontStyle.normal,
//           size: 14.0,
//         ),
//         tertiaryTextStyle: NativeTemplateTextStyle(
//           textColor: Colors.grey,
//           backgroundColor: Colors.transparent,
//           style: NativeTemplateFontStyle.normal,
//           size: 12.0,
//         ),
//       ),
//     )..load();
//   }

//   @override
//   void dispose() {
//     _nativeAd?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 300,
//       padding: const EdgeInsets.all(16),
//       child: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _nativeAd != null
//           ? AdWidget(ad: _nativeAd!)
//           : const Text('Ad not available'),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/Providers/PremiumProvider.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:provider/provider.dart';

class NativeAdExample extends StatefulWidget {
  const NativeAdExample({Key? key}) : super(key: key);

  @override
  State<NativeAdExample> createState() => _NativeAdExampleState();
}

class _NativeAdExampleState extends State<NativeAdExample> {
  NativeAd? _nativeAd;
  bool _isLoading = false;
  bool _hasAttemptedLoad = false;

  final String _adUnitId = 'ca-app-pub-3446887832160511/5069136721';
  // final String _adUnitId = 'ca-app-pub-3940256099942544/2247696110';

  // @override
  // void didChangeDependencies() {
  //   debugPrint(
  //     'TRENDPOST NATIVE CHECK: '
  //     'checked=${premium.premiumStatusChecked}, '
  //     'isPremium=${premium.isPremium}, '
  //     'attempted=$_hasAttemptedLoad',
  //   );
  //   super.didChangeDependencies();

  //   final premium = context.watch<PremiumProvider>();

  //   if (!premium.premiumStatusChecked || premium.isPremium) {
  //     _nativeAd?.dispose();
  //     _nativeAd = null;
  //     _isLoading = false;
  //     _hasAttemptedLoad = false;
  //     return;
  //   }

  //   if (!_hasAttemptedLoad) {
  //     _loadAd();
  //   }
  // }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final premium = context.watch<PremiumProvider>();

    debugPrint(
      'TRENDPOST NATIVE CHECK: '
      'checked=${premium.premiumStatusChecked}, '
      'isPremium=${premium.isPremium}, '
      'attempted=$_hasAttemptedLoad',
    );

    if (!premium.premiumStatusChecked || premium.isPremium) {
      _nativeAd?.dispose();
      _nativeAd = null;
      _isLoading = false;
      _hasAttemptedLoad = false;
      return;
    }

    if (!_hasAttemptedLoad) {
      _loadAd();
    }
  }

  void _loadAd() {
    _hasAttemptedLoad = true;
    _isLoading = true;

    _nativeAd = NativeAd(
      adUnitId: _adUnitId,
      listener: NativeAdListener(
        onAdLoaded: (Ad ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }

          final premium = context.read<PremiumProvider>();

          if (!premium.premiumStatusChecked || premium.isPremium) {
            ad.dispose();
            return;
          }

          setState(() {
            _isLoading = false;
          });

          debugPrint('Native ad loaded successfully.');
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          debugPrint('Native ad failed: $error');
          ad.dispose();

          if (!mounted) return;

          setState(() {
            _nativeAd = null;
            _isLoading = false;
          });
        },
        onAdClicked: (Ad ad) {
          debugPrint('Native ad clicked.');
        },
        onAdImpression: (Ad ad) {
          debugPrint('Native ad impression.');
        },
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        cornerRadius: 12.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.blue,
          style: NativeTemplateFontStyle.monospace,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 18.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.grey,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 14.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.grey,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 12.0,
        ),
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumProvider>();

    if (!premium.premiumStatusChecked || premium.isPremium) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _nativeAd != null
          ? AdWidget(ad: _nativeAd!)
          : const Center(
              // child: Text(
              //   'Advertisement unavailable',
              //   style: TextStyle(color: Colors.grey, fontSize: 12),
              // ),
              child: CircularProgressIndicator(),
            ),
    );
  }
}
