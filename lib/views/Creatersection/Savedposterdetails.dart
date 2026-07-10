import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Readinghistory.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitexplore.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/more/Contentarticleview.dart';
import 'package:makkalcalendar/views/more/Contentupdateview.dart';
import 'package:path/path.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class Savedposterslist extends StatefulWidget {
  const Savedposterslist({Key? key}) : super(key: key);

  @override
  _SavedposterslistState createState() => _SavedposterslistState();
}

class _SavedposterslistState extends State<Savedposterslist> {
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    history = await SaveposterHiveService.getAllSavedPosters();
    setState(() {});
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
              body: Column(
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  _TopBar(
                    onBack: () {
                      navigatePop(context);
                    },
                  ),
                  Expanded(
                      child: history.length == 0
                          ? Center(
                              child: Container(
                              height: MediaQuery.of(context).size.width * 0.75,
                              width: MediaQuery.of(context).size.width * 0.75,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      width: 1,
                                      color: ThemeStore.isDark
                                          ? Color(0XFF1E1E24)
                                          : const Color(0xFFEAEAEA)),
                                  color: ThemeStore.isDark
                                      ? Color(0XFF131316)
                                      : const Color(0xFFF6F6F6)),
                              child: Column(
                                children: [
                                  Lottie.asset("assets/lottie/emptydata.json",
                                      width: MediaQuery.of(context).size.width *
                                          0.50,
                                      height:
                                          MediaQuery.of(context).size.width *
                                              0.50,
                                      repeat: false),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    "No saved articles and posters",
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: ThemeStore.isDark
                                          ? AppColor.colorlighthighlight
                                          : AppColor.colorBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ))
                          : ListView.builder(
                              itemCount: history.length,
                              itemBuilder: (context, index) {
                                final item = history[index];

                                return GestureDetector(
                                  onTap: () {
                                    if (item['type'] == "article") {
                                      navigatePush(context,
                                          Savedpreviewnews(postId: item['id']));
                                    } else if (item['type'] == "update") {
                                      navigatePush(context,
                                          Savedpreviewpost(postId: item['id']));
                                    }
                                  },
                                  child: followcard(
                                    context,
                                    item,
                                  ),
                                );
                              },
                            ))
                ],
              ));
        });
  }
}

showLoginBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const LoginBottomSheet(),
  );
}

Widget followcard(BuildContext context, Map<String, dynamic> data) {
  final store = context.read<FollowStore>();

  return ValueListenableBuilder(
      valueListenable: Hive.box(HiveBoxes.appBox).listenable(
        keys: [AppSettingsHiveService.isLoggedIn],
      ),
      builder: (context, value, child) {
        final bool loggedin = AppSettingsHiveService.getLoggedIn();
        return ValueListenableBuilder(
            valueListenable: ThemeStore.isDarkNotifier,
            builder: (context, value, child) {
              final isDark = ThemeStore.isDark;
              final primaryText = isDark ? Colors.white : Colors.black;
              final secondaryText = isDark ? Colors.white70 : Colors.black54;
              final bgColor =
                  isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
              final boxColor =
                  isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
              final borderColor =
                  isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
              final bannerborderColor =
                  isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
              final TextColor =
                  isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
              final highlihtColor =
                  isDark ? Color(0XFF555555) : const Color(0xFF555555);
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 0.8)),
                child: Column(
                  children: [
                    Row(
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
                                      imageUrl: data['channel_image'] ?? "",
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
                                  data['channel_name'] ?? "",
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
                                    SvgPicture.asset(
                                      AppImage.icfeedsave,
                                      height: 10,
                                      color: ThemeStore.isDark
                                          ? AppColor.colorlighthighlight
                                          : AppColor.colorBlack,
                                    ),
                                    Text(
                                      "Saved at",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: ThemeStore.isDark
                                            ? AppColor.colorlighthighlight
                                            : AppColor.colorBlack,
                                      ),
                                    ),
                                    Text(
                                      " ${shortTimeAgoNoTilde(data['viewedAt'] ?? "")} ago",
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
                          channelId: data['channel_id'] ?? "",
                          channelName: data['channel_name'] ?? "",
                          channelImageUrl: data["channel_image"] ?? "",
                          authToken: "",
                          compact: true,
                          ontap: () async {
                            if (!loggedin) {
                              showLoginBottomSheet(context);
                            } else {
                              store.toggleFollow(
                                channelId: data['channel_id'] ?? "",
                                channelName: data['channel_name'] ?? "",
                                channelImageUrl: data["channel_image"] ?? "",
                                authToken: "",
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (data['type'] == "article") ...[
                      AspectRatio(
                        aspectRatio: 16 / 9, // YouTube thumbnail ratio
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8), // optional
                          child: data['image'] != null &&
                                  data['image'].isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: data['image'] ?? "",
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
                    ],
                    if (data['type'] == "update") ...[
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
                              imageUrl: data['image'] ?? "",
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
                      height: 10,
                    ),
                    Container(
                      padding: const EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(),
                      width: double.infinity,
                      child: Text(
                        data['title'],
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
                  ],
                ),
              );
            });
      });
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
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
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: boxColor,
          border: Border.all(width: 0.7, color: borderColor)),
      margin: EdgeInsets.symmetric(horizontal: 15),
      // padding: EdgeInsets.all(3),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                    border: Border.all(
                      width: 0.8,
                      color: borderColor,
                    ),
                    color: boxColor,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.chevron_left, color: TextColor, size: 24),
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              "Saved Articles&Posters",
              style: GoogleFonts.dmSans(
                  color: TextColor, fontSize: 17, fontWeight: FontWeight.w700),
            )
          ]),
    );
  }
}
