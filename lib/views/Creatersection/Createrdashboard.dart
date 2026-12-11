import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/Monetization/Monetization.dart';
import 'package:makkalcalendar/Monetization/earningdashboard.dart';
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
import 'package:makkalcalendar/views/Creatersection/Contentstatus.dart';
import 'package:makkalcalendar/views/Creatersection/Contentviewer.dart';
import 'package:makkalcalendar/views/Creatersection/creator_form_screen.dart';
import 'package:makkalcalendar/views/Creatersection/poll_list_screen.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit2.0/Feeddesgin.dart';
import 'package:makkalcalendar/views/lookit2.0/Paperfoldview.dart';
import 'package:makkalcalendar/views/more/Contentarticleview.dart';
import 'package:makkalcalendar/views/more/Contentupdateview.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Createrdashboard extends StatefulWidget {
  const Createrdashboard({Key? key}) : super(key: key);

  @override
  _CreaterdashboardState createState() => _CreaterdashboardState();
}

class _CreaterdashboardState extends State<Createrdashboard> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Provider.of<Channelstore>(context, listen: false).fetchrelatedarticles();
    });
  }

  Future<void> openMonetization(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final activated = prefs.getBool('monetization_activated') ?? false;

    if (!context.mounted) return;

    if (activated) {
      navigatePush(context, MonetizationDashboard());
    } else {
      navigatePush(context, const EarningsDashboard());
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, value, child) {
        final isDark = ThemeStore.isDark;
        final primaryText = isDark ? Colors.white : Colors.black;
        final secondaryText = isDark ? Colors.white70 : Colors.black54;
        final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
        final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
        final borderColor = isDark
            ? Color(0XFF1E1E24)
            : const Color(0xFFEAEAEA);
        final bannerborderColor = isDark
            ? Color(0XFF2A1A4A)
            : const Color(0xFF3B1F6B);
        final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
        final highlihtColor = isDark
            ? Color(0XFF555555)
            : const Color(0xFF555555);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            toolbarHeight: 45,
            backgroundColor: bgColor,
            automaticallyImplyLeading: false,
            title: Image.asset(AppImage.lookitlogotext, height: 60, width: 80),
            actions: [
              // GestureDetector(onTap: () async {}, child: Icon(Icons.face)),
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
          body: Consumer<Channelstore>(
            builder: (context, channelprovider, child) {
              if (channelprovider.ChanneldasboarddataLoading) {
                return GlassShimmer(isDark: isDark);
              }
              final data = channelprovider.Channeldasboarddata;
              if (data == null) {
                return const Center(child: Text("No dashboard data"));
              }

              List<Insightsdata> channelinsight = [
                Insightsdata(
                  title: "Total Views",
                  count: data.totalViews ?? "0",
                  svgname: AppImage.ic_svgeye,
                  svgcolor: const Color(0xFF8BB5E3),
                  roundcolor: const Color(0xFFD6EAFF),
                ),
                Insightsdata(
                  title: "Followers",
                  count: data.totalFollowers ?? "0",
                  svgname: AppImage.ic_svgfollowers,
                  svgcolor: const Color(0xFF41C678),
                  roundcolor: const Color(0xFFC5FEDC),
                ),
                Insightsdata(
                  title: "Total Likes",
                  count: data.totalLikes ?? "0",
                  svgname: AppImage.ic_svglikeHeart,
                  svgcolor: const Color(0xFFEC4477),
                  roundcolor: const Color(0xFFFFEEF3),
                ),
                Insightsdata(
                  title: "Content",
                  count: data.totalPosts ?? "0",
                  svgname: AppImage.ic_svgcontent,
                  svgcolor: const Color(0xFFEAB448),
                  roundcolor: const Color(0xFFFFF5E1),
                ),
              ];

              bool pollvisible = channelprovider.visibleTabs.contains(
                ContentType.polls,
              );

              return RefreshIndicator(
                onRefresh: () async {
                  channelprovider.fetchrelatedarticles();
                },
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          height: 135,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: AssetImage(AppImage.createrdash),
                              fit: BoxFit.fitWidth,
                            ),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: bannerborderColor,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 50,
                                      width: 50,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: const Color(0xFF2A1A4A),
                                        border: Border.all(
                                          width: 1,
                                          color: const Color(0xFF5B21B6),
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: CachedNetworkImage(
                                          imageUrl: data.profileImage!,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const Center(
                                                child: SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                ),
                                              ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(
                                                Icons.person,
                                                color: Colors.white,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.channelName!,
                                          style: GoogleFonts.dmSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xffF0F0F0),
                                          ),
                                        ),

                                        //                     const data = {
                                        // "name" : "aaramm",
                                        // "gram" : "1.100 g"
                                        //  }
                                        Container(
                                          // width: double.maxFinite,
                                          padding: EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                            color: Color(0xFF1E1428),
                                            border: Border.all(
                                              width: 1,
                                              color: Color(0xFF5B21B6),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.star,
                                                size: 10,
                                                color: Color(0xFFFFBE56),
                                              ),
                                              SizedBox(width: 3),
                                              Text(
                                                "Creator",
                                                style: GoogleFonts.dmSans(
                                                  fontSize: 10,
                                                  color: Color(0xffC084FC),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Center(
                                      child: GestureDetector(
                                        onTap: () {
                                          navigatePush(
                                            context,
                                            CreatorFormScreen(),
                                          );
                                        },
                                        child: Container(
                                          height: 30,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          // margin:
                                          //     EdgeInsets.symmetric(horizontal: 10),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            gradient: LinearGradient(
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                              colors: [
                                                Color(0xFF720A84),
                                                Color(0xFFCA11EA),
                                              ],
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "+ Create",
                                                style: GoogleFonts.dmSans(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFFFFFFFF),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Container(
                                height: 40,
                                width: double.maxFinite,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: Color(0xFF0D0D0F),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        children: [
                                          SizedBox(width: 5),
                                          Image.asset(
                                            height: 25,
                                            width: 25,
                                            "assets/images/categoryicon/graph-increase.png",
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            textAlign: TextAlign.left,
                                            "This week's reach:",
                                            style: GoogleFonts.dmSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xffF0F0F0),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Center(
                                        child: Text(
                                          data.total_week_views!,
                                          style: GoogleFonts.dmSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFFFFFFF),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        // height: 300,
                        child: GridView.builder(
                          itemCount: channelinsight.length,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.6,
                              ),
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index) {
                            final data = channelinsight[index];
                            return _insightbox(
                              headline: data.title!,
                              svgimg: data.svgname!,
                              counts: data.count!,
                              cardColor: data.roundcolor!,
                              boxColor: data.svgcolor!,
                              textColor: TextColor,
                              countcolor: highlihtColor,
                              bordercolor: borderColor,
                              boxcolor: boxColor,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: _StaticContent(
                          context: context,
                          isDark: isDark,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          borderColor: borderColor,
                          boxColor: boxColor,
                          onMonetizationTap: () => openMonetization(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: GestureDetector(
                          onTap: () {
                            navigatePush(context, Contentstatus());
                          },
                          child: _ContentStatus(
                            "CONTENT STATUS",
                            "Just Click and see your content status",
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (pollvisible)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: GestureDetector(
                            onTap: () {
                              navigatePush(context, PollListScreen());
                            },
                            child: _ContentStatus(
                              "POLL STATUS",
                              "Just Click and see your poll list",
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: _AcheivementHeader(
                          "ACHIVEMENTS",
                          primaryText,
                          () {},
                          false,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: _AchievementContainer(
                          svgPaths: [
                            "assets/images/svg/TopWriter.svg",
                            "assets/images/svg/Trending.svg",
                            "assets/images/svg/Verified.svg",
                            "assets/images/svg/Popular.svg",
                            "assets/images/svg/Champion.svg",
                          ],
                          names: [
                            "Top Writer",
                            "Trending",
                            "Verified",
                            "Popular",
                            "Champion",
                          ],
                          colors: [
                            const Color(0xFFA582DD),
                            const Color(0xFFEA994A),
                            const Color(0xFF46B667),
                            const Color(0xFFD44987),
                            const Color(0xFF5B89DC),
                          ],
                          Backgroundcolor: [
                            Color(0xFF440E99),
                            Color(0xFFAB621B),
                            Color(0xFF18622E),
                            Color(0xFF8F184E),
                            Color(0xFF073487),
                          ],
                          Bordercolor: [
                            Color(0xFF9854ED),
                            Color(0xFFE8A840),
                            Color(0xFF72D582),
                            Color(0xFFEE5287),
                            Color(0xFF3A92F0),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: _AcheivementHeader(
                          "TRENDING POSTS",
                          primaryText,
                          () {
                            navigatePush(context, Contentstatus());
                          },
                          true,
                        ),
                      ),
                      SizedBox(height: 10),
                      ...(data.latestPosts ?? []).asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;

                        return GestureDetector(
                          onTap: () {
                            print(item.type);
                            if (item.type == "post") {
                              navigatePush(
                                context,
                                Savedpreviewnews(postId: item.id!),
                              );
                            } else if (item.type == "updates") {
                              navigatePush(
                                context,
                                Savedpreviewpost(postId: item.id!),
                              );
                            }
                          },
                          child: _TrendingPostsList(
                            img: item.image!,
                            headline: item.title!,
                            views: item.viewCount!,
                            likes: item.likesCount!,
                            textColor: TextColor,
                            secondaryText: secondaryText,
                            cardColor: boxColor,
                            primaryText: borderColor,
                          ),
                        );
                      }).toList(),
                    ],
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

class Insightsdata {
  String? title;
  String? count;
  String? svgname;
  Color? svgcolor;
  Color? roundcolor;

  Insightsdata({
    this.title,
    this.count,
    this.svgname,
    this.svgcolor,
    this.roundcolor,
  });
}

Widget _StaticContent({
  required BuildContext context,
  required bool isDark,
  required Color primaryText,
  required Color secondaryText,
  required Color borderColor,
  required Color boxColor,
  required VoidCallback onMonetizationTap,
}) {
  return Container(
    height: 80,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    width: double.infinity,
    decoration: BoxDecoration(
      color: boxColor,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: borderColor, width: 1.5),
    ),
    child: Row(
      children: [
        const SizedBox(width: 10),
        Container(
          height: 50,
          width: 50,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: boxColor,
            border: Border.all(color: borderColor, width: 1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              "assets/images/lookithome/Content.png",
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Earnings",
                style: GoogleFonts.dmSans(
                  color: primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Monetisation launching soon",
                style: GoogleFonts.dmSans(
                  color: secondaryText,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onMonetizationTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
              ),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: const Color(0xFFBA68C8)),
            ),
            child: Text(
              "Coming Soon",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _insightbox({
  required String svgimg,
  required String headline,
  required String counts,
  required Color cardColor,
  required Color boxColor,
  required Color textColor,
  required Color countcolor,
  required Color boxcolor,
  required Color bordercolor,
}) {
  return Container(
    // height: 80,
    // width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: bordercolor, width: 1),
      color: boxcolor,
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          headline,
                          style: GoogleFonts.poppins(
                            color: textColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          height: 30,
                          width: 30,
                          padding: EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cardColor,
                            border: Border.all(width: 0.8, color: boxColor),
                          ),
                          child: SvgPicture.asset(svgimg, color: boxColor),
                        ),
                      ],
                    ),
                    Text(
                      formatCount(int.parse(counts)),
                      style: GoogleFonts.poppins(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class GlassShimmer extends StatefulWidget {
  final bool isDark;

  const GlassShimmer({super.key, required this.isDark});

  @override
  State<GlassShimmer> createState() => _GlassShimmerState();
}

class _GlassShimmerState extends State<GlassShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget shimmerBox({
    required double height,
    required double width,
    double radius = 12,
  }) {
    final baseColor = widget.isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.06);

    final highlightColor = widget.isDark
        ? Colors.white.withOpacity(0.20)
        : Colors.white.withOpacity(0.75);

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + _controller.value * 2, -0.3),
              end: Alignment(1.0 + _controller.value * 2, 0.3),
              colors: [baseColor, highlightColor, baseColor],
            ),
          ),
        );
      },
    );
  }

  Widget glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: widget.isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.white.withOpacity(0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.70),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        glassCard(
          child: Container(
            height: 135,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    shimmerBox(height: 50, width: 50, radius: 10),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          shimmerBox(height: 14, width: 130),
                          const SizedBox(height: 8),
                          shimmerBox(height: 18, width: 75, radius: 6),
                        ],
                      ),
                    ),
                    shimmerBox(height: 30, width: 90, radius: 8),
                  ],
                ),
                const Spacer(),
                shimmerBox(height: 40, width: double.infinity, radius: 6),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: GridView.builder(
            itemCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
            ),
            itemBuilder: (context, index) {
              return glassCard(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      shimmerBox(height: 32, width: 32, radius: 10),
                      const Spacer(),
                      shimmerBox(height: 12, width: 85),
                      const SizedBox(height: 8),
                      shimmerBox(height: 16, width: 55),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Widget _ContentStatus(String title, String desc) {
  return Container(
    height: 60,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
      ),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
    ),
    padding: EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(desc, style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        Icon(Icons.arrow_forward_ios, size: 15, color: Colors.white),
      ],
    ),
  );
}

Widget _AcheivementHeader(
  String title,
  Color isdark,
  VoidCallback ontap,
  bool seeall,
) {
  return Container(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF7B2CBF),
          ),
        ),
        seeall
            ? GestureDetector(
                onTap: ontap,
                child: Row(
                  children: [
                    Text(
                      "See all",
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w300,
                        fontSize: 11,
                        color: isdark,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(Icons.arrow_forward_ios, size: 10, color: isdark),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ],
    ),
  );
}

Widget _AchievementContainer({
  required List<String> svgPaths,
  required List<String> names,
  required List<Color> colors,
  required List<Color> Backgroundcolor,
  required List<Color> Bordercolor,
}) {
  return Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: Color.fromARGB(66, 224, 224, 224)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {},
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 50,
                width: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: StarPainter(
                          fillColor: Backgroundcolor[index],
                          borderColor: Bordercolor[index],
                        ),
                      ),
                    ),
                    Center(
                      child: SvgPicture.asset(
                        svgPaths[index],
                        height: 22,
                        width: 22,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        colorFilter: ColorFilter.mode(
                          colors[index],
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 6),
              Text(
                names[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    ),
  );
}

Widget _TrendingPostHeader() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "TRENDING POST",
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF7B2CBF),
          ),
        ),
      ),
      Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(
            color: Color.fromARGB(66, 224, 224, 224),
            width: 1,
          ),
          borderRadius: BorderRadius.all(Radius.circular(15)),
          color: const Color.fromARGB(149, 255, 255, 255),
        ),
        child: Center(
          child: Row(
            children: [
              Text(
                "See all",
                style: TextStyle(color: Colors.black, fontSize: 10),
              ),
              SizedBox(width: 5),
              SvgPicture.asset(
                "assets/images/lookithome/RightArrow.svg",
                height: 10,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _TrendingPostsList({
  required String img,
  required String headline,
  required String views,
  required String likes,
  required Color textColor,
  required Color secondaryText,
  required Color cardColor,
  required Color primaryText,
}) {
  return Container(
    height: 80,
    width: double.infinity,
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Color.fromARGB(66, 224, 224, 224), width: 1),
      color: cardColor,
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: img!,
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
                  headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    SvgPicture.asset(AppImage.ic_svgeye, height: 15, width: 15),
                    SizedBox(width: 4),
                    Text(
                      views,
                      style: GoogleFonts.dmSans(
                        color: secondaryText,
                        fontSize: 13,
                      ),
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
                      likes,
                      style: GoogleFonts.dmSans(
                        color: secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Color(0x38FBBF24)),
              color: Color(0x1FFBBF24),
            ),
            child: const Text(
              "Trending",
              style: TextStyle(
                color: Color(0xFFFBBF24),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class StarPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;

  StarPainter({required this.fillColor, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final double pathWidth = 39.0875;
    final double pathHeight = 43.6278;
    final double dx = (size.width - pathWidth) / 2;
    final double dy = (size.height - pathHeight) / 2;

    canvas.translate(dx, dy);

    Path path_0 = Path();
    path_0.moveTo(17.2936, 1.45361);
    path_0.cubicTo(18.9179, 0.515791, 20.9192, 0.515791, 22.5436, 1.45361);
    path_0.lineTo(36.4625, 9.48877);
    path_0.cubicTo(38.0868, 10.4266, 39.0874, 12.1601, 39.0875, 14.0356);
    path_0.lineTo(39.0875, 30.1079);
    path_0.cubicTo(39.0874, 31.9834, 38.0868, 33.717, 36.4625, 34.6548);
    path_0.lineTo(22.5436, 42.6899);
    path_0.cubicTo(20.9192, 43.6278, 18.9179, 43.6278, 17.2936, 42.6899);
    path_0.lineTo(3.37463, 34.6548);
    path_0.cubicTo(1.75038, 33.717, 0.749717, 31.9834, 0.749634, 30.1079);
    path_0.lineTo(0.749634, 14.0356);
    path_0.close();

    // fill (dynamic)
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fillColor;

    // border (dynamic)
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = borderColor;

    canvas.drawPath(path_0, fillPaint);
    canvas.drawPath(path_0, strokePaint);
  }

  @override
  bool shouldRepaint(covariant StarPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}
