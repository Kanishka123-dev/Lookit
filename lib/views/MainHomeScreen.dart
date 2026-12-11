import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/Providers/RewardProvider.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/utils/Googlesignservice.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/hive/Findandviewpost.dart';
import 'package:makkalcalendar/hive/article_detail_page.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/services/Notificationview.dart';
import 'package:makkalcalendar/views/Assets/AssetsDetailsScreen.dart';
import 'package:makkalcalendar/views/InfoNotificationScreen.dart';
import 'package:makkalcalendar/views/WhatsappStatusViewerScreen.dart';
import 'package:makkalcalendar/views/kurukal/ServiceKurukalListScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Referrallogin.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Marriagenatchathiram.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Numerlogy.dart';
import 'package:makkalcalendar/views/lookit/Calender/CalenderHome.dart';
import 'package:makkalcalendar/views/lookit/Calender/Daycalenderhome.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitexplore.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Monthlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasipalanmain.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Yearlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/weeklyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/share/Rewardpopup.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/Trendingpage.dart/TrendingPage.dart';
import 'package:makkalcalendar/views/lookit/Updates/Updatescreen.dart';
import 'package:makkalcalendar/views/more/MoreScreen.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/rasicommon.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/sanipeyarchi.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProviderListScreen.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import '../MyHomePage.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import '../Providers/BaseProvider.dart';
import '../api_services/APIServices.dart';
import '../core/res/AppColor.dart';
import '../core/res/AppImage.dart';
import '../core/res/AppStyle.dart';
import '../core/utils/AppDateUtils.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/Constants.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../core/widgets/WidgetText.dart';
import '../models/MenuList.dart';
import '../models/ResultInfoNotification.dart';
import '../onboard/LoginScreen.dart';
import '../onboard/ProfileScreen.dart';
import '../onboard/RegisterScreen.dart';
import 'AnmekaPathipu/AnmekaPathivalarScreen.dart';
import 'DashboardScreen.dart';
import 'HomeMenusScreen.dart';
import 'Kuduthal/schedule/ScheduleDetailsScreen.dart';
import 'Kuduthal/spiritual/SpiritualDetailsScreen.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart'; // for compute

enum Availability { loading, available, unavailable }

class MainHomeScreen extends StatelessWidget {
  const MainHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BaseProvider>(
      create: (context) => BaseProvider(context, "முகப்பு", ""),
      child: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainHomeScreenPage();
}

class _MainHomeScreenPage extends State<MainScreen> {
  String hometamilMonth = '';
  String articeid = '';
  String hometamilDay = '';
  String hometamilWeek = '';
  String humanFormat = '';
  String? username = "";
  String name = '';
  var currentTime;
  int initialIndex = 0;
  bool isLoggedin = false;
  int _tabChangesSinceInterstitial = 0;

  static const int _showInterstitialEvery = 3;

  var scaffoldKey = GlobalKey<ScaffoldState>();

  Future<bool> _onWillPop(BuildContext context) async {
    debugPrint("BACK BUTTON: _onWillPop called");
    int randomIndex = Random().nextInt(Constants.bottommenus.length);
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  Constants.bottommenus[randomIndex],
                  // height: 50,
                  // width: 200,
                ),
              ),
              Center(
                child: Text(
                  "Do you want to exit?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // EXPLORE BUTTON
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        debugPrint("EXIT POPUP: Explore tapped");

                        // Close the "Do you want to exit?" sheet
                        Navigator.of(context).pop();

                        // Show the interstitial, then stay on the current page.
                        // No onAdClosed callback, so there is no screen change.
                        AdMobHelper.showInterstitialarticlesection();
                      },
                      child: Container(
                        margin: const EdgeInsets.all(10),
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColor.colorwhite,
                        ),
                        child: Text(
                          "Explore",
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontSize: 13,
                            color: AppColor.colorPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // EXIT BUTTON
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        debugPrint("EXIT POPUP: Exit tapped");
                        Navigator.of(context).pop();
                        exit(0);
                      },
                      child: Container(
                        margin: const EdgeInsets.all(10),
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            width: 1.0,
                            color: AppColor.colorwhite,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: AppColor.colorPrimary,
                        ),
                        child: Text(
                          "Exit",
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontSize: 13,
                            color: AppColor.colorwhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    return false; // Prevent default back action
  }

  void _changeScreenWithInterstitial(String screen, BaseProvider provider) {
    if (provider.selectedMenu == screen) return;

    _tabChangesSinceInterstitial++;

    void continueNavigation() {
      if (!mounted) return;
      provider.updateScreen(screen);
    }

    if (_tabChangesSinceInterstitial >= _showInterstitialEvery) {
      _tabChangesSinceInterstitial = 0;

      AdMobHelper.showInterstitialarticlesection(
        onAdClosed: continueNavigation,
      );
    } else {
      continueNavigation();
    }
  }

  void showContentPopup({
    required BuildContext context,
    required String image,
    required String content,
  }) {
    var dialog1 = AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      surfaceTintColor: AppColor.colorWhite,
      content: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              appText(text: "Lookit", style: AppStyle.txtTitle),
              const SizedBox(height: 10),
              if (image != "" && image != "no-image")
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(image: NetworkImage(image)),
                  ),
                ),
              const SizedBox(height: 10),
              appText(
                text: content,
                style: AppStyle.txtFieldValue,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: popupSuccessButton(
                      context: context,
                      strButtonName: "Ok",
                      callback: () {
                        setState(() {
                          Navigator.pop(context);
                        });
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog1,
      barrierDismissible: false,
    );
  }

  Widget popupSuccessButton({
    required BuildContext context,
    required String strButtonName,
    required VoidCallback? Function() callback,
  }) {
    return Material(
      color: AppColor.colorPrimary,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        child: Container(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorPrimary, width: 0.5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: appText(
            text: strButtonName,
            textAlign: TextAlign.center,
            style: AppStyle.txtFieldHeader.copyWith(
              fontSize: 13,
              color: AppColor.colorWhite,
            ),
          ),
        ),
        onTap: () {
          FocusScope.of(context).unfocus();
          callback();
        },
      ),
    );
  }

  final List<String> _screenNames = [
    "Home",
    "Explore",
    "Trending",
    "Calender",
    "Account",
  ];

