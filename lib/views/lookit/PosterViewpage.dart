import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultLikes.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class PosterViewpage extends StatefulWidget {
  final ResPost? articles;
  final String postId;
  const PosterViewpage({Key? key, this.articles, required this.postId})
      : super(key: key);

  @override
  _PosterViewpageState createState() => _PosterViewpageState();
}

class _PosterViewpageState extends State<PosterViewpage>
    with SingleTickerProviderStateMixin {
  Offset? tapPosition;
  bool showHeart = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  void _onTap(TapDownDetails details) {
    final renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    if (userLike == false) {
      apiLikeNews(context);
      APIServices().postLikeDetails('like', widget.postId).then((val) {
        // _fetchPostDetails(widget.postId);
      });
    }

    setState(() {
      tapPosition = localPosition;
      showHeart = true;
    });

    _controller.forward();
  }

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied Prompt'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1400),
        ),
      );
    }
  }

  List<ResComments> commentsdata = [];
  bool userLike = false;
  bool isLoading = false;
  bool showDescription = true;
  bool showAudio = false;
  bool showVideo = false;
  bool isShareLoading = false;
  int likecount = 0;

  String audioFilepath = '';
  ResPost? _postDetails;
  Map<String, dynamic> _getCommond = {};
  String? getCommond;
  late ResPost _relatedpostDetails;
  bool _isLoading = true;
  double _fontSize = 16.0;
  final player = AudioPlayer();
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;
  List<ResPost> relatedNews = [];
  List<Map<String, dynamic>> audioFiles = [];
  List<Map<String, dynamic>> videoFiles = [];

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _postDetails = widget.articles;
    likecount = int.tryParse(widget.articles!.likesCount!) ?? 0;
    fetcharticles();
    print(widget.articles!.title!);
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.5, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _opacityAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _bannerAd = AdMobHelper.createBannerAd(
      onLoaded: () {
        setState(() {
          _isBannerAdReady = true;
        });
      },
      onFailed: (error) {
        debugPrint("Banner Failed: $error");
      },
    )..load();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          showHeart = false;
        });
        _controller.reset();
      }
    });
  }

  int likecountnum = 0;

  fetcharticles() {
    setState(() {
      isLoading = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
      if (!Constants.isLoggedIn || APIConfig.authToken == "") {
        print("return");

        if (APIConfig.authToken == "") {
          navigatePush(context, LoginLookit());
          return;
        }

        print("isloggedin");
      }

      // apiCheckLikeStatus(widget.postId);
      fetchCommentlegth();
      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
      ));
    });
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _fetchRelatedNews(int postId) async {
    try {
      print(postId);
      print('Fetching related news...');
      final postResponse = await http.get(
        Uri.parse('https://tnreaders.in/api/user/postdetailbyid?id=$postId'),
      );
      // log('https://tnreaders.in/api/user/postdetailbyid?id=$postId');
      print('Response received===. ${postResponse.statusCode}');

      if (postResponse.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(postResponse.body);

        relatedNews = List<ResPost>.from(data['relatedPosts'] ?? []);
        if (data['assetsInfo'] != null && data['assetsInfo'] is Map) {
          audioFiles = List<Map<String, dynamic>>.from(
              data['assetsInfo']['audio'] ?? []);
          videoFiles = List<Map<String, dynamic>>.from(
              data['assetsInfo']['video'] ?? []);
        }

        setState(() {});

        print('Related News: $relatedNews');
        print('Audio Files: $audioFiles');
        print('Video Files: $videoFiles');
      } else {
        print('Failed to fetch data. Status code: ${postResponse.statusCode}');
        print('Response body: ${postResponse.body}');
        throw Exception('Failed to fetch data');
      }
    } catch (e) {
      print('Error fetching related news: $e');
    }
  }

  apiCheckLikeStatus(int postId) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    print(APIConfig.authToken);
    print("tring");
    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      print("return");

      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
        return;
      }
    }
    var request = {'userId': Constants.strUserId, 'post_id': postId};

    fetchNewsLikeStatus(request);
  }

  int commentlength = 0;

  Future<void> fetchCommentlegth() async {
    final articledid = widget.postId;
    final response = await http.get(Uri.parse(
        "https://api.todaytalks.in/api/comment/getcommentlength/?id=${articledid}"));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data["comments"]);
      setState(() {
        commentlength = data["comments"];
      });
    } else {
      throw Exception("Failed to load comments");
    }
  }

  Future<void> fetchNewsLikeStatus(Map<String, dynamic> data) async {
    final String url = "${APIConfig.appURL}post-likecheck";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${APIConfig.authToken}', // optional
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        final respon = ResultLikeStatus.fromJson(responseData);

        print(respon.data);
        setState(() {
          userLike = respon.data?.toString().toLowerCase() == "true";
          // userLike = (response.data == "true");
        });
      } else {
        print("HTTP Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Exception during like check: $e");
    }
  }

  apiLikeNews(BuildContext buildContext) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    print(APIConfig.authToken);
    print("articles is liked");
    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      print("return");

      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
        return;
      }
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

  apiDislikeNews(BuildContext buildContext) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    print(APIConfig.authToken);
    print("articles is disliked");
    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      print("return");

      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
        return;
      }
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
  }

  Future<void> _playCoinSound() async {
    try {
      await player.setAsset('assets/images/lookithome/likesound.mp3');
      await player.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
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
          likecount = int.tryParse(_postDetails!.likesCount!) ?? 0;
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

  Future<void> shareToWhatsApp({
    required String title,
    required String desc,
    required String slug,
  }) async {
    String trimDesc = desc.trim();
    if (trimDesc.length > 50) {
      trimDesc = trimDesc.substring(0, 50) +
          "... " +
          "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
    }

    final message = "*📱$title*\n\n👉$trimDesc📰 \n\n🌏$slug\n\n";
    final encoded = Uri.encodeComponent(message);
    final url = "whatsapp://send?text=$encoded";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint("❌ WhatsApp is not installed!");
    }
  }

  void _showKatturai() {
    setState(() {
      showDescription = true;
      showAudio = false;
      showVideo = false;
    });
  }

  void _toggleAudio() {
    setState(() {
      showAudio = !showAudio;
      if (showAudio) showVideo = false;
      showDescription = false;
      showVideo = false;
    });
  }

  void _toggleVideo() {
    setState(() {
      showVideo = !showVideo;
      if (showVideo) showAudio = false;
      showDescription = false;
      showAudio = false;
    });
  }

  String _extractVideoId(String url) {
    final regex = RegExp(r'video/(\d+)');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? '';
  }

  String? safeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasAbsolutePath) return null;
    return url;
  }

  void openComments(BuildContext context, String postid) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.colorwhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            Navigator.pop(context, true); // ✅ send true on back press
            return false; // prevent default pop (since we already did it)
          },
          child: CommentsSheet(id: postid),
        );
      },
    );

    if (result == true) {
      print("✅ User closed with back press");
      fetchCommentlegth();
    } else {
      print("❌ Closed in some other way");
    }
  }

  List<String> bottomlist = [
    "Save article",
    "Remove from Save articles",
    "Share article",
    "Report article",
  ];

  savefunction(BuildContext context, dynamic id) async {
    final id = _postDetails!.id ?? '';
    if (id.isEmpty) return;

    // Show bottom sheet with list options
    String? selectedOption = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView.separated(
          // shrinkWrap: true,
          itemCount: bottomlist.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(bottomlist[index]),
              onTap: () {
                Navigator.pop(context, bottomlist[index]);
              },
            );
          },
        );
      },
    );

    // 🔽 Handle selected option
    if (selectedOption == null) return;

    switch (selectedOption) {
      case "Save article":
        customAlertPopupcolorful(
            context, "Success", "Article", "Save article Successfully", "Save",
            (context) {
          // SavedArticlesService.save(
          //   ResPostHive.fromResPost(_postDetails!),
          // );
        });

        break;

      case "Remove from Save articles":
        customAlertPopupcolorful(
            context, "Success", "Article", "Remove from Save article", "Remove",
            (context) {
          // SavedArticlesService.remove(id);
        });
        break;

      case "Share article":
        // Your share logic
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Share clicked')),
        );
        break;

      case "Report article":
        // Your report logic
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;
    final screenheight = MediaQuery.of(context).size.height;

    return Scaffold(
      // backgroundColor: Colors.transparent,
      body: Container(
        color: AppColor.colorBlack,
        height: screenheight,
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(color: AppColor.colorBlack),
                  child: CachedNetworkImage(
                    imageUrl: widget.articles!.webThumbnail! ?? "",
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      highlightColor: Colors.white,
                      baseColor: Colors.grey.shade400,
                      child: Container(
                        color: Colors.grey,
                      ),
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      'assets/images/lookithome/emptywebthumbnail.webp',
                      fit: BoxFit.fitWidth,
                      height: screenheight,
                      width: screenheight,
                    ),
                  ),
                ),
                // Positioned(
                //   // left: 10,
                //   right: 10,
                //   bottom: 10,
                //   child: ArticleDescription(
                //     title: _postDetails!.title ?? "No Title",
                //     description: _postDetails!.description ?? "",
                //   ),
                // ),

                // Bottom right buttons

                // Container(
                //   height: 10,
                // )
              ],
            ),
            Positioned(
              bottom: 50,
              right: 5,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color.fromARGB(66, 0, 0, 0),
                  // color: AppColor.brownyellow,
                  // borderRadius: BorderRadius.circular(15)
                ),
                // padding: EdgeInsets.all(5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Like Button

                    Container(
                      // decoration: BoxDecoration(
                      //   boxShadow: [
                      //     BoxShadow(
                      //         spreadRadius: -30,
                      //         blurRadius: 30,
                      //         offset: Offset(0, 2),
                      //         color: AppColor.colorBlack)
                      //   ],
                      // ),
                      child: Column(
                        children: [
                          Text(likecount.toString(),
                              style: AppStyle.textStyleBold.copyWith(
                                  color: AppColor.colorwhite, fontSize: 18)),
                          LikeJumpSvg(
                            assetPath: AppImage.ic_svgFilllike,
                            size: 25,
                            tilte: "like",
                            isdark: false,
                            isliked: userLike,
                            isposter: true,
                            onLiked: () async {
                              if (userLike) {
                                apiDislikeNews(context);
                                await APIServices()
                                    .postLikeDetails('dislike', widget.postId)
                                    .then((val) {
                                  // _fetchPostDetails(widget.postId);
                                });
                              } else {
                                apiLikeNews(context);
                                _playCoinSound();
                                await APIServices()
                                    .postLikeDetails('like', widget.postId)
                                    .then((val) {
                                  // _fetchPostDetails(widget.postId);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () {
                        openComments(context, _postDetails!.id!);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            children: [
                              Container(
                                height: 5,
                                width: 5,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black, // shadow color
                                      spreadRadius:
                                          5, // how wide the shadow spreads
                                      blurRadius: 20, // softness of the shadow
                                      offset: const Offset(0, 25),
                                    )
                                  ],
                                ),
                              ),
                              Container(
                                  // height: 40,
                                  alignment: Alignment.bottomCenter,
                                  child: Text(commentlength.toString(),
                                      style: AppStyle.textStyleBold.copyWith(
                                          color: AppColor.colorwhite,
                                          fontSize: 18))),
                            ],
                          ),
                          SvgPicture.asset(AppImage.ic_message,
                              color: AppColor.colorwhite, height: 25),
                          const SizedBox(
                            width: 5,
                          ),
                          Container(
                            // height: 40,
                            alignment: Alignment.bottomCenter,
                            child: Text("comment",
                                style: AppStyle.textStyleBold.copyWith(
                                    color: AppColor.colorwhite, fontSize: 14)),
                          )
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () async {
                        String slug =
                            "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}" ??
                                '';
                        String title = _postDetails!.title ?? 'No title';
                        String id = _postDetails!.id ?? "";
                        String desc = _postDetails!.description!;
                        String? imageUrl = _postDetails!.webThumbnail;
                        // <-- make sure you have image

                        if (!slug.contains("https://www")) {
                          slug = slug.replaceAll("https://", "https://www.");
                        }
                        String trimdesc = desc.trim();
                        if (trimdesc.length > 50) {
                          trimdesc = trimdesc.substring(0, 50) +
                              "... " +
                              "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                        }

                        if (imageUrl != null && imageUrl.isNotEmpty) {
                          try {
                            // download image and save locally
                            final response =
                                await http.get(Uri.parse(imageUrl));
                            final bytes = response.bodyBytes;

                            final tempDir = await getTemporaryDirectory();
                            final file =
                                File('${tempDir.path}/shared_image.jpg');
                            await file.writeAsBytes(bytes);

                            // Share text + image
                            await Share.shareXFiles(
                              [XFile(file.path)],
                              text:
                                  "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                            );
                          } catch (e) {
                            debugPrint("❌ Error sharing with image: $e");

                            // fallback: share only text if image fails
                            await Share.share("$title\n\n$slug\n\n");
                          }
                        } else {
                          // if no image available, just share text
                          await Share.share("$title\n\n$slug\n\n");
                        }
                      },
                      child: Container(
                        // decoration: BoxDecoration(
                        // boxShadow: [
                        //   BoxShadow(
                        //       spreadRadius: -10,
                        //       blurRadius: 20,
                        //       offset: Offset(0, 2),
                        //       color: AppColor.colorAppHint)
                        // ],
                        // ),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  height: 5,
                                  width: 5,
                                  decoration: BoxDecoration(
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black, // shadow color
                                        spreadRadius:
                                            5, // how wide the shadow spreads
                                        blurRadius:
                                            20, // softness of the shadow
                                        offset: const Offset(7, 13),
                                      )
                                    ],
                                  ),
                                ),
                                SvgPicture.asset(
                                  key: ValueKey<bool>(userLike),
                                  AppImage.ic_svgFillshare,
                                  color: AppColor.colorwhite,
                                  height: 25,
                                ),
                              ],
                            ),
                            Text('Share',
                                style: AppStyle.textStyleBold.copyWith(
                                    color: AppColor.colorwhite, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () async {
                        String slug =
                            "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}";
                        String title = _postDetails!.title ?? "No title";
                        String desc = _postDetails!.description ?? "";
                        String? imageUrl = _postDetails!.webThumbnail;

                        if (!slug.contains("https://www")) {
                          slug = slug.replaceAll("https://", "https://www.");
                        }

                        await shareToWhatsApp(
                            title: title, desc: desc, slug: slug);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                                spreadRadius: -10,
                                blurRadius: 20,
                                offset: Offset(0, 2),
                                color: AppColor.colorAppHint)
                          ],
                        ),
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              key: ValueKey<bool>(userLike),
                              AppImage.ic_svgFillbookmark,
                              color: AppColor.greenshade,
                              height: 25,
                            ),
                            Text('Whatsapp',
                                style: AppStyle.textStyleBold.copyWith(
                                    color: AppColor.colorwhite, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Column(children: [
                      InkWell(
                        onTap: () async {
                          savefunction(context, _postDetails!.id.toString());
                        },
                        child: Column(
                          children: [
                            Container(
                              height: 30,
                              width: 30,
                              padding: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                        spreadRadius: -10,
                                        blurRadius: 20,
                                        offset: Offset(0, 2),
                                        color: AppColor.colorAppHint)
                                  ],
                                  borderRadius: BorderRadius.circular(50),
                                  color: AppColor.colorBlack),
                              child: SvgPicture.asset(
                                AppImage.ic_svgroundbookmark,
                                color: AppColor.colorTFFFocus,
                                // color: const Color.fromARGB(255, 0, 145, 255),
                                width: 30,
                                height: 30,
                              ),
                            ),
                            Text('Bookmark',
                                style: AppStyle.textStyleBold.copyWith(
                                    color: AppColor.colorwhite, fontSize: 14)),
                          ],
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ArticleDescription extends StatefulWidget {
  final String title;
  final String description;

  const ArticleDescription({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  State<ArticleDescription> createState() => _ArticleDescriptionState();
}

class _ArticleDescriptionState extends State<ArticleDescription> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10,
      bottom: 10,
      right: 10,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 6),

            // Description
            GestureDetector(
              onTap: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: Text(
                widget.description,
                maxLines: isExpanded ? null : 2,
                overflow:
                    isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),

            // "more / less"
            if (widget.description.length > 80) // only show if long
              InkWell(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: Text(
                  isExpanded ? "less" : "more",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
