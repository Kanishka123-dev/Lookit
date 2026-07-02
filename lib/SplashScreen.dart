import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:app_links/app_links.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/app_notification.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboardingscreen.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_services/APIServices.dart';
import 'core/APIConfig.dart';
import 'core/utils/AppDateUtils.dart';
import 'core/utils/AppNavigator.dart';
import 'core/utils/Constants.dart';
import 'core/utils/PreferencesManager.dart';
import 'core/utils/Support.dart';
import 'core/widgets/WidgetPopup.dart';
import 'core/widgets/WidgetSupport.dart';
import 'models/ModelCalendar.dart';
import 'models/ResultInfoNotification.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  late Animation<double> _fadeAnimation;
  int randomIndex = 0;
  bool showFullScreenGod = false;
  List<ResInfoNotification> listNotification = [];
  bool isAPILoading = true;

  Future<void> checkAndUpdate() async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      print(updateInfo);

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        print("show");
        if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          await InAppUpdate.startFlexibleUpdate();
          await InAppUpdate.completeFlexibleUpdate();
        }
      }
    } catch (e) {
      print("Update check failed: $e");
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      _checkInternet();

      context.read<HomeProvider>().fetchTrendingNews();
      context.read<HomeProvider>().fetchTrendingArticle();
      context.read<HomeProvider>().fetchPoster();
      context.read<HomeProvider>().fetchBreakingnews();
      context.read<HomeProvider>().fetchSpotlightArticle();
      context.read<HomeProvider>().fetchEntertainmentArticle();
      context.read<HomeProvider>().fetchPollquestion();
      context.read<HomeProvider>().loadNotifications();

      context.read<FollowStore>().initFollowingFromApi();
      context.read<FollowStore>().initarticleLikeFromApi();
      context.read<FollowStore>().initpostLikeFromApi();
    });
  }

  Future<void> _checkInternet() async {
    final box = Hive.box('appBox');
    Constants.isLoggedIn = box.get('isloggedin', defaultValue: false);
    print(Constants.isLoggedIn);

    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();

    if (APIConfig.authToken == "") {
      box.put('isloggedin', false);
      print("not logged in");
    } else {
      box.put('isloggedin', true);
      print("logged in");
    }

    final result = await isInternetAvailable();
    if (result) {
      accessSetting();
      initDeepLinks();
    } else {
      loadMonth(context);
    }
  }

  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();

    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      debugPrint('onAppLink: $uri');
      openAppLink(uri);
    });
  }

  void openAppLink(Uri uri) {
    _processLink(uri.toString());
    // _navigatorKey.currentState?.pushNamed(uri.fragment);
  }

  Future<void> _processLink(String link) async {
    if (link.contains("article-detail")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "DEEPLINK-ARTICLE";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      print("deeplinkworkarticle ${splitLink[splitLink.length - 1]}");
      print(Constants.notificationId);
      await _fetchPostartId(Constants.notificationId);
    }
    if (link.contains("DAY-CALENDER")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "DAY-CALENDER";
      Constants.notificationId = splitLink[splitLink.length - 2];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      print("DAY-CALENDER ${splitLink[splitLink.length - 2]}");
      // print(Constants.notificationId);
      // await _fetchPostartId(Constants.notificationId);
    }
    if (link.contains("refer-detail")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "REFERRAL-PAGE";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      print(" ${splitLink[splitLink.length - 1]}");
      print(Constants.notificationId);
    }

    if (link.contains("poll-question")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      print(" ${splitLink[splitLink.length - 1]}");
      print(Constants.notificationId);
    }
    if (link.contains("post-detail")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "DEEPLINK-POST";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      print("deeplinkworkpost -- ${splitLink[splitLink.length - 1]}");
      await _fetchPostwithId(Constants.notificationId);
    }
    if (link.contains("spiritual-info")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "DEEPLINK-SPIRITUAL-INFO";
      Constants.notificationId = splitLink[splitLink.length - 2];
      Constants.notificationImage = "";
      Constants.notificationContent = splitLink[splitLink.length - 1];
    }
    if (link.contains("schedule-info/")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "DEEPLINK-SCHEDULE-INFO";
      Constants.notificationId = splitLink[splitLink.length - 2];
      Constants.notificationImage = "";
      Constants.notificationContent = splitLink[splitLink.length - 1];
    }
    if (link.contains("rasi-palan")) {
      Constants.notificationType = "RASI-PALAN";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
    if (link.contains("sani-peyarchi")) {
      Constants.notificationType = "SANI-PEYARCHI";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
    if (link.contains("rasi-common")) {
      Constants.notificationType = "RASI-COMMON";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
    if (link.contains("rasi-details-weekly")) {
      Constants.notificationType = "DEEPLINK-WEEKLYRASI-PALAN";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
    if (link.contains("rasi-details-monthly")) {
      Constants.notificationType = "DEEPLINK-MONTHRASI-PALAN";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
    if (link.contains("rasi-details-yearly")) {
      Constants.notificationType = "DEEPLINK-YEARRASI-PALAN";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
  }

  Future<void> _fetchPostwithId(String title) async {
    // final response = await http
    //     .get(Uri.parse('https://tnreaders.in/api/user/getupdatepostid/$title'));
    final response = await http.get(Uri.parse(
        'https://${APIConfig.appURL}/api/user/getupdatepostid/$title'));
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
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchPostartId(String title) async {
    final response = await http
        .get(Uri.parse('https://tnreaders.in/api/user/getpostid/$title'));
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
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage("assets/images/onboard/splashback.webp"),
                fit: BoxFit.cover)
            // gradient: LinearGradient(
            //     begin: Alignment.topLeft,
            //     end: Alignment.bottomRight,
            //     colors: [
            //   Color(0xFFB938DA),
            //   Color(0xFF3B1872),
            //   Color(0xFF3B1872)
            // ])
            ),
        child: Lottie.asset("assets/lottie/lookittwo.json",
            fit: BoxFit.cover, repeat: false));
  }

  prepareDays() {
    List<String> enDayList = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    List<String> tmDayList = ["ஞா", "தி", "செ", "பு", "வி", "வெ", "ச"];

    List<DayElement> dayNames = [];
    for (var i = 0; i < enDayList.length; i++) {
      dayNames.add(DayElement(
          date: enDayList[i],
          tamilDate: tmDayList[i],
          tamilMonth: '',
          day: '',
          tamilDay: '',
          type: 'header',
          specialDay: [],
          govtholiday: '',
          Emptyday: ''));
    }
    return dayNames;
  }

  loadMonth(context) async {
    final box = Hive.box('appBox');
    final bool onboardingDone = box.get('onboardingDone', defaultValue: false);
    Constants.Applanguage = box.get('Applanguage', defaultValue: "English");
    bool _isDark = Hive.box('appbox').get('isDarkmode', defaultValue: false);
    print(Constants.Applanguage);

    subscribeToTopic();
    Constants.calendarData.clear();

    setState(() {
      showFullScreenGod = true;
    });

    final String jsonString =
        await rootBundle.loadString('assets/json/month2025.json');
    final jsonData = json.decode(jsonString);
    ModelCalendar data = ModelCalendar.fromJson(jsonData);
    for (var month in data.calendar) {
      List<DayElement> dayElement = [];
      var dateElement = month.days;
      var start = false;
      dayElement.addAll(prepareDays());
      for (var date in dateElement) {
        for (var day in Constants.daysName) {
          if (!start && day != date.day) {
            var days = DayElement(
                date: "",
                tamilDate: '',
                tamilMonth: '',
                day: '',
                tamilDay: '',
                type: 'empty',
                specialDay: [],
                govtholiday: '',
                Emptyday: '');
            dayElement.add(days);
          } else {
            start = true;
          }
        }
        dayElement.add(date);
      }
      var index =
          Constants.daysName.indexOf(dayElement[dayElement.length - 1].day);
      var nextMonthDate = 1;
      for (var i = index; i < 6; i++) {
        var days = DayElement(
            date: (nextMonthDate++).toString(),
            tamilDate: '',
            tamilMonth: '',
            day: '',
            tamilDay: '',
            type: 'empty',
            specialDay: [],
            govtholiday: '',
            Emptyday: '');
        dayElement.add(days);
      }

      month.days = dayElement;
      Constants.calendarData.add(month);
      navigatePushAndRemoveUntil(context, Mainpage());
      // Future.delayed(Duration(seconds: 0), () async {
      //   if (!onboardingDone) {
      //     // Navigate to onboarding screen
      //     navigatePushAndRemoveUntil(context, OnboardingPage());
      //   } else if (onboardingDone) {
      //     // Default navigation

      //   }
      // });
    }
  }

  // void showGodSplashImage({required BuildContext context}) {
  //   var dialog = AlertDialog(
  //       backgroundColor: Colors.transparent,
  //       elevation: 0,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
  //       surfaceTintColor: Color(0xAA808080),
  //       content: Image.asset(
  //         Constants.splashImages[randomIndex],
  //       ));

  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) => dialog,
  //     barrierDismissible: false,
  //   );
  // }

  // Future<List<ResPost>> _fetchRelatedNews(String postId) async {
  // showProgress(context);
  //   try {
  //     print('Fetching related news for post ID: $postId');
  //     final response = await http.get(
  //       Uri.parse('https://tnreaders.in/api/user/postdetailbyid?id=$postId'),
  //     );

  //     if (response.statusCode == 200) {
  //       print("success");
  //       final Map<String, dynamic> data = jsonDecode(response.body);

  //       // Current article
  //       ResPost idArticle = ResPost.fromJson(data["post"]);

  //       // Related posts
  //       final relatedPosts = data['relatedPosts'] as List<dynamic>? ?? [];

  //       // Combine: first the main article, then related ones
  //       final respost =
  //           relatedPosts.map((item) => ResPost.fromJson(item)).toList();
  //       respost.insert(0, idArticle);

  //       print("relatedPosts: ${relatedPosts.length}");
  //       print("respost total: ${respost.length}");
  //       hideProgress(context);
  //       return respost;
  //     } else {
  //       print('Failed to fetch related news. Status: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Error fetching related news: $e');
  //   }

  //   return [];
  // }

  accessSetting() async {
    print("article open5 ${Constants.appopen} / ${Constants.appopen}");
    await checkAndUpdate();
    loadMonth(context);
  }

  apiAccessTodayGodImage() {
    setState(() {
      isAPILoading = true;
    });
    APIServices()
        .getGodImage(AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10))
        .then((response) {
      listNotification = response.notificationcontent!;
      print(listNotification.length);
      setState(() {
        isAPILoading = false;
      });
    });
  }

  validateAppInfo(version) {
    if (Constants.versionId < int.parse(version)) {
      String strTitle = "Updates available";
      String strMessage = "";

      if (Platform.isAndroid) {
        strMessage = "New version of app is available in playstore.";
      } else {
        strMessage = "New version of app is available in appstore.";
      }

      customDoubleButtonPopup(
          context: context,
          strTitle: strTitle,
          strMessage: strMessage,
          yesButtonName: "Update",
          noButtonName: "Cancel",
          yesCallBack: (context) {
            if (Platform.isAndroid) {
              final url = Uri.parse(
                  "https://play.google.com/store/apps/details?id=com.makkal.calendar");
              launchInBrowser(url);
            } else {
              final url = Uri.parse(
                  "https://apps.apple.com/in/app/firstlook/id6474432241");
              launchInBrowser(url);
            }
            return null;
          },
          noCallBack: (context) {
            exit(0);
          });
    } else {
      loadMonth(context);
    }
  }

  subscribeToTopic() async {
    await FirebaseMessaging.instance.subscribeToTopic("MakkalCalendar");
    await FirebaseMessaging.instance.subscribeToTopic("MPeoplesNEWS");
  }
}