  // final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    AdMobHelper.loadInterstitialarticle();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      // await PreferenceManager.getNotificationContent();
      if (Constants.notificationType == "RASI") {
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        navigatePush(
          context,
          Panjangamscreen(showBottom: false, title: '', selectedTabIndex: 1),
        );
      } else if (Constants.notificationType == "INFO-NOTIFICATION") {
        Constants.notificationType = "";
        navigatePush(
          context,
          InfoNotificationScreen(id: Constants.notificationId),
        );
      } else if (Constants.notificationType == "CONTENT") {
        showContentPopup(
          context: context,
          image: Constants.notificationImage,
          content: Constants.notificationContent,
        );
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
      } else if (Constants.notificationType == "ARTICLE") {
        print("working");
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        // _fetchRelatedNews5(notificationId);
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //       builder: (context) => ArticleDetailPage(
        //         postId: notificationId,
        //         // categoryname: "",
        //       ),
        //     ));
      } else if (Constants.notificationType == "POSTERS") {
        print("working");
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Posterviewerpage(
              postId: notificationId,
              // categoryname: "",
            ),
          ),
        );
      } else if (Constants.notificationType == "NOTIFICATION") {
        print("working");
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NotificationDetailPage(
              id: int.parse(notificationId!),
              // categoryname: "",
            ),
          ),
        );
      } else if (Constants.notificationType == "CONTENT-GALLERY") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AssetsDetailsScreen(id: notificationId),
          ),
        );
      } else if (Constants.notificationType == "CONTENT-WHATSAPP") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AssetsDetailsScreen(id: notificationId),
          ),
        );
      } else if (Constants.notificationType == "DEEPLINK-ARTICLE") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        print("deeplink-article $notificationId");
        // await _fetchPostId(context, articeid);
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //       builder: (context) => ArticleDetailPage(
        //         postId: notificationId,
        //         // categoryname: "",
        //       ),
        //     ));
      } else if (Constants.notificationType == "DAY-CALENDER") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        print("$notificationId");
        // await _fetchPostId(context, articeid);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DayCalendarHome(
              mainDate: AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
            ),
          ),
        );
      } else if (Constants.notificationType == "MARRIAGE-ASPECT") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        print("$notificationId");
        // await _fetchPostId(context, articeid);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Marriagenatchathiram(),
            // DayCalendarHome(
            //       mainDate: AppDateUtils.getCurrentTime(
            //           AppDateUtils.DatePattern10),
            //     )
          ),
        );
      } else if (Constants.notificationType == "NUMERLOGY") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        print("$notificationId");
        // await _fetchPostId(context, articeid);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Numerlogy()),
        );
      } else if (Constants.notificationType == "RASIPAGE") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        // print("$notificationId");
        // await _fetchPostId(context, articeid);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Rasipalanmain()),
        );
      } else if (Constants.notificationType == "DEEPLINK-POST") {
        String notificationId = Constants.notificationId;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        print("deeplink-post");
        // await _fetchPostwithId(context, Constants.notificationId);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Posterviewerpage(
              postId: notificationId,
              // categoryname: "",
            ),
          ),
        );
      } else if (Constants.notificationType == "DEEPLINK-SPIRITUAL-INFO") {
        String notificationId = Constants.notificationId;
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        navigatePush(
          context,
          SpiritualDetailsScreen(
            type: notificationId,
            typeName: notificationContent,
          ),
        );
      } else if (Constants.notificationType == "REFERRAL-PAGE") {
        String notificationId = Constants.notificationId;
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        navigatePush(context, Referrallogin(id: notificationId));
      } else if (Constants.notificationType == "DEEPLINK-SCHEDULE-INFO") {
        String notificationId = Constants.notificationId;
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        navigatePush(
          context,
          ScheduleDetailsScreen(
            type: notificationId,
            typeName: notificationContent,
          ),
        );
      } else if (Constants.notificationType == "RASI-PALAN") {
        navigatePush(context, Rasipalanmain());
      } else if (Constants.notificationType == "SANI-PEYARCHI") {
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Uri uri = Uri.parse(notificationContent);
        String? id = uri.queryParameters["id"];
        String? tenure = uri.queryParameters["tenure"];

        navigatePush(context, Sanipeyarchi(id: convertToInteger(id)));
      } else if (Constants.notificationType == "RASI-COMMON") {
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";

        Uri uri = Uri.parse(notificationContent);
        String? id = uri.queryParameters["id"];

        navigatePush(context, Rasicommon(id: convertToInteger(id)));
      } else if (Constants.notificationType == "NOTIFICATION") {
        String notificationId = Constants.notificationId;
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
      } else if (Constants.notificationType == "DEEPLINK-MONTHRASI-PALAN") {
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        List<String> splitLink = notificationContent.split("/");

        String? id = splitLink[splitLink.length - 1];

        String? mainDate = splitLink[splitLink.length - 2];

        print(mainDate);
        print(id);
        print("deeplink-monthly-rasipalan");
        navigatePush(
          context,
          Monthlyrasipalan(date: mainDate, rasiid: id, title: "monthrasipalan"),
        );
      } else if (Constants.notificationType == "DEEPLINK-YEARRASI-PALAN") {
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        List<String> splitLink = notificationContent.split("/");

        String? id = splitLink[splitLink.length - 1];

        String? mainDate = splitLink[splitLink.length - 2];

        print(mainDate);
        print(id);
        print("deeplink-yearly-rasipalan");
        navigatePush(
          context,
          Yearlyrasipalan(date: mainDate, rasiid: id, title: "monthrasipalan"),
        );
      } else if (Constants.notificationType == "DEEPLINK-WEEKLYRASI-PALAN") {
        String notificationContent = Constants.notificationContent;
        Constants.notificationType = "";
        Constants.notificationId = "";
        Constants.notificationImage = "";
        Constants.notificationContent = "";
        List<String> splitLink = notificationContent.split("/");

        String? id = splitLink[splitLink.length - 1];

        String? mainDate = splitLink[splitLink.length - 2];

        print(mainDate);
        print(id);
        print("deeplink-WEEKLY-rasipalan");
        navigatePush(
          context,
          Weeklyrasipalan(date: mainDate, rasiid: id, title: "monthrasipalan"),
        );
      } else {
        var box = Hive.box('appBox');
        Constants.isLoggedIn = box.get('isloggedin');
        // print(Constants.isLoggedIn);
        await PreferenceManager.getUserInfo();
        // PreferenceManager.isLoggedIn().then((value) async {
        //   if (value) {
        //     Constants.isLoggedIn = value;
        //     if (APIConfig.authToken == "" || !Constants.isProfileCalled) {
        //       Constants.isProfileCalled = true;
        //       apiAccessUserInfo(context);
        //     }
        //   }
        // }
        // );
      }
    });
  }

  final _loginFormKey = GlobalKey<FormState>();
  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91', 'flag': '🇮🇳'},
    {'name': 'அமெரிக்கா', 'code': '+1', 'flag': '🇺🇸'},
    {'name': 'கனடா', 'code': '+1', 'flag': '🇨🇦'},
    {'name': 'யுகே', 'code': '+44', 'flag': '🇬🇧'},
    {'name': 'ஆஸ்திரேலியா', 'code': '+61', 'flag': '🇦🇺'},
  ];
  String? _selectedCountryCode = '+91';
  late TextEditingController _ttfMobileNumber = TextEditingController();
  bool isloading = false;

  // Future<void> googleSignIn() async {
  //   setState(() => isloading = true);

  //   try {
  //     final User? user = await LoginService().signInWithGooglecrendial();

  //     if (user == null) {
  //       throw Exception("Google sign-in cancelled");
  //     }

  //     debugPrint("Name : ${user.displayName}");
  //     debugPrint("Email: ${user.email}");
  //     debugPrint("Phone: ${user.phoneNumber}");
  //     debugPrint("Photo: ${user.photoURL}");

  //     final String deviceId = await getDeviceId();
  //     final String fcmToken = Constants.fcmToken ?? "";
  //     final String deviceInfo = "";

  //     final response = await APIServices().postMobilegooglelogin(
  //       user.displayName ?? "",
  //       user.email ?? "",
  //       user.phoneNumber ?? "",
  //       user.photoURL ?? "",
  //       deviceId,
  //       fcmToken,
  //       deviceInfo,
  //     );

  //     debugPrint(response.message);
  //     await _apiAccessUserInfo();
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Google Sign-In failed")),
  //     );
  //     debugPrint("Google SignIn Error: $e");
  //   } finally {
  //     if (mounted) {
  //       setState(() => isloading = false);
  //     }
  //   }
  // }

  _apiAccessUserInfo() {
    APIServices().getAccessUserInfo().then((value) async {
      hideProgress(context);
      if (value.code == 200) {
        final box = Hive.box('appBox');
        await box.put('isloggedin', true);
        Constants.userInfo = value.data[0];
        print(Constants.userInfo.profileImage);
        await PreferenceManager.updateUserInfo(
          formatResponseData(Constants.userInfo.id.toString()),
          formatResponseData(Constants.userInfo.name.toString()),
          formatResponseData(Constants.userInfo.mobile.toString()),
          formatResponseData(Constants.userInfo.email.toString()),
          formatResponseData(Constants.userInfo.dob.toString()),
          formatResponseData(Constants.userInfo.referalCode.toString()),
          formatResponseData(Constants.userInfo.couponExist.toString()),
          formatResponseData(Constants.userInfo.userRights.toString()),
          formatResponseData(Constants.userInfo.contentRequest.toString()),
          formatResponseData(Constants.userInfo.userRole.toString()),
          formatResponseData(Constants.userInfo.profileImage.toString()),
          formatResponseData(Constants.userInfo.gender.toString()),
          formatResponseData(Constants.userInfo.marriagestatus.toString()),
          formatResponseData(Constants.userInfo.district.toString()),
          formatResponseData(Constants.userInfo.city.toString()),
          formatResponseData(Constants.userInfo.rasi.toString()),
          formatResponseData(Constants.userInfo.natchathiram.toString()),
          formatResponseData(Constants.userInfo.isCreater.toString()),
        );

        await PreferenceManager.getUserInfo();
        navigatePushAndRemoveUntil(context, MainHomeScreen());
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "error" ?? '');
      }
    });
  }

  Future<void> bottompopuplogin(String mobilenumber) async {
    setState(() => isloading = true);

    try {
      final String deviceId = await getDeviceId();
      final String fcmToken = Constants.fcmToken ?? "";

      final response = await APIServices().postMobilehomelogin(
        mobilenumber,
        deviceId,
        fcmToken,
      );
      debugPrint("Login response: ${response.message}");
      if (response.message == "usernotfound") {
        showDoubleButtonPopup(context);
        return;
      }
      _apiAccessUserInfo();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login failed")));
      debugPrint("Login Error: $e");
    } finally {
      if (mounted) {
        setState(() => isloading = false);
      }
    }
  }

  showDoubleButtonPopup(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "double_btn",
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 100),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔔 Title
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: AppColor.colorwhite,
                      border: Border.all(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(AppImage.lookitexcesmarkicon),
                  ),

                  const SizedBox(height: 12),

                  // 📝 Message
                  Text(
                    "No account found for this number. Let’s create one to continue.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 🔘 Buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColor.colorboxcolor,
                              border: Border.all(
                                color: AppColor.colorbordercolor,
                              ),
                            ),
                            child: Text(
                              "Cancel",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                color: AppColor.colorBlack,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            navigatePushAndRemoveUntil(context, LoginLookit());
                          },
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Color(0XFF540C97),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "Continue",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                color: AppColor.colorBlack,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  showLockedAnimatedBottomPopup(BuildContext context) {
    showGeneralDialog(
      context: context,

      barrierDismissible: false, // ❌ outside tap disable
      barrierColor: const Color.fromARGB(10, 0, 0, 0), // ✅ no black background
      transitionDuration: const Duration(milliseconds: 100),

      pageBuilder: (context, anim1, anim2) {
        return WillPopScope(
          onWillPop: () async => false,
          // navigatePop(context),
          // false, // ❌ back button disable
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(
                  context,
                ).viewInsets.bottom, // 🔥 keyboard fix
              ),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  // height: MediaQuery.of(context).size.height * 0.5,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  child: Form(
                    key: _loginFormKey,
                    child: Column(
                      // crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: 10),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Login",
                            textAlign: TextAlign.left,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Phone number',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.poppins(
                              color: AppColor.colorGray,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        // const SizedBox(height: 5),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColor.colorbordercolor,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                // 🇮🇳 FLAG / COUNTRY CODE → 20%
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField2<String>(
                                    isExpanded: true,
                                    value: _selectedCountryCode,
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 6,
                                      ),
                                    ),
                                    buttonStyleData: const ButtonStyleData(
                                      height: 35,
                                      padding: EdgeInsets.zero,
                                    ),
                                    dropdownStyleData: const DropdownStyleData(
                                      padding: EdgeInsets.zero,
                                    ),
                                    iconStyleData: const IconStyleData(
                                      iconSize: 18,
                                    ),
                                    items: _countries.map((country) {
                                      return DropdownMenuItem<String>(
                                        value: country['code'],
                                        alignment: Alignment.center,
                                        child: Text(
                                          country['flag'] ?? '',
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedCountryCode = value;
                                      });
                                    },
                                  ),
                                ),

                                VerticalDivider(
                                  color: AppColor.colorbordercolor,
                                  thickness: 1,
                                  width: 1,
                                ),

                                // const SizedBox(width: 10),

                                // 📱 MOBILE NUMBER → 80%
                                Expanded(
                                  flex: 8,
                                  child: TextFormField(
                                    controller: _ttfMobileNumber,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Please enter your Mobile Number',
                                      isDense: true,
                                      counterText: "", // 🔥 hide 0/10
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 10,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Mobile Number required';
                                      }
                                      if (value.length != 10) {
                                        return 'Enter valid 10 digit mobile number';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                height: 1,
                                color: AppColor.colorbordercolor,
                              ),
                            ),
                            Text(
                              "OR",
                              style: GoogleFonts.poppins(
                                color: AppColor.colorGray,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                height: 1,
                                color: AppColor.colorbordercolor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () {
                            // googleSignIn();
                          },
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColor.colorbordercolor,
                                width: 1.0,
                              ),
                            ),
                            margin: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 15,
                            ),
                            child: isloading
                                ? Center(child: CircularProgressIndicator())
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AppImage.lookitgoogleicon,
                                        width: 30,
                                        height: 30,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "Continue with Google",
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: 6),
                        GestureDetector(
                          onTap: () {
                            if (_loginFormKey.currentState!.validate()) {
                              bottompopuplogin(_ttfMobileNumber.text.trim());
                            }
                          },
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color.fromARGB(255, 117, 17, 211),
                                  Color.fromARGB(255, 105, 15, 189),
                                  Color(0XFF540C97),
                                ],
                              ),
                              color: Color(0XFF540C97),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Color(0XFFC1AAF0),
                                width: 1.0,
                              ),
                            ),
                            margin: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 15,
                            ),
                            alignment: Alignment.center,
                            child: isloading
                                ? Center(
                                    child: CircularProgressIndicator(
                                      color: AppColor.colorWhite,
                                    ),
                                  )
                                : Text(
                                    "Continue",
                                    style: GoogleFonts.poppins(
                                      color: AppColor.colorWhite,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },

      /// 🎬 Animation
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        final fade = Tween<double>(begin: 0, end: 1).animate(animation);

        return SlideTransition(
          position: slide,
          child: FadeTransition(opacity: fade, child: child),
        );
      },
    );
  }

  Future<void> _fetchPostId(BuildContext context, String title) async {
    final response = await http.get(
      Uri.parse('https://tnreaders.in/api/user/getpostid/$title'),
    );
    print(response);
    if (response.statusCode == 200) {
      var postResponse = json.decode(response.body);
      print(postResponse);
      articeid = postResponse["post_id"].toString();

      print(articeid);
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => ArticleDetailPage(postId: notificationIdonce
      //           // categoryname: "",
      //           ),
      //     ));
      // Future.delayed(Duration(seconds: 2), () async {

      // });
    } else {
      print('Failed to load post details. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
  }

  Future<void> _fetchPostwithId(BuildContext context, String title) async {
    final response = await http.get(
      Uri.parse('https://tnreaders.in/api/user/getupdatepostid/$title'),
    );
    print(response);
    if (response.statusCode == 200) {
      var postResponse = json.decode(response.body);
      print(postResponse);
      Constants.notificationId = postResponse["post_id"].toString();

      print(Constants.notificationId);
    } else {
      print('Failed to load post details. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> openWhatsApp() async {
    var phoneNumber = "+919487812715";
    var message = "நான் மக்கள் நாட்காட்டியில் சேர தயாராக இருக்கிறேன்.";
    final Uri whatsappUri = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      print("WhatsApp not installed.");
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   // BuildContext mainContext = context;
  //   final provider = Provider.of<BaseProvider>(context);
  //   return WillPopScope(
  //     // onWillPop: () async {
  //     //   if (provider.selectedMenu != "Home") {
  //     //     // 🔥 If not Home → Go to Home instead of exit
  //     //     provider.updateScreen("Home");
  //     //     return false;
  //     //   } else {
  //     //     // final shouldPop = await showDialog<bool>(
  //     //     //   context: context,
  //     //     //   builder: (context) => AlertDialog(
  //     //     //     title: const Text("Exit"),
  //     //     //     content: const Text("Are you sure you want to exit?"),
  //     //     //     actions: [
  //     //     //       TextButton(
  //     //     //         onPressed: () => Navigator.of(context).pop(false),
  //     //     //         child: const Text("No"),
  //     //     //       ),
  //     //     //       TextButton(
  //     //     //         onPressed: () => Navigator.of(context).pop(true),
  //     //     //         child: const Text("Yes"),
  //     //     //       ),
  //     //     //     ],
  //     //     //   ),
  //     //     // );
  //     //     // _onWillPop(context);

  //     //     // return shouldPop ?? false;
  //     //   }
  //     // },
  //     onWillPop: () => _onWillPop(context),
  //     child: Scaffold(
  //       key: scaffoldKey,
  //       body: Consumer<BaseProvider>(
  //         builder: (context, providerValue, child) => Stack(
  //           children: [
  //             Column(
  //               children: [
  //                 getSelectedScreen(
  //                   provider: provider,
  //                   screen: provider.selectedMenu,
  //                 ),
  //               ],
  //             ),
  //             if (Constants.showSplash) ...[],
  //           ],
  //         ),
  //       ),
  //       bottomNavigationBar: Consumer<BaseProvider>(
  //         builder: (context, providerValue, child) => ConvexAppBar(
  //           backgroundColor: const Color.fromARGB(214, 255, 255, 255),
  //           color: AppColor.colorBlack,
  //           activeColor: AppColor.colorPrimary,
  //           curveSize: 0,
  //           style: TabStyle.fixed,
  //           items: [
  //             TabItem(
  //               icon: SvgPicture.asset(
  //                 AppImage.lookitBottomHome,
  //                 height: 23,
  //                 width: 23,
  //                 colorFilter: const ColorFilter.mode(
  //                   AppColor.colorBlack,
  //                   BlendMode.srcIn,
  //                 ),
  //               ),
  //               activeIcon: SvgPicture.asset(
  //                 AppImage.lookitBottomHome,
  //                 height: 26,
  //                 width: 26,
  //                 color: AppColor.colorPrimary,
  //               ),
  //               title: "Home",
  //             ),
  //             TabItem(
  //               icon: SvgPicture.asset(
  //                 AppImage.lookitBottomcategory,
  //                 height: 23,
  //                 width: 23,
  //                 colorFilter: const ColorFilter.mode(
  //                   AppColor.colorBlack,
  //                   BlendMode.srcIn,
  //                 ),
  //               ),
  //               activeIcon: SvgPicture.asset(
  //                 AppImage.lookitBottomcategory,
  //                 height: 26,
  //                 width: 26,
  //                 color: AppColor.colorPrimary,
  //               ),
  //               title: 'Explore',
  //             ),
  //             TabItem(
  //               icon: SizedBox.shrink(),
  //               activeIcon: SizedBox.shrink(),
  //               title: '', // empty title
  //             ),

  //             // TabItem(
  //             //   icon: SvgPicture.asset(AppImage.lookitBottomtrending,
  //             //       height: 23,
  //             //       width: 23,
  //             //       colorFilter: const ColorFilter.mode(
  //             //           AppColor.colorBlack, BlendMode.srcIn)),
  //             //   activeIcon: Container(
  //             //     padding: EdgeInsets.all(3),
  //             //     decoration: BoxDecoration(
  //             //         borderRadius: BorderRadius.circular(50),
  //             //         color: AppColor.colorPrimary),
  //             //     child: SvgPicture.asset(
  //             //       AppImage.lookitBottomtrending,
  //             //       height: 26,
  //             //       width: 26,
  //             //       colorFilter: const ColorFilter.mode(
  //             //           AppColor.colorwhite, BlendMode.srcIn),
  //             //     ),
  //             //   ),
  //             //   // title: 'Trending'
  //             // ),
  //             TabItem(
  //               icon: SvgPicture.asset(
  //                 AppImage.lookitBottomtrending,
  //                 height: 23,
  //                 width: 23,
  //                 colorFilter: const ColorFilter.mode(
  //                   AppColor.colorBlack,
  //                   BlendMode.srcIn,
  //                 ),
  //               ),
  //               activeIcon: SvgPicture.asset(
  //                 AppImage.lookitBottomtrending,
  //                 height: 26,
  //                 width: 26,
  //                 color: AppColor.colorPrimary,
  //               ),
  //               title: 'Trending',
  //             ),
  //             TabItem(
  //               icon: SvgPicture.asset(
  //                 AppImage.lookitBottomupdates,
  //                 height: 23,
  //                 width: 23,
  //                 colorFilter: const ColorFilter.mode(
  //                   AppColor.colorBlack,
  //                   BlendMode.srcIn,
  //                 ),
  //               ),
  //               activeIcon: SvgPicture.asset(
  //                 AppImage.lookitBottomupdates,
  //                 height: 26,
  //                 width: 26,
  //                 color: AppColor.colorPrimary,
  //               ),
  //               title: 'Updates',
  //             ),
  //           ],
  //           initialActiveIndex: 0,
  //           // onTap: (int i) {
  //           //   if (i == 0) {
  //           //     providerValue.updateScreen("Home");
  //           //   } else if (i == 1) {
  //           //     providerValue.updateScreen("Explore");
  //           //   } else if (i == 2) {
  //           //     // Center button action → you can also showBottomSheetMenu
  //           //     // showBottomSheetMenu(mainContext: context);
  //           //     providerValue.updateScreen("");
  //           //   } else if (i == 3) {
  //           //     providerValue.updateScreen("Trending");
  //           //   } else if (i == 4) {
  //           //     providerValue.updateScreen("Updates");
  //           //   }
  //           // },
  //           onTap: (int i) {
  //             if (i == 0) {
  //               _changeScreenWithInterstitial("Home", providerValue);
  //             } else if (i == 1) {
  //               debugPrint("EXPLORE TAB: Tapped");
  //               AdMobHelper.showInterstitialarticlesection(
  //                 onAdClosed: () {
  //                   if (!mounted) return;
  //                   providerValue.updateScreen("Explore");
  //                 },
  //               );
  //             } else if (i == 2) {
  //               providerValue.updateScreen("");
  //             } else if (i == 3) {
  //               _changeScreenWithInterstitial("Trending", providerValue);
  //             } else if (i == 4) {
  //               _changeScreenWithInterstitial("Updates", providerValue);
  //             }
  //           },
  //         ),
  //       ),
  //       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
  //       floatingActionButton: SizedBox(
  //         width: 70, // ← custom width
  //         height: 70, // ← custom height
  //         child: FloatingActionButton(
  //           tooltip: 'Calendar',
  //           onPressed: () => navigatePush(context, CalenderHome()),

  //           backgroundColor: Colors.transparent,
  //           elevation: 0,

  //           // shape must be ShapeBorder → so we use CircleBorder
  //           shape: const CircleBorder(),

  //           child: Image.asset(
  //             AppImage.lookitBottomcalender,
  //             height: 60, // ← image size inside
  //             fit: BoxFit.contain,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    debugPrint("MAINSCREEN BUILD: PopScope version");
    final provider = Provider.of<BaseProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint("BACK BUTTON: PopScope fired, didPop=$didPop");
        if (didPop) return;
        _onWillPop(context);
      },
      child: Scaffold(
        key: scaffoldKey,
        body: Consumer<BaseProvider>(
          builder: (context, providerValue, child) => Stack(
            children: [
              Column(
                children: [
                  getSelectedScreen(
                    provider: provider,
                    screen: provider.selectedMenu,
                  ),
                ],
              ),
              if (Constants.showSplash) ...[],
            ],
          ),
        ),
        bottomNavigationBar: Consumer<BaseProvider>(
          builder: (context, providerValue, child) => ConvexAppBar(
            backgroundColor: const Color.fromARGB(214, 255, 255, 255),
            color: AppColor.colorBlack,
            activeColor: AppColor.colorPrimary,
            curveSize: 0,
            style: TabStyle.fixed,
            items: [
              TabItem(
                icon: SvgPicture.asset(
                  AppImage.lookitBottomHome,
                  height: 23,
                  width: 23,
                  colorFilter: const ColorFilter.mode(
                    AppColor.colorBlack,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  AppImage.lookitBottomHome,
                  height: 26,
                  width: 26,
                  color: AppColor.colorPrimary,
                ),
                title: "Home",
              ),
              TabItem(
                icon: SvgPicture.asset(
                  AppImage.lookitBottomcategory,
                  height: 23,
                  width: 23,
                  colorFilter: const ColorFilter.mode(
                    AppColor.colorBlack,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  AppImage.lookitBottomcategory,
                  height: 26,
                  width: 26,
                  color: AppColor.colorPrimary,
                ),
                title: 'Explore',
              ),
              TabItem(
                icon: const SizedBox.shrink(),
                activeIcon: const SizedBox.shrink(),
                title: '',
              ),
              TabItem(
                icon: SvgPicture.asset(
                  AppImage.lookitBottomtrending,
                  height: 23,
                  width: 23,
                  colorFilter: const ColorFilter.mode(
                    AppColor.colorBlack,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  AppImage.lookitBottomtrending,
                  height: 26,
                  width: 26,
                  color: AppColor.colorPrimary,
                ),
                title: 'Trending',
              ),
              TabItem(
                icon: SvgPicture.asset(
                  AppImage.lookitBottomupdates,
                  height: 23,
                  width: 23,
                  colorFilter: const ColorFilter.mode(
                    AppColor.colorBlack,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  AppImage.lookitBottomupdates,
                  height: 26,
                  width: 26,
                  color: AppColor.colorPrimary,
                ),
                title: 'Updates',
              ),
            ],
            initialActiveIndex: 0,
            onTap: (int i) {
              if (i == 0) {
                _changeScreenWithInterstitial("Home", providerValue);
              } else if (i == 1) {
                debugPrint("EXPLORE TAB: Tapped");
                AdMobHelper.showInterstitialarticlesection(
                  onAdClosed: () {
                    if (!mounted) return;
                    providerValue.updateScreen("Explore");
                  },
                );
              } else if (i == 2) {
                providerValue.updateScreen("");
              } else if (i == 3) {
                _changeScreenWithInterstitial("Trending", providerValue);
              } else if (i == 4) {
                _changeScreenWithInterstitial("Updates", providerValue);
              }
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox(
          width: 70,
          height: 70,
          child: FloatingActionButton(
            tooltip: 'Calendar',
            onPressed: () => navigatePush(context, CalenderHome()),
            backgroundColor: Colors.transparent,
            elevation: 0,
            shape: const CircleBorder(),
            child: Image.asset(
              AppImage.lookitBottomcalender,
              height: 60,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Widget getSelectedScreen({
    required BaseProvider provider,
    required String screen,
  }) {
    if (screen == "Home") {
      return Expanded(child: Container(child: Lookithome()));
    } else if (screen == "Explore") {
      return Expanded(child: Container(child: Lookitexplore()));
    } else if (screen == "Calender") {
      return Expanded(child: Container(child: HomeMenusScreen()));
    } else if (screen == "Updates") {
      return Expanded(child: Container(child: const Updatescreen()));
    } else if (screen == "Trending") {
      return Expanded(child: Container(child: const TrendingPage()));
    } else if (screen == "தகவல்") {
      return Expanded(child: Container(child: const MoreScreen()));
    } else {
      return Expanded(child: Container(child: const DashboardScreen()));
    }
  }

  Widget formatBottomTabs({
    required String title,
    required String icon,
    required VoidCallback? Function() onClick,
  }) {
    return Consumer<BaseProvider>(
      builder: (context, providerValue, child) => InkWell(
        onTap: () {
          onClick();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (providerValue.selectedMenu == title) ...[
              SvgPicture.asset(
                icon,
                height: 25,
                width: 25,
                colorFilter: const ColorFilter.mode(
                  AppColor.colorPrimary,
                  BlendMode.srcIn,
                ),
              ),
              appText(
                text: title,
                style: AppStyle.textStyleNormal.copyWith(
                  fontSize: 12,
                  color: AppColor.colorPrimary,
                ),
              ),
            ],
            if (providerValue.selectedMenu != title) ...[
              SvgPicture.asset(
                icon,
                height: 25,
                width: 25,
                colorFilter: const ColorFilter.mode(
                  AppColor.colorTextDark,
                  BlendMode.srcIn,
                ),
              ),
              appText(
                text: title,
                style: AppStyle.textStyleNormal.copyWith(
                  fontSize: 11,
                  color: AppColor.colorBlack,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget formatBottomCenterTabs({
    required String title,
    required String icon,
    required VoidCallback? Function() onClick,
  }) {
    return Consumer<BaseProvider>(
      builder: (context, providerValue, child) => GestureDetector(
        onTap: () {
          onClick();
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -15,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 8, color: AppColor.colormain),
                ),
                // padding: EdgeInsets.all(5),
                child: Center(
                  child: CircleAvatar(
                    backgroundColor: AppColor.colorPrimary,
                    radius: 30,
                    child: Icon(
                      Icons.calendar_month_outlined,
                      color: AppColor.colorWhite,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildGridViewLayout(Menu subMenu, double screenWidth, int len) {
    return Container(
      width: (screenWidth) / len,
      height: 135,
      decoration: BoxDecoration(
        border: Border.all(color: Color(0XF15A244D), width: 0.2),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 5, right: 5, top: 10, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(subMenu.image.toString(), height: 50),
            const SizedBox(height: 10),
            Text(
              subMenu.title,
              textAlign: TextAlign.center,
              style: AppStyle.txtFieldHeader.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> showBottomSheetMenu({required mainContext}) async {
    double screenWidth = MediaQuery.of(mainContext).size.width;

    List<Menu> listMenu1 = [
      Menu(
        title: "ஜோதிடர் தேடல்",
        image: "assets/images/main_menu/img_main_menu_31.webp",
        object: "ஜோதிடர் தேடல்",
      ),
      Menu(
        title: "மனையடி சாஸ்திரம்\nநிபுணர் தேடல்",
        image: "assets/images/main_menu/img_main_menu_32.webp",
        object: "மனையடி சாஸ்திரம்\nநிபுணர் தேடல்",
      ),
      Menu(
        title: "ஆன்மீக குருக்கள்",
        image: "assets/images/main_menu/img_main_menu_33.webp",
        object: "ஆன்மீக குருக்கள்",
      ),
      Menu(
        title: "ஜோதிடம் பாக்க",
        image: "assets/images/main_menu/img_main_menu_34.webp",
        object: "ஜோதிடம் பாக்க",
      ),
      Menu(
        title: "மனையடி சாஸ்திரம்\nநிபுணர் பாக்க",
        image: "assets/images/main_menu/img_main_menu_35.webp",
        object: "மனையடி சாஸ்திரம்\nநிபுணர் பாக்க",
      ),
      Menu(
        title: "ஆன்மீக பதிவாளர்",
        image: "assets/images/main_menu/img_main_menu_36.webp",
        object: "ஆன்மீக பதிவாளர்",
      ),
    ];

    final res = await showModalBottomSheet(
      context: mainContext,
      isScrollControlled: true,
      backgroundColor: AppColor.colorWhite,
      builder: (BuildContext cont) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 16.0, right: 16),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 0, right: 0),
                      child: InkWell(
                        onTap: () {
                          navigatePop(mainContext);
                        },
                        child: const Icon(
                          Icons.cancel,
                          size: 30,
                          color: AppColor.colorRed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            appText(
              text: "சேவைகள்",
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 18,
                decoration: TextDecoration.underline,
              ),
            ),
            SizedBox(height: 16),
            Wrap(
              children: List.generate(listMenu1.length, (index) {
                return InkWell(
                  onTap: () {
                    if (listMenu1[index].title == "ஆன்மீக குருக்கள்") {
                      navigatePop(mainContext);

                      navigatePush(
                        mainContext,
                        ServiceKurukalListScreen(
                          type: Constants.serviceTypeKurukal,
                        ),
                      );
                    }
                    if (listMenu1[index].title == "ஜோதிடர் தேடல்") {
                      navigatePop(mainContext);
                      if (Constants.isLoggedIn) {
                        navigatePush(
                          mainContext,
                          ServiceProviderListScreen(
                            type: Constants.serviceTypeJosiyar,
                          ),
                        );
                      } else {
                        navigatePush(mainContext, LoginScreen());
                      }
                    } else if (listMenu1[index].title == "ஜோதிடம் பாக்க") {
                      navigatePop(mainContext);
                      if (Constants.isLoggedIn) {
                        customDoubleButtonPopup(
                          context: mainContext,
                          strTitle: "ஜோதிடம் பாக்க",
                          strMessage: "நீங்கள் ஜோதிடரை அணுக நினைக்கிறீர்களா?",
                          yesButtonName: "Yes",
                          noButtonName: "No",
                          yesCallBack: (con) {
                            apiBookService(
                              mainContext,
                              Constants.serviceTypeJosiyar,
                            );
                          },
                          noCallBack: (con) {},
                        );
                      } else {
                        navigatePush(mainContext, LoginScreen());
                      }
                    } else if (listMenu1[index].title ==
                        "மனையடி சாஸ்திரம்\nநிபுணர் தேடல்") {
                      navigatePop(mainContext);
                      if (Constants.isLoggedIn) {
                        navigatePush(
                          mainContext,
                          ServiceProviderListScreen(
                            type: Constants.serviceTypeManaiyadiSasthiram,
                          ),
                        );
                      } else {
                        navigatePush(context, LoginScreen());
                      }
                    } else if (listMenu1[index].title ==
                        "மனையடி சாஸ்திரம்\nநிபுணர் பாக்க") {
                      navigatePop(mainContext);
                      if (Constants.isLoggedIn) {
                        customDoubleButtonPopup(
                          context: mainContext,
                          strTitle: "ஜோதிடம் பாக்க",
                          strMessage:
                              "நீங்கள் மனையடி சாஸ்திர நிபுணரை அணுக நினைக்கிறீர்களா?",
                          yesButtonName: "Yes",
                          noButtonName: "No",
                          yesCallBack: (con) {
                            apiBookService(
                              mainContext,
                              Constants.serviceTypeManaiyadiSasthiram,
                            );
                          },
                          noCallBack: (con) {},
                        );
                      } else {
                        navigatePush(mainContext, LoginScreen());
                      }
                    } else if (listMenu1[index].title == "ஆன்மீக பதிவாளர்") {
                      navigatePop(mainContext);
                      if (Constants.isLoggedIn) {
                        if (Constants.userInfo.userRole == "3" ||
                            Constants.userInfo.contentRequest == "Y") {
                          navigatePush(context, AnmekaPathivalarScreen());
                        } else if (Constants.userInfo.contentRequest == "") {
                          showAnmekamPopup(buildContext: context);
                        }
                      } else {
                        navigatePush(mainContext, LoginScreen());
                      }
                    }
                  },
                  child: buildGridViewLayout(listMenu1[index], screenWidth, 3),
                );
              }),
            ),
            SizedBox(height: 20),
          ],
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }

  void showAnmekamPopup({required BuildContext buildContext}) {
    var dialog1 = AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      surfaceTintColor: AppColor.colorWhite,
      content: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(AppImage.login, height: 100),
                  // appText(text: "மக்கள் நாட்காட்டி", style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                  const SizedBox(height: 20),
                  appText(
                    text:
                        "அன்பான ஆன்மீக செய்தியாளரே எங்களின் மக்கள் நாட்காட்டிக்கு உங்களை பெருமகிழ்வுடன் வரவேற்கிறோம்.\n\nஆன்மீக செய்தியாளராக இனைய விண்ணப்பிக்கவும்",
                    style: AppStyle.txtFieldValue,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  primaryButton(
                    context: buildContext,
                    strButtonName: "சமர்ப்பிக்கவும்",
                    callback: () {
                      navigatePop(buildContext);
                      apiSendRightsRequest(buildContext: buildContext);
                    },
                  ),
                ],
              ),
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0, right: 0),
                  child: InkWell(
                    onTap: () {
                      navigatePop(buildContext);
                    },
                    child: const Icon(
                      Icons.cancel,
                      size: 30,
                      color: AppColor.colorRed,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog1,
      barrierDismissible: false,
    );
  }

  apiSendRightsRequest({required BuildContext buildContext}) {
    var request = {'userId': Constants.strUserId, 'applyFrom': "calendarapp"};
    showProgress(buildContext);
    APIServices().getSendApplyForCreator(request).then((response) {
      hideProgress(buildContext);
      if (response.code == 200) {
        customSingleButtonPopup(
          context: buildContext,
          strTitle: "கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது",
          strMessage:
              "உங்கள் கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது, கோரிக்கை புதுப்பிக்கப்பட்டதும் உங்களுக்குத் தெரிவிப்போம்",
          yesButtonName: "Ok",
          okCallBack: (con) {
            apiAccessUserInfo(buildContext);
          },
        );
      }
    });
  }

  apiBookService(BuildContext buildContext, String typeId) {
    showProgress(buildContext);

    var bookingInfo = {
      'user_id': Constants.strUserId,
      'service_type_id': typeId,
      'provider_id': "0",
      'coins': "0",
    };

    APIServices().postBookService(bookingInfo).then((response) {
      hideProgress(buildContext);
      if (response.status == true) {
        customSingleButtonPopup(
          context: buildContext,
          strTitle: "Success!",
          strMessage:
              "Booking request sent successfully, Our team will contact you shortly",
          yesButtonName: "Ok",
          okCallBack: (context) {
            navigatePushAndRemoveUntil(context, MainHomeScreen());
          },
        );
      } else {}
    });
  }

  apiAccessUserInfo(BuildContext context) {
    APIServices().getAccessUserInfo().then((value) async {
      if (!mounted) return;
      if (value.code == 200) {
        Constants.userInfo = value.data[0];
        PreferenceManager.updateUserInfo(
          formatResponseData(Constants.userInfo.id.toString()),
          formatResponseData(Constants.userInfo.name.toString()),
          formatResponseData(Constants.userInfo.mobile.toString()),
          formatResponseData(Constants.userInfo.email.toString()),
          formatResponseData(Constants.userInfo.dob.toString()),
          formatResponseData(Constants.userInfo.referalCode.toString()),
          formatResponseData(Constants.userInfo.couponExist.toString()),
          formatResponseData(Constants.userInfo.userRights.toString()),
          formatResponseData(Constants.userInfo.contentRequest.toString()),
          formatResponseData(Constants.userInfo.userRole.toString()),
          formatResponseData(Constants.userInfo.profileImage.toString()),
          formatResponseData(Constants.userInfo.gender.toString()),
          formatResponseData(Constants.userInfo.marriagestatus.toString()),
          formatResponseData(Constants.userInfo.district.toString()),
          formatResponseData(Constants.userInfo.city.toString()),
          formatResponseData(Constants.userInfo.rasi.toString()),
          formatResponseData(Constants.userInfo.natchathiram.toString()),
          formatResponseData(Constants.userInfo.isCreater.toString()),
        );

        PreferenceManager.getUserInfo();

        // if (Constants.userInfo.userRole == "1" ||

        //     Constants.userInfo.userRole == "2" ||
        //     Constants.userInfo.userRole == "3") {
        //   String last10Digits = Constants.userInfo.mobile.length >= 10
        //       ? Constants.userInfo.mobile
        //           .substring(Constants.userInfo.mobile.length - 10)
        //       : Constants.userInfo.mobile;

        //   await FirebaseMessaging.instance.subscribeToTopic(last10Digits);
        // }

        //   if (Constants.userInfo.onBoarding == "0" ||
        //       Constants.userInfo.onBoarding == "") {
        //     Navigator.pushReplacement(
        //       context,
        //       MaterialPageRoute(builder: (context) => const RegisterScreen()),
        //     );
        //   } else if (Constants.userInfo.name == "") {
        //     Navigator.pushReplacement(
        //       context,
        //       MaterialPageRoute(builder: (context) => const ProfileScreen()),
        //     );
        //   } else {
        //     postUpdateDeviceInfo(buildContext: context);
        //   }
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  // Future<void> _fetchPostId(BuildContext context, String title) async {
  //   showProgress(context);
  //   final response = await http
  //       .get(Uri.parse('https://tnreaders.in/api/user/getpostid/$title'));
  //   print(response);
  //   if (response.statusCode == 200) {
  //     hideProgress(context);
  //     setState(() {
  //       var postResponse = json.decode(response.body);
  //       String postId = postResponse["post_id"].toString();
  //       if (postId != "0") {
  //         Navigator.push(
  //           context,
  //           MaterialPageRoute(
  //             builder: (context) => ArticleViewpage(
  //               postId: convertToInteger(postId),
  //             ),
  //           ),
  //         );
  //       } else {
  //         toast("Article Not Found");
  //       }
  //     });
  //   } else {
  //     hideProgress(context);
  //     print('Failed to load post details. Status code: ${response.statusCode}');
  //     print('Response body: ${response.body}');
  //   }
  // }

  postUpdateDeviceInfo({required BuildContext buildContext}) async {
    var fcm = await PreferenceManager.getPrefString(
      PreferenceManager.PREF_FCM_TOKEN,
      "",
    );
    if (fcm == "") {
      var strDeviceId = await getDeviceId();
      var strFCMToken = Constants.fcmToken;
      var strDeviceInfo = "";

      APIServices()
          .postUpdateDeviceInfo(strDeviceId, strFCMToken, strDeviceInfo)
          .then((value) {
            if (value.code == 200) {
              PreferenceManager.setPrefString(
                PreferenceManager.PREF_FCM_TOKEN,
                Constants.fcmToken,
              );
            }
          });
    }
  }

  apiAccessWhatsappStatus() {
    showProgress(context);
    APIServices()
        .getAccessWhatsappStatus(
          AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
        )
        .then((response) {
          List<ResInfoNotification> listNotification = [];
          listNotification = response.notificationcontent!;
          hideProgress(context);
          int length = listNotification.length;
          List<String> listImages = [];
          for (int i = 0; i < length; i++) {
            listImages.add(listNotification[i].fullImagePathUpdate.toString());
          }
          navigatePushCallBack(
            context,
            WhatsappStatusViewerScreen(imageIndex: 0, listImages: listImages),
          );
        });
  }
}

class menus {
  String id;
  String icon;
  String name;
  Color colorStart;
  Color colorEnd;
  int len;

  menus({
    required this.id,
    required this.icon,
    required this.name,
    required this.colorStart,
    required this.colorEnd,
    required this.len,
  });

  factory menus.fromJson(Map<String, dynamic> json) => menus(
    id: json["id"],
    icon: json["icon"],
    name: json["name"],
    colorStart: json["color_start"],
    colorEnd: json["color_end"],
    len: json["len"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "icon": icon,
    "name": name,
    "color_start": colorStart,
    "color_end": colorEnd,
    "len": len,
  };
}
