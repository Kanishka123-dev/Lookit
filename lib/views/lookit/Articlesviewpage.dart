import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Providers/TimetrackProvider.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetTextFormField.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultLikes.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';

import 'package:makkalcalendar/views/lookit/youtube/Youtubeplayer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleViewpage extends StatefulWidget {
  final ResPost? articles;
  final int postId;

  const ArticleViewpage({Key? key, this.articles, required this.postId})
      : super(key: key);

  @override
  _ArticleViewpageState createState() => _ArticleViewpageState();
}

class _ArticleViewpageState extends State<ArticleViewpage>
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
        _fetchPostDetails(widget.postId);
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

      apiCheckLikeStatus(widget.postId);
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
        "https://tnreaders.in/api/comment-length?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        setState(() {
          commentlength = data["comment_count"];
        });
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }

    // if (response.statusCode == 200) {
    //   final data = json.decode(response.body);
    //   print(data["comments"]);
    //   setState(() {
    //     commentlength = data["comments"];
    //   });
    // } else {
    //   throw Exception(response. "Failed to load comments");
    // }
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
          shrinkWrap: true,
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

  Widget _buildPlayOverlay() {
    if (!["shorts", "video"].contains(_postDetails!.contentType))
      return SizedBox();
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              if (_postDetails!.contentType == "video" ||
                  _postDetails!.contentType == "shorts") {
                _openYouTube(_postDetails!.youtubeUrl ?? '');
              }
            },
            child: // Play button
                Align(
              alignment: Alignment.center,
              child: CircleAvatar(
                backgroundColor: AppColor.colorBlack.withOpacity(0.1),
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorPrimaryDark, shape: BoxShape.circle),
                  child: Icon(
                    Icons.play_circle,
                    size: 40,
                    color: AppColor.colorwhite,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "Play",
            textAlign: TextAlign.center,
            style: AppStyle.textStyleBold
                .copyWith(fontSize: 15, color: AppColor.colorwhite),
          )
        ],
      ),
    );
  }

  void _openYouTube(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.inAppWebView, // Opens inside app
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open YouTube link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? fullScreenLoader()
        : _postDetails == null
            ? fullScreenLoader()
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10),
                    Container(
                      height: 180,
                      width: double.infinity,
                      child: GestureDetector(
                        onTapDown: _onTap,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned.fill(
                              child: CustomCachedImage(
                                _postDetails!.webThumbnail!,
                                200,
                                double.infinity,
                                BoxFit.cover,
                              ),
                            ),
                            if (showHeart && tapPosition != null)
                              Positioned(
                                top: (tapPosition!.dy - 25).clamp(0, 130),
                                left: (tapPosition!.dx - 25).clamp(
                                    0, MediaQuery.of(context).size.width - 50),
                                child: AnimatedBuilder(
                                  animation: _controller,
                                  builder: (_, child) => Opacity(
                                    opacity: _opacityAnimation.value,
                                    child: Transform.scale(
                                      scale: _scaleAnimation.value,
                                      child: const Icon(Icons.favorite,
                                          color: Colors.pinkAccent, size: 50),
                                    ),
                                  ),
                                ),
                              ),
                            _buildPlayOverlay(),
                            Align(
                              alignment: Alignment.topRight,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(15),
                                onTap: () => savefunction(
                                    context, _postDetails!.id.toString()),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: SvgPicture.asset(
                                    AppImage.ic_svgroundbookmark,
                                    color:
                                        const Color.fromARGB(255, 0, 145, 255),
                                    width: 24,
                                    height: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Container(
                    //   decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.circular(10)),
                    //   child: Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     mainAxisAlignment: MainAxisAlignment.start,
                    //     children: [
                    //       Container(
                    //         height: 180,
                    //         width: double.infinity,
                    //         decoration: BoxDecoration(
                    //             // color: Colors.white,
                    //             // borderRadius: BorderRadius.circular(10),
                    //             // boxShadow: [
                    //             //   BoxShadow(
                    //             //     blurRadius: 4,
                    //             //     spreadRadius: 0,
                    //             //     offset: const Offset(0, 4),
                    //             //     color: Colors.black.withOpacity(0.25),
                    //             //   )
                    //             // ],
                    //             ),
                    //         child: GestureDetector(
                    //           onTapDown: _onTap,
                    //           child: Stack(
                    //             alignment: Alignment.bottomCenter,
                    //             children: [
                    //               Container(
                    //                 decoration: BoxDecoration(boxShadow: [
                    //                   BoxShadow(
                    //                     color: Colors.black.withOpacity(0.1),
                    //                     blurRadius: 6,
                    //                     spreadRadius: 2,
                    //                     offset: const Offset(0,
                    //                         -3), // 👈 negative Y = shadow at top
                    //                   ),
                    //                 ]),
                    //                 child: Positioned.fill(
                    //                     child: CustomCachedImage(
                    //                   _postDetails!.webThumbnail!,
                    //                   180,
                    //                   double.infinity,
                    //                   BoxFit.cover,
                    //                 )),
                    //               ),
                    //               if (showHeart && tapPosition != null)
                    //                 Positioned(
                    //                   top: tapPosition!.dy - 25,
                    //                   right: tapPosition!.dx - 25,
                    //                   child: AnimatedBuilder(
                    //                     animation: _controller,
                    //                     builder: (_, child) => Opacity(
                    //                       opacity: _opacityAnimation.value,
                    //                       child: Transform.scale(
                    //                         scale: _scaleAnimation.value,
                    //                         child: Icon(
                    //                           Icons.favorite,
                    //                           color: Colors.pinkAccent,
                    //                           size: 50,
                    //                         ),
                    //                       ),
                    //                     ),
                    //                   ),
                    //                 ),
                    //               if (_postDetails!.contentType == "shorts")
                    //                 Align(
                    //                   alignment: Alignment.center,
                    //                   child: Row(
                    //                     mainAxisAlignment:
                    //                         MainAxisAlignment.center,
                    //                     children: [
                    //                       InkWell(
                    //                         onTap: () {
                    //                           // navigatePush(
                    //                           //     context,
                    //                           //     ShortsFeedPage(
                    //                           //        shortsUrls: _postDetails;
                    //                           //
                    //                           //     ));
                    //                           // Uri strURL = Uri.parse(
                    //                           //     _postDetails!.youtubeUrl
                    //                           //         .toString());
                    //                           // launchURL(strURL);
                    //                         },
                    //                         child: Image.asset(
                    //                           "assets/images/lookithome/click-play.png",
                    //                           height: 50,
                    //                           width: 50,
                    //                         ),
                    //                       ),
                    //                       SizedBox(
                    //                         width: 10,
                    //                       ),
                    //                       Text(
                    //                         textAlign: TextAlign.center,
                    //                         "click\nTo\nPlay",
                    //                         style: AppStyle.textStyleBold
                    //                             .copyWith(
                    //                                 fontSize: 15,
                    //                                 color: AppColor.colorwhite),
                    //                       )
                    //                     ],
                    //                   ),
                    //                 ),
                    //               if (_postDetails!.contentType == "video")
                    //                 Align(
                    //                   alignment: Alignment.center,
                    //                   child: Row(
                    //                     mainAxisAlignment:
                    //                         MainAxisAlignment.center,
                    //                     children: [
                    //                       InkWell(
                    //                         onTap: () {
                    //                           navigatePush(
                    //                               context,
                    //                               YouTubeWithAdScreen(
                    //                                 videoId: _postDetails!
                    //                                     .youtubeUrl
                    //                                     .toString(),
                    //                               ));
                    //                           // Uri strURL = Uri.parse(
                    //                           //     _postDetails!.youtubeUrl
                    //                           //         .toString());
                    //                           // launchURL(strURL);
                    //                         },
                    //                         child: Image.asset(
                    //                           "assets/images/lookithome/click-play.png",
                    //                           height: 50,
                    //                           width: 50,
                    //                         ),
                    //                       ),
                    //                       SizedBox(
                    //                         width: 10,
                    //                       ),
                    //                       Text(
                    //                         textAlign: TextAlign.center,
                    //                         "click\nTo\nPlay",
                    //                         style: AppStyle.textStyleBold
                    //                             .copyWith(
                    //                                 fontSize: 15,
                    //                                 color: AppColor.colorwhite),
                    //                       )
                    //                     ],
                    //                   ),
                    //                 ),
                    //               Align(
                    //                 alignment: Alignment.topRight,
                    //                 child: GestureDetector(
                    //                   onTap: () async {
                    //                     savefunction(context,
                    //                         _postDetails!.id.toString());
                    //                   },
                    //                   child: Container(
                    //                     height: 30,
                    //                     width: 30,
                    //                     padding: EdgeInsets.only(right: 10),
                    //                     decoration: BoxDecoration(
                    //                       shape: BoxShape.circle,
                    //                       // color: AppColor.colorwhite
                    //                     ),
                    //                     child: SvgPicture.asset(
                    //                       AppImage.ic_svgroundbookmark,
                    //                       color: const Color.fromARGB(
                    //                           255, 0, 145, 255),
                    //                       width: 15,
                    //                       height: 15,
                    //                     ),
                    //                   ),
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       ),
                    SizedBox(
                      height: 8,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        userLike
                            ? likecount >= 3
                                ? Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppImage.ic_svgFilllike,
                                        color: const Color.fromARGB(
                                            255, 0, 145, 255),
                                        width: 15,
                                        height: 15,
                                      ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(" you and ${likecount - 1}others",
                                          style: GoogleFonts.balooThambi2(
                                              fontSize: 13,
                                              color: AppColor.colorAppHint)),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppImage.ic_svgFilllike,
                                        color: const Color.fromARGB(
                                            255, 0, 145, 255),
                                        width: 10,
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        "${likecount}",
                                        style: GoogleFonts.balooThambi2(
                                            fontSize: 13,
                                            color: AppColor.colorAppHint),
                                      ),
                                    ],
                                  )
                            : Row(
                                children: [
                                  SvgPicture.asset(
                                    AppImage.ic_svgFilllike,
                                    color:
                                        const Color.fromARGB(255, 0, 145, 255),
                                    width: 15,
                                    height: 15,
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    "${likecount}",
                                    style: GoogleFonts.balooThambi2(
                                        fontSize: 13,
                                        color: AppColor.colorAppHint),
                                  ),
                                ],
                              ),
                        Row(
                          children: [
                            Text(commentlength.toString(),
                                style: GoogleFonts.balooThambi2(
                                    fontSize: 13,
                                    color: AppColor.colorAppHint)),
                            SizedBox(
                              width: 4,
                            ),
                            Text('comments',
                                style: GoogleFonts.balooThambi2(
                                    fontSize: 13,
                                    color: AppColor.colorAppHint)),
                          ],
                        )
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                              width: 1, color: AppColor.colorAppHint),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          LikeJumpSvg(
                            assetPath: AppImage.ic_svgFilllike,
                            size: 20,
                            tilte: "like",
                            isliked: userLike,
                            isposter: false,
                            isdark: false,
                            onLiked: () async {
                              if (userLike) {
                                apiDislikeNews(context);
                                await APIServices()
                                    .postLikeDetails('dislike', widget.postId)
                                    .then((val) {
                                  _fetchPostDetails(widget.postId);
                                });
                              } else {
                                apiLikeNews(context);
                                _playCoinSound();
                                await APIServices()
                                    .postLikeDetails('like', widget.postId)
                                    .then((val) {
                                  _fetchPostDetails(widget.postId);
                                });
                              }
                            },
                          ),
                          InkWell(
                            onTap: () {
                              openComments(context, _postDetails!.id!);
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(AppImage.ic_message,
                                    color: AppColor.colorGrayDark, height: 25),
                                const SizedBox(
                                  width: 5,
                                ),
                                Container(
                                    // height: 40,
                                    alignment: Alignment.bottomCenter,
                                    child: Text("comment",
                                        style: GoogleFonts.balooThambi2(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColor.colorAppHint)))
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              String slug = "${_postDetails!.blogUrl}" ?? '';
                              String title = _postDetails!.title ?? 'No title';
                              String id = _postDetails!.id ?? "";
                              String desc = _postDetails!.description!;
                              String? imageUrl = _postDetails!.webThumbnail;
                              // <-- make sure you have image

                              if (!slug.contains("https://www")) {
                                slug =
                                    slug.replaceAll("https://", "https://www.");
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
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  key: ValueKey<bool>(userLike),
                                  AppImage.ic_svgFillshare,
                                  color: AppColor.colorGrayDark,
                                  height: 25,
                                ),
                                Text('Share',
                                    style: GoogleFonts.balooThambi2(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                        color: AppColor.colorAppHint)),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              String slug = "${_postDetails!.blogUrl}";
                              String title = _postDetails!.title ?? "No title";
                              String desc = _postDetails!.description ?? "";
                              String? imageUrl = _postDetails!.webThumbnail;

                              if (!slug.contains("https://www")) {
                                slug =
                                    slug.replaceAll("https://", "https://www.");
                              }

                              await shareToWhatsApp(
                                  title: title, desc: desc, slug: slug);
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  key: ValueKey<bool>(userLike),
                                  AppImage.ic_svgFillbookmark,
                                  color: AppColor.greenshade,
                                  height: 25,
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Text('WhatsApp',
                                    style: GoogleFonts.balooThambi2(
                                        fontSize: 13,
                                        color: AppColor.colorAppHint)),
                              ],
                            ),
                          ),
                          if (_postDetails!.category.parentId == "210")
                            Row(children: [
                              InkWell(
                                onTap: () =>
                                    _copy(context, _postDetails!.description!),
                                child: const Icon(Icons.copy_rounded),
                              ),
                            ])
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(width: 1, color: AppColor.colorWhite),
                        ),
                      ),
                      width: double.infinity,
                      child: MediaQuery(
                        data: MediaQuery.of(context)
                            .copyWith(textScaleFactor: 1.0),
                        child: Text(
                          _postDetails!.title!,
                          textAlign: TextAlign.start,
                          style: GoogleFonts.balooThambi2(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColor.colorBlack,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: Container(
                        // padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: _postDetails?.description == null
                            ? const Center(child: Text("Loading..."))
                            : SingleChildScrollView(
                                child: MediaQuery(
                                  data: MediaQuery.of(context)
                                      .copyWith(textScaleFactor: 1.0),
                                  child: Text(
                                    extractTextFromHtml(
                                        _postDetails?.description ??
                                            "No description"),
                                    style: GoogleFonts.balooThambi2(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: AppColor.colorBlack,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    _isBannerAdReady && _bannerAd != null
                        ? Container(
                            alignment: Alignment.center,
                            width: _bannerAd!.size.width.toDouble(),
                            height: _bannerAd!.size.height.toDouble(),
                            child: AdWidget(ad: _bannerAd!),
                          )
                        : SizedBox(),
                  ],
                ),
              );
  }
}
