import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:vibration/vibration.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/Creatersection/CreaterForm.dart';
import 'package:makkalcalendar/views/Creatersection/Createrdashboard.dart';
import 'package:makkalcalendar/views/Creatersection/Creatersunpeded.dart';
import 'package:makkalcalendar/views/Creatersection/Createsuccess.dart';
import 'package:makkalcalendar/views/Creatersection/Readinghistorylist.dart';
import 'package:makkalcalendar/views/Creatersection/Savedposterdetails.dart';
import 'package:makkalcalendar/views/Creatersection/Settingscreen.dart';
import 'package:makkalcalendar/views/Followsection/Followerslist.dart';
import 'package:makkalcalendar/views/Creatersection/Profileview.dart';
import 'package:makkalcalendar/views/Creatersection/Updateprofile.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:provider/provider.dart';

class CreaterAccount extends StatefulWidget {
  const CreaterAccount({Key? key}) : super(key: key);

  @override
  _CreaterAccountState createState() => _CreaterAccountState();
}

class _CreaterAccountState extends State<CreaterAccount> {
  String savedPostCount = "0";
  String followedCreatorCount = "0";

  Future<void> loadData() async {
    final savedCount = await SaveposterHiveService.getTotalSavedPosterCount();

    final followedCount = FollowHiveService.getAllFollowed().length;

    if (!mounted) return;

    setState(() {
      savedPostCount = savedCount.toString();
      followedCreatorCount = followedCount.toString();
    });
  }

