import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter_html/flutter_html.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetTextFormField.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/widgets/app_loader.dart';
import '../api_services/APIServices.dart';
import '../core/utils/Constants.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/widgets/WidgetPopup.dart';
import '../onboard/LoginScreen.dart';

class NewsDetailsPage extends StatefulWidget {
  final int postId;

  const NewsDetailsPage({super.key, required this.postId});

  @override
  _NewsDetailsPageState createState() => _NewsDetailsPageState();
}

String extractTextFromHtml(String htmlString) {
  dom.Document document = parse(htmlString);
  return document.body?.text ?? '';
}

String formatHtml(String html) {
  return html.replaceAll('\n', '<br>');
}

Widget buildDescription(String? description, {bool isDark = false}) {
  return Html(
    data: formatHtml(description ?? ""),
    style: {
      "body": Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        color: isDark ? Colors.white : Colors.black87,
        fontSize: FontSize(15),
      ),
      "p": Style(margin: Margins.zero),
    },
  );
}

class _NewsDetailsPageState extends State<NewsDetailsPage> {
  List<ResComments> commentsdata = [];
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool isLoading = false;
  bool showDescription = true;
  bool showAudio = false;
  bool showVideo = false;
  bool isShareLoading = false;

  String audioFilepath = '';
  Map<String, dynamic> _postDetails = {};
  Map<String, dynamic> _getCommond = {};
  String? getCommond;
  final Map<String, dynamic> _relatedpostDetails = {};
  bool _isLoading = true;
  double _fontSize = 16.0;

  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;
  List<Map<String, dynamic>> relatedNews = [];
  List<Map<String, dynamic>> audioFiles = [];
  List<Map<String, dynamic>> videoFiles = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      PreferenceManager.isLoggedIn().then((value) async {
        if (value) {
          Constants.isLoggedIn = value;
          apiCheckLikeStatus(widget.postId);
        }
      });
      _fetchPostDetails(widget.postId);
      apiGetPostComments(widget.postId);
      _fetchRelatedNews(widget.postId);
      _getCommendDetails(widget.postId);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.white),
      );
    });
  }

  Future<void> _fetchRelatedNews(int postId) async {
    try {
      print(postId);
      print('Fetching related news...');
      final postResponse = await http.get(
        Uri.parse('https://tnreaders.in/api/user/postdetailbyid?id=$postId'),
      );
      log('https://tnreaders.in/api/user/postdetailbyid?id=$postId');
      print('Response received===. ${postResponse.statusCode}');

      if (postResponse.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(postResponse.body);

        relatedNews = List<Map<String, dynamic>>.from(
          data['relatedPosts'] ?? [],
        );
        if (data['assetsInfo'] != null && data['assetsInfo'] is Map) {
          audioFiles = List<Map<String, dynamic>>.from(
            data['assetsInfo']['audio'] ?? [],
          );
          videoFiles = List<Map<String, dynamic>>.from(
            data['assetsInfo']['video'] ?? [],
          );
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

  apiCheckLikeStatus(int postId) {
    if (!Constants.isLoggedIn) {
      return;
    }
    var request = {'userId': Constants.strUserId, 'post_id': postId};
    APIServices().fetchNewsLikeStatus(request).then((response) {
      if (response.code == 200) {
        setState(() {
          userLike = (response.data == "true");
        });
      } else {}
    });
  }

  apiGetPostComments(int postId) {
    var request = {'userId': Constants.strUserId, 'post_id': postId};
    APIServices().fetchPostComments(request).then((response) {
      if (response.code == 200) {
        setState(() {
          commentsdata = response.data;
        });
      } else {}
    });
  }

  apiLikeNews(BuildContext buildContext) {
    if (!Constants.isLoggedIn) {
      navigatePush(context, LoginScreen());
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
      'comment': comments,
    };
    showProgress(buildContext);
    APIServices().postCommentForNews(request).then((response) {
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
    final response = await http.get(
      Uri.parse('https://tnreaders.in/api/user/findPostById?id=$postId'),
    );
    print(response);
    if (response.statusCode == 200) {
      setState(() {
        _postDetails = json.decode(response.body);
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load post details. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
  }

  Future<void> _getCommendDetails(int postId) async {
    final response = await http.get(
      Uri.parse(
        'https://${APIConfig.appURL}/api/get-post-comment-count/$postId',
      ),
    );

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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          // backgroundColor: Colors.white,
          title: Text(
            _isLoading ? 'Loading...' : _postDetails['title'] ?? 'Post Details',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            GestureDetector(
              onTap: _increaseFontSize,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: const Text(
                  'A+',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
            GestureDetector(
              onTap: _decreaseFontSize,
              child: Padding(
                padding: EdgeInsets.all(5),
                child: const Text(
                  'A-',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                String slug = _postDetails['BlogURL'] ?? '';
                String title = _postDetails['title'] ?? 'No title';
                if (!slug.contains("https://www")) {
                  slug = slug.replaceAll("https://", "https://www.");
                }
                Share.share(title + "\n\n" + slug);
              },
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: const Icon(Icons.share, color: Colors.white),
              ),
            ),
          ],
        ),
        body: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColor.colorPrimary!,
                  ),
                ),
              )
            : Container(
                color: Colors.transparent,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppColor.colorGray.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 5),
                                    _postDetails['FullImgPath'] != null &&
                                            _postDetails['FullImgPath']
                                                .isNotEmpty
                                        ? Container(
                                            decoration: const BoxDecoration(
                                              // color: Colors.grey[200],
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(10),
                                              ),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                    Radius.circular(10),
                                                  ),
                                              child: Image.network(
                                                _postDetails['FullImgPath'],
                                                width: double.infinity,
                                                height: 200,
                                                fit: BoxFit.fitWidth,
                                                loadingBuilder:
                                                    (
                                                      BuildContext context,
                                                      Widget child,
                                                      ImageChunkEvent?
                                                      loadingProgress,
                                                    ) {
                                                      if (loadingProgress ==
                                                          null) {
                                                        return child;
                                                      } else {
                                                        return Center(
                                                          child: CircularProgressIndicator(
                                                            value:
                                                                loadingProgress
                                                                        .expectedTotalBytes !=
                                                                    null
                                                                ? loadingProgress
                                                                          .cumulativeBytesLoaded /
                                                                      (loadingProgress
                                                                              .expectedTotalBytes ??
                                                                          1)
                                                                : null,
                                                          ),
                                                        );
                                                      }
                                                    },
                                                errorBuilder:
                                                    (
                                                      BuildContext context,
                                                      Object exception,
                                                      StackTrace? stackTrace,
                                                    ) {
                                                      return Container(
                                                        width: double.infinity,
                                                        height: 200,
                                                        color: Colors.white,
                                                        child: Image.asset(
                                                          'assets/default_image.png',
                                                          width:
                                                              double.infinity,
                                                          height: 200,
                                                        ),
                                                      );
                                                    },
                                              ),
                                            ),
                                          )
                                        : Container(
                                            decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(10),
                                              ),
                                            ),
                                            width: double.infinity,
                                            height: 200,
                                            child: ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                    Radius.circular(10),
                                                  ),
                                              child: Image.asset(
                                                'assets/default_image.png',
                                                width: double.infinity,
                                                height: 200,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _postDetails['category_name'] ??
                                          'No category name',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF440058),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _postDetails['title'] ?? 'No title',
                                      style: TextStyle(
                                        fontSize: _fontSize + 2,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.colorPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Text(
                                    //   _postDetails['sub_title'] ?? 'No title',
                                    //   style: const TextStyle(
                                    //     fontSize: 15,
                                    //   ),
                                    //   maxLines: 3,
                                    //   overflow: TextOverflow.ellipsis,
                                    // ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Column(
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: _showKatturai,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: AppColor.seOrangeL
                                                  .withOpacity(0.5),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                    Radius.circular(5),
                                                  ),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 5,
                                              horizontal: 10,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'கட்டுரை',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color:
                                                        AppColor.colorPrimary,
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                SvgPicture.asset(
                                                  AppImage.ic_article,
                                                ),
                                                const SizedBox(width: 8),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (videoFiles.isNotEmpty)
                                      Row(
                                        children: [
                                          GestureDetector(
                                            onTap: _toggleVideo,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: AppColor.seOrangeL
                                                    .withOpacity(0.5),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(10),
                                                    ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 5,
                                                    horizontal: 10,
                                                  ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'காணொளி',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color:
                                                          AppColor.colorPrimary,
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons.video_chat,
                                                    color:
                                                        AppColor.colorPrimary,
                                                  ),
                                                  SizedBox(width: 8),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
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
                                                                8.0,
                                                              ),
                                                          child: WidgetTextFormField(
                                                            validator: (value) {
                                                              if (value ==
                                                                      null ||
                                                                  value
                                                                      .isEmpty) {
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
                                                                TextInputType
                                                                    .text,
                                                            headerLabelText: "",
                                                            labelText:
                                                                "Enter your comments",
                                                            hintText: "",
                                                            maxLine: 1,
                                                            action:
                                                                TextInputAction
                                                                    .next,
                                                            suffix: IconButton(
                                                              icon: const Icon(
                                                                Icons.send,
                                                                color: Color(
                                                                  0xFF440058,
                                                                ),
                                                              ),
                                                              onPressed: () {
                                                                apiPostComments(
                                                                  buildContext:
                                                                      context,
                                                                );
                                                                _getCommendDetails(
                                                                  widget.postId,
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      formatCommentList(),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                          child: Row(
                                            children: [
                                              SvgPicture.asset(
                                                AppImage.ic_message,
                                                height: 35,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                _getCommond['commentCount']
                                                            .toString() !=
                                                        null
                                                    ? _getCommond['commentCount']
                                                          .toString()
                                                    : '',
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          transitionBuilder:
                                              (
                                                Widget child,
                                                Animation<double> animation,
                                              ) {
                                                return ScaleTransition(
                                                  scale: animation,
                                                  child: child,
                                                );
                                              },
                                          child: userLike
                                              ? InkWell(
                                                  onTap: () async {
                                                    apiDislikeNews(context);
                                                    APIServices()
                                                        .postLikeDetails(
                                                          'dislike',
                                                          widget.postId,
                                                        )
                                                        .then((val) {
                                                          _fetchPostDetails(
                                                            widget.postId,
                                                          );
                                                        });
                                                  },
                                                  child: Row(
                                                    children: [
                                                      SvgPicture.asset(
                                                        AppImage
                                                            .ic_svgFillHeart,
                                                        colorFilter:
                                                            const ColorFilter.mode(
                                                              AppColor
                                                                  .colorPrimary,
                                                              BlendMode.srcIn,
                                                            ),
                                                        height: 35,
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                        _postDetails['likes_count'] !=
                                                                null
                                                            ? _postDetails['likes_count']
                                                                  .toString()
                                                            : '0',
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : InkWell(
                                                  onTap: () async {
                                                    apiLikeNews(context);
                                                    APIServices()
                                                        .postLikeDetails(
                                                          'like',
                                                          widget.postId,
                                                        )
                                                        .then((val) {
                                                          _fetchPostDetails(
                                                            widget.postId,
                                                          );
                                                        });
                                                  },
                                                  child: Row(
                                                    children: [
                                                      SvgPicture.asset(
                                                        AppImage.ic_heart,
                                                        colorFilter:
                                                            const ColorFilter.mode(
                                                              AppColor
                                                                  .colorPrimary,
                                                              BlendMode.srcIn,
                                                            ),
                                                        height: 35,
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                        _postDetails['likes_count'] !=
                                                                null
                                                            ? _postDetails['likes_count']
                                                                  .toString()
                                                            : '0',
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: 8.0),
                                        InkWell(
                                          onTap: () async {
                                            String slug =
                                                _postDetails['BlogURL'] ?? '';
                                            String title =
                                                _postDetails['title'] ??
                                                'No title';
                                            if (!slug.contains("https://www")) {
                                              slug = slug.replaceAll(
                                                "https://",
                                                "https://www.",
                                              );
                                            }
                                            await Share.share(
                                              title + "\n\n" + slug,
                                            );
                                          },
                                          child: SvgPicture.asset(
                                            key: ValueKey<bool>(userLike),
                                            AppImage.ic_share_post,
                                            color: AppColor.colorPrimary,
                                            height: 35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFF60439A),
                                        ),
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                              AppImage.ic_author,
                                              height: 20,
                                              color: const Color(0xFF60439A),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${_postDetails['user_name'] ?? 'Unknown'}',
                                              style: const TextStyle(
                                                fontSize: 12.0,
                                                color: Color(0xFF60439A),
                                                // color:
                                                //     AppColor.colorPrimary.withOpacity(0.8),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _postDetails['created_at'] != null
                                          ? DateFormat.yMMMd().format(
                                              DateTime.parse(
                                                _postDetails['created_at'],
                                              ),
                                            )
                                          : 'Unknown date',
                                      style: const TextStyle(
                                        fontSize: 14.0,
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                if (showDescription)
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColor.colorGray.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(15),
                                    child: Text(
                                      extractTextFromHtml(
                                        _postDetails['description'].toString(),
                                      ),
                                      style: TextStyle(fontSize: _fontSize + 5),
                                    ),
                                  ),
                                const SizedBox(height: 20),
                                if (showVideo)
                                  if (videoFiles.isNotEmpty)
                                    isLoading
                                        ? Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppColor.colorPrimary!,
                                                  ),
                                            ),
                                          )
                                        : SingleChildScrollView(
                                            child: isLoading
                                                ? Center(
                                                    child: CircularProgressIndicator(
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(
                                                            Colors.orange[900]!,
                                                          ),
                                                    ),
                                                  )
                                                : Container(
                                                    color: Colors.white,
                                                    child: ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount:
                                                          videoFiles.length,
                                                      itemBuilder: (context, index) {
                                                        final videoUrl =
                                                            videoFiles[index]['filepath'];
                                                        final videoId =
                                                            _extractVideoId(
                                                              videoUrl,
                                                            );
                                                        return Container(
                                                          color: Colors.black,
                                                          margin:
                                                              const EdgeInsets.symmetric(
                                                                vertical: 8.0,
                                                              ),
                                                          height: 400,
                                                          child: Text(
                                                            'VimeoPlayer Hide',
                                                          ),
                                                          // child: VimeoPlayer(
                                                          //   videoId: videoId,
                                                          // ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                          )
                                  else
                                    isLoading
                                        ? Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppColor.colorPrimary!,
                                                  ),
                                            ),
                                          )
                                        : const Padding(
                                            padding: EdgeInsets.only(
                                              top: 6.0,
                                              bottom: 10,
                                              left: 10,
                                              right: 10,
                                            ),
                                            child: Text(
                                              'வீடியோ இல்லை',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                const SizedBox(height: 20),
                              ],
                            ),

                            // Related News
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0, bottom: 10),
                              child: Text(
                                'தொடர்புடைய செய்திகள்',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.prPurple,
                                ),
                              ),
                            ),

                            Container(
                              // padding: EdgeInsets.all(8.0),
                              child: isLoading
                                  ? Center(
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColor.colorPrimary!,
                                            ),
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,

                                      // children: relatedNews.map((newsItem) {
                                      //   final postId = newsItem['id'];
                                      //   final title =
                                      //       newsItem['title'] ?? 'No Title';
                                      //   final subTitle =
                                      //       newsItem['sub_title'] ?? '';
                                      //   final blogUrl = newsItem['BlogURL'];
                                      //   final fullImgPath =
                                      //       newsItem['FullImgPath'] ?? '';
                                      //   final createdAt =
                                      //       newsItem['created_at'] != null
                                      //           ? DateFormat.yMMMd().format(
                                      //               DateTime.parse(
                                      //                   newsItem['created_at']))
                                      //           : 'Unknown date';
                                      //   final user_name =
                                      //       newsItem['user_name'] ?? '';

                                      //   return InkWell(
                                      //     onTap: () {
                                      //       Navigator.push(
                                      //         context,
                                      //         MaterialPageRoute(
                                      //           builder: (context) =>
                                      //               NewsDetailsPage(
                                      //                   postId: postId),
                                      //         ),
                                      //       );
                                      //     },
                                      //     child: Container(
                                      //       padding: const EdgeInsets.all(8.0),
                                      //       margin: const EdgeInsets.only(
                                      //           bottom: 8.0),
                                      //       decoration: BoxDecoration(
                                      //         border: Border.all(
                                      //             color: AppColor.silverLight),
                                      //         //   color: Colors.grey[200],
                                      //         borderRadius:
                                      //             BorderRadius.circular(8.0),
                                      //       ),
                                      //       child: Row(
                                      //         crossAxisAlignment:
                                      //             CrossAxisAlignment.start,
                                      //         mainAxisAlignment:
                                      //             MainAxisAlignment.start,
                                      //         children: [
                                      //           ClipRRect(
                                      //             borderRadius:
                                      //                 const BorderRadius.all(
                                      //                     Radius.circular(10)),
                                      //             child: Image.network(
                                      //               fullImgPath,
                                      //               width: 100,
                                      //               height: 100,
                                      //               fit: BoxFit.cover,
                                      //               errorBuilder: (context,
                                      //                   error, stackTrace) {
                                      //                 return Image.asset(
                                      //                   'assets/default_image.png',
                                      //                   width: 100,
                                      //                   height: 100.0,
                                      //                   fit: BoxFit.cover,
                                      //                 );
                                      //               },
                                      //             ),
                                      //           ),
                                      //           const SizedBox(width: 10),
                                      //           Expanded(
                                      //             child: Column(
                                      //               crossAxisAlignment:
                                      //                   CrossAxisAlignment
                                      //                       .start,
                                      //               children: [
                                      //                 Row(
                                      //                     mainAxisAlignment:
                                      //                         MainAxisAlignment
                                      //                             .end,
                                      //                     children: [
                                      //                       Expanded(
                                      //                         child: Text(
                                      //                           title,
                                      //                           maxLines: 10,
                                      //                           overflow:
                                      //                               TextOverflow
                                      //                                   .ellipsis,
                                      //                           style:
                                      //                               const TextStyle(
                                      //                             fontSize: 13,
                                      //                             fontWeight:
                                      //                                 FontWeight
                                      //                                     .bold,
                                      //                           ),
                                      //                         ),
                                      //                       ),
                                      //                       IconButton(
                                      //                         onPressed: () {
                                      //                           setState(() {
                                      //                             isShareLoading =
                                      //                                 true;
                                      //                           });
                                      //                           _shareLink(
                                      //                             blogUrl:
                                      //                                 blogUrl,
                                      //                           );
                                      //                         },
                                      //                         icon: SvgPicture
                                      //                             .asset(
                                      //                           AppImage
                                      //                               .ic_share_post,
                                      //                           height: 30,
                                      //                           color: AppColor
                                      //                               .colorPrimary,
                                      //                         ),
                                      //                       ),
                                      //                     ]),
                                      //                 const SizedBox(
                                      //                     height: 10),
                                      //                 Row(
                                      //                   crossAxisAlignment:
                                      //                       CrossAxisAlignment
                                      //                           .center,
                                      //                   mainAxisAlignment:
                                      //                       MainAxisAlignment
                                      //                           .spaceBetween,
                                      //                   children: [
                                      //                     Container(
                                      //                       decoration:
                                      //                           BoxDecoration(
                                      //                         // border: Border.all(color: Colors.orange),
                                      //                         border: Border.all(
                                      //                             color: const Color(
                                      //                                 0xFF60439A)),

                                      //                         borderRadius:
                                      //                             BorderRadius
                                      //                                 .circular(
                                      //                                     20),
                                      //                       ),
                                      //                       child: Padding(
                                      //                         padding:
                                      //                             const EdgeInsets
                                      //                                 .symmetric(
                                      //                                 horizontal:
                                      //                                     3,
                                      //                                 vertical:
                                      //                                     2),
                                      //                         child: Row(
                                      //                             children: [
                                      //                               SvgPicture.asset(
                                      //                                   color: const Color(
                                      //                                       0xFF60439A),
                                      //                                   AppImage
                                      //                                       .ic_author,
                                      //                                   height:
                                      //                                       15),
                                      //                               const SizedBox(
                                      //                                   width:
                                      //                                       6),
                                      //                               Text(
                                      //                                 '${_postDetails['user_name'] ?? 'Unknown'}',
                                      //                                 style:
                                      //                                     const TextStyle(
                                      //                                   fontSize:
                                      //                                       10.0,
                                      //                                   color: Color(
                                      //                                       0xFF60439A),
                                      //                                   // color: AppColor
                                      //                                   //     .colorPrimary
                                      //                                   //     .withOpacity(
                                      //                                   //         0.8),
                                      //                                   fontWeight:
                                      //                                       FontWeight.bold,
                                      //                                 ),
                                      //                               ),
                                      //                               const SizedBox(
                                      //                                 width: 5,
                                      //                               ),
                                      //                             ]),
                                      //                       ),
                                      //                     ),
                                      //                     const SizedBox(
                                      //                         width: 10),
                                      //                     Text(
                                      //                       _postDetails[
                                      //                                   'created_at'] !=
                                      //                               null
                                      //                           ? DateFormat
                                      //                                   .yMMMd()
                                      //                               .format(DateTime.parse(
                                      //                                   _postDetails[
                                      //                                       'created_at']))
                                      //                           : 'Unknown date',
                                      //                       style:
                                      //                           const TextStyle(
                                      //                         fontSize: 12.0,
                                      //                         color:
                                      //                             Colors.orange,
                                      //                       ),
                                      //                     ),
                                      //                     const Spacer(),
                                      //                   ],
                                      //                 ),
                                      //                 const SizedBox(height: 4),
                                      //               ],
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     ),
                                      //   );
                                      // }).toList(),
                                      children: List.generate(
                                        relatedNews.length +
                                            (relatedNews.length ~/ 3),
                                        (index) {
                                          // Insert Native Ad after every 3 news cards
                                          if ((index + 1) % 4 == 0) {
                                            return  NativeAdExample();
                                          }

                                          // Get the correct original news index
                                          final newsIndex =
                                              index - ((index + 1) ~/ 4);
                                          final newsItem =
                                              relatedNews[newsIndex];

                                          final postId = newsItem['id'];
                                          final title =
                                              newsItem['title'] ?? 'No Title';
                                          final blogUrl = newsItem['BlogURL'];
                                          final fullImgPath =
                                              newsItem['FullImgPath'] ?? '';

                                          return InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      NewsDetailsPage(
                                                        postId: postId,
                                                      ),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              // KEEP YOUR EXISTING RELATED NEWS CARD UI HERE
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        isShareLoading ? AppLoader() : const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _shareLink({required String blogUrl}) async {
    // String updatedUrl = _replaceDomain(imageUrl);

    try {
      final response = await http.get(Uri.parse(blogUrl));
      if (response.statusCode == 200) {
        // final directory = await getTemporaryDirectory();
        // final filePath = '${directory.path}/image.jpg';
        // final file = File(filePath);
        // await file.writeAsBytes(response.bodyBytes);
        setState(() {
          isShareLoading = false;
        });
        await Share.share(blogUrl);
      } else {
        await Share.share('No Link Found');
      }
    } catch (e) {
      await Share.share('Broken Link');
    }
  }

  String _replaceDomain(String url) {
    Uri? uri = Uri.tryParse(url);
    if (uri != null) {
      String newUrl = url.replaceAll(uri.host, 'www.readersmenu.com');
      return newUrl;
    }
    return url;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  formatCommentList() {
    return ListView.separated(
      separatorBuilder: (context, innerIndex) {
        return SizedBox(height: 2);
      },
      itemCount: commentsdata.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, innerIndex) {
        var item = commentsdata[innerIndex];
        return Container(
          padding: EdgeInsets.all(10),
          child: Row(
            children: [
              Image.asset('assets/profile.png', width: 40, height: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Spacer(),
                        Text(
                          AppDateUtils.formatPostDate(
                            item.createdAt.toString(),
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Text(item.comments, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}

class PositionData1 {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData1(this.position, this.bufferedPosition, this.duration);
}

class PositionData2 {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData2(this.position, this.bufferedPosition, this.duration);
}

class PositionData3 {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData3(this.position, this.bufferedPosition, this.duration);
}

class PositionData4 {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData4(this.position, this.bufferedPosition, this.duration);
}

class CommentsScreen extends StatefulWidget {
  final int postId;

  const CommentsScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: const Column(
        children: [
          Text(
            'Comments',
            style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
}

void showSliderDialog({
  required BuildContext context,
  required String title,
  required int divisions,
  required double min,
  required double max,
  required double value,
  required Stream<double> stream,
  required ValueChanged<double> onChanged,
}) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamBuilder<double>(
              stream: stream,
              builder: (context, snapshot) {
                return Slider(
                  divisions: divisions,
                  min: min,
                  max: max,
                  value: snapshot.data ?? value,
                  onChanged: onChanged,
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}

class SeekBar extends StatelessWidget {
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final ValueChanged<Duration>? onChangeEnd;

  const SeekBar({
    super.key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          min: 0.0,
          max: duration.inMilliseconds.toDouble(),
          value: position.inMilliseconds.toDouble(),
          onChanged: (value) {
            // Optionally use this method to show a tooltip or feedback
          },
          onChangeEnd: onChangeEnd != null
              ? (value) {
                  onChangeEnd!(Duration(milliseconds: value.toInt()));
                }
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(position)),
            Text(_formatDuration(duration - position)),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class SeekBar1 extends StatelessWidget {
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final ValueChanged<Duration>? onChangeEnd;

  const SeekBar1({
    super.key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          min: 0.0,
          max: duration.inMilliseconds.toDouble(),
          value: position.inMilliseconds.toDouble(),
          onChanged: (value) {
            // Optionally use this method to show a tooltip or feedback
          },
          onChangeEnd: onChangeEnd != null
              ? (value) {
                  onChangeEnd!(Duration(milliseconds: value.toInt()));
                }
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(position)),
            Text(_formatDuration(duration - position)),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class SeekBar2 extends StatelessWidget {
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final ValueChanged<Duration>? onChangeEnd;

  const SeekBar2({
    super.key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          min: 0.0,
          max: duration.inMilliseconds.toDouble(),
          value: position.inMilliseconds.toDouble(),
          onChanged: (value) {},
          onChangeEnd: onChangeEnd != null
              ? (value) {
                  onChangeEnd!(Duration(milliseconds: value.toInt()));
                }
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(position)),
            Text(_formatDuration(duration - position)),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class SeekBar3 extends StatelessWidget {
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final ValueChanged<Duration>? onChangeEnd;

  const SeekBar3({
    super.key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          min: 0.0,
          max: duration.inMilliseconds.toDouble(),
          value: position.inMilliseconds.toDouble(),
          onChanged: (value) {},
          onChangeEnd: onChangeEnd != null
              ? (value) {
                  onChangeEnd!(Duration(milliseconds: value.toInt()));
                }
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(position)),
            Text(_formatDuration(duration - position)),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class SeekBar4 extends StatelessWidget {
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final ValueChanged<Duration>? onChangeEnd;

  const SeekBar4({
    super.key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          min: 0.0,
          max: duration.inMilliseconds.toDouble(),
          value: position.inMilliseconds.toDouble(),
          onChanged: (value) {},
          onChangeEnd: onChangeEnd != null
              ? (value) {
                  onChangeEnd!(Duration(milliseconds: value.toInt()));
                }
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(position)),
            Text(_formatDuration(duration - position)),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
