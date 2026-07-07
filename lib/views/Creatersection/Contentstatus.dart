import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Channelprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/Creatersection/Contentviewer.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/more/Contentarticleview.dart';
import 'package:makkalcalendar/views/more/Contentupdateview.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class Contentstatus extends StatefulWidget {
  const Contentstatus({Key? key}) : super(key: key);

  @override
  _ContentstatusState createState() => _ContentstatusState();
}

class _ContentstatusState extends State<Contentstatus> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<Channelstore>().fetchcontentlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final primaryText = isDark ? Colors.white : Colors.black;
          final secondaryText = isDark ? Colors.white70 : Colors.black54;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                toolbarHeight: 45,
                backgroundColor: bgColor,
                automaticallyImplyLeading: false,
                title: Image.asset(
                  AppImage.lookitlogotext,
                  height: 60,
                  width: 80,
                ),
                actions: [
                  // GestureDetector(
                  //     onTap: () async {
                  //       context.read<fetchAuthprovider>().fetchProfile();
                  //       // _refreshUserInfo();
                  //     },
                  //     child: Icon(Icons.face)),
                  // InkWell(
                  //   onTap: () {
                  //     navigatePush(context, const NotificationListPage());
                  //   },
                  //   child: NotificationIcon(),
                  // ),
                  SunMoonToggle(isDark: isDark, onToggle: ThemeStore.toggle),
                  const SizedBox(width: 10),
                ],
              ),
              body: NestedScrollView(
                controller: _scrollController,
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 20,
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildinsightsbar(isDark)),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Divider(
                            color: highlihtColor,
                            indent: 8,
                            endIndent: 8,
                          ),
                          SizedBox(
                            height: 35,
                            child: Center(
                              child: Text(
                                "CONTENT STATUS",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFF7B2CBF),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: CategoryStickyHeader(
                        child: Container(
                          decoration: BoxDecoration(
                            // border: Border(
                            //   bottom: BorderSide(
                            //     width: 1,
                            //     color: isDark
                            //         ? AppColor.colordarkborder
                            //         : AppColor.colorbordercolor,
                            //   ),
                            // ),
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
                                  child:
                                      _buildCategoryBar(isDark), // height: 40
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ];
                },
                body: NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.axisDirection != AxisDirection.down)
                      return false;

                    if (scrollInfo.metrics.extentAfter < 500) {
                      final p = context.read<Channelstore>();
                      if (!p.iscontentlistLoadMore &&
                          !p.iscontentlistLoading &&
                          p.contentlistHasMore) {
                        p.fetchcontentlist();
                      }
                    }
                    return false;
                  },
                  child: _buildArticleList(),
                ),
              ));
        });
  }
}

// ── Category bar ───────────────────────────────────────────────
Widget _buildCategoryBar(bool isdark) {
  final isDark = ThemeStore.isDark;
  final primaryText = isDark ? Colors.white : Colors.black;
  final secondaryText = isDark ? Colors.white70 : Colors.black54;
  final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
  final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
  final borderColor = isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
  final bannerborderColor =
      isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
  final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
  final highlihtColor = isDark ? Color(0XFF555555) : const Color(0xFF555555);

  return Consumer<Channelstore>(
    builder: (Cache, p, __) {
      return SizedBox(
        height: 40,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1)),
          child: Row(
            children: [
              _statusTab(
                title: "Review",
                value: "pending",
                count: p.Channeldasboarddata!.pending_count!,
                selectedValue: p.contentlistCategory,
                onTap: () => p.changeTrendingnewsCategory("pending"),
              ),
              _statusTab(
                title: "Approved",
                value: "approved",
                count: p.Channeldasboarddata!.approved_count!,
                selectedValue: p.contentlistCategory,
                onTap: () => p.changeTrendingnewsCategory("approved"),
              ),
              _statusTab(
                title: "Rejected",
                value: "reject",
                count: p.Channeldasboarddata!.reject_count!,
                selectedValue: p.contentlistCategory,
                onTap: () => p.changeTrendingnewsCategory("reject"),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ── Category bar ───────────────────────────────────────────────
Widget _buildinsightsbar(bool isdark) {
  final isDark = ThemeStore.isDark;
  final primaryText = isDark ? Colors.white : Colors.black;
  final secondaryText = isDark ? Colors.white70 : Colors.black54;
  final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
  final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
  final borderColor = isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
  final bannerborderColor =
      isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
  final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
  final highlihtColor = isDark ? Color(0XFF555555) : const Color(0xFF555555);
  return Consumer<Channelstore>(
    builder: (Cache, p, __) {
      final data = p.Channeldasboarddata;
      return Container(
        child: Row(
          children: [
            _contentTab(
                title: "All Content",
                value: data!.totalPosts!,
                bordercolor: borderColor,
                boxcolor: boxColor,
                titlecolor: Color(0xFF1877F2),
                valuecolor: TextColor),
            _contentTab(
                title: "Approved",
                value: data!.approved_count!,
                bordercolor: borderColor,
                boxcolor: boxColor,
                titlecolor: Color(0xFF148642),
                valuecolor: TextColor),
            _contentTab(
                title: "Rejected",
                value: data!.reject_count!,
                bordercolor: borderColor,
                boxcolor: boxColor,
                titlecolor: Color(0xFFDB272D),
                valuecolor: TextColor),
          ],
        ),
      );
    },
  );
}

Widget _contentTab(
    {required String title,
    required String value,
    required Color bordercolor,
    required Color boxcolor,
    required Color titlecolor,
    required Color valuecolor}) {
  return Expanded(
      child: Container(
    height: 60,
    margin: EdgeInsets.symmetric(horizontal: 8),
    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: boxcolor,
        border: Border.all(color: bordercolor, width: 0.8)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w400, color: titlecolor),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          formatCount(int.parse(value)),
          style: GoogleFonts.dmSans(
              fontSize: 18, fontWeight: FontWeight.w700, color: valuecolor),
        )
      ],
    ),
  ));
}

Widget _statusTab({
  required String title,
  required String value,
  required String count,
  required String selectedValue,
  required VoidCallback onTap,
}) {
  final isSelected = selectedValue == value;
  final isDark = ThemeStore.isDark;

  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFF720A84),
                    Color(0xFFCA11EA),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(20),
          border:
              isSelected ? Border.all(color: const Color(0xFFCA11EA)) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : isDark
                        ? Colors.white70
                        : Colors.black87,
              ),
            ),
            SizedBox(
              width: 2,
            ),
            Container(
              height: 25,
              width: 25,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Color(0xFFE7120C) : Color(0xFFACADAD)),
              child: Center(
                child: Text(
                  formatCount(int.parse(count)),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Color(0xFFFFFFFF)
                          : Color.fromARGB(255, 239, 235, 235)),
                ),
              ),
            )
          ],
        ),
      ),
    ),
  );
}