  @override
  void initState() {
    super.initState();

    loadData();
    PreferenceManager.getUserInfo();

    print(Constants.striscreator);
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  Future<void> fetchProfile() async {
    print("profile fetcjhing");

    try {
      final response = await APIServices().getAccessUserInfo();

      if (response.code != 200) {
        Vibration.vibrate();
        return;
      }

      Constants.userInfo = response.data[0];
      final u = Constants.userInfo;

      await PreferenceManager.updateUserInfo(
        formatResponseData(u.id.toString()),
        formatResponseData(u.name.toString()),
        formatResponseData(u.mobile.toString()),
        formatResponseData(u.email.toString()),
        formatResponseData(u.dob.toString()),
        formatResponseData(u.referalCode.toString()),
        formatResponseData(u.couponExist.toString()),
        formatResponseData(u.userRights.toString()),
        formatResponseData(u.contentRequest.toString()),
        formatResponseData(u.userRole.toString()),
        formatResponseData(u.profileImage.toString()),
        formatResponseData(u.gender.toString()),
        formatResponseData(u.marriagestatus.toString()),
        formatResponseData(u.district.toString()),
        formatResponseData(u.city.toString()),
        formatResponseData(u.rasi.toString()),
        formatResponseData(u.natchathiram.toString()),
        formatResponseData(u.isCreater.toString()),
      );

      final userModel = UserProfileModel.fromApi(u);
      await UserHiveService.saveUser(userModel);
      await AppSettingsHiveService.setLoggedIn(true);
      await PreferenceManager.getUserInfo();
      await UserHiveService.getUser();
      Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Setting> accountOptions = [
      Setting(
        title: 'Saved Posts',
        subtitle: 'savedarticles',
        desc: '$savedPostCount articles saved',
        icon: AppImage.icfeedsave,
        svgColor: const Color(0xFFC962DA),
        BoxColor: const Color(0xFF311F50),
        BorderColor: const Color(0xFF9369DB),
      ),
      Setting(
        title: 'Reading History',
        subtitle: 'readinghistory',
        desc: 'Last 30 days',
        icon: AppImage.icfeedclock,
        svgColor: const Color(0xFFDCC97A),
        BoxColor: const Color(0xFF5A4C11),
        BorderColor: const Color.fromARGB(255, 221, 184, 36),
      ),
      Setting(
        title: 'Followed Creators',
        subtitle: 'creatorslist',
        desc: '$followedCreatorCount creators followed',
        icon: AppImage.icfeedfollower,
        svgColor: const Color(0xFF78D891),
        BoxColor: const Color(0xFF16381F),
        BorderColor: const Color(0xFF247224),
      ),
      Setting(
        title: 'Settings',
        subtitle: 'managesettings',
        desc: "Manage Settings",
        icon: AppImage.icfeedsettings,
        svgColor: const Color(0xFFDB414F),
        BoxColor: const Color(0xFF582B2F),
        BorderColor: const Color(0xFF5D1B1B),
      ),
    ];

    return Consumer<fetchAuthprovider>(
        builder: (context, providervalue, child) {
      return ValueListenableBuilder(
          valueListenable: ThemeStore.isDarkNotifier,
          builder: (context, value, child) {
            final isDark = ThemeStore.isDark;
            final bgColor =
                isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
            final boxColor =
                isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
            final borderColor =
                isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
            final bannerborderColor =
                isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
            final TextColor =
                isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
            final highlihtColor =
                isDark ? Color(0XFF555555) : const Color(0xFF555555);

            return ValueListenableBuilder(
                valueListenable: Hive.box(HiveBoxes.appBox).listenable(
                  keys: [AppSettingsHiveService.isLoggedIn],
                ),
                builder: (context, value, child) {
                  final bool loggedin = AppSettingsHiveService.getLoggedIn();

                  return Scaffold(
                    backgroundColor: bgColor,
                    appBar: AppBar(
                      toolbarHeight: 45,
                      backgroundColor: bgColor,
                      title: Image.asset(
                        AppImage.lookitlogotext,
                        height: 60,
                        width: 80,
                      ),
                      actions: [
                        // GestureDetector(
                        //     onTap: () async {
                        //       context.read<fetchAuthprovider>().fetchProfile();
                        //     },
                        //     child: Icon(Icons.face)),
                        InkWell(
                          onTap: () {
                            navigatePush(context, const NotificationListPage());
                          },
                          child: NotificationIcon(),
                        ),
                        const SizedBox(width: 5),
                        SunMoonToggle(
                            isDark: isDark, onToggle: ThemeStore.toggle),
                        const SizedBox(width: 10),
                      ],
                    ),
                    body: Consumer<HomeProvider>(builder: (_, p, __) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          providervalue.fetchProfile();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: SingleChildScrollView(
                            child: RefreshIndicator(
                              onRefresh: () async {
                                providervalue.fetchProfile();
                              },
                              child: Column(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      // Handle tap, e.g., navigate to creator account details
                                      print(
                                          "Creator Account tapped! Navigating to details...");
                                      print(
                                          "Creator Account tapped! Navigating to details...");
                                      if (!loggedin) {
                                        showLoginBottomSheet();
                                      } else {
                                        navigatePush(context, Profileview());
                                      }

                                      // navigatePush(context, Accountscreen());
                                    },
                                    child: Container(
                                      height: 100,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        image: DecorationImage(
                                            image: AssetImage(
                                                AppImage.createraccount),
                                            fit: BoxFit.cover),
                                        border: Border.all(
                                            color: bannerborderColor, width: 1),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Stack(
                                            children: [
                                              Container(
                                                height: 60,
                                                width: 60,
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color:
                                                      const Color(0xFF2A1A4A),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFF7C3AED),
                                                    width: 1,
                                                  ),
                                                  image: (Constants
                                                              .strprofileicon
                                                              .isNotEmpty &&
                                                          Constants
                                                                  .strprofileicon !=
                                                              "null")
                                                      ? DecorationImage(
                                                          image: NetworkImage(
                                                              Constants
                                                                  .strprofileicon),
                                                          fit: BoxFit.cover,
                                                        )
                                                      : null,
                                                ),
                                                child: (Constants.strprofileicon
                                                            .isEmpty ||
                                                        Constants
                                                                .strprofileicon ==
                                                            "null")
                                                    ? const Icon(
                                                        Icons.person,
                                                        color: Colors.white,
                                                        size: 40,
                                                      )
                                                    : null,
                                              ),
                                              Positioned(
                                                bottom: 7,
                                                right: 7,
                                                child: Container(
                                                  height: 15,
                                                  width: 15,
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          width: 0.5,
                                                          color: Colors.white),
                                                      color: Colors.green,
                                                      shape: BoxShape.circle),
                                                ),
                                              )
                                            ],
                                          ),
                                          Expanded(
                                              flex: 4,
                                              child: Stack(
                                                children: [
                                                  Container(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 16),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            Constants.strUserName ==
                                                                    ""
                                                                ? "User"
                                                                : Constants
                                                                    .strUserName,
                                                            style: GoogleFonts
                                                                .poppins(
                                                              fontSize: 17,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: Color
                                                                  .fromARGB(
                                                                      255,
                                                                      255,
                                                                      255,
                                                                      255),
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            height: 4,
                                                          ),
                                                          Text(
                                                            Constants.strcity ==
                                                                    ""
                                                                ? ""
                                                                : Constants
                                                                    .strcity,
                                                            style: GoogleFonts
                                                                .poppins(
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color: Color(
                                                                  0xFFA1A1A1),
                                                            ),
                                                          ),
                                                        ],
                                                      )),
                                                  Align(
                                                      alignment:
                                                          Alignment.topRight,
                                                      child: Container(
                                                          height: 30,
                                                          width: 30,
                                                          margin:
                                                              const EdgeInsets
                                                                  .only(
                                                                  right: 5,
                                                                  top: 5),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Color(
                                                                0xFF2A1A4A),
                                                            shape:
                                                                BoxShape.circle,
                                                            border: Border.all(
                                                                color: Color(
                                                                    0xFF7C3AED),
                                                                width: 2),
                                                          ),
                                                          child:
                                                              GestureDetector(
                                                                  onTap: () {
                                                                    if (!loggedin) {
                                                                      showLoginBottomSheet();
                                                                    } else {
                                                                      navigatePush(
                                                                          context,
                                                                          Updateprofile());
                                                                    }
                                                                  },
                                                                  child: Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .topRight,
                                                                    child:
                                                                        Center(
                                                                      child: SvgPicture.asset(
                                                                          height:
                                                                              20,
                                                                          width:
                                                                              20,
                                                                          AppImage
                                                                              .ic_edit,
                                                                          color:
                                                                              Color(0xFFC084FC)),
                                                                    ),
                                                                  ))))
                                                ],
                                              )),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          "MY ACCOUNT",
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF7B2CBF),
                                          ),
                                        )),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    child: Column(
                                      children: [
                                        ValueListenableBuilder(
                                            valueListenable: Hive.box(
                                                    SaveposterHiveService
                                                        .boxName)
                                                .listenable(),
                                            builder: (context, value, child) {
                                              final savedpostcount =
                                                  value.length;

                                              return naviagtecontainer(
                                                  context: context,
                                                  borderColor: borderColor,
                                                  boxcolor: boxColor,
                                                  TextColor: TextColor,
                                                  highlihtColor: highlihtColor,
                                                  item: accountOptions[0],
                                                  ontap: () {
                                                    navigatePush(context,
                                                        Savedposterslist());
                                                  },
                                                  countdetails:
                                                      '$savedpostcount contents saved');
                                            }),
                                        naviagtecontainer(
                                            context: context,
                                            borderColor: borderColor,
                                            boxcolor: boxColor,
                                            TextColor: TextColor,
                                            highlihtColor: highlihtColor,
                                            item: accountOptions[1],
                                            ontap: () {
                                              navigatePush(context,
                                                  Readinghistorylist());
                                            },
                                            countdetails:
                                                accountOptions[1].desc),
                                        ValueListenableBuilder<
                                            Box<FollowedChannel>>(
                                          valueListenable: FollowHiveService.box
                                              .listenable(),
                                          builder: (context, box, child) {
                                            return naviagtecontainer(
                                              context: context,
                                              borderColor: borderColor,
                                              boxcolor: boxColor,
                                              TextColor: TextColor,
                                              highlihtColor: highlihtColor,
                                              item: accountOptions[2],
                                              ontap: () {
                                                if (!loggedin) {
                                                  showLoginBottomSheet();
                                                } else {
                                                  navigatePush(
                                                      context, Followerslist());
                                                }
                                              },
                                              countdetails:
                                                  "${box.length} creators followed",
                                            );
                                          },
                                        ),
                                        naviagtecontainer(
                                            context: context,
                                            borderColor: borderColor,
                                            boxcolor: boxColor,
                                            TextColor: TextColor,
                                            highlihtColor: highlihtColor,
                                            item: accountOptions[3],
                                            ontap: () {
                                              navigatePush(context,
                                                  SettingsScreenpage());
                                            },
                                            countdetails:
                                                accountOptions[3].desc)
                                      ],
                                    ),
                                  ),
                                  Container(
                                    child: ValueListenableBuilder(
                                      valueListenable:
                                          Hive.box<UserProfileModel>(
                                                  HiveBoxes.userBox)
                                              .listenable(),
                                      builder: (context,
                                          Box<UserProfileModel> box, _) {
                                        final user = UserHiveService.getUser();
                                        final String isCreator =
                                            user?.isCreater?.toString() ?? "";

                                        if (isCreator == "suspended") {
                                          return _ContactSupportButton(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AccountSuspendedPage(),
                                                ),
                                              );
                                            },
                                          );
                                        }

                                        if (isCreator == "pending") {
                                          return _VerificationPendingButton(
                                            onTap: () {
                                              navigatePush(context,
                                                  ChannelPendingApprovalPage());
                                            },
                                          );
                                        }

                                        if (isCreator == "approved") {
                                          return GestureDetector(
                                            onTap: () {
                                              navigatePush(
                                                  context, Createrdashboard());
                                            },
                                            child: Container(
                                              height: 60,
                                              width: double.maxFinite,
                                              margin: EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 5),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                gradient: const LinearGradient(
                                                  begin: Alignment.centerLeft,
                                                  end: Alignment.centerRight,
                                                  colors: [
                                                    Color(0xFF720A84),
                                                    Color(0xFFCA11EA),
                                                  ],
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  "Become a Creator Dashboard",
                                                  style: GoogleFonts.dmSans(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        const Color(0xFFFFFFFF),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        return GestureDetector(
                                          onTap: () {
                                            if (!loggedin) {
                                              showLoginBottomSheet();
                                              return;
                                            } else if (isCreator == "" ||
                                                isCreator == "null") {
                                              navigatePush(
                                                  context, OnboardingFlow());
                                            }
                                          },
                                          child: Container(
                                            height: 175,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              image: const DecorationImage(
                                                image: AssetImage(
                                                    AppImage.createrchannel),
                                                fit: BoxFit.fitWidth,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              border: Border.all(
                                                  color: bannerborderColor,
                                                  width: 2),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "FOR YOU",
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: const Color(
                                                            0xFFC084FC),
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 5,
                                                          vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF2A1050),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFF4A2080),
                                                          width: 2,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        "New",
                                                        style:
                                                            GoogleFonts.dmSans(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: const Color(
                                                              0xFFC084FC),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  "Become a Creator",
                                                  style: GoogleFonts
                                                      .playfairDisplay(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w400,
                                                    color:
                                                        const Color(0xFFF0EEFF),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  "Share your voice. Build your audience. Earn from your stories.",
                                                  style: GoogleFonts.dmSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,
                                                    color:
                                                        const Color(0xFF7A6A9A),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                if (isCreator == "" ||
                                                    isCreator == "null")
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 8),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFF7C3AED),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Text(
                                                      "Start Creating Now",
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    height: 100,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                });
          });
    });
  }
}

