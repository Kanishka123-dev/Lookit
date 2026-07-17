import 'dart:convert';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Findandviewpost.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/models/CategoryModelList.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitlistpost.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/Updates/Reelscreen.dart';
import 'package:makkalcalendar/views/lookit/Updates/Updatescreen.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/share/videoplayer.dart';
import 'package:makkalcalendar/views/lookit2.0/Paperfoldview.dart';
import 'package:makkalcalendar/views/lookit2.0/Pollfeedcard.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;
import 'package:just_audio/just_audio.dart';

class Trendpost extends StatefulWidget {
  const Trendpost({Key? key}) : super(key: key);

  @override
  _TrendpostState createState() => _TrendpostState();
}

class _TrendpostState extends State<Trendpost> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll2);
  }

  void _onScroll() {
    final p = context.read<HomeProvider>();
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= maxScroll - 250) {
      print("TRIGGERING");

      p.fetchPoster();
    }
  }

  void _onScroll2() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    // debugPrint(
    //   "SCROLL: ${position.pixels} / ${position.maxScrollExtent}",
    // );

    if (position.pixels >= position.maxScrollExtent - 300) {
      final p = context.read<HomeProvider>();

      if (!p.isPosterLoading && !p.isPosterLoadMore) {
        debugPrint("TRIGGERING LOAD MORE");
        p.fetchPoster();
      }
    }
  }

  Future<void> handleView(String postId) async {
    APIServices().updateviewspostviews(
      postId,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
          final borderColor =
              isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final TextColor =
              isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final highlihtColor =
              isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              backgroundColor: bgColor,
              title: Image.asset(
                AppImage.lookitlogotext,
                height: 60,
                width: 80,
              ),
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
            body: Column(
              children: [
                _buildArticleList(),
              ],
            ),
          );
        });
  }

  Widget _buildArticleList() {
    return Consumer<HomeProvider>(
      builder: (_, p, __) {
        if (p.isPosterLoading && p.posterList.isEmpty) {
          return Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, __) => _buildShimmerCard(),
            ),
          );
        }

        if (!p.isPosterLoading && p.posterList.isEmpty) {
          return Expanded(
            child: _EmptyState(
              onRefresh: () => p.refreshPoster(),
            ),
          );
        }

        final list = p.posterList;
        final polls = p.pollList;

        final List<dynamic> displayItems = [];

        for (int i = 0; i < list.length; i++) {
          displayItems.add(list[i]);

          if ((i + 1) % 5 == 0) {
            final pollIndex = ((i + 1) ~/ 5) - 1;

            if (pollIndex < polls.length) {
              displayItems.add(polls[pollIndex]);
            }
          }
        }

        return Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF111827),
            onRefresh: () => p.refreshPoster(),
            child: ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
              itemCount: displayItems.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 15),
              itemBuilder: (_, index) {
                if (index == displayItems.length) {
                  if (p.isPosterLoadMore) {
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

                final item = displayItems[index];

                if (item is PollModel) {
                  return PollCard(poll: item);
                }

                final article = item;

                return VisibilityDetector(
                  key: Key("article_${article.id}_$index"),
                  onVisibilityChanged: (visibilityInfo) {
                    final visiblePercentage =
                        visibilityInfo.visibleFraction * 100;

                    if (visiblePercentage > 70) {
                      Future.delayed(const Duration(seconds: 2), () {
                        handleView(article.id!);
                      });
                    }
                  },
                  child: GestureDetector(
                    onTap: () {},
                    child: Updatefeedview(
                      articles: article,
                      postId: article.id!,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerCard() {
    final isDark = ThemeStore.isDark;

    final baseColor = isDark ? const Color(0xFF1E1E2A) : Colors.grey.shade300;
    final highlightColor =
        isDark ? const Color(0xFF2E2E3E) : Colors.grey.shade100;
    final blockColor = isDark ? const Color(0xFF2A2A3A) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2E2E40) : AppColor.colorbordercolor;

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
            // ── Top row: avatar + name + category + icon ──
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

  Widget formatcardloading() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TOP USER INFO
          Row(
            children: [
              const CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white,
              ),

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
              const Text('Articles',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                      letterSpacing: -0.8,
                      height: 1.15)),
              Text('Curated reads for you',
                  style: TextStyle(fontSize: 13, color: Colors.grey[500])),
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

  Widget _buildCategoryBar(List<CategoryModelList> alltabs) {
    return Consumer<HomeProvider>(
      builder: (_, p, __) => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          physics: const BouncingScrollPhysics(),
          itemCount: alltabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final cat = alltabs[i];
            final isSelected = p.trendingArticleCategory == cat.id;
            return GestureDetector(
              onTap: () {},
              // => _onCategoryTap(cat.id!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  border:
                      Border.all(width: 1, color: AppColor.colorbordercolor),
                  color: isSelected ? null : AppColor.colorboxcolor,
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xFF720A84), Color(0XFFCA11EA)])
                      : null,
                  // color: isSelected
                  //     ? const Color(0xFF111827)
                  //     : const Color(0xFFE5E3DB),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  cat.name,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color:
                        isSelected ? AppColor.colorWhite : AppColor.colorBlack,
                  ),
                ),
              ),
            );
          },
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
          const Text('No articles found',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF333333))),
          const SizedBox(height: 6),
          Text('Pull down or tap below to try again',
              style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF111827),
              backgroundColor: const Color(0xFFE5E3DB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class Updatefeedview extends StatefulWidget {
  final Sufflenews articles;
  final String postId;

  const Updatefeedview({Key? key, required this.articles, required this.postId})
      : super(key: key);

  @override
  _UpdatefeedviewState createState() => _UpdatefeedviewState();
}

class _UpdatefeedviewState extends State<Updatefeedview> {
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

  // Future<void> handleReaction({
  //   required Box box,
  //   required String postId,
  //   required String newReaction, // "like" or "dislike"
  //   required BuildContext context,
  // }) async {
  //   final currentReaction = box.get(postId);
  //   print(Constants.isLoggedIn);

  //   if (currentReaction == null) {
  //     // First time reaction
  //     await box.put(postId, newReaction);

  //     if (Constants.isLoggedIn) {
  //       // apiLikeloginlike(context, postId, newReaction);
  //       apiLikeNewsnew(context, postId, newReaction, "");
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, "");
  //     }
  //   } else if (currentReaction == newReaction) {
  //     // Remove same reaction
  //     await box.delete(postId);
  //     if (Constants.isLoggedIn) {
  //       // apiLikeloginlike(context, postId, newReaction);
  //       apiLikeNewsnew(context, postId, "", newReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, "", newReaction);
  //     }
  //   } else if (currentReaction != "like") {
  //     // Switching reaction
  //     await box.put(postId, newReaction);
  //     if (Constants.isLoggedIn) {
  //       // apiLikeloginlike(context, postId, newReaction);
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     }
  //   } else if (currentReaction != "dislike") {
  //     // Switching reaction
  //     await box.put(postId, newReaction);
  //     print(APIConfig.authToken);
  //     if (Constants.isLoggedIn) {
  //       // apiLikeloginlike(context, postId, newReaction);
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     }
  //   }
  // }

  // Future<void> apiLikeNewsnew(
  //   BuildContext buildContext,
  //   String postid,
  //   String increase,
  //   String decrease,
  // ) async {
  //   var request = {
  //     'id': postid,
  //     'increment': increase,
  //     'decrement': decrease,
  //   };

  //   try {
  //     final response = await APIServices().putupdatelike(request);

  //     if (response.success == true && mounted) {
  //       setState(() {
  //         likecount = response.likesCount ?? 0;
  //         dislikecount = response.dislikeCount ?? 0;

  //         totalvotes = likecount + dislikecount;

  //         likePercentage = totalvotes > 0 ? (likecount / totalvotes) * 100 : 0;

  //         dislikePercentage =
  //             totalvotes > 0 ? (dislikecount / totalvotes) * 100 : 0;
  //       });

  //       print("Like Count : $likecount");
  //       print("Dislike Count : $dislikecount");
  //       print("Total Votes : $totalvotes");
  //       print("Like % : $likePercentage");
  //       print("Dislike % : $dislikePercentage");
  //     }
  //   } catch (e) {
  //     print("Like update failed: $e");
  //   }
  // }

  // apiLikeloginlike(BuildContext buildContext, postid, action) async {
  //   var request = {'post_id': postid, 'type': action};

  //   try {
  //     final response = await APIServices().putupdateloginlike(request);
  //     if (response.success == true && context.mounted) {
  //       setState(() {
  //         likecount = response!.likesCount!;
  //         dislikecount = response!.dislikeCount!;
  //         totalvotes = likecount + dislikecount;
  //       });
  //     }
  //   } catch (e) {
  //     print("Like check failed: $e");
  //   }
  // }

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
    var request = {
      'id': postid,
      'increment': increase,
      'decrement': decrease,
    };

    try {
      final response = await APIServices().putupdatelike(request);

      if (response.success == true && mounted) {
        context.read<HomeProvider>().updateLikeDislikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
        context.read<HomeProvider>().updateLikepostlikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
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
        context.read<HomeProvider>().updateLikeDislikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
        context.read<HomeProvider>().updateLikepostlikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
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
    final response = await http.get(
        Uri.parse("${APIConfig.appURL}comment-length?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final count = data["comment_count"];

        context
            .read<HomeProvider>()
            .updateCommentCount(articledid, count.toString());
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
    // final bool loggedin = loginbox.get('isloggedin');
    final store = context.read<FollowStore>();

    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
            ? formatcarosoulloading()
            : ValueListenableBuilder(
                valueListenable: Hive.box(HiveBoxes.appBox).listenable(
                  keys: [AppSettingsHiveService.isLoggedIn],
                ),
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
                              : AppColor.colorlightborder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                                          imageUrl:
                                              _postDetails!.profile_image!,
                                          width: 25,
                                          height: 25,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              Image.asset(
                                                  AppImage.lookitprofile),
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
                                    )
                                  ],
                                )),
                            FollowButton(
                              channelId: _postDetails!.channelId!,
                              channelName: _postDetails!.channelName!,
                              channelImageUrl: _postDetails!.profile_image!,
                              authToken: "",
                              compact: true,
                              ontap: () async {
                                if (!loggedin) {
                                  showLoginBottomSheet();
                                } else {
                                  store.toggleFollow(
                                    channelId: _postDetails!.channelId!,
                                    channelName: _postDetails!.channelName!,
                                    channelImageUrl:
                                        _postDetails!.profile_image,
                                    authToken: "",
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 5,
                        ),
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
                        // ExpandableText(
                        //   text: _postDetails!.title! ?? '',
                        //   maxLines: 2,
                        //   fontsize: 14,
                        // ),

                        //          Container(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        //   decoration: BoxDecoration(
                        //       color: const Color(0xFFEF4444),
                        //       borderRadius: BorderRadius.circular(5)),
                        //   child: const Text('Live',
                        //       style: TextStyle(
                        //           color: Colors.white,
                        //           fontSize: 11,
                        //           fontWeight: FontWeight.w600)),
                        // ),
                        SizedBox(
                          height: 5,
                        ),

                        if (_postDetails!.up_type == "VIDEO") ...[
                          CustomSquareVideoPlayer(
                            context: context,
                            videoUrl: _postDetails!.video_url!,
                            autoPlay: AppSettingsHiveService.getAutoPlay(),
                            thumbnailUrl: _postDetails!.image,
                            size: 300,
                          )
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
                                        : AppColor.colorlightborder),
                              ),
                              margin: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: _postDetails!.image!,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) =>
                                      Shimmer.fromColors(
                                    highlightColor: Colors.white,
                                    baseColor: Colors.grey.shade400,
                                    child: Container(
                                      height: 200,
                                      width: double.maxFinite,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    'assets/images/lookithome/emptywebthumbnail.webp',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        // GestureDetector(
                        //   onDoubleTap: () {
                        //     // Navigator.push(
                        //     //     context,
                        //     //     MaterialPageRoute(
                        //     //       builder: (context) => Posterviewerpage(
                        //     //         postId: _postDetails!.id!,
                        //     //         // categoryname: "",
                        //     //       ),
                        //     //     ));
                        //   },
                        //   child: Container(
                        //     decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(10),
                        //       border: Border.all(
                        //           color: ThemeStore.isDark
                        //               ? AppColor.colordarkborder
                        //               : AppColor.colorlightborder),
                        //     ),
                        //     margin:
                        //         EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        //     child: ClipRRect(
                        //       borderRadius: BorderRadius.circular(10),
                        //       child: CachedNetworkImage(
                        //         imageUrl: _postDetails!.image!,
                        //         fit: BoxFit.contain,
                        //         placeholder: (context, url) => Shimmer.fromColors(
                        //           highlightColor: Colors.white,
                        //           baseColor: Colors.grey.shade400,
                        //           child: Container(
                        //             height: 200,
                        //             width: double.maxFinite,
                        //             color: Colors.grey,
                        //           ),
                        //         ),
                        //         errorWidget: (context, url, error) => Image.asset(
                        //           'assets/images/lookithome/emptywebthumbnail.webp',
                        //           fit: BoxFit.contain,
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ),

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
                                /// DISLIKE
                                // Expanded(
                                //   flex: 3,
                                //   child: ValueListenableBuilder(
                                //     valueListenable: Hive.box('updatereaction')
                                //         .listenable(keys: [widget.postId]),
                                //     builder: (context, Box box, _) {
                                //       final reaction = box.get(widget.postId);
                                //       final isDisliked = reaction == "dislike";

                                //       return LikeJumpSvg(
                                //         assetPath: AppImage.ic_svgdislikeHeart,
                                //         isliked: isDisliked,
                                //         isdark: ThemeStore.isDark,
                                //         size: 24,
                                //         fontsize: 12,
                                //         tilte: dislikecount.toString(),
                                //         isposter: false,
                                //         onLiked: () async {
                                //           await handleReaction(
                                //             box: box,
                                //             postId: widget.postId,
                                //             newReaction: "dislike",
                                //             context: context,
                                //           );
                                //         },
                                //       );
                                //     },
                                //   ),
                                // ),

                                // const SizedBox(
                                //   width: 5,
                                //   child: VerticalDivider(
                                //       width: 1, color: AppColor.colorbordercolor),
                                // ),

                                Expanded(
                                  flex: 3,
                                  child: ValueListenableBuilder(
                                    valueListenable: Hive.box('updatereaction')
                                        .listenable(
                                            keys: [widget.postId.toString()]),
                                    builder: (context, Box box, _) {
                                      final reaction =
                                          box.get(widget.postId.toString());
                                      final isLiked = reaction == "like";

                                      return LikeJumpSvg(
                                        assetPath: AppImage.ic_svglikeHeart,
                                        isliked: isLiked,
                                        isdark: ThemeStore.isDark,
                                        size: 24,
                                        fontsize: 12,
                                        tilte: widget.articles.likesCount!,
                                        isposter: false,
                                        onLiked: () async {
                                          await handlelikReaction(
                                            box: likebox,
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
                                        // onLiked: () async {
                                        //   await handleReaction(
                                        //     box: box,
                                        //     postId: widget.postId,
                                        //     newReaction: "like",
                                        //     context: context,
                                        //   );

                                        //   final current = box.get(widget.postId);
                                        //   if (current == "like") {
                                        //     _playCoinSound();
                                        //   }
                                        // },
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
                                              widget.articles.commentCount!),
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
                                      String? imageUrl =
                                          _postDetails!.webThumbnail;

                                      String trimdesc = desc.trim();
                                      if (trimdesc.length > 50) {
                                        trimdesc = trimdesc.substring(0, 50) +
                                            "... " +
                                            "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                      }

                                      await apisharecountadd(_postDetails!.id!);

                                      Share.share(
                                          "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n");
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
                                          formatCount(int.parse(
                                              widget.articles.shareCount!)),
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
                        SizedBox(
                          height: 10,
                        ),
                      ],
                    ),
                  );
                });
  }
}

// Widget pollResultButton({
//   required String title,
//   required String value,
//   required String? selectedValue,
//   required double percent,
//   required VoidCallback onTap,
// }) {
//   final bool isVoted = selectedValue != null;
//   final bool isSelected = selectedValue == value;

//   return GestureDetector(
//     onTap: isVoted ? onTap : onTap,
//     child: Stack(
//       children: [
//         if (isVoted)
//           AnimatedFractionallySizedBox(
//             duration: const Duration(milliseconds: 700),
//             curve: Curves.easeOutCubic,
//             widthFactor: (percent / 100).clamp(0.0, 1.0),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? const Color(0xFF16852E)
//                     : const Color(0xFF5A5A61),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//             ),
//           ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           child: Row(
//             children: [
//               if (!isVoted) ...[
//                 Icon(
//                   Icons.radio_button_unchecked,
//                   size: 18,
//                   color: Colors.grey.shade400,
//                 ),
//                 const SizedBox(width: 8),
//               ],
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(
//                     color: Color(0xFFBDBDC4),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//               if (isVoted)
//                 Text(
//                   "${percent.toStringAsFixed(0)}%",
//                   style: const TextStyle(
//                     color: Color(0xFFBDBDC4),
//                     fontSize: 15,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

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
