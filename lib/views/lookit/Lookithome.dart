import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/ui/Caresoularticles.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Googlesignservice.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetButton.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/hive/app_notification.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/services/Appnotifcationservice.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/HomeMenusScreen.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Aboutapp.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountscreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Referrallogin.dart';
import 'package:makkalcalendar/views/lookit/Alarm/alarm_list_page.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Astromainscreen.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';
import 'package:makkalcalendar/views/lookit/Explore/Postviewpage.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Dailyessential.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';
import 'package:makkalcalendar/views/lookit/informationsection.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubeplayer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:http/http.dart' as http;

class Lookithome extends StatefulWidget {
  const Lookithome({Key? key}) : super(key: key);

  @override
  _LookithomeState createState() => _LookithomeState();
}

class _LookithomeState extends State<Lookithome> {
  int count = 0;
  List<String> outerStyleImages = [];

  late CarouselController outerCarouselController;
  int outerCurrentPage = 0;
  bool isLoading = false;

  List<ResPost> listsports = [];
  List<ResPost> listhealth = [];
  List<ResPost> listastro = [];

  List<ResPost> listinformation = [];
  List<ResPost> listhealthtips = [];
  List<ResPost> listwomens = [];
  List<ResPost> listeducation = [];
  List<ResPost> listtechtips = [];
  List<ResPost> listlaws = [];
  List<ResPost> listentertaiment = [];
  List<ResPost> listhowtoapply = [];
  List<ResPost> listsuccesstory = [];
  List<ResPost> listmotivation = [];
  List<ResPost> listyoutubelist = [];
  bool isLoggedin = false;

