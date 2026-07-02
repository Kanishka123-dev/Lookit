import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Googlesignservice.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetTextFormField.dart';
import 'package:makkalcalendar/hive/Findandviewpost.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountscreen.dart';
import 'package:makkalcalendar/views/lookit/Alarm/alarm_list_page.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/Updates/Betterplayer.dart';
import 'package:makkalcalendar/views/lookit/Updates/Reelscreen.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinput/pinput.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:vibration/vibration.dart';

class Updatescreen extends StatefulWidget {
  const Updatescreen({Key? key}) : super(key: key);

  @override
  _UpdatescreenState createState() => _UpdatescreenState();
}

class _UpdatescreenState extends State<Updatescreen> {
  List<UpdatePostModel> listeducation = [];
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();

  String categoryName = "";
  bool isLoading = false;
  bool mainLoading = false;
  int currentPage = 1;
  bool hasMore = true;
  final int itemsPerPage = 10;
  final ScrollController _scrollController = ScrollController();
  // NativeAd? _nativeAd;
  // bool _adLoaded = false;
  // final String _nativeAdUnitId = "ca-app-pub-3446887832160511/5069136721";
  //  Platform.isAndroid
  //     ? 'ca-app-pub-3446887832160511/5069136721'
  //     : 'ca-app-pub-3940256099942544/3986624511';
  // AdMobHelper.loadInterstitialarticle();

  @override
  void initState() {
    super.initState();
    print("vjjfvnj");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchnotifications();
      _loadNativeAd();
    });

    // // Initialize banner ad
    // _bannerAd = AdMobHelper.createBannerAd(
    //   onLoaded: () {
    //     setState(() {
    //       _isBannerAdReady = true;
    //     });
    //   },
    //   onFailed: (error) {
    //     debugPrint("Banner Failed: $error");
    //   },
    // )..load();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !isLoading &&
          hasMore) {
        fetchnotificationspage();
      }
    });
  }

  // ═══════════════════════════════════════════════════════
// REPLACE these fields and methods in _UpdatescreenState
// ═══════════════════════════════════════════════════════

  NativeAd? _nativeAd;
  bool _adLoaded = false;
  int _adRetryCount = 0;
  static const int _maxAdRetries = 3;
  final String _nativeAdUnitId = "ca-app-pub-3446887832160511/5069136721";

