import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitexplore.dart';
import 'package:path/path.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class Followerslist extends StatefulWidget {
  const Followerslist({Key? key}) : super(key: key);

  @override
  _FollowerslistState createState() => _FollowerslistState();
}

class _FollowerslistState extends State<Followerslist> {
  List<FollowedChannel> followchannel = FollowHiveService.getAllFollowed();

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
                      child: followchannel.length == 0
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
                                    "No followed creators",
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
                              itemCount: followchannel.length,
                              itemBuilder: (context, index) {
                                final item = followchannel[index];

                                return followcard(item, context);
                              },
                            ))
                ],
              ));
        });
  }
}

Widget followcard(FollowedChannel data, BuildContext context) {
  final store = context.read<FollowStore>();

  return Container(
    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
            flex: 2,
            child: CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFF2A1A4A),
              backgroundImage: (data.channelImageUrl?.isNotEmpty ?? false)
                  ? CachedNetworkImageProvider(data.channelImageUrl!)
                  : null,
              child: (data.channelImageUrl?.isEmpty ?? true)
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            )),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.channelName!,
                style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ThemeStore.isDark
                        ? Color(0XFFDDDDDD)
                        : const Color(0xFF1B1B1B)),
              ),
              Container(
                  // width: double.maxFinite,
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: Color(0xFF1E1428),
                      border: Border.all(
                        width: 1,
                        color: Color(0xFF5B21B6),
                      )),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 8,
                        color: Color(0xFFFFBE56),
                      ),
                      SizedBox(
                        width: 3,
                      ),
                      Text(
                        "Creater",
                        style: GoogleFonts.dmSans(
                            fontSize: 8, color: Color(0xffC084FC)),
                      ),
                    ],
                  ))
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: FollowButton(
            channelId: data.channelId,
            channelName: data.channelName,
            channelImageUrl: "image",
            authToken: "",
            impact: true,
            compact: true,
            ontap: () async {
              store.toggleFollow(
                channelId: data.channelId,
                channelName: data.channelName,
                channelImageUrl: data.channelImageUrl ?? "",
                authToken: "",
              );
            },
          ),
        ),
      ],
    ),
  );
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
              "Followed Creators",
              style: GoogleFonts.dmSans(
                  color: TextColor, fontSize: 17, fontWeight: FontWeight.w700),
            )
          ]),
    );
  }
}
