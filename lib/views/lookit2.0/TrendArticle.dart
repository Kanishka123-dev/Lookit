import 'dart:convert';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart' as admob;
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit2.0/Feeddesgin.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;
import 'package:just_audio/just_audio.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';

class TrendArticle extends StatefulWidget {
  const TrendArticle({Key? key}) : super(key: key);

  @override
  _TrendArticleState createState() => _TrendArticleState();
}

class _TrendArticleState extends State<TrendArticle> {
  final ScrollController _scrollController = ScrollController();
  int length = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Future.microtask(() {
    //   context.read<HomeProvider>().fetchSpotlightArticle();
    //   context.read<HomeProvider>().fetchEntertainmentArticle();

    // });
  }

  List<CategoryjsonModel> alltabs = [
    CategoryjsonModel(
      id: "all",
      title: "For you",
      tamiltitle: "உங்களுக்காக",
      subtitle: "One Tap, 100 Facts",
      image: "assets/images/categoryicon/Arivu+.webp",
    ),
    CategoryjsonModel(
      id: "157",
      title: "Arivu+",
      tamiltitle: "அறிவு",
      subtitle: "One Tap, 100 Facts",
      image: "assets/images/categoryicon/Arivu+.webp",
    ),
    CategoryjsonModel(
      id: "158",
      title: "Aarokiyam",
      tamiltitle: "ஆரோக்கியம்",
      subtitle: "Ungal Body oda Friend",
      image: "assets/images/categoryicon/arokiyam2.webp",
    ),
    CategoryjsonModel(
      id: "172",
      title: "Kalvi",
      tamiltitle: "கல்வி",
      subtitle: "Open. Learn. Level Up",
      image: "assets/images/categoryicon/kalvi2.webp",
    ),
    CategoryjsonModel(
      id: "160",
      title: "Pengal",
      tamiltitle: "பெண்கள்",
      subtitle: "Namma Pengal Choice",
      image: "assets/images/categoryicon/pengal2.webp",
    ),
    CategoryjsonModel(
      id: "178",
      title: "TechZone",
      tamiltitle: "தொழில்நுட்பம் ",
      subtitle: "Smart tricks for you",
      image: "assets/images/categoryicon/techzone2.webp",
    ),
    CategoryjsonModel(
      id: "185",
      title: "Law",
      tamiltitle: "சட்ட உரிமைகள்",
      subtitle: "Know your rights",
      image: "assets/images/categoryicon/law2.webp",
    ),
    CategoryjsonModel(
      id: "190",
      title: "KadhaiWorld",
      tamiltitle: "கதை உலகம்",
      subtitle: "Oru Kadhai, Oru Unarvu",
      image: "assets/images/categoryicon/kadhiworld2.webp",
    ),
    CategoryjsonModel(
      id: "195",
      title: "How to Apply",
      tamiltitle: "ஆன்லைன் விண்ணப்பிக்க",
      subtitle: "Follow step Reach your goal",
      image: "assets/images/categoryicon/howtoapply2.webp",
    ),
    CategoryjsonModel(
      id: "200",
      title: "Success Story",
      tamiltitle: "வெற்றிக் கதை",
      subtitle: "Real stories. Real inspiration",
      image: "assets/images/categoryicon/successstoryi0webp",
    ),
    CategoryjsonModel(
      id: "210",
      title: "AI Prompt",
      tamiltitle: "AI ப்ராம்ட்",
      subtitle: "Where imagination meets AI",
      image: "assets/images/categoryicon/aiprompts.webp",
    ),
    CategoryjsonModel(
      id: "214",
      title: "Sports",
      tamiltitle: "விளையாட்டு",
      subtitle: "Game. Glory. Greatness",
      image: "assets/images/categoryicon/sports1.webp",
    ),
  ];

  void _onScroll() {
    final p = context.read<HomeProvider>();
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= maxScroll - 250) {
      print("TRIGGERING");

      p.fetchTrendingArticle();
    }
  }