// ─── Load with retry ──────────────────────────────────
  void _loadNativeAd() {
    if (_adRetryCount >= _maxAdRetries) {
      debugPrint('🔴 Max ad retries reached. Showing list only.');
      return;
    }

    _nativeAd?.dispose();
    _nativeAd = null;

    _nativeAd = NativeAd(
      adUnitId: _nativeAdUnitId,
      factoryId: 'listTile',
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('✅ Native ad loaded.');
          if (mounted) {
            setState(() {
              _adLoaded = true;
              _adRetryCount = 0; // reset on success
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint(
              '❌ Native ad failed (attempt ${_adRetryCount + 1}): ${error.message}');
          ad.dispose();

          if (mounted) {
            setState(() {
              _adLoaded = false;
              _nativeAd = null;
            });
          }

          _adRetryCount++;

          if (_adRetryCount < _maxAdRetries) {
            // Retry after delay: 5s, 10s, 20s
            final delay = Duration(seconds: 5 * _adRetryCount);
            debugPrint('🔄 Retrying ad in ${delay.inSeconds}s...');
            Future.delayed(delay, () {
              if (mounted) _loadNativeAd();
            });
          }
        },
        onAdClicked: (ad) => debugPrint('Native ad clicked.'),
        onAdImpression: (ad) => debugPrint('Native ad impression.'),
      ),
      request: const AdRequest(),
    )..load();
  }

// ─── Total item count ─────────────────────────────────
// Only adds ad slots if ad actually loaded successfully
  int get _totalItemCount {
    if (listeducation.isEmpty) return 0;
    if (!_adLoaded || _nativeAd == null) {
      // No ad loaded → show articles only, no extra slots
      return listeducation.length;
    }
    // 1 ad slot for every 5 articles
    final adSlots = listeducation.length ~/ 5;
    return listeducation.length + adSlots;
  }

// ─── Is this list index an ad slot? ──────────────────
// Ad appears after every 5 articles: indices 5, 11, 17...
// Only returns true when ad is confirmed loaded
  bool _isAdSlot(int listIndex) {
    if (!_adLoaded || _nativeAd == null) return false;
    return (listIndex + 1) % 6 == 0;
  }

// ─── Map list index → article index ──────────────────
  int _articleIndexFor(int listIndex) {
    if (!_adLoaded || _nativeAd == null) return listIndex;
    final adsBefore = (listIndex + 1) ~/ 6;
    return listIndex - adsBefore;
  }

  // void _loadNativeAd() {
  //   _nativeAd = NativeAd(
  //     adUnitId: _nativeAdUnitId,
  //     factoryId: 'listTile',
  //     listener: NativeAdListener(
  //       onAdLoaded: (ad) {
  //         print('✅ Native ad loaded successfully.');
  //         setState(() => _adLoaded = true);
  //       },
  //       onAdFailedToLoad: (ad, error) {
  //         debugPrint('❌ Failed to load native ad: $error');
  //         setState(() => _adLoaded = false);
  //         ad.dispose();
  //       },
  //       onAdClicked: (ad) => print('Native ad clicked.'),
  //       onAdImpression: (ad) => print('Native ad impression.'),
  //     ),
  //     request: const AdRequest(),
  //   )..load();
  // }

  Future<void> fetchnotifications() async {
    // showProgress(context);
    const String apiUrl = 'https://${APIConfig.appURL}/api/articles?';
    setState(() {
      isLoading = true;
    });
    listeducation.clear();
    print("trsrrs");
    try {
      final response = await http.get(Uri.parse(
          '${apiUrl}perpage=${itemsPerPage}&currentpage=$currentPage'));
      print("bxhvs");
      if (response.statusCode == 200) {
        print("bxhvs");
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['data'];
        print(newItems.length);
        // hideProgress(context);
        setState(() {
          if (newItems.isNotEmpty) {
            listeducation.addAll(
              newItems.map((item) => UpdatePostModel.fromJson(item)).toList(),
            );
            print(listeducation.length);
            currentPage++;
          } else {
            hasMore = false; // No more data to load
          }
          isLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching images: $error');
    }
  }

  Future<void> fetchnotificationspage() async {
    // showProgress(context);
    const String apiUrl = 'https://${APIConfig.appURL}/api/articles?';
    setState(() {
      mainLoading = true;
    });
    print("trsrrs");
    try {
      final response = await http.get(Uri.parse(
          '${apiUrl}perpage=${itemsPerPage}&currentpage=$currentPage'));
      print("bxhvs");
      if (response.statusCode == 200) {
        print("bxhvs");
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['data'];
        print(newItems.length);
        // hideProgress(context);
        setState(() {
          if (newItems.isNotEmpty) {
            listeducation.addAll(
              newItems.map((item) => UpdatePostModel.fromJson(item)).toList(),
            );
            print(listeducation.length);
            currentPage++;
          } else {
            hasMore = false; // No more data to load
          }
          mainLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching images: $error');
    }
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  // @override
  // void dispose() {
  //   _nativeAd?.dispose();
  //   _scrollController.dispose();
  //   super.dispose();
  // }

  // ═══════════════════════════════════════════════════
// REPLACE dispose()
// ═══════════════════════════════════════════════════

  @override
  void dispose() {
    _nativeAd?.dispose();
    _nativeAd = null;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                AppImage.lookitlogo,
                fit: BoxFit.contain,
                // width: ,
                height: 25,
              ),
            ),
            SizedBox(
              width: 5,
            ),
            Text(
              "Lookit",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColor.colorBlack,
              ),
            )
          ],
        ),
        actions: [
          InkWell(
            onTap: () {
              // navigatePush(context, const AlarmListPage());
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Image.asset(AppImage.lookitclock,
                  fit: BoxFit.contain, width: 30, height: 30),
            ),
          ),
          InkWell(
            onTap: () {
              navigatePush(context, const NotificationListPage());
            },
            child: NotificationIcon(),
          ),
          GestureDetector(
            onTap: () {
              if (!Constants.isLoggedIn) {
                showLoginBottomSheet();
              } else {
                navigatePush(context, Accountscreen());
              }
            },
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: Constants.strprofileicon,
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 500),
                    placeholder: (context, url) => Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey,
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),

                    // ❌ Error fallback
                    errorWidget: (context, url, error) => Image.asset(
                      width: 30,
                      height: 30,
                      AppImage.lookitprofile,
                      fit: BoxFit.cover,
                    ),
                  ),
                )),
          )
        ],
      ),
      body: isLoading
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [fullScreenpageLoader()],
            )
          : listeducation.isEmpty
              ? const Center(child: Text("No Articles"))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        controller: _scrollController,
                        itemCount: _totalItemCount,
                        separatorBuilder: (context, index) {
                          // No divider before or after an ad slot
                          if (_isAdSlot(index) || _isAdSlot(index + 1)) {
                            return const SizedBox.shrink();
                          }
                          return const Divider(height: 1, thickness: 0.5);
                        },
                        itemBuilder: (context, index) {
                          // ── Guard: ad slot ──
                          if (_isAdSlot(index)) {
                            // Double-check ad is still valid before rendering
                            if (_adLoaded && _nativeAd != null) {
                              return _buildNativeAdItem();
                            }
                            // Ad was disposed between frames — skip slot
                            return const SizedBox.shrink();
                          }

                          // ── Article item ──
                          final articleIndex = _articleIndexFor(index);
                          if (articleIndex < 0 ||
                              articleIndex >= listeducation.length) {
                            return const SizedBox.shrink();
                          }
                          return _buildArticleItem(
                            listeducation[articleIndex],
                            articleIndex,
                          );
                        },
                      ),
                    ),
                    if (mainLoading)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                  ],
                ),

      // isLoading
      //     ? Column(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: [fullScreenpageLoader()],
      //       )
      //     : (listeducation.isEmpty)
      //         ? Center(
      //             child: Text("No Articles"),
      //           )
      //         : Column(
      //             children: [
      //               // ─── In build() → body → Column → Expanded child ─────────────────────────

      //               Expanded(
      //                 child: ListView.separated(
      //                   controller: _scrollController,
      //                   itemCount: _totalItemCount,
      //                   separatorBuilder: (context, index) {
      //                     if (_isAdSlot(index) || _isAdSlot(index + 1)) {
      //                       return const SizedBox
      //                           .shrink(); // no divider around ads
      //                     }
      //                     return const Divider(height: 1);
      //                   },
      //                   itemBuilder: (context, index) {
      //                     // ── Ad slot ──────────────────────────────────────────────────
      //                     if (_isAdSlot(index)) {
      //                       return _buildNativeAdItem();
      //                     }

      //                     // ── Article ──────────────────────────────────────────────────
      //                     final articleIndex = _articleIndexFor(index);
      //                     if (articleIndex < 0 ||
      //                         articleIndex >= listeducation.length) {
      //                       return const SizedBox.shrink();
      //                     }
      //                     final article = listeducation[articleIndex];
      //                     return _buildArticleItem(article, articleIndex);
      //                   },
      //                 ),
      //               ),

      //               // Expanded(
      //               //   child: ListView.separated(
      //               //     itemCount: listeducation.length +
      //               //         _getAdCount(listeducation.length),
      //               //     controller: _scrollController,
      //               //     itemBuilder: (context, index) {
      //               //       // Check if this index should show an ad
      //               //       if (_shouldShowAd(index)) {
      //               //         return _buildNativeAdItem();
      //               //       }

      //               //       // Calculate the actual article index considering inserted ads
      //               //       final articleIndex = _calculateArticleIndex(index);

      //               //       if (articleIndex >= listeducation.length) {
      //               //         return SizedBox.shrink();
      //               //       }

      //               //       final article = listeducation[articleIndex];
      //               //       return _buildArticleItem(article, articleIndex);
      //               //     },
      //               //     separatorBuilder: (context, index) {
      //               //       // Don't show divider after ads
      //               //       if (_shouldShowAd(index)) {
      //               //         return SizedBox.shrink();
      //               //       }
      //               //       return Divider();
      //               //     },
      //               //   ),
      //               // ),
      //               if (mainLoading)
      //                 const Padding(
      //                   padding: EdgeInsets.all(16.0),
      //                   child: CircularProgressIndicator(),
      //                 ),
      //             ],
      //           ),
    );
  }

