import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/calendar_provider.dart';
import 'package:makkalcalendar/Providers/PremiumProvider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/models/ResultInfoNotification.dart';
import 'package:makkalcalendar/onboardingscreen.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:provider/provider.dart';

class NewSplashscreen extends StatefulWidget {
  const NewSplashscreen({Key? key}) : super(key: key);

  @override
  _NewSplashscreenState createState() => _NewSplashscreenState();
}

class _NewSplashscreenState extends State<NewSplashscreen> {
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
        if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          await InAppUpdate.startFlexibleUpdate();
          await InAppUpdate.completeFlexibleUpdate();
        }
      }
    } catch (e) {
      // print("Update check failed: $e");
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) => _startup());
  }

  Future<void> _startup() async {
    debugPrint('SPLASH 1: Startup started');

    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();
    Constants.Applanguage = AppSettingsHiveService.getAppLanguage();
    Constants.isonboarding = AppSettingsHiveService.getOnboardingCompleted();

    debugPrint('SPLASH 2: Preferences loaded');
    debugPrint('SPLASH 3: Logged in = ${Constants.isLoggedIn}');
    debugPrint('SPLASH 4: Onboarding = ${Constants.isonboarding}');

    final hasInternet = await isInternetAvailable().timeout(
      const Duration(seconds: 10),
    );

    debugPrint('SPLASH 5: Internet check = $hasInternet');

    if (hasInternet) {
      debugPrint('SPLASH 6: Checking app update');

      await checkAndUpdate().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('SPLASH: Update check timed out');
        },
      );

      debugPrint('SPLASH 7: Update check completed');

      await initDeepLinks();
      debugPrint('SPLASH 8: Deep links initialized');

      await initnotification();
      debugPrint('SPLASH 9: Notifications initialized');

      _prefetchProviders();
      debugPrint('SPLASH 10: Providers started');
    }

    context.read<CalendarProvider>().load().catchError((e) {
      debugPrint('Calendar error: $e');
    });

    debugPrint('SPLASH 11: Navigating');

    if (!mounted) return;
    _navigate();
  }

  void _navigate() {
    if (!Constants.isonboarding) {
      navigatePushAndRemoveUntil(context, OnboardingPage());
    } else {
      navigatePushAndRemoveUntil(context, Mainpage());
    }
  }

  void _prefetchProviders() {
    if (!mounted) return;
    final home = context.read<HomeProvider>();
    home.fetchTrendingNews();
    home.fetchTrendingArticle();
    home.fetchPoster();
    home.fetchBreakingnews();
    home.fetchSpotlightArticle();
    home.fetchEntertainmentArticle();
    home.fetchPollquestion();
    home.loadNotifications();

    final auth = context.read<fetchAuthprovider>();
    auth.fetchProfile();

    final follow = context.read<FollowStore>();
    follow.initFollowingFromApi();
    follow.initarticleLikeFromApi();
    follow.initpostLikeFromApi();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> initnotification() async {
    if (Constants.notificationType == "ARTICLE") {
      context.read<HomeProvider>().fetcharticlebyid(Constants.notificationId);
    }

    if (Constants.notificationType == "POSTER") {
      context.read<HomeProvider>().fetchupdatesbyid(Constants.notificationId);
    }

    if (Constants.notificationType == "NEWS-UPDATE") {
      context.read<HomeProvider>().fetchnewsbyid(Constants.notificationId);
    }
    if (Constants.notificationType == "POLL-QUESTION") {
      context.read<HomeProvider>().fetchpollbyid(Constants.notificationId);
    }
  }

  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();

    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      // debugPrint('onAppLink: $uri');
      openAppLink(uri);
    });
  }

  void openAppLink(Uri uri) {
    _processLink(uri.toString());
  }

  Future<void> _processLink(String link) async {
    if (link.contains("article-detail")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "DEEPLINK-ARTICLE";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
    }

    if (link.contains("news-detail")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "DEEPLINK-NEWS-UPDATE";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      context.read<HomeProvider>().fetcharticlebyslug(Constants.notificationId);
    }
    if (link.contains("DAY-CALENDER")) {
      List<String> splitLink = link.split("/");
      print(splitLink);
      Constants.notificationType = "DAY-CALENDER";
      Constants.notificationId = splitLink[splitLink.length - 2];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
    }
    if (link.contains("refer-detail")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "REFERRAL-PAGE";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
    }
    if (link.contains("update-detail")) {
      List<String> splitLink = link.split("/");

      Constants.notificationType = "DEEPLINK-POST";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      context.read<HomeProvider>().fetchupdatesbyslug(Constants.notificationId);
    }
    if (link.contains("poll-details")) {
      List<String> splitLink = link.split("/");
      Constants.notificationType = "DEEPLINK-POLL-QUESTION";
      Constants.notificationId = splitLink[splitLink.length - 1];
      Constants.notificationImage = "";
      Constants.notificationContent = "";
      context.read<HomeProvider>().fetchpollbyslug(Constants.notificationId);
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

    if (link.contains("rasi-details-yearly")) {
      Constants.notificationType = "DEEPLINK-YEARRASI-PALAN";
      Constants.notificationId = "";
      Constants.notificationImage = "";
      Constants.notificationContent = link;
    }
  }

  @override
  Widget build(BuildContext context) {
    return (Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/onboard/splashback.webp"),
          fit: BoxFit.cover,
        ),
      ),
      child: Lottie.asset(
        "assets/lottie/lookittwo.json",
        fit: BoxFit.cover,
        repeat: false,
      ),
    ));
  }
}