  @override
  void initState() {
    outerCarouselController = CarouselController();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('https://tnreaders.in/mobile/listNotifications'),
        headers: {
          'Accept': 'application/json',
        },
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        await AppNotificationService.saveFromApi(body['data']);
      }
      count = AppNotificationService.unreadCount();
    } catch (e) {
      print(e);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  postUpdateDeviceInfo({required BuildContext buildContext}) async {
    var fcm = await PreferenceManager.getPrefString(
        PreferenceManager.PREF_FCM_TOKEN, "");
    if (fcm == "") {
      var strDeviceId = await getDeviceId();
      var strFCMToken = Constants.fcmToken;
      var strDeviceInfo = "";

      APIServices()
          .postUpdateDeviceInfo(strDeviceId, strFCMToken, strDeviceInfo)
          .then((value) {
        if (value.code == 200) {
          PreferenceManager.setPrefString(
              PreferenceManager.PREF_FCM_TOKEN, Constants.fcmToken);
        }
      });
    }
  }

  List<CategoryjsonModel> listMenus = [
    CategoryjsonModel(
        id: "100",
        title: "Video",
        image: "assets/images/lookithome/video.png",
        subtitle: "videos"),
    CategoryjsonModel(
      id: "210",
      title: "AI Prompt",
      subtitle: "Where imagination meets AI",
      image: "assets/images/categoryicon/aiprompts.webp",
    ),
    CategoryjsonModel(
      id: "157",
      title: "Arivu+",
      subtitle: "One Tap, 100 Facts",
      image: "assets/images/categoryicon/ariviplus.png",
    ),
    CategoryjsonModel(
        id: "000",
        title: "Lookit Tools",
        image: "assets/images/lookithome/lookittools.png",
        subtitle: "lookittools")
  ];

//  Future<UserCredential?> login() async {
//   try {
//     final googleSignIn = GoogleSignIn();

//     final user = await googleSignIn.signIn();
//     if (user == null) return null;

//     final auth = await user.authentication;

//     final credential = GoogleAuthProvider.credential(
//       idToken: auth.idToken,
//       accessToken: auth.accessToken,
//     );

//     return await FirebaseAuth.instance
//         .signInWithCredential(credential);
//   } catch (e, s) {
//     debugPrint("Google login error: $e");
//     debugPrintStack(stackTrace: s);
//     return null;
//   }
// }

  showComingSoonPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Coming Soon 🚀",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "This feature is under development.\nFuture update will be available soon!",
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  List<ResPost> respost = [];

  Future<void> _fetchRelatedNews(String postId) async {
    try {
      print('Fetching related news for post ID: $postId');
      final response = await http.get(
        Uri.parse('https://tnreaders.in/api/user/postdetailbyid?id=$postId'),
      );

      if (response.statusCode == 200) {
        print("success");
        final Map<String, dynamic> data = jsonDecode(response.body);
        ResPost idArticle = ResPost.fromJson(data["post"]);
        final relatedPosts = data['relatedPosts'] as List<dynamic>? ?? [];
        respost = relatedPosts.map((item) => ResPost.fromJson(item)).toList();
        respost.insert(0, idArticle);
        print(relatedPosts.length);
        print(respost.length);
        // if (!mounted) return;
        print("test");

        navigatePush(
          context,
          ArticleSwipePage(
            articles: respost,
            initialIndex: 0,
            categoryname: idArticle.category?.name ?? "",
          ),
        );
      } else {
        print('Failed to fetch related news. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching related news: $e');
    }
  }

  List<CategoryjsonModel> allcategories = [
    CategoryjsonModel(
      id: "157",
      title: "Arivu+",
      subtitle: "One Tap, 100 Facts",
      image: "assets/images/categoryicon/Arivu+.webp",
    ),
    CategoryjsonModel(
      id: "158",
      title: "Aarokiyam",
      subtitle: "Ungal Body oda Friend",
      image: "assets/images/categoryicon/arokiyam2.webp",
    ),
    CategoryjsonModel(
      id: "172",
      title: "Kalvi",
      subtitle: "Open. Learn. Level Up",
      image: "assets/images/categoryicon/kalvi2.webp",
    ),
    CategoryjsonModel(
      id: "160",
      title: "Pengal",
      subtitle: "Namma Pengal Choice",
      image: "assets/images/categoryicon/pengal2.webp",
    ),
    CategoryjsonModel(
      id: "178",
      title: "TechZone",
      subtitle: "Smart tricks for you",
      image: "assets/images/categoryicon/techzone2.webp",
    ),
    CategoryjsonModel(
      id: "185",
      title: "Law",
      subtitle: "",
      image: "assets/images/categoryicon/law2.webp",
    ),
    CategoryjsonModel(
      id: "190",
      title: "KadhaiWorld",
      subtitle: "Oru Kadhai, Oru Unarvu",
      image: "assets/images/categoryicon/kadhiworld2.webp",
    ),
    CategoryjsonModel(
      id: "195",
      title: "How to Apply",
      subtitle: "Follow step Reach your goal",
      image: "assets/images/categoryicon/howtoapply2.webp",
    ),
    CategoryjsonModel(
      id: "200",
      title: "Success Story",
      subtitle: "Real stories. Real inspiration",
      image: "assets/images/categoryicon/successstoryic.webp",
    ),
    CategoryjsonModel(
      id: "202",
      title: "Motivation",
      subtitle: "Start strong,stay stronger",
      image: "assets/images/categoryicon/motivation2.webp",
    ),
    CategoryjsonModel(
      id: "210",
      title: "AI Prompt",
      subtitle: "Where imagination meets AI",
      image: "assets/images/categoryicon/aiprompts.webp",
    ),
    CategoryjsonModel(
      id: "214",
      title: "Sports",
      subtitle: "Game. Glory.Greatness",
      image: "assets/images/categoryicon/sports1.webp",
    ),
    CategoryjsonModel(
      id: "224",
      title: "Update",
      subtitle: "Stay updated.Stay ahead",
      image: "assets/images/categoryicon/updates2.webp",
    ),
  ];

  void showContentPopup(
      {required BuildContext context,
      required String image,
      required String content}) {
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
                  textAlign: TextAlign.center),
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
                        }),
                  ),
                ],
              )
            ],
          );
        }));

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog1,
      barrierDismissible: false,
    );
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final home = context.watch<HomeProvider>();

    if (home.isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            // mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                AppImage.lookitlogo,
                fit: BoxFit.contain,
                // width: ,
                height: 30,
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                "Lookit",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack,
                ),
              )
            ],
          ),
          actions: [
            GestureDetector(
              onTap: () {
                // log("Clock icon tapped");
                // showComingSoonPopup(context);
                // navigatePush(context, const AlarmListPage());
                // navigatePush(context, AlarmListdetails());
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Image.asset(AppImage.lookitclock,
                    fit: BoxFit.contain, width: 30, height: 30),
              ),
            ),
            GestureDetector(
                onTap: () {
                  // Handle notification tap
                  navigatePush(context, const NotificationListPage());
                },
                child: NotificationIcon()),
            SizedBox(
              width: 5,
            ),
            GestureDetector(
              onTap: () {
                if (!Constants.isLoggedIn) {
                  showLoginBottomSheet();
                } else {
                  navigatePush(context, Accountscreen());
                }
              },
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: Constants.strprofileicon,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                      fadeInDuration: const Duration(milliseconds: 500),
                      placeholder: (context, url) => Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey,
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),

                      // ❌ Error fallback
                      errorWidget: (context, url, error) => Image.asset(
                        width: 30,
                        height: 30,
                        AppImage.lookitprofile,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )),
            )
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [formatloadingcontainer(context, screenWidth)],
          ),
        ),
      );
    }

    if (home.error.isNotEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            // mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                AppImage.lookitlogo,
                fit: BoxFit.contain,
                // width: ,
                height: 30,
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                "Lookit",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack,
                ),
              )
            ],
          ),
          actions: [
            InkWell(
              onTap: () {
                // googleSignIn();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Image.asset(AppImage.lookitclock,
                    fit: BoxFit.contain, width: 30, height: 30),
              ),
            ),
            InkWell(
              onTap: () {
                navigatePush(context, const NotificationListPage());
              },
              child: NotificationIcon(),
            ),
            GestureDetector(
              onTap: () {
                if (!Constants.isLoggedIn) {
                  showLoginBottomSheet();
                } else {
                  navigatePush(context, Accountscreen());
                }
              },
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: Constants.strprofileicon,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                      fadeInDuration: const Duration(milliseconds: 500),
                      placeholder: (context, url) => Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey,
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),

                      // ❌ Error fallback
                      errorWidget: (context, url, error) => Image.asset(
                        width: 30,
                        height: 30,
                        AppImage.lookitprofile,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )),
            )
          ],
        ),
        body: RetryInternetView(
          onRetry: () {
            context.read<HomeProvider>().refresh();
          },
        ),
      );
    }
    final banners = home.data.banners;
    final videos = home.data.trendingposts;
    final categories = home.data.homepageposts.homepageposts;
    final searchPosts = categories["all"] ?? [];
    final information = categories["157"] ?? [];
    final healthTips = categories["158"] ?? [];
    final womensChoice = categories["160"] ?? [];
    final education = categories["172"] ?? [];
    final techTips = categories["178"] ?? [];
    final laws = categories["185"] ?? [];
    final storySpot = categories["190"] ?? [];
    final howToApply = categories["195"] ?? [];
    final aiPrompts = categories["210"] ?? [];
    final sports = categories["214"] ?? [];
    final successStory = categories["200"] ?? [];
    final motivation = categories["202"] ?? [];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                AppImage.lookitlogo,
                fit: BoxFit.contain,
                // width: ,
                height: 25,
              ),
            ),
            SizedBox(
              width: 5,
            ),
            Text(
              "Lookit",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColor.colorBlack,
              ),
            )
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () {
              // googleSignIn();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Image.asset(AppImage.lookitclock,
                  fit: BoxFit.contain, width: 30, height: 30),
            ),
          ),
          GestureDetector(
            onTap: () {
              navigatePush(context, const NotificationListPage());
            },
            child: NotificationIcon(),
          ),
          GestureDetector(
            onTap: () {
              if (!Constants.isLoggedIn) {
                showLoginBottomSheet();
              } else {
                navigatePush(context, Accountscreen());
              }
            },
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: Constants.strprofileicon,
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 500),
                    placeholder: (context, url) => Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey,
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),

                    // ❌ Error fallback
                    errorWidget: (context, url, error) => Image.asset(
                      width: 30,
                      height: 30,
                      AppImage.lookitprofile,
                      fit: BoxFit.cover,
                    ),
                  ),
                )),
          )
        ],
      ),
      body: LiquidPullToRefresh(
        onRefresh: () async {
          await context.read<HomeProvider>().refresh();
          context.read<HomeProvider>().loadNotifications();
        },
        color: AppColor.colorPrimary.withOpacity(0.3),
        backgroundColor: AppColor.colorPrimary,
        height: 100,
        animSpeedFactor: 6.0,
        showChildOpacityTransition: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              banners.isEmpty
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: OuterBannerSlider(
                        outerCarouselController: outerCarouselController,
                        outerStyleImages: banners,
                        radio: 6,
                        okCallBack: (Context) => null,
                      ),
                    ),
              formatCategorySection(
                  context, listMenus, "Lookit Categories", screenWidth),
              Constants.ismainLoading
                  ? formatloadingcontainer(context, screenWidth)
                  : Column(
                      children: [
                        if (videos != null &&
                            videos.length >= 6 &&
                            videos.isNotEmpty) ...[
                          formattopvideos(context, screenWidth, videos),
                        ],

                        if (searchPosts.length >= 3)
                          FormatLayoutCarouselArticle(
                            articles: searchPosts,
                            title: "Trending",
                            section: "224",
                            categoryId: "224",
                          ),

                        /// ℹ️ Information
                        if (information.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            information,
                            "ℹ️ Information",
                            screenWidth,
                            "Information",
                            "157",
                            allcategories[0],
                            3,
                          ),

                        /// ❤️‍🩹 Health Tips
                        if (healthTips.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            healthTips,
                            "❤️‍🩹 Healthtips",
                            screenWidth,
                            "Health",
                            "158",
                            allcategories[1],
                            3,
                          ),

                        /// 💃 Women’s Choice
                        if (womensChoice.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            womensChoice,
                            "💃 Women's Choice",
                            screenWidth,
                            "Women's Choice",
                            "160",
                            allcategories[3],
                            3,
                          ),

                        /// 📕 Education
                        if (education.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            education,
                            "📕 Education",
                            screenWidth,
                            "Education",
                            "172",
                            allcategories[2],
                            3,
                          ),

                        /// 💻 Tech Tips
                        if (techTips.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            techTips,
                            "💻 Tech Tips",
                            screenWidth,
                            "Tech Tips",
                            "178",
                            allcategories[4],
                            3,
                          ),

                        /// ⚖️ Law
                        if (laws.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            laws,
                            "⚖️ Law",
                            screenWidth,
                            "Law",
                            "185",
                            allcategories[5],
                            3,
                          ),

                        /// 🏏 Sports
                        if (sports.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            sports,
                            "🏏 Sports",
                            screenWidth,
                            "Sports",
                            "214",
                            allcategories[11],
                            3,
                          ),

                        /// 🧑‍💻 AI Prompts
                        if (aiPrompts.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            aiPrompts,
                            "🧑‍💻 AI Prompts",
                            screenWidth,
                            "AI Prompts",
                            "210",
                            allcategories[10],
                            3,
                          ),

                        /// 💁 Story Spot
                        if (storySpot.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            storySpot,
                            "💁 Story Spot",
                            screenWidth,
                            "Story Spot",
                            "190",
                            allcategories[6],
                            3,
                          ),

                        /// ⚡ Motivation
                        if (motivation.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            motivation,
                            "⚡ Motivation",
                            screenWidth,
                            "Motivation",
                            "202",
                            allcategories[9],
                            3,
                          ),

                        /// 👉 How to Apply
                        if (howToApply.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            howToApply,
                            "👉 How to Apply?",
                            screenWidth,
                            "How to Apply?",
                            "195",
                            allcategories[7],
                            3,
                          ),

                        /// 👍 Success Story
                        if (successStory.length >= 6)
                          formatlayoutsuccesarticle(
                            context,
                            successStory,
                            "👍 Success Story",
                            screenWidth,
                            "Success Story",
                            "200",
                            allcategories[8],
                            3,
                          ),
                      ],
                    )
            ],
          ),
        ),
      ),
    );
  }
}