//   // ─── In Updatescreen widget ───────────────────────────────────────────────

// // Total list item count: articles + ad slots (only if ad loaded)
//   int get _totalItemCount {
//     if (!_adLoaded || _nativeAd == null || listeducation.isEmpty) {
//       return listeducation.length;
//     }
//     // One ad after every 5 articles
//     final adCount = listeducation.length ~/ 5;
//     return listeducation.length + adCount;
//   }

// // Is this list index an ad slot?
// // Ad slots sit AT positions 5, 11, 17 … (every 6th item starting at index 5)
//   bool _isAdSlot(int listIndex) {
//     if (!_adLoaded || _nativeAd == null) return false;
//     // listIndex 5 → first ad, listIndex 11 → second ad, etc.
//     return (listIndex + 1) % 6 == 0;
//   }

// // Map a list index → real article index (subtract number of ads before it)
//   int _articleIndexFor(int listIndex) {
//     final adsBefore =
//         (listIndex + 1) ~/ 6; // ads that came before this position
//     return listIndex - adsBefore;
//   }

  // Calculate how many ads to show based on article count
  int _getAdCount(int articleCount) {
    if (articleCount <= 5) return 0;
    return (articleCount / 5).floor();
  }

  // Check if current index should display an ad
  bool _shouldShowAd(int index) {
    // Show ad after every 5 articles, starting from index 5
    return index > 0 && index % 6 == 0 && _adLoaded && _nativeAd != null;
  }

  // Calculate article index considering inserted ads
  int _calculateArticleIndex(int listIndex) {
    int adsBefore = (listIndex ~/ 6);
    return listIndex - adsBefore;
  }

  Widget _buildNativeAdItem() {
    return Container(
      height: 350,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Mandatory AD Label
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                "Ad",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Expanded(
            child: _adLoaded && _nativeAd != null
                ? AdWidget(ad: _nativeAd!)
                : const Center(
                    child: CircularProgressIndicator(),
                  ),
          ),
        ],
      ),
    );
  }

