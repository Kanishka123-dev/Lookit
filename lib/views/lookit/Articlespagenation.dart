import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetTextFormField.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultLikes.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

class Articlespagenation extends StatefulWidget {
  const Articlespagenation({Key? key}) : super(key: key);

  @override
  _ArticlespagenationState createState() => _ArticlespagenationState();
}

class _ArticlespagenationState extends State<Articlespagenation> {
  List<ResPost> listeducation = [];
  final ScrollController _scrollController = ScrollController();

  bool isLoading = false;
  bool hasMore = true;

  final int itemsPerPage = 3;

  List<String> allCategories = [
    "Did you know?",
    "Must Known",
    "Science Facts",
    "History",
    "இயற்கை மருத்துவம்",
    "உணவு முறைகள்",
    "மருத்துவ குறிப்புகள்",
    "யோகா & முத்திரைகள்",
    "Beauty Tips",
    "Kitchen Facts",
    "Child Care",
    "Healthy Women",
    "Govt Exams",
    "Learn English",
    "அரசியலமைப்பு",
    "College List",
    "University List",
    "Mobile Tricks",
    "Payment Apps Info",
    "Social Media Settings",
    "Gadgets Info",
    "Smart Phone",
    "RTI Act",
    "அடிப்படை சட்ட உரிமை",
    "சட்டத்தின் விளக்கங்கள்",
    "சிறுகதைகள்",
    "விடுகதை",
    "பழமொழி",
    "கவிதைகள்"
  ];

  List<String> usedCategories = [];

  String? currentCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      _loadInitialCategory();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        AdMobHelper.loadInterstitialarticle();
        _loadNextCategory();
      }
    });
  }

  void _loadInitialCategory() {
    currentCategory = _getRandomUnusedCategory();
    if (currentCategory != null) {
      fetchnotifications(currentCategory!);
    } else {
      hasMore = false;
    }
  }

  void _loadNextCategory() {
    final nextCategory = _getRandomUnusedCategory();
    if (nextCategory != null) {
      setState(() {
        currentCategory = nextCategory;
      });
      fetchnotifications(nextCategory);
    } else {
      setState(() {
        hasMore = false;
      });
    }
  }

  String? _getRandomUnusedCategory() {
    final remaining =
        allCategories.where((c) => !usedCategories.contains(c)).toList();
    if (remaining.isEmpty) return null;
    remaining.shuffle();
    final chosen = remaining.first;
    usedCategories.add(chosen);
    return chosen;
  }

  Future<void> fetchnotifications(String category) async {
    const String apiUrl = 'https://tnreaders.in/api/user/pagenationPostsBK?';

    setState(() {
      isLoading = true;
    });
    showProgress(context);

    try {
      final response = await http.get(Uri.parse(
          '${apiUrl}category=${Uri.encodeComponent(category)}&currentPage=1&postsPerPage=$itemsPerPage'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['data'];
        hideProgress(context);
        if (newItems.isNotEmpty) {
          final newPosts = newItems.map((e) => ResPost.fromJson(e)).toList();
          setState(() {
            listeducation.addAll(newPosts);
          });
        }
      }
    } catch (e) {
      hideProgress(context);
      print('Fetch error: $e');
    } finally {
      hideProgress(context);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColor.colormain,
              AppColor.colorwhite,
              AppColor.colorwhite,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: Text(
              "Trending Articles",
              style: AppStyle.textStyleSemiBold
                  .copyWith(fontSize: 16, color: AppColor.colorBlack),
            ),
          ),
          body: (listeducation.length == 0 || listeducation == null)
              ? Center(
                  child: Text("No Articles"),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: listeducation.length,
                        controller: _scrollController,
                        itemBuilder: (context, index) {
                          final article = listeducation[index];
                          return TweenAnimationBuilder(
                            duration: Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            tween: Tween<double>(begin: 0.8, end: 1.0),
                            builder: (context, scale, child) {
                              return Transform.scale(
                                scale: scale,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ArticleSwipePage(
                                          articles: listeducation,
                                          initialIndex: index,
                                          categoryname: article.category.name!,
                                        ),
                                      ),
                                    );
                                  },
                                  child: AnimatedContainer(
                                      duration: Duration(milliseconds: 400),
                                      curve: Curves.easeOut,
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8, horizontal: 10),
                                      child: Newarticle(
                                          articles: article,
                                          postId: int.parse(article.id!))),
                                ),
                              );
                            },
                          );
                        },
                        separatorBuilder: (context, index) => Divider(),
                      ),
                    ),
                    if (isLoading)
                      Shimmer.fromColors(
                        highlightColor: Colors.white,
                        baseColor: Colors.grey,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(10)),
                                height: 25,
                                width: double.infinity,
                                padding: EdgeInsets.all(5.0),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(10)),
                                height: 50,
                                width: double.infinity,
                                padding: EdgeInsets.all(5.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ));
  }
}