Widget formatCategorySection(BuildContext context,
    List<CategoryjsonModel> categoryList, String title, double screenWidth) {
  return Container(
    // padding: EdgeInsets.symmetric(horizontal: 10.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: formatoptitle(
              context: context,
              title: title,
              subtitle: "View all",
              callback: () {}),
        ),
        // formatcategorytop(context, "", "maincategory"),
        SizedBox(height: 10),
        Container(
          // padding: EdgeInsets.only(top: 10),
          child: Wrap(
              children: List.generate(categoryList.length, (index) {
            return InkWell(
                onTap: () {
                  if (categoryList[index].title == "Video") {
                    navigatePush(context, Youtubevideos());
                  } else if (categoryList[index].title == "AI Prompt") {
                    navigatePush(
                        context,
                        // Referrallogin(
                        //   id: "",
                        // ));
                        Lookitsubcategory(
                          categoryid: categoryList[1].id,
                          categoryname: categoryList[1].title,
                          object: categoryList[1],
                        ));
                  } else if (categoryList[index].title == "Arivu+") {
                    navigatePush(
                        context,
                        Lookitsubcategory(
                          categoryid: categoryList[2].id,
                          categoryname: categoryList[2].title,
                          object: categoryList[2],
                        ));
                  } else if (categoryList[index].title == "Lookit Tools") {
                    navigatePush(
                        context,
                        Dailyessential(
                          pagename: categoryList[index].title,
                        ));
                  }
                },
                child: buildGridViewLayout2(
                    context, categoryList[index], screenWidth));
          })),
        ),
      ],
    ),
  );
}