//   Widget _buildArticleItem(UpdatePostModel article, int index) {
//     return TweenAnimationBuilder(
//       duration: Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//       tween: Tween<double>(begin: 0.8, end: 1.0),
//       builder: (context, scale, child) {
//         return Transform.scale(
//           scale: scale,
//           child: GestureDetector(
//             onTap: () {},
//             child: AnimatedContainer(
//               duration: Duration(milliseconds: 400),
//               curve: Curves.easeOut,
//               padding: EdgeInsets.symmetric(vertical: 8),
//               child: Posterviewer(
//                 articles: article,
//                 postId: article!.id!,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

  Widget _buildArticleItem(UpdatePostModel article, int index) {
    return Posterviewer(
      articles: article,
      postId: article!.id!,
    );
  }
}

class Posterviewer extends StatefulWidget {
  final UpdatePostModel articles;
  final String postId;

  const Posterviewer({Key? key, required this.articles, required this.postId})
      : super(key: key);

  @override
  _PosterviewerState createState() => _PosterviewerState();
}

class _PosterviewerState extends State<Posterviewer> {
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  bool userviewed = false;
  bool isloading = false;
  bool isotp = false;
  UpdatePostModel? _postDetails;
  String videourl = "";
  final videourl2 = "";
  int likecount = 0;
  int dislikecount = 0;
  int commentcount = 0;
  int sharecount = 0;
  int viewscount = 0;