Widget naviagtecontainer(
    {required BuildContext context,
    required Setting item,
    required VoidCallback ontap,
    required String countdetails,
    required Color boxcolor,
    required Color borderColor,
    required Color TextColor,
    required Color highlihtColor}) {
  return GestureDetector(
    onTap: ontap,
    child: Container(
      height: 65,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: boxcolor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            margin: const EdgeInsets.only(left: 10),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              color: item.BoxColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(width: 1, color: item.BorderColor),
            ),
            child: SvgPicture.asset(
              item.icon,
              height: 16,
              width: 16,
              color: item.svgColor,
            ),
          ),
          // Icon(item.title ?? "", color: Colors.black87),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: TextColor),
                ),
                Text(
                  countdetails,
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: highlihtColor),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
        ],
      ),
    ),
  );
}

class RPSCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Path path_0 = Path();
    path_0.moveTo(17.293, 1.45215);
    path_0.cubicTo(18.9173, 0.514326, 20.9186, 0.514326, 22.543, 1.45215);
    path_0.lineTo(36.4619, 9.4873);
    path_0.cubicTo(38.0862, 10.4251, 39.0868, 12.1587, 39.0869, 14.0342);
    path_0.lineTo(39.0869, 30.1064);
    path_0.cubicTo(39.0868, 31.982, 38.0862, 33.7155, 36.4619, 34.6533);
    path_0.lineTo(22.543, 42.6885);
    path_0.cubicTo(20.9186, 43.6263, 18.9173, 43.6263, 17.293, 42.6885);
    path_0.lineTo(3.37402, 34.6533);
    path_0.cubicTo(1.74977, 33.7155, 0.749107, 31.982, 0.749023, 30.1064);
    path_0.lineTo(0.749023, 14.0342);
    path_0.cubicTo(0.749107, 12.1587, 1.74977, 10.4251, 3.37402, 9.4873);
    path_0.lineTo(17.293, 1.45215);
    path_0.close();

    Paint paint_0_stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03750000;
    paint_0_stroke.color = Color(0xff9854ED).withOpacity(1.0);
    canvas.drawPath(path_0, paint_0_stroke);

    Paint paint_0_fill = Paint()..style = PaintingStyle.fill;
    paint_0_fill.color = Color(0xff440E99).withOpacity(1.0);
    canvas.drawPath(path_0, paint_0_fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class Setting {
  final String title;
  final String subtitle;
  final String icon;
  final String desc;
  final Color svgColor;
  final Color BoxColor;
  final Color BorderColor;

  Setting(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.desc,
      required this.svgColor,
      required this.BoxColor,
      required this.BorderColor});
}

