import 'dart:convert';
import 'dart:developer';

import 'package:makkalcalendar/Reelscategories.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import '../core/widgets/app_loader.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:share_plus/share_plus.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'core/utils/Constants.dart';
import 'view_reel_widget.dart';

class VideosReelScreen extends StatefulWidget {
  final int tab_id;
  const VideosReelScreen({super.key, required this.tab_id});

  @override
  _VideosReelScreenState createState() => _VideosReelScreenState();
}

class _VideosReelScreenState extends State<VideosReelScreen> {
  final int _selectedIndex = 3;
  bool isLoading = false;
  bool _isLoading = true;
  List<Map<String, dynamic>> commentsdata = [];
  late List<Map<String, dynamic>> asstesdata = [];
  final int _currentPage = 0;
  bool userLike = false;
  String usertoken = '';
  String userId = '';
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    asstesdata;
    _getreels();
  }

  String _extractVideoId(String url) {
    return url.split('/').last;
  }

  Future<void> _getreels() async {
    setState(() {
      _isLoading = true;
    });
    const apiUrl = "https://tnreaders.in/mobile/media?type=reels";
    final response = await http.get(Uri.parse(apiUrl));
    try {
      final responsedata = jsonDecode(response.body);
      final List<dynamic> assetsdata = responsedata['assets'];
      if (response.statusCode == 200) {
        setState(() {
          asstesdata = List<Map<String, dynamic>>.from(assetsdata);
          // _videoControllers = asstesdata.map((data) {
          //   final videoId = _extractVideoId(data['path']);
          //   final sharepath = data['path'];
          //   // _controller
          //   //   ..loadRequest(_videoPage(sharepath))
          //   //   ..setJavaScriptMode(JavaScriptMode.unrestricted);
          //   // super.initState();
          //
          //
          //   return VideoPlayerController.network(
          //     'https://vimeo.com/$videoId?autoplay=1&loop=1&autopause=0',
          //   )..initialize();
          // }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Exception during API call: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      userId = prefs.getString('userId') ?? '';
    });
    print('object');
    print(userId);

    String token = prefs.getString('token') ?? '';
    if (_isTokenExpired(token)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  bool _isTokenExpired(String token) {
    if (token.isEmpty) return true;
    DateTime expiryDate = JwtDecoder.getExpirationDate(token);
    return DateTime.now().isAfter(expiryDate);
  }

  Future<void> _fetchuserlike(int postId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        usertoken = prefs.getString('token') ?? '';
      });

      final Map<String, dynamic> body = {'post_id': postId};
      final uri = Uri.parse('https://${APIConfig.appURL}/api/post-likecheck');
      print(uri);
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $usertoken',
        },
        body: jsonEncode(body),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['code'] == 200) {
        setState(() {
          userLike = responseData['data'] == 'true';
        });
      } else {
        print(
            'Failed to load data. Status code: ${response.statusCode}, Response: $responseData');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  Future<void> _fetchpostcomments(int postId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        usertoken = prefs.getString('token') ?? '';
      });

      final Map<String, dynamic> body = {'post_id': postId.toString()};
      final uri = Uri.parse('https://${APIConfig.appURL}/api/get-comments');

      final response = await http.post(
        uri,
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body)['data'];

        setState(() {
          commentsdata = List<Map<String, dynamic>>.from(responseData);
        });
        print('commentsdata');
        print(commentsdata);
      } else {
        print(
            'Failed to load data. Custom status code: ${response.statusCode}');
        print('Error response body: $response.statusCode');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  Future<void> _userlikepost(int postId, String like) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        usertoken = prefs.getString('token') ?? '';
        _loadProfileData();
      });

      final Map<String, dynamic> body = {
        'post_id': postId.toString(),
        "likeaction": like
      };
      final uri = Uri.parse('https://${APIConfig.appURL}/api/post-like');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $usertoken',
        },
        body: jsonEncode(body),
      );

      final responseData = json.decode(response.body);
      if (responseData['code'] == 200) {
        print(responseData);
        setState(() {
          userLike = "true" as bool;
        });
      } else {
        print(
            'Failed to load data. Custom status code: ${responseData['code']}');
        print('Error response body: $responseData');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  Future<void> _addpostcomment(int postId) async {
    try {
      if (!_commentformkey.currentState!.validate()) return;

      final comments = _commentController.text;

      final prefs = await SharedPreferences.getInstance();
      setState(() {
        Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        usertoken = prefs.getString('token') ?? '';
        _loadProfileData();
      });
      setState(() {
        isLoading = true;
      });

      final Map<String, dynamic> body = {
        'post_id': postId.toString(),
        'comment': comments
      };
      final uri = Uri.parse('https://${APIConfig.appURL}/api/new-comments');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $usertoken',
        },
        body: jsonEncode(body),
      );

      final responseData = json.decode(response.body);
      if (responseData['code'] == 200) {
        print(responseData);
        setState(() {
          _commentController.clear();
          isLoading = false;
        });
        // Fetch updated comments
        await _fetchpostcomments(postId);
      } else {
        print(
            'Failed to load data. Custom status code: ${responseData['code']}');
        print('Error response body: $responseData');
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      print('An error occurred: $error');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _userliketnreader(int postId, String like) async {
    try {
      final Map<String, dynamic> body = {
        'postId': postId.toString(),
        'actionReq': like,
      };
      const String uri = 'https://tnreaders.in/api/user/postlikedislike';

      final response = await http.post(
        Uri.parse(uri),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print(response);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print(responseData);
        setState(() {
          userLike = "true" as bool;
        });
      } else {
        print(
            'Failed to load data. Custom status code: ${response.statusCode}');
        print('Error response body: ${response.body}');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  Future<void> _userunliketnreader(int postId, String dislike) async {
    try {
      final Map<String, dynamic> body = {
        'postId': postId.toString(),
        'actionReq': dislike,
      };
      const String uri = 'https://tnreaders.in/api/user/postlikedislike';

      final response = await http.post(
        Uri.parse(uri),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print(response);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print(responseData);
        setState(() {
          userLike = "false" as bool;
        });
      } else {
        print(
            'Failed to load data. Custom status code: ${response.statusCode}');
        print('Error response body: ${response.body}');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  Future<void> _userunlikepost(int postId, String unlike) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        usertoken = prefs.getString('token') ?? '';
        _loadProfileData();
      });

      final Map<String, dynamic> body = {
        'post_id': postId.toString(),
        "unlikeaction": unlike
      };
      final uri = Uri.parse('https://${APIConfig.appURL}/api/post-unlike');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $usertoken',
        },
        body: jsonEncode(body),
      );

      final responseData = json.decode(response.body);
      print(responseData);
      if (responseData['code'] == 200) {
        setState(() {
          userLike = "false" as bool;
        });
        print(responseData);
      } else {
        print(
            'Failed to load data. Custom status code: ${responseData['code']}');
        print('Error response body: $responseData');
      }
    } catch (error) {
      print('An error occurred: $error');
    }
  }

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  @override
  void dispose() {
    super.dispose();
  }

  final PageController pageController = PageController(initialPage: 1);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? Center(child: AppLoader())
          : Container(
              child: Stack(
                children: [
                  PageView.builder(
                    scrollDirection: Axis.vertical,
                    controller: pageController,
                    itemCount: asstesdata.length,
                    onPageChanged: (index) async {},
                    itemBuilder: (context, index) {
                      var id = asstesdata[index]['id'];
                      final sharepath = asstesdata[index]['path'];
                      final videoId = _extractVideoId(sharepath);
                      log("Video Share path===>$sharepath");

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          ViewReelWidget(
                            autoPlay: true,
                            vimeoId: videoId,
                          ),
                          Positioned(
                            right: screenWidth * 0.01,
                            bottom: screenHeight * 0.03,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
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
                                              if (!Constants.isLoggedIn) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          const LoginScreen()),
                                                );
                                                return;
                                              }
                                              setState(() {
                                                userLike = false;
                                              });

                                              final postId = id;
                                              const unlike = 'unlike';
                                              const dislike = 'dislike';

                                              await _userunlikepost(
                                                  postId, unlike);
                                              await _userunliketnreader(
                                                  postId, dislike);

                                              print(
                                                  'User unliked post $postId');
                                            },
                                            child: SvgPicture.asset(
                                                AppImage.ic_svgFillHeart),
                                          )
                                        : InkWell(
                                            onTap: () async {
                                              if (!Constants.isLoggedIn) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          const LoginScreen()),
                                                );
                                                return;
                                              }
                                              setState(() {
                                                userLike = true;
                                              });

                                              final postId = id;
                                              const like = 'like';

                                              await _userlikepost(postId, like);
                                              await _userliketnreader(
                                                  postId, like);

                                              print('User liked post $postId');
                                            },
                                            child: SvgPicture.asset(
                                              height: 35,
                                              AppImage.ic_heart,
                                              color: Colors.white,
                                            ),
                                          )),
                                const SizedBox(height: 20),
                                InkWell(
                                  onTap: () async {
                                    showModalBottomSheet(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return Container(
                                          color: Colors.white,
                                          child: Column(
                                            children: <Widget>[
                                              Form(
                                                key: _commentformkey,
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16.0,
                                                      vertical: 8.0),
                                                  child: TextFormField(
                                                    controller:
                                                        _commentController,
                                                    decoration: InputDecoration(
                                                      hintText:
                                                          'Add a comment...',
                                                      border: InputBorder.none,
                                                      suffixIcon: IconButton(
                                                        icon: const Icon(
                                                            Icons.send,
                                                            color: Color(
                                                                0xFF440058)),
                                                        onPressed: isLoading
                                                            ? null
                                                            : () =>
                                                                _addpostcomment(
                                                                    id),
                                                      ),
                                                    ),
                                                    validator: (value) {
                                                      if (value == null ||
                                                          value.isEmpty) {
                                                        return 'Please enter a comment';
                                                      }
                                                      return null;
                                                    },
                                                  ),
                                                ),
                                              ),
                                              isLoading
                                                  ? Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 20.0),
                                                      child: Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                      Color>(
                                                                  Colors.orange[
                                                                      900]!),
                                                        ),
                                                      ),
                                                    )
                                                  : Expanded(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          children: <Widget>[
                                                            if (commentsdata
                                                                .isNotEmpty)
                                                              for (var item
                                                                  in commentsdata)
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          16.0),
                                                                  child: Row(
                                                                    children: <Widget>[
                                                                      Image
                                                                          .asset(
                                                                        'assets/mmpeoples.png',
                                                                        width:
                                                                            40,
                                                                        height:
                                                                            30,
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              12),
                                                                      Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: <Widget>[
                                                                          Row(
                                                                            children: <Widget>[
                                                                              Text(
                                                                                '${item['user_name']}',
                                                                                style: const TextStyle(
                                                                                  fontWeight: FontWeight.bold,
                                                                                  fontSize: 16,
                                                                                ),
                                                                              ),
                                                                              const SizedBox(width: 8),
                                                                              Text(
                                                                                formatDate(item['created_at']),
                                                                                style: const TextStyle(
                                                                                  fontSize: 12,
                                                                                  color: Colors.grey,
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          const SizedBox(
                                                                              height: 4),
                                                                          Text(
                                                                            '${item['comments']}',
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 12,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                )
                                                            else
                                                              const Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(
                                                                            16.0),
                                                                child: Text(
                                                                  'No Comments',
                                                                  style:
                                                                      TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        16,
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: SvgPicture.asset(
                                    height: 35,
                                    AppImage.ic_message,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                InkWell(
                                  onTap: () {
                                    Share.share(sharepath);
                                  },
                                  child: SvgPicture.asset(
                                    height: 35,
                                    AppImage.ic_share_post,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                  onSelected: (String result) {
                                    print(result);
                                  },
                                  itemBuilder: (BuildContext context) =>
                                      <PopupMenuEntry<String>>[
                                    const PopupMenuItem<String>(
                                      value: 'Report',
                                      child: Text('Report'),
                                    ),
                                    const PopupMenuItem<String>(
                                      value: 'Hide',
                                      child: Text('Hide'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: screenHeight * 0.03,
                            left: screenWidth * 0.05,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.white,
                                  radius: 20,
                                  child: Image.asset(
                                    'assets/mmpeoples.png',
                                    width: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Mpeoples',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  Container(
                    child: Padding(
                      padding: EdgeInsets.only(top: 30, left: 10),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () {
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //       builder: (context) => const Reelscategories()),
                          // );
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
