import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Providers/TimetrackProvider.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/views/lookit/Articlesviewpage.dart';
import 'package:makkalcalendar/views/lookit/PosterViewpage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ArticleSwipePage extends StatefulWidget {
  final List<ResPost> articles;
  final String categoryname;
  final int initialIndex;

  const ArticleSwipePage({
    Key? key,
    required this.articles,
    required this.initialIndex,
    required this.categoryname,
  }) : super(key: key);

  @override
  _ArticleSwipePageState createState() => _ArticleSwipePageState();
}

class _ArticleSwipePageState extends State<ArticleSwipePage> {
  late PageController _pageController;
  List<ResPost> newarticles = [];
  late DateTime _startTime;
  double _spentHours = 0.0;
  int _spentMinutes = 0;
  int _spentseconds = 0;
  int currentCategoryIndex = 0;
  bool hasTriggeredLastPageAction = false;
  bool isLoading = false;

  final int itemsPerPage = 5;

  final List<String> allCategories = [
    "Did you know?",
    "Must Known",
    "Science Facts",
    "History",
    "இயற்கை மருத்துவம்",
    "உணவு முறைகள்",
    "மருத்துவ குறிப்புகள்",
    "யோகா & முத்திரைகள்",
    "motivationalposter",
    "Beauty Tips",
    "Kitchen Facts",
    "Child Care",
    "Healthy Women",
    "General Sports",
    "Image prompts",
    "Business prompt",
    "Education prompt"
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
    newarticles.addAll(widget.articles);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TimeTrackerProvider>(context, listen: false).startTimer();
      if (!Constants.isswiping) {
        _simulateSwipeHint();
      }
    });

    currentCategoryIndex = allCategories.indexOf(widget.categoryname);
    _startTime = DateTime.now();
    _pageController.addListener(() {
      int lastPageIndex = newarticles.length - 3;
      int currentPage = _pageController.page?.round() ?? 0;

      if (currentPage == lastPageIndex && !hasTriggeredLastPageAction) {
        hasTriggeredLastPageAction = true;
        _loadNextCategory(); // Load next 3 articles
      }
    });
  }

  Future<void> _loadNextCategory() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    // Move to next category; loop if end is reached
    currentCategoryIndex = (currentCategoryIndex + 1) % allCategories.length;
    String selectedCategory = allCategories[currentCategoryIndex];

    print("Fetching from category: $selectedCategory");

    try {
      final response = await http.get(Uri.parse(
        'https://tnreaders.in/api/user/pagenationPostsBK?category=${Uri.encodeComponent(selectedCategory)}&currentPage=1&postsPerPage=$itemsPerPage',
      ));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'];

        if (data.isNotEmpty) {
          final newPosts = data.map((e) => ResPost.fromJson(e)).toList();

          setState(() {
            newarticles.addAll(newPosts);
            hasTriggeredLastPageAction = false;
          });
        } else {
          print("No posts found in category: $selectedCategory");
        }
      } else {
        print("HTTP error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("❌ Error fetching next category: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    // Provider.of<TimeTrackerProvider>(context, listen: false).stopTimer();

    _pageController.dispose();
    super.dispose();
  }

  void _calculateAndStoreTime() {
    final sessionDuration = DateTime.now().difference(_startTime);
    final currentHours = sessionDuration.inMinutes / 60.0;
    _spentHours += currentHours;
    print("Total Hours: ${_spentHours.toStringAsFixed(2)}");
  }

  void _calculateAndStoreinMinutes() {
    final sessionDuration = DateTime.now().difference(_startTime);
    _spentMinutes += sessionDuration.inMinutes;
    print("Total Minutes: $_spentMinutes");
  }

  void _calculateAndStoreBySeconds() {
    final sessionDuration = DateTime.now().difference(_startTime);
    _spentseconds += sessionDuration.inSeconds;
    print("Total Seconds: $_spentseconds");
  }

  void calculateFunctions() {
    Provider.of<TimeTrackerProvider>(context, listen: false).stopTimer();
    _calculateAndStoreTime();
    _calculateAndStoreinMinutes();
    _calculateAndStoreBySeconds();
  }

  Future<void> _simulateSwipeHint() async {
    if (!mounted || !_pageController.hasClients) return; // ✅ Safe guard

    print("working");

    // Slight scroll forward
    await _pageController.animateTo(
      80, // pixels (small nudge right)
      duration: Duration(milliseconds: 1000),
      curve: Curves.easeOut,
    );

    if (!mounted || !_pageController.hasClients) return; // re-check

    // Then scroll back to original position
    await _pageController.animateTo(
      0,
      duration: Duration(milliseconds: 1000),
      curve: Curves.easeIn,
    );

    // Save preference
    PreferenceManager.setPrefboolean(PreferenceManager.PREF_Onswipe, true);

    Constants.isswiping =
        await PreferenceManager.getonboarding(PreferenceManager.PREF_Onswipe) ??
            false;

    print(Constants.isswiping);
  }

  @override
  Widget build(BuildContext context) {
    var mainContext = context;
    return Container(
      decoration: getgredientDecoration(),
      //  const BoxDecoration(
      //   gradient: LinearGradient(
      //     colors: [
      //       AppColor.colormain,
      //       AppColor.colorwhite,
      //       AppColor.colorwhite
      //     ],
      //     begin: Alignment.topCenter,
      //     end: Alignment.bottomCenter,
      //     stops: [0.0, 0.5, 1.0],
      //   ),
      // ),
      child: WillPopScope(
        onWillPop: () async {
          calculateFunctions();
          if (Constants.appopen == "deeplink" ||
              Constants.notificationType == "ARTICLE") {
            Constants.appopen = "";
            exit(0);
            // customDoubleButtonPopup(
            //     context: mainContext,
            //     strTitle: "வெளியேறு",
            //     strMessage: "நீங்கள் வெளியேற விரும்புகிறீர்களா?",
            //     yesButtonName: "ஆம்",
            //     noButtonName: "இல்லை",
            //     yesCallBack: (conte) {
            //       Navigator.pushReplacement(context,
            //           MaterialPageRoute(builder: (_) => const MainScreen()));
            //     },
            //     noCallBack: (context) {
            //       return null;
            //     });
          } else {
            navigatePop(context);
          }
          return true;
        },
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            // appBar: AppBar(
            //   backgroundColor: Colors.white,
            //   // title: Text(
            //   //   newarticles[widget.initialIndex].contentType!,
            //   //   style: AppStyle.textStyleSemiBold
            //   //       .copyWith(fontSize: 16, color: AppColor.colorBlack),
            //   // ),

            //   leading:
            // ),

            body: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: newarticles.length,
                  pageSnapping: true,
                  allowImplicitScrolling: true,
                  onPageChanged: (index) {
                    print("Page Changed: $index");

                    // Example: Show ad on every 10th page
                    if (index % 10 == 0 && index != 0) {
                      AdMobHelper.showInterstitialarticlesection();
                    }
                  },
                  itemBuilder: (context, index) {
                    final article = newarticles[index];
                    final postId = int.tryParse(article.id ?? "0") ?? 0;
                    if (article.categoryName == "motivationalposter" ||
                        article.category.dataQuery == "motivationalposter") {
                      return PosterViewpage(
                        postId: article!.id!,
                        articles: article,
                      );
                    } else {
                      return ArticleViewpage(
                        articles: article,
                        postId: postId,
                      );
                    }
                  },
                ),
                Positioned(
                  top: 10,
                  left: 5,
                  child: IconButton(
                    icon: Image.asset(AppImage.lookitnavcancel,
                        height: 24, width: 24),
                    onPressed: () {
                      calculateFunctions();
                      if (Constants.appopen == "deeplink" ||
                          Constants.notificationType == "ARTICLE") {
                        Constants.appopen = "";
                        exit(0);
                        //  Navigator.pushReplacement(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => const MainScreen()));
                        // customDoubleButtonPopup(
                        //     context: mainContext,
                        //     strTitle: "வெளியேறு",
                        //     strMessage: "நீங்கள் வெளியேற விரும்புகிறீர்களா?",
                        //     yesButtonName: "ஆம்",
                        //     noButtonName: "இல்லை",
                        //     yesCallBack: (conte) {

                        //     },
                        //     noCallBack: (context) {
                        //       return null;
                        //     });
                      } else {
                        navigatePop(context);
                      }
                    },
                  ),
                ),
                if (!Constants.isswiping)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 25,
                    child: Center(
                      child: Lottie.asset(
                        "assets/images/lookithome/swipejson.json",
                        height: 90,
                        width: 90,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