Widget formatlayoutsuccesarticle(
  BuildContext context,
  List<ResPost> articles,
  String title,
  double screenWidth,
  String section,
  String categoryId,
  CategoryjsonModel category,
  int len,
) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
    padding: const EdgeInsets.symmetric(horizontal: 5.0),
    decoration: BoxDecoration(
      color: Colors.white,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: formatoptitle(
            context: context,
            title: category.title,
            subtitle: "View all",
            callback: () {
              navigatePush(
                context,
                Lookitsubcategory(
                  object: category,
                  categoryid: category.id,
                  categoryname: category.title,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 7),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: GridView.builder(
            itemCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.6,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final item = articles[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Postviewpage(
                        articles: articles,
                        initialIndex: index,
                        categoryname: section,
                      ),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: item.appThumbnail ?? "",
                        fit: BoxFit.cover,
                        // width: 100,
                        // height: isTablet ? 200 : 100,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            color: Colors.white,
                            width: double.infinity,
                            // height: isTablet ? 200 : 120,
                          ),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/lookithome/notfound-image.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          // height: isTablet ? 200 : 120,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    MediaQuery(
                      data:
                          MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                      child: Text(
                        item.title ?? "",
                        textAlign: TextAlign.left,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

buildGridViewLayout2(
    BuildContext context, CategoryjsonModel subMenu, double screenWidth) {
  return formatcategorystaticbuttontype(
      context, screenWidth, subMenu.image, subMenu.title, 4, 10);
}

formatloadingcontainer(BuildContext context, double screenWidth) {
  return Column(
    children: [
      // formatcarosoulloading(context, screenWidth),
      formatarticleloading(context, screenWidth, "Top videos"),
      formatarticleloading(context, screenWidth, "Beauty Tips"),
      formatarticleloading(context, screenWidth, "Articles"),
      formatarticleloading(context, screenWidth, "Success Stories"),
    ],
  );
}

formatarticleloading(BuildContext context, double screenWidth, String title) {
  return Shimmer.fromColors(
    highlightColor: Colors.white,
    baseColor: Colors.grey,
    child: Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: formatoptitle(
              context: context,
              title: title,
              subtitle: "View all",
              callback: () {}),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              height: 120,
              width: screenWidth / 4,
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
            Container(
              height: 120,
              width: screenWidth / 4,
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
            Container(
              height: 120,
              width: screenWidth / 4,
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
            )
          ],
        ),
      ],
    ),
  );
}

formattopvideos1(
    BuildContext context, double screenWidth, List<ResPost> listyoutube) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 5.0),
    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.0),
      boxShadow: [
        BoxShadow(
          color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.2),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3), // changes position of shadow
        ),
      ],
    ),
    child: Column(
      children: [
        SizedBox(
          height: 10,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: formatoptitle(
              context: context,
              title: "Top videos",
              subtitle: "View all",
              callback: () {
                navigatePush(context, Youtubevideos());
              }),
        ),
        SizedBox(
          height: 10,
        ),
        Container(
          width: screenWidth,
          child: Wrap(
              children: List.generate(listyoutube.length, (index) {
            return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArticleSwipePage(
                        articles: listyoutube,
                        initialIndex: index,
                        categoryname: listyoutube[index].category.name!,
                      ),
                    ),
                  );
                },
                child: buildGridViewyoutube(listyoutube[index]));
          })),
        ),
      ],
    ),
  );
}