Widget _buildArticleList() {
  return Consumer<Channelstore>(
    builder: (_ContentstatusState, p, __) {
      /// =========================
      /// SHIMMER LOADING
      /// =========================
      if (p.iscontentlistLoading && p.contentlist.isEmpty) {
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
                separatorBuilder: (_, __) => const SizedBox(height: 5),
                itemBuilder: (_, __) =>
                    _buildArticleRowShimmer(_ContentstatusState),
              ),
            ),
          ],
        );
      }

      /// =========================
      /// EMPTY
      /// =========================
      if (!p.iscontentlistLoading && p.contentlist.isEmpty) {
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
            _EmptyState(
              onRefresh: () => p.fetchcontentlist(),
            ),
          ],
        );
      }

      final list = p.contentlist;

      return RefreshIndicator(
        color: const Color(0xFF111827),
        onRefresh: () => p.refreshfetchcontentlist(),
        child: ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10,
          ),
          controller: null,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: list.length + 1,
          itemBuilder: (_, index) {
            /// =========================
            /// FOOTER
            /// =========================
            if (index == list.length) {
              if (p.iscontentlistLoadMore) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                  ),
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

              if (!p.iscontentlistLoadMore) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                  ),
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

            final article = list[index];

            return GestureDetector(
              onTap: () {
                print(article.type);
                if (article.type == "post") {
                  navigatePush(_ContentstatusState,
                      Savedpreviewnews(postId: article.id!));
                } else if (article.type == "updates") {
                  navigatePush(_ContentstatusState,
                      Savedpreviewpost(postId: article.id!));
                }
              },
              // onTap: () {

              // navigatePush(
              //   _ContentstatusState,
              //   Postcontentviewer(
              //     articles: list,
              //     initialIndex: index,
              //   ),
              // );
              // },
              child: _TrendingPostsList(
                  selectedcategory: p.contentlistCategory,
                  data: article,
                  isdark: ThemeStore.isDark),
            );
          },
        ),
      );
    },
  );
}

Widget _TrendingPostsList(
    {required String selectedcategory,
    required Sufflenews data,
    required bool isdark}) {
  final isDark = ThemeStore.isDark;
  final primaryText = isDark ? Colors.white : Colors.black;
  final secondaryText = isDark ? Colors.white70 : Colors.black54;
  final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
  final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
  final borderColor = isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
  final bannerborderColor =
      isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
  final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
  final highlihtColor = isDark ? Color(0XFF555555) : const Color(0xFF555555);

  return Container(
    height: 80,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: borderColor, width: 1),
      color: boxColor,
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl:
                    data.type! == "post" ? data.webThumbnail! : data.image!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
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
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    color: TextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    SvgPicture.asset(
                      AppImage.ic_svgeye,
                      height: 15,
                      width: 15,
                    ),
                    SizedBox(width: 4),
                    Text(
                      data.viewCount!,
                      style: GoogleFonts.dmSans(
                          color: secondaryText, fontSize: 13),
                    ),
                    SizedBox(width: 12),
                    SvgPicture.asset(
                      AppImage.ic_svglikeHeart,
                      height: 15,
                      width: 15,
                      color: Color(0xFFFA709A),
                    ),
                    SizedBox(width: 4),
                    Text(
                      data.likesCount!,
                      style: GoogleFonts.dmSans(
                          color: secondaryText, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          statuscard(selectedcategory)
        ],
      ),
    ),
  );
}

Widget statuscard(String Category) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: statusColor(Category), width: 0.8),
      color: statusColor(Category).withOpacity(0.2),
    ),
    child: Text(
      categoryname(Category),
      style: TextStyle(
        color: statusColor(Category),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

String categoryname(String category) {
  switch (category.toLowerCase()) {
    case "pending":
      return "Pending";

    case "approved":
      return "Approved";

    case "reject":
      return "Rejected";

    default:
      return "Draft";
  }
}

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case "pending":
      return Color(0xFF1877F2);

    case "approved":
      return Color(0xFF1A7529);

    case "reject":
      return Color(0xFFCF3C08);

    default:
      return Color(0xFFfbc12c);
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
                      )
                    ],
                  ),
                ),
              ),
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: post.webThumbnail ?? "",
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              )
            ],
          );
        });
  }
}

Widget _buildArticleRowShimmer(BuildContext context) {
  final isDark = ThemeStore.isDark;

  final baseColor = isDark ? const Color(0xFF1E1E2A) : Colors.grey.shade300;
  final highlightColor =
      isDark ? const Color(0xFF2E2E3E) : Colors.grey.shade100;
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
