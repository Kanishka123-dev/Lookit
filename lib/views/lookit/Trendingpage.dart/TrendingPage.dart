import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Explore/Articlepreviewpage.dart';
import 'package:makkalcalendar/views/lookit/Explore/Postviewpage.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/PosterViewpage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

class TrendingPage extends StatefulWidget {
  const TrendingPage({
    Key? key,
  }) : super(key: key);

  @override
  _TrendingPageState createState() => _TrendingPageState();
}

class _TrendingPageState extends State<TrendingPage>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<CategoryjsonModel> alltabs = [
    CategoryjsonModel(
      id: "all",
      title: "ALL",
      subtitle: "",
      image: "assets/images/categoryicon/updates2.webp",
    ),
    CategoryjsonModel(
        id: "224",
        title: "Update",
        subtitle: "Stay updated.Stay ahead",
        image: "assets/images/categoryicon/updates2.webp"),
    CategoryjsonModel(
        id: "157",
        title: "Arivu+",
        subtitle: "One Tap, 100 Facts",
        image: "assets/images/categoryicon/Arivu+.webp"),
    CategoryjsonModel(
        id: "158",
        title: "Aarokiyam",
        subtitle: "Ungal Body oda Friend",
        image: "assets/images/categoryicon/arokiyam2.webp"),
    CategoryjsonModel(
        id: "172",
        title: "Kalvi",
        subtitle: "Open. Learn. Level Up",
        image: "assets/images/categoryicon/kalvi2.webp"),
    CategoryjsonModel(
        id: "160",
        title: "Pengal",
        subtitle: "Namma Pengal Choice",
        image: "assets/images/categoryicon/pengal2.webp"),
    CategoryjsonModel(
        id: "178",
        title: "TechZone",
        subtitle: "Smart tricks for you",
        image: "assets/images/categoryicon/techzone2.webp"),
    CategoryjsonModel(
        id: "185",
        title: "Law",
        subtitle: "",
        image: "assets/images/categoryicon/law2.webp"),
    CategoryjsonModel(
        id: "190",
        title: "KadhaiWorld",
        subtitle: "Oru Kadhai, Oru Unarvu",
        image: "assets/images/categoryicon/kadhiworld2.webp"),
    CategoryjsonModel(
        id: "195",
        title: "How to Apply",
        subtitle: "Follow step Reach your goal",
        image: "assets/images/categoryicon/howtoapply2.webp"),
    CategoryjsonModel(
        id: "200",
        title: "Success Story",
        subtitle: "Real stories. Real inspiration",
        image: "assets/images/categoryicon/successstoryic.webp"),
    CategoryjsonModel(
        id: "210",
        title: "AI Prompt",
        subtitle: "Where imagination meets AI",
        image: "assets/images/categoryicon/aiprompts.webp"),
    CategoryjsonModel(
        id: "214",
        title: "Sports",
        subtitle: "Game. Glory.Greatness",
        image: "assets/images/categoryicon/sports1.webp")
  ];

  // keep a key per tab so parent can call methods on child states
  List<GlobalKey<_LookitlistState>> _tabKeys = [];

  @override
  void initState() {
    super.initState();
    _createKeys();
    _createController(initialIndex: 0);
  }

  void _createKeys() {
    _tabKeys = List.generate(
      alltabs.length,
      (_) => GlobalKey<_LookitlistState>(),
    );
  }

  void _createController({int initialIndex = 0}) {
    // cleanup old controller
    _tabController?.removeListener(_onTabChanged);
    _tabController?.dispose();

    if (alltabs.isEmpty) {
      _tabController = null;
      return;
    }

    final safeIndex = (initialIndex < alltabs.length) ? initialIndex : 0;
    _tabController = TabController(
      length: alltabs.length,
      vsync: this,
      initialIndex: safeIndex,
    );
    _tabController!.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!mounted || _tabController == null) return;
    if (_tabController!.indexIsChanging) return;
    final visibleIndex = _tabController!.index;
    if (visibleIndex >= 0 && visibleIndex < _tabKeys.length) {
      final key = _tabKeys[visibleIndex];
      // key.currentState?.refresh(force: true);
    }
    setState(() {}); // ensure visuals update when index finishes changing
  }

  @override
  void didUpdateWidget(covariant TrendingPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    setState(() {
      _createKeys();
      _createController(initialIndex: 0);
    });
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        // title: Text(
        //   "Trending",
        //   style: GoogleFonts.poppins(
        //       fontSize: 16,
        //       color: AppColor.colorBlack,
        //       fontWeight: FontWeight.w500),
        // ),
        // leading: IconButton(
        //   onPressed: () {
        //     navigatePop(context);
        //   },
        //   icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
        // ),
        bottom: alltabs.isEmpty
            ? null
            : PreferredSize(
                preferredSize: Size.fromHeight(-5),
                child: AnimatedBuilder(
                  // use animation when available so we can track fractional value during swipe
                  animation: _tabController?.animation ??
                      const AlwaysStoppedAnimation(0.0),
                  builder: (context, child) {
                    // if controller is null (edge case) return empty
                    if (_tabController == null) return const SizedBox.shrink();

                    final animValue = _tabController!.animation?.value ??
                        _tabController!.index.toDouble();

                    return TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.black,
                      padding: EdgeInsets.zero,
                      labelPadding: EdgeInsets.zero,
                      tabAlignment: TabAlignment.start,
                      indicator: const BoxDecoration(color: Colors.transparent),
                      tabs: List.generate(alltabs.length, (index) {
                        final t = alltabs[index];

                        final bool isSelected = animValue.round() == index;

                        return Tab(
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 50,
                            ),
                            margin: EdgeInsets.symmetric(horizontal: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 8),
                            decoration: isSelected
                                ? BoxDecoration(
                                    color: AppColor.colorPrimary
                                        .withOpacity(0.2), // active background
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColor.colorPrimary),
                                    // boxShadow: [
                                    //   BoxShadow(
                                    //     color: Colors.black26,
                                    //     blurRadius: 6,
                                    //     offset: Offset(0, 2),
                                    //   ),
                                    // ],
                                  )
                                : BoxDecoration(
                                    color: AppColor.colorBlack.withOpacity(
                                        0.05), // subtle fill or transparent
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      width: 1,
                                      color:
                                          AppColor.colorBlack.withOpacity(0.2),
                                    ),
                                  ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // If your asset supports tinting you can pass 'color'
                                // If not, keep it as-is.
                                index == 0
                                    ? SizedBox()
                                    : Image.asset(
                                        t.image,
                                        height: 20,
                                        width: 20,
                                        // color: isSelected ? Colors.white : AppColor.colorBlack.withOpacity(0.8),
                                        // Uncomment color if your asset is a single-color mask that supports tinting.
                                      ),
                                const SizedBox(width: 3),
                                Text(
                                  index == 0 ? "ALL" : t.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isSelected
                                        ? AppColor.colorPrimary
                                        : AppColor.colorBlack.withOpacity(0.8),
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
      ),
      body: alltabs.isEmpty
          ? Center(child: Text("No categories"))
          : TabBarView(
              controller: _tabController,
              children: List.generate(alltabs.length, (i) {
                final t = alltabs[i];
                return Lookitlist(
                  key: _tabKeys[i],
                  categoryname: t.id,
                );
              }),
            ),
    );
  }
}

class Lookitlist extends StatefulWidget {
  final String categoryname;
  const Lookitlist({Key? key, required this.categoryname}) : super(key: key);

  @override
  _LookitlistState createState() => _LookitlistState();
}

class _LookitlistState extends State<Lookitlist>
    with AutomaticKeepAliveClientMixin<Lookitlist> {
  final PageController _pageController = PageController();

  List<ResPost> listeducation = [];
  late String id;

  int currentPage = 1;
  final int perpage = 5;
  bool isLoading = false;
  bool hasMore = true;
  bool _didInitialFetch = false;
  bool hasTriggeredLastPageAction = false;

  // 🔔 Ad control
  int _lastAdShownIndex = -1;

  @override
  void initState() {
    super.initState();
    id = widget.categoryname;

    // ✅ Preload interstitial ad
    AdMobHelper.loadInterstitialastrosection();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_didInitialFetch) {
        _didInitialFetch = true;
        _fetchNotifications();
      }
    });

    _pageController.addListener(() {
      // ================= Pagination =================
      if (listeducation.isNotEmpty) {
        int lastPageIndex = listeducation.length - 3;
        int lastindexid = listeducation.length - 1;
        String pid = listeducation[lastindexid].id.toString();
        int current = _pageController.page?.round() ?? 0;

        if (current == lastPageIndex && !hasTriggeredLastPageAction) {
          hasTriggeredLastPageAction = true;
          _loadNextCategory(pid);
        }

        // ================= Interstitial Ad (10 + 1) =================
        if (current > 0 && current % 15 == 0 && _lastAdShownIndex != current) {
          _lastAdShownIndex = current;

          AdMobHelper.showInterstitialastrosection();
        }
      }
    });
  }

  // ================= API =================

  Future<void> _loadNextCategory(String pid) async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse(
          "https://tnreaders.in/api/user/getNextPosts?post_id=$pid&ctype=article"));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['posts'];

        if (data.isNotEmpty) {
          final newPosts = data.map((e) => ResPost.fromJson(e)).toList();

          setState(() {
            listeducation.addAll(newPosts);
            hasTriggeredLastPageAction = false;
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Next category error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchNotifications() async {
    setState(() => isLoading = true);

    const String apiUrl = 'https://tnreaders.in/api/user/getPostsByID?';
    final uri = '${apiUrl}id=$id&page=$currentPage&perpage=$perpage';

    try {
      final response = await http.get(Uri.parse(uri));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['posts'] ?? [];

        setState(() {
          if (newItems.isNotEmpty) {
            listeducation.addAll(
              newItems.map((e) => ResPost.fromJson(e)).toList(),
            );
          } else {
            hasMore = false;
          }
        });
      }
    } catch (e) {
      debugPrint('❌ Fetch error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return PageView.builder(
      key: PageStorageKey("scroll-${widget.categoryname}"),
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: listeducation.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == listeducation.length) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [fullScreenpageLoader()],
          );
        }

        final item = listeducation[index];
        return Trendingpreviewpage(
          article: item,
          postId: item.id.toString(),
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class Trendingpreviewpage extends StatefulWidget {
  final ResPost? article;
  final String postId;

  const Trendingpreviewpage({Key? key, this.article, required this.postId})
      : super(key: key);

  @override
  _TrendingpreviewpageState createState() => _TrendingpreviewpageState();
}

class _TrendingpreviewpageState extends State<Trendingpreviewpage>
    with SingleTickerProviderStateMixin {
  bool userLike = false;
  bool userdislike = false;
  bool userviewed = false;
  bool isLoading = false;
  int likecount = 0;
  int dislikecount = 0;
  int commentcount = 0;
  int sharecount = 0;
  int viewscount = 0;
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  ResPost? _postDetails;
  String? getCommond;
  final player = AudioPlayer();
  List<ResPost> relatedNews = [];

  @override
  void initState() {
    super.initState();

    fetcharticles();
    _bannerAd = AdMobHelper.createBannerAd(
      onLoaded: () {
        setState(() {
          _isBannerAdReady = true;
        });
      },
      onFailed: (error) {
        debugPrint("Banner Failed: $error");
      },
    )..load();
  }

  fetcharticles() async {
    setState(() => isLoading = true);

    _postDetails = widget.article;
    likecount = int.tryParse(widget.article!.likesCount!) ?? 0;
    dislikecount = int.tryParse(widget.article!.dislikeCount!) ?? 0;
    commentcount = int.tryParse(widget.article!.commentCount!) ?? 0;
    sharecount = int.tryParse(widget.article!.shareCount!) ?? 0;
    viewscount = int.tryParse(widget.article!.viewsCount!) ?? 0;
    await handleView(widget.postId);

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> handleView(String postId) async {
    final box = Hive.box('updateviews');

    List viewedPosts = box.get('articlepostviewes', defaultValue: []);

    if (!viewedPosts.contains(postId)) {
      viewedPosts.add(postId);
      print("not viwed $postId");
      await box.put('articlepostviewes', viewedPosts);

      // Call API to update server count
      APIServices().fetcharticeliewStatus(postId);
    }
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchNewssharecountadd(postId);
  }

  Future<void> _playCoinSound() async {
    try {
      await player.setAsset('assets/images/lookithome/likesound.mp3');
      await player.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  Future<void> shareToWhatsApp({
    required String title,
    required String desc,
    required String slug,
  }) async {
    String trimDesc = desc.trim();
    if (trimDesc.length > 50) {
      trimDesc = trimDesc.substring(0, 50) +
          "... " +
          "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
    }

    final message = "*📱$title*\n\n👉$trimDesc📰 \n\n🌏$slug\n\n";
    final encoded = Uri.encodeComponent(message);
    final url = "whatsapp://send?text=$encoded";
    apisharecountadd(_postDetails!.id!);

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint("❌ WhatsApp is not installed!");
    }
  }

  String? safeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasAbsolutePath) return null;
    return url;
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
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
          child: CommentsSheet(id: postid),
        );
      },
    );

    if (result == true) {
      print("✅ User closed with back press");
      fetchCommentlegth();
    } else {
      print("❌ Closed in some other way");
    }
  }

  Future<void> fetchCommentlegth() async {
    final articledid = widget.postId;
    final response = await http.get(Uri.parse(
        "https://tnreaders.in/api/comment-length?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        setState(() {
          commentcount = data["comment_count"];
        });
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
  }

  Future<void> _copy(BuildContext context, ResPost post) async {
    try {
      // Use the passed `post` (not some other field)
      final String title = (post.title ?? 'No title').trim();
      final String desc = (post.description ?? '').trim();

      // Build trimmed description
      String trimdesc = desc;
      if (trimdesc.length > 50) {
        trimdesc = trimdesc.substring(0, 50) +
            "... \n\nமேலும் படிக்க 👇\n👉 Click the Link";
      }

      // Build slug safely from fields of `post`
      String blogUrl = post.blogUrl ?? '';
      String seo = post.seoTitle ?? '';
      // Remove accidental extra slashes
      blogUrl = blogUrl.trim().replaceAll(RegExp(r'\/+$'), '');
      seo = seo.trim().replaceAll(RegExp(r'^\/+'), '');
      String slug = blogUrl.isNotEmpty ? '$blogUrl/${seo}' : seo;

      // Ensure scheme and www where appropriate
      if (slug.startsWith('http://') || slug.startsWith('https://')) {
        if (!slug.contains('www.')) {
          slug = slug.replaceFirst('https://', 'https://www.');
          slug = slug.replaceFirst('http://', 'http://www.');
        }
      } else if (slug.isNotEmpty) {
        slug = 'https://www.$slug'; // fallback if user stored only domain/path
      }

      final String clipboardText =
          "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n";

      // Copy and await
      await Clipboard.setData(ClipboardData(text: clipboardText));

      // Show success snackbar
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied Successfully'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(milliseconds: 1400),
          ),
        );
      }

      // Optional debug print
      // print('Copied text: $clipboardText');
    } catch (e, st) {
      // If copy fails, show error to user and log
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Copy failed: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      // print('Copy error: $e\n$st');
    }
  }

  Future<void> _downloadWithGallerySaverPlus(
      BuildContext context, ResPost post) async {
    final String? imageUrl = post.webThumbnail;
    if (imageUrl == null || imageUrl.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No image found to download')));
      }
      return;
    }
    try {
      final perm = await Permission.photos.request();
      if (!perm.isGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Permission denied')));
        }
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Downloading...')));
      }

      // Download image bytes
      final dio = Dio();
      final response = await dio.get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Uint8List bytes = Uint8List.fromList(response.data!);

        // Use image_gallery_saver_plus to save bytes to gallery
        // You can set a filename (without extension) or let the plugin pick one
        final String fileName = 'post_${DateTime.now().millisecondsSinceEpoch}';
        final result =
            await ImageGallerySaverPlus.saveImage(bytes, name: fileName);

        // result may be a bool or a map depending on platform/version; handle both
        final bool saved = (result == true) ||
            (result is Map &&
                (result['isSuccess'] == true || result['success'] == true));

        if (saved) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved to gallery')));
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to save image')));
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Download failed: ${response.statusCode}')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void showShareBottomSheet(BuildContext context, ResPost post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Social Share Icons Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _socialItem(
                      "assets/images/gallery/whatsapp.png",
                      "WhatsApp",
                    ),
                    _socialItem("assets/images/gallery/sms.png", "SMS"),
                    _socialItem(
                        "assets/images/gallery/facebook.png", "Facebook"),
                    _socialItem(
                        "assets/images/gallery/instagram.png", "Instagram"),
                    _socialItem(
                        "assets/images/gallery/telegram.png", "Snapchat"),
                  ],
                ),
              ),
              const SizedBox(height: 5),

              Divider(thickness: 1, color: Colors.grey.shade300),
              const SizedBox(height: 5),

              // Option List Items
              _optionItem(Icons.notifications_none, "Post Notification", () {}),
              _optionItem(Icons.bookmark_border, "Save", () {
                customAlertPopupcolorful(context, "Success", "Article",
                    "Save article Successfully", "Save", (context) {});
              }),
              _optionItem(Icons.flag_outlined, "Report", () {
                showDialog(
                  context: context,
                  builder: (context) {
                    TextEditingController nameCtrl = TextEditingController();
                    TextEditingController msgCtrl = TextEditingController();
                    final formKey = GlobalKey<FormState>();

                    return Dialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Report Content",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                controller: nameCtrl,
                                decoration: InputDecoration(
                                  labelText: "Name",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? "Enter your name"
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: msgCtrl,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: "Message",
                                  alignLabelWithHint: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? "Enter your message"
                                    : null,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    child: const Text("Cancel"),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    child: const Text("Submit"),
                                    onPressed: () {
                                      if (formKey.currentState!.validate()) {
                                        print("Name: ${nameCtrl.text}");
                                        print("Message: ${msgCtrl.text}");
                                      }
                                    },
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
              _optionItem(
                Icons.copy,
                "Copy text",
                () async {
                  await _copy(context, post);
                },
              ),

              _optionItem(Icons.download_outlined, "Download", () {
                _downloadWithGallerySaverPlus(context, post);
              }),
              _optionItem(Icons.link, "Copy Link", () {
                _copylink(context, post.blogUrl!);
              }),
              _optionItem(Icons.phone_iphone, "Share Via Mobile", () {}),

              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copylink(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied Prompt'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1400),
        ),
      );
    }
  }

  Widget _socialItem(String icon, String text) {
    return InkWell(
      onTap: () async {
        String slug =
            "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}" ?? '';
        String title = _postDetails!.title ?? 'No title';
        String id = _postDetails!.id ?? "";
        String desc = _postDetails!.description!;
        String? imageUrl = _postDetails!.webThumbnail;
        // <-- make sure you have image

        if (!slug.contains("https://www")) {
          slug = slug.replaceAll("https://", "https://www.");
        }
        String trimdesc = desc.trim();
        if (trimdesc.length > 50) {
          trimdesc = trimdesc.substring(0, 50) +
              "... " +
              "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
        }

        if (imageUrl != null && imageUrl.isNotEmpty) {
          try {
            // download image and save locally
            final response = await http.get(Uri.parse(imageUrl));
            final bytes = response.bodyBytes;

            final tempDir = await getTemporaryDirectory();
            final file = File('${tempDir.path}/shared_image.jpg');
            await file.writeAsBytes(bytes);

            // Share text + image
            await Share.shareXFiles(
              [XFile(file.path)],
              text: "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
            );
          } catch (e) {
            debugPrint("❌ Error sharing with image: $e");

            // fallback: share only text if image fails
            await Share.share("$title\n\n$slug\n\n");
          }
        } else {
          // if no image available, just share text
          await Share.share("$title\n\n$slug\n\n");
        }
      },
      child: Column(
        children: [
          Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                icon,
                height: 45,
                width: 45,
              )),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 12, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _optionItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: Colors.black87,
        size: 30,
      ),
      title: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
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

  Widget _buildPlayOverlay() {
    if (!["shorts", "video"].contains(_postDetails!.contentType))
      return SizedBox();
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              if (_postDetails!.contentType == "video" ||
                  _postDetails!.contentType == "shorts") {
                _openYouTube(_postDetails!.youtubeUrl ?? '');
                // navigatePush(
                //     context,
                //     YouTubeWithAdScreen(
                //         videotype: _postDetails!.contentType!,
                //         videoId: _postDetails!.youtubeUrl.toString()));
              }
            },
            child: // Play button
                Align(
              alignment: Alignment.center,
              child: CircleAvatar(
                backgroundColor: AppColor.colorBlack.withOpacity(0.1),
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorPrimaryDark, shape: BoxShape.circle),
                  child: Icon(
                    Icons.play_circle,
                    size: 40,
                    color: AppColor.colorwhite,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "Play",
            textAlign: TextAlign.center,
            style: AppStyle.textStyleBold
                .copyWith(fontSize: 15, color: AppColor.colorwhite),
          )
        ],
      ),
    );
  }

  void _openYouTube(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.inAppWebView, // Opens inside app
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open YouTube link")),
      );
    }
  }

  String shortTimeAgoNoTilde(String date) {
    final Date = DateTime.tryParse(date);
    final formatted = timeago.format(Date!, locale: 'en_short');

    // remove any leading "~" and any leading whitespace
    return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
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

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    PreferenceManager.getUserInfo();
    var request = {
      'user_id': Constants.strUserId,
      'post_id': postid,
      'action': action,
    };

    try {
      final response = await APIServices().postArticleLike(request);
      if (!mounted) return; //
      if (response.success == true && context.mounted) {
        setState(() {
          userLike = response.like == true ? true : false;
          userdislike = response.dislike == true ? true : false;
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  apiLikeNewsnew(BuildContext buildContext, postid, String increase,
      String decrease) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putarticlelike(request);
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
  Widget build(BuildContext context) {
    final box = Hive.box('articlereaction');
    final loginbox = Hive.box('appBox');
    final bool loggedin = loginbox.get('isloggedin');

    return isLoading
        ? fullScreenLoader()
        : _postDetails == null
            ? fullScreenLoader()
            : Column(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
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
                                        _postDetails!.user_name!,
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColor.colorBlack),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        shortTimeAgoNoTilde(
                                            _postDetails!.createdAt!),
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
                                          fontSize: 10,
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
                                                    horizontal: 8.0,
                                                    vertical: 3.0),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    color: AppColor.colorPrimary
                                                        .withOpacity(0.1)),
                                                child: Text(
                                                  _postDetails!.category.name!,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      color: AppColor
                                                          .colorPrimary),
                                                ),
                                              ),
                                            )
                                          : SizedBox.shrink(),
                                      InkWell(
                                        onTap: () {
                                          showShareBottomSheet(
                                              context, _postDetails!);
                                        },
                                        child: Icon(
                                          Icons.more_vert,
                                          color: AppColor.colorBlack,
                                          size: 25,
                                        ),
                                      )
                                    ],
                                  ))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Padding(
                          padding:
                              EdgeInsetsGeometry.symmetric(horizontal: 10.0),
                          child: AspectRatio(
                            aspectRatio: 16 / 9, // YouTube thumbnail ratio
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(8), // optional
                              child: _postDetails?.webThumbnail != null &&
                                      _postDetails!.webThumbnail!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: _postDetails!.webThumbnail!,
                                      fit:
                                          BoxFit.cover, // 🔥 fills like YouTube
                                      placeholder: (context, url) =>
                                          Shimmer.fromColors(
                                        baseColor: Colors.grey.shade400,
                                        highlightColor: Colors.white,
                                        child: Container(color: Colors.grey),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Image.asset(
                                        'assets/images/lookithome/emptywebthumbnail.webp',
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Image.asset(
                                      'assets/images/lookithome/emptywebthumbnail.webp',
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          /// 👍 LIKE BUTTON
                                          LikeJumpSvg(
                                            assetPath: AppImage.ic_svglikeHeart,
                                            isliked: isLiked,
                                            size: 25,
                                            isdark: false,
                                            fontsize: 12,
                                            tilte: likecount.toString(),
                                            // tilte: likecount.toString(),
                                            isposter: false,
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
                                                color:
                                                    AppColor.colorbordercolor),
                                          ),

                                          LikeJumpSvg(
                                            assetPath:
                                                AppImage.ic_svgdislikeHeart,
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
                                width: 5,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        width: 0.5,
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: InkWell(
                                  onTap: () {
                                    if (!loggedin) {
                                      showLoginBottomSheet();
                                      // showLockedAnimatedBottomPopup(context);
                                    } else {
                                      openComments(context, _postDetails!.id!);
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          AppImage.ic_svgcommenticon,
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
                                                // fontWeight: FontWeight.bold,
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
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: InkWell(
                                  onTap: () async {
                                    String slug =
                                        "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                            '';
                                    String title =
                                        _postDetails!.title ?? 'No title';
                                    String id = _postDetails!.id ?? "";
                                    String desc = _postDetails!.description!;
                                    String? imageUrl =
                                        _postDetails!.webThumbnail;
                                    // <-- make sure you have image

                                    // if (!slug.contains("https://www")) {
                                    //   slug = slug.replaceAll(
                                    //       "https://", "https://www.");
                                    // }
                                    String trimdesc = desc.trim();
                                    if (trimdesc.length > 50) {
                                      trimdesc = trimdesc.substring(0, 50) +
                                          "... " +
                                          "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                    }
                                    apisharecountadd(_postDetails!.id!);

                                    if (imageUrl != null &&
                                        imageUrl.isNotEmpty) {
                                      try {
                                        // download image and save locally
                                        final response =
                                            await http.get(Uri.parse(imageUrl));
                                        final bytes = response.bodyBytes;

                                        final tempDir =
                                            await getTemporaryDirectory();
                                        final file = File(
                                            '${tempDir.path}/shared_image.jpg');
                                        await file.writeAsBytes(bytes);

                                        // Share text + image
                                        await Share.shareXFiles(
                                          [XFile(file.path)],
                                          text:
                                              "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                        );
                                      } catch (e) {
                                        debugPrint(
                                            "❌ Error sharing with image: $e");

                                        // fallback: share only text if image fails
                                        await Share.share(
                                            "$title\n\n$slug\n\n");
                                      }
                                    } else {
                                      // if no image available, just share text
                                      await Share.share("$title\n\n$slug\n\n");
                                    }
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
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    InkWell(
                                        onTap: () async {
                                          String slug =
                                              "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                                  '';
                                          String title =
                                              _postDetails!.title ?? "No title";
                                          String desc =
                                              _postDetails!.description ?? "";
                                          String? imageUrl =
                                              _postDetails!.webThumbnail;

                                          // if (!slug.contains("https://www")) {
                                          //   slug = slug.replaceAll(
                                          //       "https://", "https://www.");
                                          // }

                                          await shareToWhatsApp(
                                              title: title,
                                              desc: desc,
                                              slug: slug);
                                        },
                                        child: Image.asset(
                                          AppImage.lookitwticon,
                                          height: 23,
                                        )),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 5),
                                      height: 26,
                                      width: 1,
                                      color:
                                          AppColor.colorBlack.withOpacity(0.1),
                                    ),
                                    InkWell(
                                        onTap: () async {
                                          String slug =
                                              "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                                  '';
                                          String title =
                                              _postDetails!.title ?? 'No title';
                                          String id = _postDetails!.id ?? "";
                                          String desc =
                                              _postDetails!.description!;
                                          String? imageUrl =
                                              _postDetails!.webThumbnail;
                                          // <-- make sure you have image

                                          // if (!slug.contains("https://www")) {
                                          //   slug = slug.replaceAll(
                                          //       "https://", "https://www.");
                                          // }
                                          String trimdesc = desc.trim();
                                          if (trimdesc.length > 50) {
                                            trimdesc = trimdesc.substring(
                                                    0, 50) +
                                                "... " +
                                                "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                          }
                                          apisharecountadd(_postDetails!.id!);
                                          if (imageUrl != null &&
                                              imageUrl.isNotEmpty) {
                                            try {
                                              // download image and save locally
                                              final response = await http
                                                  .get(Uri.parse(imageUrl));
                                              final bytes = response.bodyBytes;

                                              final tempDir =
                                                  await getTemporaryDirectory();
                                              final file = File(
                                                  '${tempDir.path}/shared_image.jpg');
                                              await file.writeAsBytes(bytes);

                                              // Share text + image
                                              await Share.shareXFiles(
                                                [XFile(file.path)],
                                                text:
                                                    "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                              );
                                            } catch (e) {
                                              debugPrint(
                                                  "❌ Error sharing with image: $e");

                                              // fallback: share only text if image fails
                                              await Share.share(
                                                  "$title\n\n$slug\n\n");
                                            }
                                          } else {
                                            // if no image available, just share text
                                            await Share.share(
                                                "$title\n\n$slug\n\n");
                                          }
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
                        const SizedBox(height: 5),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10.0),
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        top: BorderSide(
                                            width: 1,
                                            color: AppColor.colorWhite),
                                      ),
                                    ),
                                    width: double.infinity,
                                    child: MediaQuery(
                                      data: MediaQuery.of(context)
                                          .copyWith(textScaleFactor: 1.0),
                                      child: Text(
                                        _postDetails!.title!,
                                        textAlign: TextAlign.start,
                                        style: GoogleFonts.anekTamil(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.colorBlack,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  ExpandableText(
                                    text: extractTextFromHtml(
                                            _postDetails?.description ??
                                                "No description") ??
                                        '',
                                    maxLines: 12,
                                    fontsize: 16,
                                  ),
                                  // Container(
                                  //   // padding: const EdgeInsets.all(5),
                                  //   decoration: const BoxDecoration(
                                  //     borderRadius:
                                  //         BorderRadius.all(Radius.circular(10)),
                                  //   ),
                                  //   child: _postDetails?.description == null
                                  //       ? const Center(
                                  //           child: Text("Loading..."))
                                  //       : MediaQuery(
                                  //           data: MediaQuery.of(context)
                                  //               .copyWith(textScaleFactor: 1.0),
                                  //           child: Text(
                                  //             extractTextFromHtml(
                                  //                 _postDetails?.description ??
                                  //                     "No description"),
                                  //             maxLines: 10,
                                  //             style: GoogleFonts.anekTamil(
                                  //               fontSize: 16,
                                  //               fontWeight: FontWeight.w400,
                                  //               color: AppColor.colorBlack,
                                  //             ),
                                  //           ),
                                  //         ),
                                  // ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _isBannerAdReady && _bannerAd != null
                      ? Container(
                          alignment: Alignment.center,
                          width: _bannerAd!.size.width.toDouble(),
                          height: _bannerAd!.size.height.toDouble(),
                          child: AdWidget(ad: _bannerAd!),
                        )
                      : Container(
                          height: 50,
                          width: double.maxFinite,
                          color: AppColor.colorBlack,
                          child: Center(
                            child: Text(
                              "advertisement",
                              style: GoogleFonts.poppins(
                                  color: AppColor.colorbordercolor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                ],
              );
  }
}