class Newarticle extends StatefulWidget {
  final ResPost articles;
  final int postId;

  const Newarticle({Key? key, required this.articles, required this.postId})
      : super(key: key);

  @override
  _NewarticleState createState() => _NewarticleState();
}

class _NewarticleState extends State<Newarticle> {
  List<ResComments> commentsdata = [];
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool isLoading = false;
  int postid = 0;

  ResPost? _postDetails;
  Map<String, dynamic> _getCommond = {};
  String? getCommond;
  // late ResPost _relatedpostDetails;
  bool _isLoading = true;
  double _fontSize = 16.0;

  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;
  List<ResPost> relatedNews = [];
  List<Map<String, dynamic>> audioFiles = [];
  List<Map<String, dynamic>> videoFiles = [];

  // @override
  // void initState() {
  //   super.initState();
  //   postid = widget.postId;

  //   fetcharticles();
  // }

  @override
  void initState() {
    super.initState();
    postid = widget.postId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetcharticles();
    });
  }

  fetcharticles() {
    setState(() {
      isLoading = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      _postDetails = widget.articles;
      fetchNewsLikeStatus(postid);
      // apiCheckLikeStatus(widget.postId);
      apiGetPostComments(widget.postId);

      _getCommendDetails(widget.postId);
      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
      ));
      // }
      // });
    });
    setState(() {
      isLoading = false;
    });
  }

  Future<void> apiCheckLikeStatus(int postId) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();

    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
      }
    }

    // final request = {'userId': Constants.strUserId, 'post_id': postId};
    // fetchNewsLikeStatus(request);

    // try {
    //   final response = await APIServices().fetchNewsLikeStatus(request);
    //   // if (!mounted) return;
    //   if (response.code == 200) {
    //     setState(() {
    //       userLike = response.data?.toString().toLowerCase() == "true";
    //     });
    //   }
    // } catch (e) {
    //   print("Like check failed: $e");
    // }
  }

  Future<void> fetchNewsLikeStatus(int postId) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();

    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
      }
    }

    final request = {'userId': Constants.strUserId, 'post_id': postId};

    final String url = "${APIConfig.appURL}post-likecheck";
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${APIConfig.authToken}', // optional
        },
        body: jsonEncode(request),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        final respon = ResultLikeStatus.fromJson(responseData);

        print(respon.data);
        setState(() {
          userLike = respon.data?.toString().toLowerCase() == "true";
          isLoading = false;
          // userLike = (response.data == "true");
        });
      } else {
        print("HTTP Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Exception during like check: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  apiGetPostComments(int postId) {
    var request = {
      'userId': Constants.strUserId,
      'post_id': postId,
    };
    APIServices().fetchPostComments(request).then((response) {
      // if (!mounted) return;
      if (response.code == 200) {
        setState(() {
          commentsdata = response.data;
        });
      } else {}
    });
  }

  apiLikeNews(BuildContext buildContext) {
    if (!Constants.isLoggedIn) {
      navigatePush(context, LoginLookit());
      return;
    }
    setState(() {
      userLike = true;
    });
    var request = {
      'userId': Constants.strUserId,
      'post_id': widget.postId,
      'actionReq': "Like",
      'likeaction': "Like",
    };
    APIServices().postNewsLike(request);
    // APIServices().postBaseNewsLike(request);
  }

  apiDislikeNews(BuildContext buildContext) {
    if (!Constants.isLoggedIn) {
      navigatePush(context, LoginScreen());
      return;
    }
    setState(() {
      userLike = false;
    });
    var request = {
      'userId': Constants.strUserId,
      'post_id': widget.postId,
      'actionReq': "dislike",
      'unlikeaction': "dislike",
    };
    APIServices().postNewsDislike(request);
    // APIServices().postBaseNewsDislike(request);
  }

  apiPostComments({required BuildContext buildContext}) {
    if (!_commentformkey.currentState!.validate()) return;
    if (!Constants.isLoggedIn) {
      navigatePush(context, LoginScreen());
      return;
    }

    final comments = _commentController.text;
    var request = {
      'userId': Constants.strUserId,
      'post_id': widget.postId.toString(),
      'comment': comments
    };

    showProgress(buildContext);
    print(APIConfig.authToken);
    if (APIConfig.authToken == "") {
      navigatePush(context, LoginLookit());
      return;
    }
    APIServices().postCommentForNews(request).then((response) {
      if (!mounted) return;
      hideProgress(buildContext);
      if (response.code == 200) {
        _commentController.text = "";
        apiGetPostComments(widget.postId);
      } else {}
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  Future<void> _fetchPostDetails(int postId) async {
    final url =
        Uri.parse('https://tnreaders.in/api/user/findPostById?id=$postId');

    try {
      final response = await http.get(url);
      if (!mounted) return;
      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body);

        setState(() {
          _postDetails = ResPost.fromJson(jsonMap); // ✅ fix here
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        print('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error fetching post: $e');
    }
  }

  Future<void> fetchLikeStatus(int postId) async {
    final url = Uri.parse('https://${APIConfig.appURL}/api/post-likecheck');
    print(url);
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    print(APIConfig.authToken);
    if (APIConfig.authToken == "") {
      navigatePush(context, LoginLookit());
      return;
    }

    final headers = {
      'Authorization':
          APIConfig.authToken, // ✅ Make sure this includes "Bearer " if needed
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      'userId': Constants.strUserId,
      'post_id': postId,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print('✅ Response: $data');
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Exception: $e');
    }
  }

  // Future<void> _fetchPostDetails(int postId) async {
  //   final response = await http.get(
  //       Uri.parse('https://tnreaders.in/api/user/findPostById?id=$postId'));
  //   print(response);
  //   if (response.statusCode == 200) {
  //     setState(() {
  //       _postDetails = json.decode(response.body);
  //       _isLoading = false;
  //     });
  //   } else {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //     print('Failed to load post details. Status code: ${response.statusCode}');
  //     print('Response body: ${response.body}');
  //   }
  // }

  Future<void> _getCommendDetails(int postId) async {
    final response = await http.get(Uri.parse(
        'https://${APIConfig.appURL}/api/get-post-comment-count/$postId'));
    // if (!mounted) return;
    if (response.statusCode == 200) {
      setState(() {
        _getCommond = json.decode(response.body);
      });
    }
  }

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  void _increaseFontSize() {
    setState(() {
      if (_fontSize < _maxFontSize) {
        _fontSize += 2.0;
        if (_fontSize > _maxFontSize) {
          _fontSize = _maxFontSize;
        }
      }
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize > _minFontSize) {
        _fontSize -= 2.0;
        if (_fontSize < _minFontSize) {
          _fontSize = _minFontSize;
        }
      }
    });
  }

  String _extractVideoId(String url) {
    final regex = RegExp(r'video/(\d+)');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
            ? formatcarosoulloading()
            : Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                            decoration: BoxDecoration(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              child: Row(children: [
                                Image.asset(
                                  "assets/images/profile.png",
                                  // AppImage.ic_author,
                                  height: 30,
                                  width: 30,
                                  // color: const Color(0xFF60439A),
                                ),
                                const SizedBox(width: 6),
                                if (_postDetails!.user_name != null)
                                  Text(
                                    // postDetails!.submasteruser.name!,
                                    '${_postDetails!.user_name ?? 'Unknown'}',
                                    style: AppStyle.textStyleMedium.copyWith(
                                      fontSize: 15,
                                      color: AppColor.colorBlack,
                                    ),
                                  ),
                                SizedBox(
                                  width: 10,
                                ),
                              ]),
                            )),
                        Container(
                          child: Icon(Icons.more_vert),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          // color: AppColor.colorGray.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            height: 180,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 4),
                                  color: Colors.black.withOpacity(0.25),
                                )
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      _postDetails!.webThumbnail!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Image.asset(
                                          'assets/images/lookithome/withoutarticle.png',
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: 100,
                                        );
                                      },
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return Shimmer.fromColors(
                                          highlightColor: Colors.white,
                                          baseColor: Colors.grey,
                                          child: Container(
                                            color: Colors.grey,
                                            height: 180,
                                            width: double.infinity,
                                          ),
                                        );

                                        // Center(
                                        //   child: CircularProgressIndicator(
                                        //     value: progress.expectedTotalBytes !=
                                        //             null
                                        //         ? progress.cumulativeBytesLoaded /
                                        //             (progress.expectedTotalBytes ??
                                        //                 1)
                                        //         : null,
                                        //   ),
                                        // );
                                      },
                                    ),
                                  ),
                                ),
                                if (_postDetails!.title != null)
                                  Container(
                                    height: 50,
                                    padding: EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        top: BorderSide(
                                            width: 1,
                                            color: AppColor.colorWhite),
                                      ),
                                      color: Colors.black.withOpacity(0.8),
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(8),
                                        bottomRight: Radius.circular(8),
                                      ),
                                    ),
                                    width: double.infinity,
                                    child: Center(
                                      child: Text(
                                        _postDetails!.title!,
                                        textAlign: TextAlign.center,
                                        style:
                                            AppStyle.textStyleSemiBold.copyWith(
                                          fontSize: 14,
                                          color: AppColor.colorWhite,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Lottie.asset('assets/lottie/viewslottie.json',
                                      width: 25, height: 25, repeat: true),
                                  // Text(
                                  //   "2.1K",
                                  //   style: AppStyle.textStyleMedium.copyWith(
                                  //     fontSize: 11,
                                  //     color: AppColor.colorGray,
                                  //   ),
                                  // ),
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 4),
                                    height: 3,
                                    width: 3,
                                    decoration: BoxDecoration(
                                        color: AppColor.colorGray,
                                        shape: BoxShape.circle),
                                  ),
                                  Text(
                                    _postDetails!.createdAt != null
                                        ? DateFormat.yMMMd().format(
                                            DateTime.parse(
                                                _postDetails!.createdAt!))
                                        : 'Unknown date',

                                    // '${_postDetails['user_name'] ?? 'Unknown'}',
                                    style: AppStyle.textStyleMedium.copyWith(
                                      fontSize: 11,
                                      color: AppColor.colorGray,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                child: Text(
                                  _postDetails?.categoryName?.toString() ??
                                      "Category",
                                  style: AppStyle.textStyleSemiBold.copyWith(
                                    color: AppColor.colorGray,
                                    fontSize: 10,
                                  ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    transitionBuilder: (Widget child,
                                        Animation<double> animation) {
                                      return ScaleTransition(
                                          scale: animation, child: child);
                                    },
                                    child: userLike
                                        ? InkWell(
                                            onTap: () async {
                                              apiDislikeNews(context);
                                              APIServices()
                                                  .postLikeDetails(
                                                      'dislike', widget.postId)
                                                  .then((val) {
                                                _fetchPostDetails(
                                                    widget.postId);
                                              });
                                            },
                                            child: Row(
                                              children: [
                                                SvgPicture.asset(
                                                    AppImage.ic_svgFillHeart,
                                                    colorFilter:
                                                        const ColorFilter.mode(
                                                            Color.fromARGB(255,
                                                                235, 6, 116),
                                                            BlendMode.srcIn),
                                                    height: 35),
                                                const SizedBox(
                                                  width: 5,
                                                ),
                                                Text(_postDetails!.likesCount !=
                                                        null
                                                    ? _postDetails!.likesCount
                                                        .toString()
                                                    : '0')
                                              ],
                                            ),
                                          )
                                        : InkWell(
                                            onTap: () async {
                                              apiLikeNews(context);
                                              APIServices()
                                                  .postLikeDetails(
                                                      'like', widget.postId)
                                                  .then((val) {
                                                _fetchPostDetails(
                                                    widget.postId);
                                              });
                                            },
                                            child: Row(
                                              children: [
                                                SvgPicture.asset(
                                                    AppImage.ic_heart,
                                                    colorFilter:
                                                        const ColorFilter.mode(
                                                            Color.fromARGB(255,
                                                                235, 6, 116),
                                                            BlendMode.srcIn),
                                                    height: 35),
                                                const SizedBox(
                                                  width: 5,
                                                ),
                                                Text(_postDetails!.likesCount !=
                                                        null
                                                    ? _postDetails!.likesCount
                                                        .toString()
                                                    : '0')
                                              ],
                                            ),
                                          ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      showModalBottomSheet(
                                        context: context,
                                        builder: (BuildContext context) {
                                          _commentController.text = "";
                                          return Container(
                                            color: Colors.white,
                                            child: Column(
                                              children: <Widget>[
                                                Form(
                                                  key: _commentformkey,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: WidgetTextFormField(
                                                      validator: (value) {
                                                        if (value == null ||
                                                            value.isEmpty) {
                                                          return "";
                                                        }
                                                        return null;
                                                      },
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .never,
                                                      controller:
                                                          _commentController,
                                                      inputFormatters: [],
                                                      textInputType:
                                                          TextInputType.text,
                                                      headerLabelText: "",
                                                      labelText:
                                                          "Enter your comments",
                                                      hintText: "",
                                                      maxLine: 1,
                                                      action:
                                                          TextInputAction.next,
                                                      suffix: IconButton(
                                                          icon: const Icon(
                                                              Icons.send,
                                                              color: Color(
                                                                  0xFF440058)),
                                                          onPressed: () {
                                                            apiPostComments(
                                                                buildContext:
                                                                    context);
                                                            _getCommendDetails(
                                                                widget.postId);
                                                          }),
                                                    ),
                                                  ),
                                                ),
                                                // formatCommentList()
                                              ],
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(AppImage.ic_message,
                                            height: 35),
                                        const SizedBox(
                                          width: 5,
                                        ),
                                        Text(_getCommond['commentCount']
                                                    .toString() !=
                                                null
                                            ? _getCommond['commentCount']
                                                .toString()
                                            : '')
                                      ],
                                    ),
                                  )
                                ],
                              ),
                              InkWell(
                                onTap: () async {
                                  String slug = _postDetails!.blogUrl ?? '';
                                  String title =
                                      _postDetails!.title ?? 'No title';
                                  if (!slug.contains("https://www")) {
                                    slug = slug.replaceAll(
                                        "https://", "https://www.");
                                  }
                                  await Share.share(title + "\n\n" + slug);
                                },
                                child: SvgPicture.asset(
                                    key: ValueKey<bool>(userLike),
                                    AppImage.ic_share_post,
                                    color: AppColor.colorGray,
                                    height: 35),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                    Text(
                      _postDetails!.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyle.textStyleSemiBold.copyWith(
                        color: AppColor.colorBlack,
                        fontSize: 14,
                      ),
                    )
                  ],
                ),
              );
  }
}

formatcarosoulloading() {
  return Shimmer.fromColors(
    highlightColor: Colors.white,
    baseColor: Colors.grey,
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
                decoration: BoxDecoration(),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(children: [
                    Image.asset(
                      "assets/images/profile.png",
                      // AppImage.ic_author,
                      height: 30,
                      width: 30,
                      // color: const Color(0xFF60439A),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      // postDetails!.submasteruser.name!,
                      'UserName',
                      style: AppStyle.textStyleMedium.copyWith(
                        fontSize: 15,
                        color: AppColor.colorgreyblue,
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                  ]),
                )),
            Container(
              child: Icon(Icons.more_vert),
            ),
          ],
        ),
        SizedBox(
          height: 8,
        ),
        Container(
          height: 150,
          width: double.infinity,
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
      ],
    ),
  );
}