buildGridViewyoutube(ResPost subMenu) {
  return InkWell(
      onTap: () {
        if (subMenu.contentType == "video") {
        } else if (subMenu.contentType == "shorts") {}
      },
      child: formatvideocategory(subMenu.appThumbnail!, subMenu.title!));
}

formatvideocategory(String imgpath, String title) {
  return Container(
    padding: EdgeInsets.all(3.0),
    // width: screenWidth / len,
    child: Stack(
      children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: imgpath,
              fit: BoxFit.cover,
              width: double.infinity,
              // height: 140,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  color: Colors.white,
                  width: double.infinity,
                  height: 140,
                ),
              ),
              errorWidget: (context, url, error) => Image.asset(
                'assets/default_image.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                // height: 140,
              ),
            )),
        Align(
          alignment: Alignment.center,
          child: Image.asset(
            AppImage.lookitvvideoicon,
            height: 30,
            width: 30,
          ),
        )
      ],
    ),
  );
}

Widget formattopvideos(
    BuildContext context, double screenWidth, List<ResPost> listyoutube) {
  // final isTablet = MediaQuery.of(context).size.width > 600;
  // final crossAxisCount = isTablet ? 3 : 2; // tablet shows 3 per row, mobile 2

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 2.0),
    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
    decoration: BoxDecoration(
      color: Colors.white,
      // borderRadius: BorderRadius.circular(8.0),
      // boxShadow: [
      //   BoxShadow(
      //     color: Colors.black.withOpacity(0.2),
      //     spreadRadius: 2,
      //     blurRadius: 5,
      //     offset: const Offset(0, 3),
      //   ),
      // ],
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: formatoptitle(
            context: context,
            title: "videos",
            subtitle: "View all",
            callback: () {
              navigatePush(context, Youtubevideos());
            },
          ),
        ),
        const SizedBox(height: 10),

        // ✅ GridView for videos
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.7,
          ),
          itemBuilder: (context, index) {
            final item = listyoutube[index];
            return InkWell(
              onTap: () {
                if (item.contentType == "video") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => FullWidthYoutubePlayer(
                              youtubeUrl: item.youtubeUrl!,
                            )),
                  );
                } else if (item.contentType == "shorts") {}
              },
              child: formatvideocategory(
                item.appThumbnail!,
                item.title!,
              ),
            );
          },
        ),
      ],
    ),
  );
}

