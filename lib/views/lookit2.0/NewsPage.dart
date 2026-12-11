import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart' as admob;
import 'package:makkalcalendar/Providers/PremiumProvider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/share/videoplayer.dart';
import 'package:makkalcalendar/views/lookit2.0/Paperfoldview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;

class NewsPage extends StatefulWidget {
  const NewsPage({Key? key}) : super(key: key);

  @override
  _NewsPageState createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage>
    with SingleTickerProviderStateMixin {
  final List<CategoryjsonModel> alltabs = [
    CategoryjsonModel(
      id: "224",
      title: "For You",
      tamiltitle: "உங்களுக்காக",
      subtitle: "Stay updated.Stay ahead",
      image: "assets/images/categorysvg/Foryou.svg",
    ),
    CategoryjsonModel(
      id: "225",
      title: "Trending",
      tamiltitle: "டிரெண்டிங்",
      subtitle: "",
      image: "assets/images/categorysvg/Trending.svg",
    ),
    CategoryjsonModel(
      id: "236",
      title: "Local",
      tamiltitle: "உள்ளூர்",
      subtitle: "",
      image: "assets/images/categorysvg/local.svg",
    ),
    CategoryjsonModel(
      id: "237",
      title: "Politics",
      tamiltitle: "அரசியல்",
      subtitle: "",
      image: "assets/images/categorysvg/politics.svg",
    ),
    CategoryjsonModel(
      id: "226",
      title: "Entertainment",
      tamiltitle: "பொழுதுபோக்கு",
      subtitle: "",
      image: "assets/images/categorysvg/Entertainment.svg",
    ),
    CategoryjsonModel(
      id: "227",
      title: "Finance",
      tamiltitle: "நிதி",
      subtitle: "",
      image: "assets/images/categorysvg/Finance.svg",
    ),
    CategoryjsonModel(
      id: "238",
      title: "Technology",
      tamiltitle: "தொழில்நுட்பம்",
      subtitle: "",
      image: "assets/images/categorysvg/Technology.svg",
    ),
    CategoryjsonModel(
      id: "239",
      title: "Sports",
      tamiltitle: "விளையாட்டு",
      subtitle: "",
      image: "assets/images/categorysvg/Sports.svg",
    ),
    CategoryjsonModel(
      id: "240",
      title: "Health",
      tamiltitle: "ஆரோக்கியம்",
      subtitle: "",
      image: "assets/images/categorysvg/Health.svg",
    ),
  ];

  final ScrollController _categoryScrollController = ScrollController();

  final Map<String, GlobalKey> _categoryKeys = {};

  String? _previousSelectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  // Future<void> printAppHash() async {
  //   final signature = await SmsAutoFill().getAppSignature;
  //   debugPrint("APP HASH: $signature");
  // }

  @override
  void dispose() {
    super.dispose();
    _categoryScrollController.dispose();
  }

  Future<void> handleView(String postId) async {
    APIServices().updateviewsarticeviews(postId);
  }

  // void _onCategoryTap(String categoryValue) {
  //   final p = context.read<HomeProvider>();
  //   if (p.trendingNewsCategory == categoryValue) return;
  //   p.changeTrendingnewsCategory(categoryValue);
  //   final sc = PrimaryScrollController.of(context);
  //   if (sc.hasClients) {
  //     sc.animateTo(0,
  //         duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  //   }
  // }

  void _onCategoryTap(String categoryValue) {
    final provider = context.read<HomeProvider>();

    if (provider.trendingNewsCategory.toString() == categoryValue) {
      return;
    }

    provider.changeTrendingnewsCategory(categoryValue);
    final primaryController = PrimaryScrollController.maybeOf(context);

    if (primaryController != null && primaryController.hasClients) {
      primaryController.animateTo(
        primaryController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    _scrollToSelectedCategory(categoryValue);
  }

  void _scrollToSelectedCategory(String categoryId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final selectedKey = _categoryKeys[categoryId];
      final selectedContext = selectedKey?.currentContext;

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

  void _onInnerScroll(ScrollNotification scrollInfo) {
    if (scrollInfo.metrics.axisDirection != AxisDirection.down) return;
    if (scrollInfo.metrics.extentAfter < 500) {
      final p = context.read<HomeProvider>();
      if (!p.isTrendingNewsLoadMore &&
          !p.isTrendingNewsLoading &&
          p.trendingNewsHasMore) {
        p.fetchTrendingNews();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, value, child) {
        final isDark = ThemeStore.isDark;
        final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            toolbarHeight: 45,
            backgroundColor: bgColor,
            title: Image.asset(AppImage.lookitlogotext, height: 60, width: 80),
            actions: [
              // GestureDetector(
              //     onTap: () async {
              //       // printAppHash();
              //       // await context.read<FollowStore>().initarticleLikeFromApi();
              //       // await context.read<FollowStore>().initpostLikeFromApi();
              //     },
              //     child: Icon(Icons.face)),
              InkWell(onTap: () {}, child: NotificationIcon()),
              const SizedBox(width: 5),
              SunMoonToggle(isDark: isDark, onToggle: ThemeStore.toggle),
              const SizedBox(width: 10),
            ],
          ),
          body: NestedScrollView(
            // ✅ No controller — NestedScrollView manages scrolling internally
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

                // ── Breaking news widget ─────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 20, 12),
                    child: BreakingNewsWidget(),
                  ),
                ),
              ];
            },

            // ── Article list ─────────────────────────────────
            body: NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                _onInnerScroll(scrollInfo);
                return false;
              },
              child: _buildArticleList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryBar() {
    return Consumer<HomeProvider>(
      builder: (_, provider, __) {
        final selectedCategory = provider.trendingNewsCategory?.toString();

        if (_previousSelectedCategory != selectedCategory) {
          _previousSelectedCategory = selectedCategory;

          if (selectedCategory != null && selectedCategory.isNotEmpty) {
            _scrollToSelectedCategory(selectedCategory);
          }
        }

        return SizedBox(
          height: _kCategoryBarHeight,
          child: ListView.separated(
            controller: _categoryScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            physics: const BouncingScrollPhysics(),
            itemCount: alltabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final cat = alltabs[index];
              final categoryId = cat.id.toString();

              _categoryKeys.putIfAbsent(categoryId, GlobalKey.new);

              final isSelected = selectedCategory == categoryId;
              final isDark = ThemeStore.isDark;

              return Container(
                key: _categoryKeys[categoryId],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onCategoryTap(categoryId),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          cat.image,
                          height: 26,
                          width: 26,
                          colorFilter: ColorFilter.mode(
                            isSelected
                                ? Colors.white
                                : isDark
                                ? const Color(0xFFB8B8C7)
                                : const Color(0xFF595151),
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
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
                      ],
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

  // ── Article list ───────────────────────────────────────────────
  Widget _buildArticleList() {
    return Consumer2<HomeProvider, PremiumProvider>(
      builder: (context, p, premiumProvider, child) {
        // Shimmer
        if (p.isTrendingNewsLoading && p.trendingNewsList.isEmpty) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, __) => _buildShimmerCard(),
          );
        }

        // Empty
        if (!p.isTrendingNewsLoading && p.trendingNewsList.isEmpty) {
          return _EmptyState(onRefresh: () => p.refreshTrendingNews());
        }

        final list = p.trendingNewsList;

        // Show one ad after every 3 articles
        final bool isPremium = premiumProvider.isPremium;
        final bool adsEnabled = !isPremium;

        final int adsCount = adsEnabled ? list.length ~/ 3 : 0;
        final int totalItemCount = list.length + adsCount + 1;

        return RefreshIndicator(
          color: const Color(0xFF111827),
          onRefresh: () => p.refreshTrendingNews(),

          // child: ListView.separated(
          //   // ✅ No controller — NestedScrollView handles this
          //   physics: const AlwaysScrollableScrollPhysics(
          //     parent: BouncingScrollPhysics(),
          //   ),
          //   padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          //   itemCount: list.length + 1,
          //   separatorBuilder: (_, __) => const SizedBox(height: 15),
          //   itemBuilder: (_, index) {
          //     // Footer
          //     if (index == list.length) {
          //       if (p.isTrendingNewsLoadMore) {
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
          //       if (!p.trendingNewsHasMore) {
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
          //       onVisibilityChanged: (info) {
          //         if (info.visibleFraction * 100 > 70) {
          //           // handleView(article.id!);
          //         }
          //       },
          //       child: GestureDetector(
          //         onTap: () {
          //           Navigator.push(
          //             context,
          //             PageRouteBuilder(
          //               transitionDuration: const Duration(milliseconds: 700),
          //               reverseTransitionDuration: const Duration(
          //                 milliseconds: 700,
          //               ),
          //               pageBuilder: (_, animation, __) => FoldArticleViewer(
          //                 // articles: list,
          //                 initialIndex: index,
          //               ),
          //               transitionsBuilder: (_, animation, __, child) {
          //                 final rotate = Tween<double>(begin: pi / 2, end: 0)
          //                     .animate(
          //                       CurvedAnimation(
          //                         parent: animation,
          //                         curve: Curves.easeOutCubic,
          //                       ),
          //                     );
          //                 return AnimatedBuilder(
          //                   animation: rotate,
          //                   child: child,
          //                   builder: (_, child) => Transform(
          //                     alignment: Alignment.centerRight,
          //                     transform: Matrix4.identity()
          //                       ..setEntry(3, 2, 0.001)
          //                       ..rotateY(rotate.value),
          //                     child: child,
          //                   ),
          //                 );
          //               },
          //             ),
          //           );
          //         },
          //         child: (article.type == "article")
          //             ? Newsfeedcard(articles: article, postId: article.id!)
          //             : Updatepostfeedview(
          //                 articles: article,
          //                 postId: article.id!,
          //               ),
          //       ),
          //     );
          //   },
          // ),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),

            itemCount: totalItemCount,

            separatorBuilder: (_, __) => const SizedBox(height: 15),

            itemBuilder: (_, index) {
              // Footer
              if (index == totalItemCount - 1) {
                if (p.isTrendingNewsLoadMore) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  );
                }

                if (!p.trendingNewsHasMore) {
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

              // Native Ad after every 3 articles
              if (adsEnabled && (index + 1) % 4 == 0) {
                return admob.NativeAdExample();
              }

              // Calculate original article index
              final articleIndex = adsEnabled
                  ? index - ((index + 1) ~/ 4)
                  : index;

              final article = list[articleIndex];

              return VisibilityDetector(
                key: Key("article_${article.id}"),
                onVisibilityChanged: (info) {
                  if (info.visibleFraction * 100 > 70) {
                    // handleView(article.id!);
                  }
                },
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 700),
                        reverseTransitionDuration: const Duration(
                          milliseconds: 700,
                        ),
                        pageBuilder: (_, animation, __) =>
                            FoldArticleViewer(initialIndex: articleIndex),
                        transitionsBuilder: (_, animation, __, child) {
                          final rotate = Tween<double>(begin: pi / 2, end: 0)
                              .animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                ),
                              );

                          return AnimatedBuilder(
                            animation: rotate,
                            child: child,
                            builder: (_, child) => Transform(
                              alignment: Alignment.centerRight,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(rotate.value),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  child: article.type == "article"
                      ? Newsfeedcard(articles: article, postId: article.id!)
                      : Updatepostfeedview(
                          articles: article,
                          postId: article.id!,
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildShimmerCard() {
    final isDark = ThemeStore.isDark;

    final baseColor = isDark ? const Color(0xFF1E1E2A) : Colors.grey.shade300;
    final highlightColor = isDark
        ? const Color(0xFF2E2E3E)
        : Colors.grey.shade100;
    final blockColor = isDark ? const Color(0xFF2A2A3A) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2E2E40)
        : AppColor.colorbordercolor;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(width: 1, color: borderColor),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 15, backgroundColor: blockColor),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 10,
                        width: 100,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 8,
                        width: 60,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 24,
                  width: 70,
                  decoration: BoxDecoration(
                    color: blockColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 20,
                  width: 20,
                  decoration: BoxDecoration(
                    color: blockColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Image placeholder ──
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: blockColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ── Title lines ──
            Container(
              height: 16,
              width: double.infinity,
              decoration: BoxDecoration(
                color: blockColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 16,
              width: MediaQuery.of(context).size.width * .7,
              decoration: BoxDecoration(
                color: blockColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 10),

            // ── Description lines ──
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: blockColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 12,
              width: MediaQuery.of(context).size.width * .8,
              decoration: BoxDecoration(
                color: blockColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const SizedBox(height: 15),

            // ── Action buttons row ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                3,
                (_) => Container(
                  height: 36,
                  width: 75,
                  decoration: BoxDecoration(
                    color: blockColor,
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

  // ── Category bar ───────────────────────────────────────────────
  // Widget _buildCategoryBar() {
  //   return Consumer<HomeProvider>(
  //     builder: (_, p, __) => SizedBox(
  //       height: _kCategoryBarHeight, // 40
  //       child: ListView.separated(
  //         scrollDirection: Axis.horizontal,
  //         padding: const EdgeInsets.symmetric(horizontal: 5),
  //         physics: const BouncingScrollPhysics(),
  //         itemCount: alltabs.length,
  //         separatorBuilder: (_, __) => const SizedBox(width: 8),
  //         itemBuilder: (_, i) {
  //           final cat = alltabs[i];
  //           final isSelected = p.trendingNewsCategory == cat.id;
  //           final isDark = ThemeStore.isDark;
  //           return GestureDetector(
  //             onTap: () => _onCategoryTap(cat.id!),
  //             child: AnimatedContainer(
  //               duration: const Duration(milliseconds: 200),
  //               curve: Curves.easeOut,
  //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
  //               child: Row(
  //                 children: [
  //                   SvgPicture.asset(
  //                     cat.image,
  //                     height: 26,
  //                     width: 26,
  //                     color: isSelected
  //                         ? Colors.white
  //                         : isDark
  //                             ? const Color(0xFFB8B8C7)
  //                             : const Color(0xFF595151),
  //                   ),
  //                   Text(
  //                     Constants.Applanguage == "English"
  //                         ? cat.title!
  //                         : cat.tamiltitle!,
  //                     style: Constants.Applanguage == "English"
  //                         ? GoogleFonts.poppins(
  //                             fontSize: 13,
  //                             fontWeight: isSelected
  //                                 ? FontWeight.w700
  //                                 : FontWeight.w500,
  //                             color: isSelected
  //                                 ? AppColor.colorWhite
  //                                 : isDark
  //                                     ? const Color(0xFFB8B8C7)
  //                                     : const Color(0xFF595151),
  //                           )
  //                         : GoogleFonts.anekTamil(
  //                             fontSize: 13,
  //                             fontWeight: isSelected
  //                                 ? FontWeight.w700
  //                                 : FontWeight.w500,
  //                             color: isSelected
  //                                 ? AppColor.colorWhite
  //                                 : isDark
  //                                     ? const Color(0xFFB8B8C7)
  //                                     : const Color(0xFF595151),
  //                           ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }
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

class Newsfeedcard extends StatefulWidget {
  final Sufflenews articles;
  final String postId;

  const Newsfeedcard({Key? key, required this.articles, required this.postId})
    : super(key: key);

  @override
  _NewsfeedcardState createState() => _NewsfeedcardState();
}

class _NewsfeedcardState extends State<Newsfeedcard> {
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  Sufflenews? _postDetails;

  @override
  void initState() {
    super.initState();
    fetcharticles();
  }

  fetcharticles() async {
    setState(() => isLoading = true);

    _postDetails = widget.articles;

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> handleView({
    required String postId,
    required String postChannelId,
  }) async {
    APIServices().fetcharticeliewStatus(postId);

    // final box = Hive.box('updateviews');
    // final myChannelId = "";
    // if (postChannelId.toString() == Constants.strUserId.toString()) {
    //   print("Own post, view not counted");
    //   return;
    // }
    // Map viewsMap = box.get('articlepostviews', defaultValue: {});
    // int currentCount = viewsMap[postId]?.toInt() ?? 0;
    // if (currentCount >= 10) {
    //   print("View limit reached for $postId");
    //   return;
    // }
    // currentCount++;
    // viewsMap[postId] = currentCount;

    // await box.put('articlepostviews', viewsMap);

    // print("View counted $postId count: $currentCount");

    // await APIServices().fetcharticeliewStatus(postId);
  }

  Future<void> handlelikReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);
    print('vnnfv1');
    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        print("login like");
        apiLikeloginlike(context, postId, newReaction);
      } else {
        print("withoutlogin like");
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        print("login deletelike");
        apiLikeloginlike(context, postId, "deletelike");
      } else {
        print("withoutlogin deletelike");
        apiLikeNewsnew(context, postId, "deletelike", "");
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
        context.read<HomeProvider>().updateLikeDislikeCount(
          postid,
          response!.likesCount.toString(),
          response!.dislikeCount.toString(),
        );
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  apiLikeNewsnew(
    BuildContext buildContext,
    postid,
    String increase,
    String decrease,
  ) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putarticlelike(request);
      context.read<HomeProvider>().updateLikeDislikeCount(
        postid,
        response!.likesCount.toString(),
        response!.dislikeCount.toString(),
      );
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  Future<void> _fetchPostDetails(int postId) async {
    final url = Uri.parse(
      'https://tnreaders.in/api/user/findPostById?id=$postId',
    );

    try {
      final response = await http.get(url);
      if (!mounted) return;
      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body);

        setState(() {
          _postDetails = Sufflenews.fromJson(jsonMap); // ✅ fix here
          // _isLoading = false;
        });
      } else {
        // setState(() => _isLoading = false);

        print('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      // setState(() => _isLoading = false);
      print('Error fetching post: $e');
    }
  }

  // Avatar list (can be network images or local assets)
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
      await launchURL(Uri.parse(url));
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
    final response = await http.get(
      Uri.parse("${APIConfig.appURL}comment-length-post?post_id=${articledid}"),
    );
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        final commentcount = data["comment_count"];

        context.read<HomeProvider>().updateCommentCount(
          articledid,
          commentcount.toString(),
        );
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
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
    APIServices().fetchNewssharecountadd(postId);
  }

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('articlereaction');
    // final loginbox = Hive.box('appBox');
    // final bool loggedin = loginbox.get('isloggedin');
    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
        ? formatcarosoulloading()
        : ValueListenableBuilder(
            valueListenable: ThemeStore.isDarkNotifier,
            builder: (context, value, box) {
              return ValueListenableBuilder(
                valueListenable: Hive.box(
                  HiveBoxes.appBox,
                ).listenable(keys: [AppSettingsHiveService.isLoggedIn]),
                builder: (context, value, child) {
                  final bool loggedin = AppSettingsHiveService.getLoggedIn();
                  return Container(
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
                        AspectRatio(
                          aspectRatio: 16 / 9, // YouTube thumbnail ratio
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ), // optional
                            child:
                                _postDetails?.webThumbnail != null &&
                                    _postDetails!.webThumbnail!.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: _postDetails!.webThumbnail ?? "",
                                    fit: BoxFit.cover, // 🔥 fills like YouTube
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
                        SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Colors.grey.shade200,
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              _postDetails!.profile_image!,
                                          width: 25,
                                          height: 25,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              Image.asset(
                                                AppImage.lookitprofile,
                                              ),
                                          placeholder: (_, __) =>
                                              const CircularProgressIndicator(),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      _postDetails!.channelName!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: ThemeStore.isDark
                                            ? AppColor.colorlighthighlight
                                            : AppColor.colorBlack,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      "•",
                                      style: GoogleFonts.poppins(
                                        color: AppColor.colorlighthighlight,
                                      ),
                                    ),
                                    Text(
                                      " ${shortTimeAgoNoTilde(_postDetails!.createdAt!)}",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: AppColor.colorlighthighlight,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    SvgPicture.asset(
                                      AppImage.ic_svgeye,
                                      height: 9,
                                      color: AppColor.colorlighthighlight,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      "${_postDetails!.viewCount.toString()} views",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: AppColor.colorlighthighlight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.only(left: 10),
                          decoration: BoxDecoration(),
                          width: double.infinity,
                          child: Text(
                            _postDetails!.title!,
                            textAlign: TextAlign.left,
                            style: GoogleFonts.notoSansTamil(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: ThemeStore.isDark
                                  ? AppColor.colorWhite
                                  : AppColor.colorBlack,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 15,
                          child: Divider(
                            endIndent: 5,
                            indent: 5,
                            height: 1,
                            color: ThemeStore.isDark
                                ? AppColor.colordarkborder
                                : AppColor.colorlightborder,
                          ),
                        ),
                        Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                /// LIKE
                                Expanded(
                                  flex: 3,
                                  child: ValueListenableBuilder(
                                    valueListenable: likebox.listenable(
                                      keys: [widget.postId],
                                    ),
                                    builder: (context, Box box, _) {
                                      final reaction = box.get(widget.postId);
                                      final isLiked = reaction == "like";

                                      return LikeJumpSvg(
                                        assetPath: AppImage.ic_svglikeHeart,
                                        isliked: isLiked,
                                        isdark: ThemeStore.isDark,
                                        size: 24,
                                        fontsize: 12,
                                        tilte: widget.articles.likesCount!,
                                        // tilte: likecount.toString(),
                                        isposter: false,
                                        onLiked: () async {
                                          await handlelikReaction(
                                            box: likebox,
                                            postId: widget.postId,
                                            newReaction: "like",
                                            context: context,
                                          );

                                          final current = box.get(
                                            widget.postId,
                                          );
                                          if (current == "like") {
                                            _playCoinSound();
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ),

                                _divider(),

                                /// COMMENT
                                Expanded(
                                  flex: 3,
                                  child: InkWell(
                                    onTap: () {
                                      if (!loggedin) {
                                        // CommonLoginBottomShe;et.show(context);
                                        // LoginSheet.show(context);
                                        showLoginBottomSheet();
                                      } else {
                                        openComments(
                                          context,
                                          _postDetails!.id!,
                                        );
                                      }
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          AppImage.ic_svgcommenticon,
                                          color: ThemeStore.isDark
                                              ? Color(0XFFBCBCBC)
                                              : Color(0xFF7E7E7E),
                                          height: 22,
                                        ),
                                        const SizedBox(width: 5),
                                        RollingNumber(
                                          value: int.parse(
                                            widget.articles.commentCount!,
                                          ),
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: ThemeStore.isDark
                                                ? Color(0XFFBCBCBC)
                                                : Color(0xFF7E7E7E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                _divider(),

                                Expanded(
                                  flex: 3,
                                  child: InkWell(
                                    onTap: () async {
                                      String slug =
                                          "${_postDetails!.blogUrl}" ?? '';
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
                                        trimdesc =
                                            trimdesc.substring(0, 50) +
                                            "... " +
                                            "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                      }
                                      apisharecountadd(_postDetails!.id!);

                                      if (imageUrl != null &&
                                          imageUrl.isNotEmpty) {
                                        try {
                                          // download image and save locally
                                          final response = await http.get(
                                            Uri.parse(imageUrl),
                                          );
                                          final bytes = response.bodyBytes;

                                          final tempDir =
                                              await getTemporaryDirectory();
                                          final file = File(
                                            '${tempDir.path}/shared_image.jpg',
                                          );
                                          await file.writeAsBytes(bytes);

                                          // Share text + image
                                          await Share.shareXFiles(
                                            [XFile(file.path)],
                                            text:
                                                "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                          );
                                        } catch (e) {
                                          debugPrint(
                                            "❌ Error sharing with image: $e",
                                          );

                                          // fallback: share only text if image fails
                                          await Share.share(
                                            "$title\n\n$slug\n\n",
                                          );
                                        }
                                      } else {
                                        // if no image available, just share text
                                        await Share.share(
                                          "$title\n\n$slug\n\n",
                                        );
                                      }
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          AppImage.ic_share_post,
                                          color: ThemeStore.isDark
                                              ? Color(0XFFBCBCBC)
                                              : Color(0xFF7E7E7E),
                                          height: 20,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          formatCount(
                                            int.parse(
                                              widget.articles.shareCount!,
                                            ),
                                          ),
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: ThemeStore.isDark
                                                ? Color(0XFFBCBCBC)
                                                : Color(0xFF7E7E7E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // _divider(),

                                // /// MORE
                                // Expanded(
                                //   flex: 2,
                                //   child: InkWell(
                                //     onTap: () {},
                                //     child: Icon(
                                //       Icons.more_vert,
                                //       color: ThemeStore.isDark
                                //           ? Color(0XFFBCBCBC)
                                //           : Color(0xFF7E7E7E),
                                //       size: 20,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
  }
}

class Updatepostfeedview extends StatefulWidget {
  final Sufflenews articles;
  final String postId;

  const Updatepostfeedview({
    Key? key,
    required this.articles,
    required this.postId,
  }) : super(key: key);

  @override
  _UpdatepostfeedviewState createState() => _UpdatepostfeedviewState();
}

class _UpdatepostfeedviewState extends State<Updatepostfeedview> {
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  bool userviewed = false;
  bool isloading = false;
  bool isotp = false;
  Sufflenews? _postDetails;
  String videourl = "";
  final videourl2 = "";
  // int likecount = 0;
  // int dislikecount = 0;
  // int commentcount = 0;
  // int sharecount = 0;
  // int viewscount = 0;

  @override
  void initState() {
    super.initState();
    fetcharticles();
  }

  Future<void> fetcharticles() async {
    setState(() => isLoading = true);
    _postDetails = widget.articles;
    // likecount = int.tryParse(widget.articles.likesCount ?? "0") ?? 0;
    // dislikecount = int.tryParse(widget.articles.dislikeCount ?? "0") ?? 0;
    // commentcount = int.tryParse(widget.articles.commentCount ?? "0") ?? 0;
    // sharecount = int.tryParse(widget.articles.shareCount ?? "0") ?? 0;
    // viewscount = int.tryParse(widget.articles.viewCount ?? "0") ?? 0;
    setState(() => isLoading = false);
  }

  Future<void> handlelikReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);
    print('vnnfv1');
    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        print("login like");
        apiLikeloginlike(context, postId, newReaction);
      } else {
        print("withoutlogin like");
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        print("login deletelike");
        apiLikeloginlike(context, postId, "deletelike");
      } else {
        print("withoutlogin deletelike");
        apiLikeNewsnew(context, postId, "deletelike", "");
      }
    }
  }

  Future<void> apiLikeNewsnew(
    BuildContext buildContext,
    String postid,
    String increase,
    String decrease,
  ) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putupdatelike(request);

      if (response.success == true && mounted) {
        context.read<HomeProvider>().updateLikeDislikeCount(
          postid,
          response!.likesCount.toString(),
          response!.dislikeCount.toString(),
        );
        context.read<HomeProvider>().updateLikepostlikeCount(
          postid,
          response!.likesCount.toString(),
          response!.dislikeCount.toString(),
        );
      }
    } catch (e) {
      print("Like update failed: $e");
    }
  }

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    var request = {'post_id': postid, 'type': action};

    try {
      final response = await APIServices().putupdateloginlike(request);
      if (response.success == true && context.mounted) {
        print("updates");
        context.read<HomeProvider>().updateLikeDislikeCount(
          postid,
          response!.likesCount.toString(),
          response!.dislikeCount.toString(),
        );
        context.read<HomeProvider>().updateLikepostlikeCount(
          postid,
          response!.likesCount.toString(),
          response!.dislikeCount.toString(),
        );
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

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
      fetchCommentlegth();
    } else {
      print("❌ Closed in some other way");
    }
  }

  Future<void> fetchCommentlegth() async {
    final articledid = widget.postId;
    final api = "${APIConfig.appURL}comment-length?post_id=${articledid}";
    print(api);
    final response = await http.get(Uri.parse(api));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final count = data["comment_count"];
        print(count);
        context.read<HomeProvider>().updateCommentCount(
          articledid,
          count.toString(),
        );
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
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

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('updatereaction');
    // final loginbox = Hive.box('appBox');
    // final bool loggedin = AppSettingsHiveService.getLoggedIn();
    final store = context.read<FollowStore>();
    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
        ? formatcarosoulloading()
        : ValueListenableBuilder(
            valueListenable: Hive.box(
              HiveBoxes.appBox,
            ).listenable(keys: [AppSettingsHiveService.isLoggedIn]),
            builder: (context, value, child) {
              final bool loggedin = AppSettingsHiveService.getLoggedIn();
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 8),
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
                  // crossAxisAlignment: CrossAxisAlignment.start,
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
                                backgroundColor: Colors.grey.shade200,
                                child: ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: _postDetails!.profile_image!,
                                    width: 25,
                                    height: 25,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) =>
                                        Image.asset(AppImage.lookitprofile),
                                    placeholder: (_, __) =>
                                        const CircularProgressIndicator(),
                                  ),
                                ),
                              ),
                              SizedBox(width: 5),
                              Text(
                                _postDetails!.channelName!,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: ThemeStore.isDark
                                      ? AppColor.colorlighthighlight
                                      : AppColor.colorBlack,
                                ),
                              ),
                              SizedBox(width: 5),
                              Row(
                                children: [
                                  Text(
                                    " ${shortTimeAgoNoTilde(_postDetails!.createdAt!)} ago",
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
                                    "${_postDetails!.viewCount.toString()} views",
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
                        FollowButton(
                          channelId: _postDetails!.channelId!,
                          channelName: _postDetails!.channelName!,
                          channelImageUrl: "image",
                          authToken: "",
                          compact: true,
                          ontap: () async {
                            if (!loggedin) {
                              showLoginBottomSheet();
                              // navigatePush(context, Lookitnewslogin());
                            } else {
                              store.toggleFollow(
                                channelId: _postDetails!.channelId!,
                                channelName: _postDetails!.channelName!,
                                channelImageUrl: _postDetails!.profile_image,
                                authToken: "",
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(),
                      width: double.infinity,
                      child: Text(
                        _postDetails!.title! ?? '',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.notoSansTamil(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: ThemeStore.isDark
                              ? AppColor.colorWhite
                              : AppColor.colorBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    if (_postDetails!.up_type == "VIDEO") ...[
                      CustomSquareVideoPlayer(
                        videoUrl: _postDetails!.video_url!,
                        context: context,
                        autoPlay: AppSettingsHiveService.getAutoPlay(),
                        thumbnailUrl: _postDetails!.image,
                        size: 300,
                      ),
                    ],
                    if (_postDetails!.up_type == "image") ...[
                      GestureDetector(
                        onDoubleTap: () {},
                        child: Container(
                          height: MediaQuery.of(context).size.width * 0.80,
                          width: MediaQuery.of(context).size.width * 0.80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: ThemeStore.isDark
                                  ? AppColor.colordarkborder
                                  : AppColor.colorlightborder,
                            ),
                          ),
                          margin: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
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
                        ),
                      ),
                    ],
                    SizedBox(
                      height: 15,
                      child: Divider(
                        endIndent: 5,
                        indent: 5,
                        height: 1,
                        color: ThemeStore.isDark
                            ? AppColor.colordarkborder
                            : AppColor.colorlightborder,
                      ),
                    ),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: ValueListenableBuilder(
                                valueListenable: Hive.box(
                                  'updatereaction',
                                ).listenable(keys: [widget.postId]),
                                builder: (context, Box box, _) {
                                  final reaction = box.get(widget.postId);
                                  final isLiked = reaction == "like";

                                  return LikeJumpSvg(
                                    assetPath: AppImage.ic_svglikeHeart,
                                    isliked: isLiked,
                                    isdark: ThemeStore.isDark,
                                    size: 24,
                                    fontsize: 12,
                                    tilte: widget.articles.likesCount
                                        .toString(),
                                    isposter: false,
                                    onLiked: () async {
                                      await handlelikReaction(
                                        box: likebox,
                                        postId: widget.postId,
                                        newReaction: "like",
                                        context: context,
                                      );

                                      final current = box.get(widget.postId);
                                      if (current == "like") {
                                        _playCoinSound();
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                            _divider(),

                            /// COMMENT
                            Expanded(
                              flex: 3,
                              child: InkWell(
                                onTap: () {
                                  if (!loggedin) {
                                    showLoginBottomSheet();
                                  } else {
                                    openComments(context, _postDetails!.id!);
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      AppImage.ic_svgcommenticon,
                                      color: ThemeStore.isDark
                                          ? Color(0XFFBCBCBC)
                                          : Color(0xFF7E7E7E),
                                      height: 22,
                                    ),
                                    const SizedBox(width: 5),
                                    RollingNumber(
                                      value: int.parse(
                                        widget.articles.commentCount!,
                                      ),
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: ThemeStore.isDark
                                            ? Color(0XFFBCBCBC)
                                            : Color(0xFF7E7E7E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            _divider(),

                            Expanded(
                              flex: 3,
                              child: InkWell(
                                onTap: () async {
                                  String slug = _postDetails!.blogUrl ?? "";
                                  String title =
                                      _postDetails!.title ?? 'No title';
                                  String id = _postDetails!.id ?? "";
                                  String desc = _postDetails!.description!;
                                  String? imageUrl = _postDetails!.webThumbnail;

                                  String trimdesc = desc.trim();
                                  if (trimdesc.length > 50) {
                                    trimdesc =
                                        trimdesc.substring(0, 50) +
                                        "... " +
                                        "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                  }

                                  await apisharecountadd(_postDetails!.id!);

                                  Share.share(
                                    "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      AppImage.ic_share_post,
                                      color: ThemeStore.isDark
                                          ? Color(0XFFBCBCBC)
                                          : Color(0xFF7E7E7E),
                                      height: 20,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      formatCount(
                                        int.parse(_postDetails!.shareCount!),
                                      ),
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: ThemeStore.isDark
                                            ? Color(0XFFBCBCBC)
                                            : Color(0xFF7E7E7E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // _divider(),

                            // /// MORE
                            // Expanded(
                            //   flex: 2,
                            //   child: InkWell(
                            //     onTap: () {},
                            //     child: Icon(
                            //       Icons.more_vert,
                            //       color: ThemeStore.isDark
                            //           ? Color(0XFFBCBCBC)
                            //           : Color(0xFF7E7E7E),
                            //       size: 20,
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              );
            },
          );
  }
}

Widget _divider() {
  return VerticalDivider(
    width: 1,
    endIndent: 2,
    thickness: 1,
    color: ThemeStore.isDark
        ? AppColor.colordarkborder
        : AppColor.colorlightborder,
  );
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

class BreakingNewsWidget extends StatefulWidget {
  const BreakingNewsWidget({super.key});

  @override
  State<BreakingNewsWidget> createState() => _BreakingNewsWidgetState();
}

class _BreakingNewsWidgetState extends State<BreakingNewsWidget>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  Timer? _rotationTimer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();

    // Fetch headlines via provider after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().fetchBreakingnews();
    });
  }

  void _startRotation(int listLength) {
    if (_rotationTimer != null) return; // already running
    _rotationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fadeController.reverse().then((_) {
        if (!mounted) return;
        setState(() {
          _currentIndex = (_currentIndex + 1) % listLength;
        });
        _fadeController.forward();
      });
    });
  }

  void _stopRotation() {
    _rotationTimer?.cancel();
    _rotationTimer = null;
  }

  @override
  void dispose() {
    _stopRotation();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (_, provider, __) {
        final bool isLoading = provider.BreakingnewsLoading;
        final List<Sufflenews> list = provider.BreakingnewsList;

        if (list.isNotEmpty) {
          if (_currentIndex >= list.length) {
            _currentIndex = 0;
          }
          _startRotation(list.length);
        } else {
          _stopRotation();
        }

        if (list.isEmpty) {
          return SizedBox.shrink();
        }

        if (isLoading) {
          return Container(
            height: 100,
            width: double.infinity,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return GestureDetector(
          onTap: () {
            if (list.isNotEmpty) {
              // Navigate or handle tap here
              // e.g. context.push('/news/${list[_currentIndex].id}')
            }
          },
          child: Container(
            height: 100,
            constraints: const BoxConstraints(maxWidth: 480),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB15B86), Color(0xFF440F50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.hardEdge,
            child: IntrinsicHeight(
              child: Row(
                // crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── BREAKING badge ──────────────────────────────
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 20,
                      width: double.maxFinite,
                      margin: EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        image: DecorationImage(
                          image: AssetImage("assets/images/breaking.png"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // child: Center(
                    //   child: Container(
                    //     decoration: BoxDecoration(
                    //       color: const Color(0xFFD91A1A),
                    //       borderRadius: BorderRadius.circular(6),
                    //     ),
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 8,
                    //       vertical: 8,
                    //     ),
                    //     margin: const EdgeInsets.symmetric(
                    //       horizontal: 3,
                    //     ),
                    //     child: Text(
                    //       'BREAKING',
                    //       style: GoogleFonts.poppins(
                    //         color: Colors.white,
                    //         fontSize: 10,
                    //         fontWeight: FontWeight.w600,
                    //         // letterSpacing: 1.0,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ),

                  // ── News text ───────────────────────────────────
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: isLoading && list.isEmpty
                          ? const Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Color(0xFFF0EAF8),
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : list.isEmpty
                          ? const SizedBox.shrink()
                          : FadeTransition(
                              opacity: _fadeAnimation,
                              child: GestureDetector(
                                onTap: () {
                                  final breakingAsSuffle =
                                      provider.BreakingnewsList.map(
                                        (e) => Sufflenews.fromJson(e.toJson()),
                                      ).toList();

                                  provider.trendingNewsList.removeWhere(
                                    (item) => breakingAsSuffle.any(
                                      (b) => b.id == item.id,
                                    ),
                                  );

                                  provider.trendingNewsList.insertAll(
                                    0,
                                    breakingAsSuffle,
                                  );

                                  navigatePush(
                                    context,
                                    FoldArticleViewer(
                                      // articles: provider.trendingNewsList,
                                      initialIndex: _currentIndex,
                                    ),
                                  );
                                },
                                child: Text(
                                  list[_currentIndex].title ?? '',
                                  maxLines: 3,
                                  textAlign: TextAlign.left,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansTamil(
                                    color: Color(0xFFF0EAF8),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    height: 1.50,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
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
