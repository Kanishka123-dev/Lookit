import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/Explore/Articlepreviewpage.dart';

class Postviewpage extends StatefulWidget {
  final List<ResPost> articles;
  final String categoryname;
  final int initialIndex;

  const Postviewpage({
    Key? key,
    required this.articles,
    required this.initialIndex,
    required this.categoryname,
  }) : super(key: key);

  @override
  _PostviewpageState createState() => _PostviewpageState();
}

class _PostviewpageState extends State<Postviewpage> {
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
  late Box box;
  bool tutorialDone = false;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: widget.initialIndex);
    newarticles.addAll(widget.articles);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final box = Hive.box('appBox');

      final bool isTutorialCompleted =
          box.get('tutorialDone', defaultValue: false);

      setState(() {
        tutorialDone = isTutorialCompleted;
      });

      // ✅ Only run once
      if (!isTutorialCompleted) {
        print("Swipe hint animation running");
        await _simulateSwipeHint();

        // ✅ Hide Lottie after animation
        if (mounted) {
          setState(() {
            tutorialDone = true;
          });
        }
      }
    });

    _pageController.addListener(() {
      int lastPageIndex = newarticles.length - 3;
      int lastindexid = newarticles.length - 1;
      String id = newarticles[lastindexid].id.toString();
      int currentPage = _pageController.page?.round() ?? 0;

      if (currentPage == lastPageIndex && !hasTriggeredLastPageAction) {
        hasTriggeredLastPageAction = true;
        _loadNextCategory(id);
      }
    });
  }

  Future<void> _simulateSwipeHint() async {
    if (!mounted || !_pageController.hasClients) return;

    final box = Hive.box('appBox');

    // 👉 Swipe hint
    await _pageController.animateTo(
      80,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
    );

    if (!mounted || !_pageController.hasClients) return;

    await _pageController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeIn,
    );

    // ✅ Save once
    await box.put('tutorialDone', true);
  }

  Future<void> _loadNextCategory(String id) async {
    if (isLoading) return;
    setState(() => isLoading = true);
    print("print triggerd");
    try {
      final response = await http.get(Uri.parse(
          "https://tnreaders.in/api/user/getNextPosts?post_id=$id&ctype=article"));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['posts'];
        print(newarticles.length);
        if (data.isNotEmpty) {
          final newPosts = data.map((e) => ResPost.fromJson(e)).toList();

          setState(() {
            newarticles.addAll(newPosts);
            hasTriggeredLastPageAction = false;
            print(newarticles.length);
          });
        } else {
          // print("No posts found in category: $selectedCategory");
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
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mainContext = context;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            navigatePop(context);
          },
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
        ),
      ),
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
              return Articlepreviewpage(
                article: article,
                postId: article.id!,
              );
            },
          ),
          if (!tutorialDone)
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
    );
  }
}