class _ContactSupportButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ContactSupportButton({required this.onTap});

  @override
  State<_ContactSupportButton> createState() => _ContactSupportButtonState();
}

class _ContactSupportButtonState extends State<_ContactSupportButton>
    with TickerProviderStateMixin {
  late final AnimationController _pingController;
  late final AnimationController _dotController;
  late final AnimationController _shimmerController;

  late final Animation<double> _pingScale;
  late final Animation<double> _pingOpacity;
  late final Animation<double> _dotOpacity;
  late final Animation<double> _shimmerSlide;

  @override
  void initState() {
    super.initState();

    _pingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _pingScale = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
    _pingOpacity = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
    _dotOpacity = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _dotController, curve: Curves.easeInOut),
    );
    _shimmerSlide = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pingController.dispose();
    _dotController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge(
            [_pingController, _dotController, _shimmerController]),
        builder: (_, __) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF3C096C),
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              children: [
                // ── Shimmer sweep ────────────────────────────────
                Positioned.fill(
                  child: FractionalTranslation(
                    translation: Offset(_shimmerSlide.value, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.4,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Color(0x14FFFFFF),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Content row ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // Ping icon
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.scale(
                              scale: _pingScale.value,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFE24B4A)
                                      .withOpacity(_pingOpacity.value),
                                ),
                              ),
                            ),
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFE24B4A),
                              ),
                              child: const Icon(
                                Icons.headset_mic_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            // Live dot
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF4ADE80)
                                      .withOpacity(_dotOpacity.value),
                                  border: Border.all(
                                    color: const Color(0xFF3C096C),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 14),

                      // Labels
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Account Has been Suspended',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Please Contact our teamS',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Arrow
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VerificationPendingButton extends StatefulWidget {
  final VoidCallback onTap;
  const _VerificationPendingButton({required this.onTap});

  @override
  State<_VerificationPendingButton> createState() =>
      _VerificationPendingButtonState();
}