  @override
  void initState() {
    super.initState();
    fetcharticles();
  }

  Future<void> fetcharticles() async {
    setState(() => isLoading = true);

    _postDetails = widget.articles;

    likecount = int.tryParse(widget.articles.like ?? "0") ?? 0;
    dislikecount = int.tryParse(widget.articles.dislike ?? "0") ?? 0;
    commentcount = int.tryParse(widget.articles.comment ?? "0") ?? 0;
    sharecount = int.tryParse(widget.articles.share ?? "0") ?? 0;
    viewscount = int.tryParse(widget.articles.views ?? "0") ?? 0;

    await handleView(widget.postId);

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> handleView(String postId) async {
    final box = Hive.box('updateviews');

    List viewedPosts = box.get('updatepostviewes', defaultValue: []);

    if (!viewedPosts.contains(postId)) {
      viewedPosts.add(postId);
      print("not viwed $postId");
      await box.put('updatepostviewes', viewedPosts);

      APIServices().fetchpostnewviewStatus(
        postId,
      );
    }
  }

  Future<void> handleReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);

    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, "", newReaction);
      }
    } else if (currentReaction != "like") {
      // Switching reaction
      await box.put(postId, newReaction);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, currentReaction);
      }
    } else if (currentReaction != "dislike") {
      // Switching reaction
      await box.put(postId, newReaction);
      print(APIConfig.authToken);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, currentReaction);
      }
    }
  }

  apiLikeNewsnew(BuildContext buildContext, postid, String increase,
      String decrease) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putupdatelike(request);
      if (response.success == true && context.mounted) {
        setState(() {
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    var request = {'post_id': postid, 'type': action};

    try {
      final response = await APIServices().putupdateloginlike(request);
      if (response.success == true && context.mounted) {
        setState(() {
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  Future<void> _fetchPostDetails(int postId) async {
    final url = Uri.parse(
        'https://${APIConfig.appURL}/api/user/findPostById?id=$postId');

    try {
      final response = await http.get(url);
      if (!mounted) return;
      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body);

        setState(() {
          _postDetails = UpdatePostModel.fromJson(jsonMap);
        });
      } else {
        print('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching post: $e');
    }
  }

  final List<String> avatars = [
    "https://i.pravatar.cc/150?img=1",
    "https://i.pravatar.cc/150?img=2",
    "https://i.pravatar.cc/150?img=3",
    "https://i.pravatar.cc/150?img=4",
    "https://i.pravatar.cc/150?img=5",
  ];

  final Random _random = Random();

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  Future<void> _openWhatsApp(message) async {
    final encodedMessage = Uri.encodeComponent(message);
    final url = "whatsapp://send?text=$encodedMessage";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // WhatsApp not installed
      debugPrint("WhatsApp is not installed on this device.");
    }
  }

  final player = AudioPlayer();

  Future<void> _playCoinSound() async {
    try {
      await player.setAsset('assets/images/lookithome/likesound.mp3');
      await player.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
  }

  void openComments(BuildContext context, String postid) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.colorwhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            Navigator.pop(context, true); // ✅ send true on back press
            return false; // prevent default pop (since we already did it)
          },
          child: Commentspost(id: postid),
        );
      },
    );

    if (result == true) {
      print("✅ User closed with back press");
      // fetchCommentlegth();
    } else {
      print("❌ Closed in some other way");
    }
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  String shortTimeAgoNoTilde(String date) {
    final Date = DateTime.tryParse(date);
    final formatted = timeago.format(Date!, locale: 'en_short');

    // remove any leading "~" and any leading whitespace
    return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchpostsharecountadd(postId);
  }

  String formatNumber(int number) {
    if (number >= 1000000000) {
      // 1B+
      return "${(number / 1000000000).toStringAsFixed(1)}B";
    } else if (number >= 1000000) {
      // 1M+
      return "${(number / 1000000).toStringAsFixed(1)}M";
    } else if (number >= 1000) {
      // 1K+
      return "${(number / 1000).toStringAsFixed(1)}K";
    } else {
      return number.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('updatereaction');
    final loginbox = Hive.box('appBox');
    final bool loggedin = loginbox.get('isloggedin');

    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
            ? formatcarosoulloading()
            : Container(
                color: Colors.white,
                // padding: EdgeInsets.symmetric(horizontal: 5.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 6,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  child: Image.asset(
                                    'assets/images/categoryicon/profile.png',
                                  ),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  _postDetails!.user!.name!,
                                  style: GoogleFonts.poppins(
                                      fontSize: 10, color: AppColor.colorBlack),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  shortTimeAgoNoTilde(_postDetails!.createdAt!),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColor.colorTFFDisableBack,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Text(
                                  "•",
                                  style: GoogleFonts.poppins(
                                    color: AppColor.colorTFFDisableBack,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Text(
                                  "${viewscount.toString()} views",
                                  style: GoogleFonts.poppins(
                                    fontSize: 8,
                                    color: AppColor.colorTFFDisableBack,
                                  ),
                                ),
                              ],
                            )),
                        Expanded(
                            flex: 4,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _postDetails!.categoryName != null
                                    ? Flexible(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8.0, vertical: 3.0),
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: AppColor.colorPrimary
                                                  .withOpacity(0.1)),
                                          child: Text(
                                            _postDetails!.categoryName!,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                            style: GoogleFonts.poppins(
                                                fontSize: 10,
                                                color: AppColor.colorPrimary),
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              Posterviewerpage(
                                            postId: _postDetails!.id!,
                                            // categoryname: "",
                                          ),
                                        ));
                                  },
                                  child: Icon(
                                    Icons.more_vert,
                                    color: AppColor.colorBlack,
                                    size: 20,
                                  ),
                                )
                              ],
                            ))
                      ],
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    if (_postDetails!.type == "VIDEO") ...[
                      GestureDetector(
                        onDoubleTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Posterviewerpage(
                                  postId: _postDetails!.id!,
                                  // categoryname: "",
                                ),
                              ));
                        },
                        child: ReelVideoWidget(
                          videoUrl: _postDetails!.video_url!,
                          thumbnailUrl: _postDetails!.image!,
                        ),
                      )
                    ],
                    if (_postDetails!.type == "image") ...[
                      GestureDetector(
                        onDoubleTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Posterviewerpage(
                                  postId: _postDetails!.id!,
                                  // categoryname: "",
                                ),
                              ));
                        },
                        child: CachedNetworkImage(
                          imageUrl: _postDetails!.image!,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => Shimmer.fromColors(
                            highlightColor: Colors.white,
                            baseColor: Colors.grey.shade400,
                            child: Container(
                              height: 200,
                              width: double.maxFinite,
                              color: Colors.grey,
                            ),
                          ),
                          errorWidget: (context, url, error) => Image.asset(
                            'assets/images/lookithome/emptywebthumbnail.webp',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(
                      height: 5,
                    ),
                    ExpandableText(
                      text: _postDetails!.title! ?? '',
                      maxLines: 2,
                      fontsize: 14,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                width: 0.5,
                                color: AppColor.colorBlack.withOpacity(0.2),
                              ),
                            ),
                            child: ValueListenableBuilder(
                              valueListenable:
                                  box.listenable(keys: [widget.postId]),
                              builder: (context, Box box, _) {
                                final reaction = box.get(widget.postId);

                                final isLiked = reaction == "like";
                                final isDisliked = reaction == "dislike";

                                return IntrinsicHeight(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      /// 👍 LIKE BUTTON
                                      LikeJumpSvg(
                                        assetPath: AppImage.ic_svglikeHeart,
                                        isliked: isLiked,
                                        size: 25,
                                        fontsize: 12,
                                        tilte: likecount.toString(),
                                        // tilte: likecount.toString(),
                                        isposter: false,
                                        isdark: false,
                                        onLiked: () async {
                                          await handleReaction(
                                            box: box,
                                            postId: widget.postId,
                                            newReaction: "like",
                                            context: context,
                                          );

                                          final current =
                                              box.get(widget.postId);
                                          if (current == "like") {
                                            _playCoinSound();
                                          }
                                        },
                                      ),

                                      const SizedBox(
                                        width: 5,
                                        child: VerticalDivider(
                                            width: 1,
                                            color: AppColor.colorbordercolor),
                                      ),

                                      LikeJumpSvg(
                                        assetPath: AppImage.ic_svgdislikeHeart,
                                        isliked: isDisliked,
                                        tilte: dislikecount.toString(),
                                        fontsize: 12,
                                        isdark: false,
                                        isposter: false,
                                        size: 25,
                                        onLiked: () async {
                                          await handleReaction(
                                            box: box,
                                            postId: widget.postId,
                                            newReaction: "dislike",
                                            context: context,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(
                            width: 2,
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 3.0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    width: 0.5,
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
                            child: InkWell(
                              onTap: () {
                                if (!Constants.isLoggedIn) {
                                  showLoginBottomSheet();
                                } else {
                                  openComments(context, _postDetails!.id!);
                                }
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(AppImage.ic_svgcommenticon,
                                      color: AppColor.colorGrayDark,
                                      height: 25),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Container(
                                      // height: 40,
                                      alignment: Alignment.bottomCenter,
                                      child: RollingNumber(
                                        value: commentcount,
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: AppColor.colorAppHint),
                                      ))
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 6.0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    width: 0.5,
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
                            child: InkWell(
                              onTap: () async {
                                String link = _postDetails!.BlogURL!;
                                print(link);

                                apisharecountadd(_postDetails!.id!);

                                await Share.share(link);
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    key: ValueKey<bool>(userLike),
                                    AppImage.ic_share_post,
                                    color: AppColor.colorGrayDark,
                                    height: 20,
                                  ),
                                  Text(
                                      // "95",
                                      formatNumber(sharecount),
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13,
                                          color: AppColor.colorAppHint)),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 3.0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    width: 0.5,
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                    onTap: () async {
                                      String link = _postDetails!.BlogURL!;
                                      print(link);
                                      apisharecountadd(_postDetails!.id!);
                                      await shareToWhatsApp(link);
                                    },
                                    child: Image.asset(
                                      AppImage.lookitwticon,
                                      height: 23,
                                    )),
                                Container(
                                  margin: EdgeInsets.symmetric(horizontal: 5),
                                  height: 26,
                                  width: 1,
                                  color: AppColor.colorBlack.withOpacity(0.1),
                                ),
                                InkWell(
                                    onTap: () async {
                                      String link = _postDetails!.BlogURL!;
                                      print(link);

                                      apisharecountadd(_postDetails!.id!);

                                      await Share.share(link);
                                    },
                                    child: Image.asset(
                                      AppImage.lookitfbicon,
                                      height: 23,
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              );
  }
}

Future<void> shareToWhatsApp(String link) async {
  final message = "$link";
  final encoded = Uri.encodeComponent(message);
  final url = "whatsapp://send?text=$encoded";

  if (await canLaunchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  } else {
    debugPrint("❌ WhatsApp is not installed!");
  }
}

formatcarosoulloading() {
  return Shimmer.fromColors(
    highlightColor: Colors.white,
    baseColor: Colors.grey,
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
                decoration: BoxDecoration(),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(children: [
                    Image.asset(
                      "assets/images/categoryicon/profile.png",
                      // AppImage.ic_author,
                      height: 30,
                      width: 30,
                      // color: const Color(0xFF60439A),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      // postDetails!.submasteruser.name!,
                      'UserName',
                      style: AppStyle.textStyleMedium.copyWith(
                        fontSize: 15,
                        color: AppColor.colorgreyblue,
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                  ]),
                )),
            Container(
              child: Icon(Icons.more_vert),
            ),
          ],
        ),
        SizedBox(
          height: 8,
        ),
        Container(
          height: 150,
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
          decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.all(Radius.circular(10))),
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