formatverticalfullbutton(
  BuildContext context,
  double height,
  double screenWidth,
  String title,
  Color textColor,
  Color gr1color,
  Color gr2color,
  int len,
  String secondarytext,
) {
  return Container(
    width: (screenWidth) / len,
    child: InkWell(
      onTap: () {},
      child: Container(
        margin: EdgeInsets.all(5),
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(width: 0.2, color: AppColor.colorGray),
          image: DecorationImage(
              image: AssetImage("assets/images/lookithome/todaytrending.webp"),
              fit: BoxFit.cover),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
      ),
    ),
  );
}

formatverticaldoublebutton(BuildContext context, double height,
    double screenWidth, int len, String fuelback) {
  return Container(
    width: (screenWidth) / len,
    child: Container(
      margin: EdgeInsets.all(5),
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: DecorationImage(image: AssetImage(fuelback), fit: BoxFit.cover),
        border: Border.all(width: 0.2, color: AppColor.colorGray),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
    ),
  );
}

class NotificationIcon extends StatelessWidget {
  const NotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<AppNotification>('notifications').listenable(),
      builder: (context, Box<AppNotification> box, _) {
        final count = box.values.where((n) => !n.isRead).length;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationListPage(),
              ),
            );
          },
          child: Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 1,
                  color: AppColor.colorbordercolor,
                )),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AppImage.lookitnotifysvg,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        AppColor.colorbordercolor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  if (count == 0)
                    Positioned(
                      top: 5,
                      right: 3,
                      child: Container(
                        // padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 6,
                          minHeight: 6,
                        ),
                        // child: Text(
                        //   count > 9 ? '9+' : count.toString(),
                        //   style: const TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 10,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                      ),
                    ),
                  if (count > 0)
                    Positioned(
                      top: 5,
                      right: 3,
                      child: Container(
                        // padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 6,
                          minHeight: 6,
                        ),
                        // child: Text(
                        //   count > 9 ? '9+' : count.toString(),
                        //   style: const TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 10,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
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