class _VerificationPendingButtonState extends State<_VerificationPendingButton>
    with TickerProviderStateMixin {
  late final AnimationController _pingController;
  late final AnimationController _dotController;
  late final AnimationController _shimmerController;
  late final AnimationController _spinController;

  late final Animation<double> _pingScale;
  late final Animation<double> _pingOpacity;
  late final Animation<double> _dotOpacity;
  late final Animation<double> _shimmerSlide;

  @override
  void initState() {
    super.initState();

    _pingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _pingScale = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
    _pingOpacity = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
    _dotOpacity = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _dotController, curve: Curves.easeInOut),
    );
    _shimmerSlide = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pingController.dispose();
    _dotController.dispose();
    _shimmerController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pingController,
          _dotController,
          _shimmerController,
          _spinController,
        ]),
        builder: (_, __) {
          return Container(
            height: 72,
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF3C096C),
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              children: [
                // ── Shimmer sweep ─────────────────────────────
                Positioned.fill(
                  child: FractionalTranslation(
                    translation: Offset(_shimmerSlide.value, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.4,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Color(0x12FFFFFF),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Content ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // Ping icon
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.scale(
                              scale: _pingScale.value,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFEF9F27)
                                      .withOpacity(_pingOpacity.value),
                                ),
                              ),
                            ),
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFEF9F27),
                              ),
                              child: const Icon(
                                Icons.access_time_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            // Blinking yellow dot
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFACC15)
                                      .withOpacity(_dotOpacity.value),
                                  border: Border.all(
                                    color: const Color(0xFF3C096C),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 14),

                      // Labels + badge
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verification pending',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Our team is reviewing your details',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Spinning badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFEF9F27).withOpacity(0.22),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      const Color(0xFFEF9F27).withOpacity(0.5),
                                  width: 0.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  RotationTransition(
                                    turns: _spinController,
                                    child: const Icon(
                                      Icons.refresh_rounded,
                                      size: 11,
                                      color: Color(0xFFFAC775),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Usually 24–48 hrs',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFFFAC775),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Arrow
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