  Future<void> handleView(String postId) async {
    APIServices().updateviewsarticeviews(postId);
    // final box = Hive.box('updateviews');

    // List viewedPosts = box.get('articlepostviewes', defaultValue: []);

    // if (!viewedPosts.contains(postId)) {
    //   viewedPosts.add(postId);
    //   print("not viwed $postId");
    //   await box.put('articlepostviewes', viewedPosts);

    //   // Call API to update server count
    //   APIServices().fetcharticeliewStatus(postId, Constants.strUserId);
    // } else {
    //   print("Already viewed");
    // }
  }

  // void _onCategoryTap(String categoryValue) {
  //   final p = context.read<HomeProvider>();
  //   if (p.trendingArticleCategory == categoryValue) return;
  //   p.changeTrendingArticleCategory(categoryValue);

  //   if (_scrollController.hasClients) {
  //     _scrollController.animateTo(0,
  //         duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  //   }
  // }

  void _onCategoryTap(String categoryValue) {
    final provider = context.read<HomeProvider>();

    if (provider.trendingArticleCategory.toString() == categoryValue) {
      return;
    }

    provider.changeTrendingArticleCategory(categoryValue);

    final primaryController = PrimaryScrollController.maybeOf(context);

    if (primaryController != null && primaryController.hasClients) {
      primaryController.animateTo(
        primaryController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    _scrollToSelectedArticleCategory(categoryValue);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _articleCategoryScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, value, child) {
        final isDark = ThemeStore.isDark;
        final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
        final boxColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
        final borderColor = isDark
            ? Color(0XFF0B0B0F)
            : const Color(0xFFF8F4F1);
        final TextColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
        final highlihtColor = isDark
            ? Color(0XFF0B0B0F)
            : const Color(0xFFF8F4F1);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            toolbarHeight: 45,
            backgroundColor: bgColor,
            title: Image.asset(AppImage.lookitlogotext, height: 60, width: 80),
            actions: [
              InkWell(
                onTap: () {
                  navigatePush(context, const NotificationListPage());
                },
                child: NotificationIcon(),
              ),
              const SizedBox(width: 5),
              SunMoonToggle(isDark: isDark, onToggle: ThemeStore.toggle),
              const SizedBox(width: 10),
            ],
          ),
          body: NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: CategoryStickyHeader(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 1,
                            color: isDark
                                ? AppColor.colordarkborder
                                : AppColor.colorbordercolor,
                          ),
                        ),
                        color: isDark
                            ? Color(0xFF0B0B0F)
                            : const Color(0xFFF6F6F6),
                      ),
                      // ✅ Use Row+Center instead of Column to avoid vertical overflow
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: _kCategoryBarPadding,
                              ),
                              child: _buildCategoryBar(), // height: 40
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _buildEntertainmentList(),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _buildSpotlightList(),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ];
            },
            body: NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (scrollInfo.metrics.axisDirection != AxisDirection.down)
                  return false;

                if (scrollInfo.metrics.extentAfter < 500) {
                  final p = context.read<HomeProvider>();
                  if (!p.isTrendingArticleLoadMore &&
                      !p.isTrendingArticleLoading &&
                      p.trendingArticleHasMore) {
                    p.fetchTrendingArticle();
                  }
                }
                return false;
              },
              child: _buildArticleList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildArticleRowShimmer() {
    final isDark = ThemeStore.isDark;

    final baseColor = isDark ? const Color(0xFF1E1E2A) : Colors.grey.shade300;
    final highlightColor = isDark
        ? const Color(0xFF2E2E3E)
        : Colors.grey.shade100;
    final blockColor = isDark ? const Color(0xFF2A2A3A) : Colors.white;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left: text block ──────────────────────────────
          Expanded(
            child: Container(
              height: 120,
              padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title lines (3 lines)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 14,
                        width: MediaQuery.of(context).size.width * 0.4,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),

                  // ── Bottom: time + eye + views ────────────
                  Row(
                    children: [
                      Container(
                        height: 10,
                        width: 55,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        height: 9,
                        width: 9,
                        decoration: BoxDecoration(
                          color: blockColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        height: 10,
                        width: 45,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Right: image placeholder ──────────────────────
          Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              color: blockColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleList() {
    return Consumer<HomeProvider>(
      builder: (_, p, __) {
        /// =========================
        /// SHIMMER LOADING
        /// =========================
        if (p.isTrendingArticleLoading && p.trendingArticleList.isEmpty) {
          return
          //  ArticleCardShimmer();
          Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Text(
                    "Trending now",
                    style: GoogleFonts.notoSansOsage(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ThemeStore.isDark
                          ? AppColor.colorWhite
                          : AppColor.colorBlack,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                  itemCount: 5,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, __) => _buildArticleRowShimmer(),
                ),
              ),
            ],
          );
        }

        /// =========================
        /// EMPTY
        /// =========================
        if (!p.isTrendingArticleLoading && p.trendingArticleList.isEmpty) {
          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Text(
                    "Trending now",
                    style: GoogleFonts.notoSansOsage(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ThemeStore.isDark
                          ? AppColor.colorWhite
                          : AppColor.colorBlack,
                    ),
                  ),
                ),
              ),
              _EmptyState(onRefresh: () => p.refreshTrendingArticle()),
            ],
          );
        }

        final list = p.trendingArticleList;

        final adCount = list.length ~/ 5;
        final totalItemCount = list.length + adCount;

        return Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Text(
                  "Trending now",
                  style: GoogleFonts.notoSansOsage(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ThemeStore.isDark
                        ? AppColor.colorWhite
                        : AppColor.colorBlack,
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF111827),
                onRefresh: () => p.refreshTrendingArticle(),
                // child: ListView.separated(
                //   separatorBuilder: (context, index) => SizedBox(
                //     height: 30,
                //     child: Divider(
                //       color: ThemeStore.isDark
                //           ? AppColor.colordarkborder
                //           : AppColor.colorlightborder,
                //     ),
                //   ),
                //   controller: null,
                //   physics: const AlwaysScrollableScrollPhysics(
                //     parent: BouncingScrollPhysics(),
                //   ),
                //   padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                //   itemCount: list.length + 1,
                //   itemBuilder: (_, index) {
                //     /// =========================
                //     /// FOOTER
                //     /// =========================
                //     if (index == list.length) {
                //       if (p.isTrendingArticleLoadMore) {
                //         return Padding(
                //           padding: const EdgeInsets.symmetric(vertical: 20),
                //           child: Center(
                //             child: SizedBox(
                //               width: 25,
                //               height: 25,
                //               child: CircularProgressIndicator(
                //                 strokeWidth: 2,
                //                 color: Colors.grey.shade700,
                //               ),
                //             ),
                //           ),
                //         );
                //       }

                //       if (!p.trendingArticleHasMore) {
                //         return Padding(
                //           padding: const EdgeInsets.symmetric(vertical: 28),
                //           child: Center(
                //             child: Text(
                //               "— You're all caught up —",
                //               style: TextStyle(
                //                 fontSize: 12,
                //                 color: Colors.grey.shade500,
                //                 letterSpacing: 0.5,
                //               ),
                //             ),
                //           ),
                //         );
                //       }

                //       return const SizedBox(height: 16);
                //     }

                //     final article = list[index];

                //     return VisibilityDetector(
                //       key: Key("article_${article.id}"),

                //       /// VIEW COUNT
                //       onVisibilityChanged: (visibilityInfo) {
                //         final visiblePercentage =
                //             visibilityInfo.visibleFraction * 100;

                //         // if (visiblePercentage > 70) {
                //         //   handleView(article.id!);
                //         // }
                //       },

                //       child: GestureDetector(
                //         onTap: () {
                //           Navigator.push(
                //             context,
                //             PageRouteBuilder(
                //               transitionDuration: const Duration(
                //                 milliseconds: 700,
                //               ),
                //               reverseTransitionDuration: const Duration(
                //                 milliseconds: 700,
                //               ),
                //               pageBuilder: (_, animation, __) {
                //                 return Feeddesgin(feeddataid: article.id!);
                //               },
                //               transitionsBuilder: (_, animation, __, child) {
                //                 final rotate =
                //                     Tween<double>(
                //                       begin: pi / 2,
                //                       end: 0,
                //                     ).animate(
                //                       CurvedAnimation(
                //                         parent: animation,
                //                         curve: Curves.easeOutCubic,
                //                       ),
                //                     );

                //                 return AnimatedBuilder(
                //                   animation: rotate,
                //                   child: child,
                //                   builder: (context, child) {
                //                     return Transform(
                //                       alignment: Alignment.centerRight,
                //                       transform: Matrix4.identity()
                //                         ..setEntry(3, 2, 0.001)
                //                         ..rotateY(rotate.value),
                //                       child: child,
                //                     );
                //                   },
                //                 );
                //               },
                //             ),
                //           );
                //         },
                //         child: _ArticleRowCard(post: article),
                //       ),
                //     );
                //   },
                // ),
                child: ListView.separated(
                  separatorBuilder: (context, index) => SizedBox(
                    height: 30,
                    child: Divider(
                      color: ThemeStore.isDark
                          ? AppColor.colordarkborder
                          : AppColor.colorlightborder,
                    ),
                  ),

                  controller: null,

                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),

                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),

                  itemCount: totalItemCount + 1,

                  itemBuilder: (_, index) {
                    // FOOTER
                    if (index == totalItemCount) {
                      if (p.isTrendingArticleLoadMore) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: SizedBox(
                              width: 25,
                              height: 25,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      if (!p.trendingArticleHasMore) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              "— You're all caught up —",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        );
                      }

                      return const SizedBox(height: 16);
                    }

                    // NATIVE AD AFTER EVERY 3 ARTICLES
                    if (index % 6 == 5) {
                      return Center(child: admob.NativeAdExample());
                    }

                    // GET ACTUAL ARTICLE INDEX
                    final articleIndex = index - (index ~/ 6);
                    final article = list[articleIndex];

                    return VisibilityDetector(
                      key: Key("article_${article.id}"),

                      onVisibilityChanged: (visibilityInfo) {
                        final visiblePercentage =
                            visibilityInfo.visibleFraction * 100;
                      },

                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              transitionDuration: const Duration(
                                milliseconds: 700,
                              ),
                              reverseTransitionDuration: const Duration(
                                milliseconds: 700,
                              ),
                              pageBuilder: (_, animation, __) {
                                return Feeddesgin(feeddataid: article.id!);
                              },
                              transitionsBuilder: (_, animation, __, child) {
                                final rotate =
                                    Tween<double>(
                                      begin: pi / 2,
                                      end: 0,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutCubic,
                                      ),
                                    );

                                return AnimatedBuilder(
                                  animation: rotate,
                                  child: child,
                                  builder: (context, child) {
                                    return Transform(
                                      alignment: Alignment.centerRight,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.001)
                                        ..rotateY(rotate.value),
                                      child: child,
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        },
                        child: _ArticleRowCard(post: article),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  int currentIndex = 0;

  Widget _buildSpotlightList() {
    return Consumer<HomeProvider>(
      builder: (_, p, __) {
        if (p.isSpotlightArticleLoading && p.SpotlightArticleList.isEmpty) {
          return SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, __) => Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          );
        }

        if (!p.isSpotlightArticleLoading && p.SpotlightArticleList.isEmpty) {
          return const SizedBox.shrink();
        }

        final list = p.SpotlightArticleList;

        return Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15.0,
                  vertical: 8,
                ),
                child: Text(
                  "Lookit Spotlight",
                  style: GoogleFonts.notoSansOsage(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ThemeStore.isDark
                        ? AppColor.colorWhite
                        : AppColor.colorBlack,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, index) {
                  final item = list[index];

                  return GestureDetector(
                    onTap: () {
                      navigatePush(context, Feeddesgin(feeddataid: item.id!));
                    },
                    child: Container(
                      width: 120,
                      height: 140,
                      // clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: ThemeStore.isDark
                            ? AppColor.colordarkcontainer
                            : AppColor.colorlightcontainer,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: ThemeStore.isDark
                              ? AppColor.colordarkborder
                              : AppColor.colorlightborder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 70,
                            width: 150,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: item.webThumbnail ?? "",
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) {
                                return Image.asset(
                                  "assets/images/lookithome/emptywebthumbnail.webp",
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3.0,
                            ),
                            child: Text(
                              item.title ?? "",
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.notoSansTamil(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: ThemeStore.isDark
                                    ? Color(0xFFCBD5E1)
                                    : AppColor.colorBlack,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                " ${shortTimeAgoNoTilde(item!.createdAt!)} ago",
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: ThemeStore.isDark
                                      ? AppColor.colorlighthighlight
                                      : AppColor.colorBlack,
                                ),
                              ),
                              SizedBox(width: 3),
                              SvgPicture.asset(
                                AppImage.ic_svgeye,
                                height: 9,
                                color: ThemeStore.isDark
                                    ? AppColor.colorlighthighlight
                                    : AppColor.colorBlack,
                              ),
                              SizedBox(width: 3),
                              Text(
                                "${item.viewCount.toString()} views",
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: ThemeStore.isDark
                                      ? AppColor.colorlighthighlight
                                      : AppColor.colorBlack,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEntertainmentList() {
    return Consumer<HomeProvider>(
      builder: (_, p, __) {
        if (p.isEntertainmentArticleLoading &&
            p.EntertainmentArticleList.isEmpty) {
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, __) => formatcardloading(),
          );
        }

        if (!p.isEntertainmentArticleLoading &&
            p.EntertainmentArticleList.isEmpty) {
          return const SizedBox.shrink();
        }

        final list = p.EntertainmentArticleList;

        return Column(
          children: [
            CarouselSlider.builder(
              itemCount: list.length,
              itemBuilder: (context, index, realIndex) {
                final item = list[index];

                return GestureDetector(
                  onTap: () {
                    navigatePush(context, Feeddesgin(feeddataid: item.id!));
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Stack(
                      children: [
                        /// IMAGE
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: CachedNetworkImage(
                            imageUrl: item.webThumbnail ?? "",
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            fadeInDuration: const Duration(milliseconds: 300),
                            memCacheWidth: 1200,
                            maxWidthDiskCache: 1200,
                            filterQuality: FilterQuality.high,
                            placeholder: (context, url) {
                              return Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorWidget: (context, url, error) {
                              return Image.asset(
                                "assets/images/lookithome/emptywebthumbnail.webp",
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),

                        /// DARK OVERLAY
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.2),
                                Colors.black.withOpacity(0.85),
                              ],
                            ),
                          ),
                        ),

                        /// CATEGORY TAG
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                width: 1,
                                color: AppColor.colorbordercolor,
                              ),
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF720A84), Color(0xFFCA11EA)],
                              ),
                            ),
                            child: Text(
                              // item.category?.name ??
                              item.categoryName ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        /// TITLE
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 14,
                          child: Text(
                            item.title ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.notoSansOsage(
                              color: Colors.white,
                              fontSize: 15,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              options: CarouselOptions(
                height: 170,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 0.85,
                autoPlayInterval: const Duration(seconds: 4),
                onPageChanged: (index, reason) {
                  setState(() {
                    currentIndex = index;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: list.asMap().entries.map((entry) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: currentIndex == entry.key ? 22 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: currentIndex == entry.key
                        ? const Color(0xFFCA11EA)
                        : Colors.grey.shade400,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget formatcardloading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TOP USER INFO
            Row(
              children: [
                const CircleAvatar(radius: 15, backgroundColor: Colors.white),

                const SizedBox(width: 5),

                /// NAME + TIME
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 10,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 8,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  ),
                ),

                /// CATEGORY
                Container(
                  height: 24,
                  width: 70,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(width: 8),

                Container(
                  height: 20,
                  width: 20,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// IMAGE
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// TITLE
            Container(
              height: 16,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 8),

            Container(
              height: 16,
              width: MediaQuery.of(context).size.width * .7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 10),

            /// DESCRIPTION
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 6),

            Container(
              height: 12,
              width: MediaQuery.of(context).size.width * .8,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 15),

            /// BUTTON ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                4,
                (index) => Container(
                  height: 36,
                  width: 75,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Articles',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.8,
                  height: 1.15,
                ),
              ),
              Text(
                'Curated reads for you',
                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
              ),
            ],
          ),
          Consumer<HomeProvider>(
            builder: (_, p, __) => IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 22),
              color: const Color(0xFF111827),
              onPressed: p.isTrendingArticleLoading
                  ? null
                  : () => p.refreshTrendingArticle(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Category bar ───────────────────────────────────────────────
  // Widget _buildCategoryBar() {
  //   return Consumer<HomeProvider>(
  //     builder: (_, p, __) => SizedBox(
  //       height: 40, // 40
  //       child: ListView.separated(
  //         scrollDirection: Axis.horizontal,
  //         padding: const EdgeInsets.symmetric(horizontal: 5),
  //         physics: const BouncingScrollPhysics(),
  //         itemCount: alltabs.length,
  //         separatorBuilder: (_, __) => const SizedBox(width: 8),
  //         itemBuilder: (_, i) {
  //           final cat = alltabs[i];
  //           final isSelected = p.trendingArticleCategory == cat.id;
  //           final isDark = ThemeStore.isDark;
  //           return GestureDetector(
  //             onTap: () => _onCategoryTap(cat.id!),
  //             child: AnimatedContainer(
  //               duration: const Duration(milliseconds: 200),
  //               curve: Curves.easeOut,
  //               padding:
  //                   const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //               decoration: BoxDecoration(
  //                 border: Border.all(
  //                   width: 1,
  //                   color: ThemeStore.isDark
  //                       ? AppColor.colordarkborder
  //                       : AppColor.colorlightborder,
  //                 ),
  //                 color: isSelected
  //                     ? null
  //                     : isDark
  //                         ? const Color(0xFF12121A)
  //                         : Color(0xFFF6F6F6),
  //                 gradient: isSelected
  //                     ? const LinearGradient(
  //                         begin: Alignment.centerLeft,
  //                         end: Alignment.centerRight,
  //                         colors: [Color(0xFF720A84), Color(0xFFCA11EA)],
  //                       )
  //                     : null,
  //                 borderRadius: BorderRadius.circular(24),
  //               ),
  //               child: Text(
  //                 Constants.Applanguage == "English"
  //                     ? cat.title!
  //                     : cat.tamiltitle!,
  //                 style: Constants.Applanguage == "English"
  //                     ? GoogleFonts.poppins(
  //                         fontSize: 13,
  //                         fontWeight:
  //                             isSelected ? FontWeight.w700 : FontWeight.w500,
  //                         color: isSelected
  //                             ? AppColor.colorWhite
  //                             : isDark
  //                                 ? const Color(0xFFB8B8C7)
  //                                 : const Color(0xFF595151),
  //                       )
  //                     : GoogleFonts.anekTamil(
  //                         fontSize: 13,
  //                         fontWeight:
  //                             isSelected ? FontWeight.w700 : FontWeight.w500,
  //                         color: isSelected
  //                             ? AppColor.colorWhite
  //                             : isDark
  //                                 ? const Color(0xFFB8B8C7)
  //                                 : const Color(0xFF595151),
  //                       ),
  //               ),
  //             ),
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }

  final ScrollController _articleCategoryScrollController = ScrollController();

  final Map<String, GlobalKey> _articleCategoryKeys = {};

  String? _previousArticleCategory;

  void _scrollToSelectedArticleCategory(String categoryId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final key = _articleCategoryKeys[categoryId];
      final selectedContext = key?.currentContext;

      if (selectedContext == null) return;

      Scrollable.ensureVisible(
        selectedContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.0,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    });
  }

  Widget _buildCategoryBar() {
    return Consumer<HomeProvider>(
      builder: (_, p, __) {
        final selectedCategory = p.trendingArticleCategory?.toString();

        // Handles both tap changes and automatic provider changes.
        if (_previousArticleCategory != selectedCategory) {
          _previousArticleCategory = selectedCategory;

          if (selectedCategory != null && selectedCategory.isNotEmpty) {
            _scrollToSelectedArticleCategory(selectedCategory);
          }
        }

        return SizedBox(
          height: 40,
          child: ListView.separated(
            controller: _articleCategoryScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            physics: const BouncingScrollPhysics(),
            itemCount: alltabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = alltabs[i];
              final categoryId = cat.id.toString();

              _articleCategoryKeys.putIfAbsent(categoryId, GlobalKey.new);

              final isSelected = selectedCategory == categoryId;
              final isDark = ThemeStore.isDark;

              return Container(
                key: _articleCategoryKeys[categoryId],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onCategoryTap(categoryId),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1,
                        color: isSelected
                            ? Colors.transparent
                            : isDark
                            ? AppColor.colordarkborder
                            : AppColor.colorlightborder,
                      ),
                      color: isSelected
                          ? null
                          : isDark
                          ? const Color(0xFF12121A)
                          : const Color(0xFFF6F6F6),
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFF720A84), Color(0xFFCA11EA)],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      Constants.Applanguage == "English"
                          ? cat.title ?? ""
                          : cat.tamiltitle ?? "",
                      style: Constants.Applanguage == "English"
                          ? GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColor.colorWhite
                                  : isDark
                                  ? const Color(0xFFB8B8C7)
                                  : const Color(0xFF595151),
                            )
                          : GoogleFonts.anekTamil(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColor.colorWhite
                                  : isDark
                                  ? const Color(0xFFB8B8C7)
                                  : const Color(0xFF595151),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ═════════════════════════════════════════════════════════════
// ROW CARD
// ═════════════════════════════════════════════════════════════
class _ArticleRowCard extends StatelessWidget {
  final Sufflenews post;
  const _ArticleRowCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, value, child) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                height: 120,
                padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      post.title ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSansTamil(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ThemeStore.isDark
                            ? Color(0xFFCBD5E1)
                            : AppColor.colorBlack,
                        height: 1.55,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          " ${shortTimeAgoNoTilde(post!.createdAt!)} ago",
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: ThemeStore.isDark
                                ? AppColor.colorlighthighlight
                                : AppColor.colorBlack,
                          ),
                        ),
                        SizedBox(width: 3),
                        SvgPicture.asset(
                          AppImage.ic_svgeye,
                          height: 9,
                          color: ThemeStore.isDark
                              ? AppColor.colorlighthighlight
                              : AppColor.colorBlack,
                        ),
                        SizedBox(width: 3),
                        Text(
                          "${post.viewCount.toString()} views",
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: ThemeStore.isDark
                                ? AppColor.colorlighthighlight
                                : AppColor.colorBlack,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(3)),
              clipBehavior: Clip.antiAlias,
              child: CachedNetworkImage(
                imageUrl: post.webThumbnail ?? "",
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) {
                  return Image.asset(
                    "assets/images/lookithome/withoutarticle3.png",
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ═════════════════════════════════════════════════════════════
// SMALL SHARED WIDGETS
// ═════════════════════════════════════════════════════════════
class _Badge extends StatelessWidget {
  final String label;
  final bool onDark;
  const _Badge({required this.label, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withOpacity(0.20)
            : const Color(0xFFEEF0FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: onDark ? Colors.white : const Color(0xFF3D56D6),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.newspaper_outlined, size: 52, color: Colors.grey[300]),
          const SizedBox(height: 14),
          const Text(
            'No articles found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pull down or tap below to try again',
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF111827),
              backgroundColor: const Color(0xFFE5E3DB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> shareToWhatsApp({
  required String title,
  required String desc,
  required String slug,
}) async {
  String trimDesc = desc.trim();
  if (trimDesc.length > 50) {
    trimDesc =
        trimDesc.substring(0, 50) +
        "... " +
        "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
  }

  final message = "*📱$title*\n\n👉$trimDesc📰 \n\n🌏$slug\n\n";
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
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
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
                    SizedBox(width: 10),
                  ],
                ),
              ),
            ),
            Container(child: Icon(Icons.more_vert)),
          ],
        ),
        SizedBox(height: 8),
        Container(
          height: 150,
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(color: Colors.grey),
            ),
          ),
        ),
      ],
    ),
  );
}

const double _kCategoryBarHeight = 40.0;
const double _kCategoryBarPadding = 4.0;
const double _kCategoryHeaderExtent =
    _kCategoryBarHeight + (_kCategoryBarPadding * 2) + 1;

class CategoryStickyHeader extends SliverPersistentHeaderDelegate {
  final Widget child;
  const CategoryStickyHeader({required this.child});

  @override
  double get minExtent => _kCategoryHeaderExtent;

  @override
  double get maxExtent => _kCategoryHeaderExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: _kCategoryHeaderExtent,
      child: ClipRect(child: child),
    );
  }

  @override
  bool shouldRebuild(CategoryStickyHeader oldDelegate) =>
      oldDelegate.child != child;
}
