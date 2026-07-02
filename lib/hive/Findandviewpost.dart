import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/lookit/Updates/Reelscreen.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

class Posterviewerpage extends StatefulWidget {
  final String postId;

  const Posterviewerpage({Key? key, required this.postId}) : super(key: key);

  @override
  _PosterviewerpageState createState() => _PosterviewerpageState();
}

class _PosterviewerpageState extends State<Posterviewerpage> {
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  bool userviewed = false;
  UpdatePostModel? _postDetails;
  int likecount = 0;
  int dislikecount = 0;
  int commentcount = 0;
  int sharecount = 0;
  int viewscount = 0;

  @override
  void initState() {
    super.initState();
    fetcharticles();
  }

  fetcharticles() async {
    setState(() {
      isLoading = true;
    });

    await _fetchPostDetails(widget.postId);
    handleView(_postDetails!.id.toString());
    setState(() => isLoading = false);
  }

  Future<void> handleView(String postId) async {
    final box = Hive.box('updateviews');

    List viewedPosts = box.get('updatepostviewes', defaultValue: []);

    if (!viewedPosts.contains(postId)) {
      viewedPosts.add(postId);
      print("not viwed $postId");
      await box.put('updatepostviewes', viewedPosts);

      APIServices().fetchpostnewviewStatus(
        postId,
      );
    }
  }

  Future<void> handleReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);

    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, "", newReaction);
      }
    } else if (currentReaction != "like") {
      // Switching reaction
      await box.put(postId, newReaction);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, currentReaction);
      }
    } else if (currentReaction != "dislike") {
      // Switching reaction
      await box.put(postId, newReaction);
      print(APIConfig.authToken);
      if (Constants.isLoggedIn) {
        apiLikeloginlike(context, postId, newReaction);
      } else {
        apiLikeNewsnew(context, postId, newReaction, currentReaction);
      }
    }
  }

  apiLikeNewsnew(BuildContext buildContext, postid, String increase,
      String decrease) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putupdatelike(request);
      if (response.success == true && context.mounted) {
        setState(() {
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    var request = {'post_id': postid, 'type': action};

    try {
      final response = await APIServices().putupdateloginlike(request);
      if (response.success == true && context.mounted) {
        setState(() {
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  Future<void> _fetchPostDetails(String postId) async {
    final url = Uri.parse(
        'https://${APIConfig.appURL}/api/user/findPostByIdupdate?id=${widget.postId}');

    print(url);
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body);

        setState(() {
          _postDetails = UpdatePostModel.fromJson(jsonMap);
          print(_postDetails!.type);
          likecount = int.parse(_postDetails!.like!);
          dislikecount = int.parse(_postDetails!.dislike!);
          sharecount = int.parse(_postDetails!.share!);
          commentcount = int.parse(_postDetails!.comment!);
          viewscount = int.parse(_postDetails!.views!);
        });
      } else {
        print('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching post: $e');
    }
  }

  Future<void> apiCheckviews(String postId) async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    PreferenceManager.getUserInfo();
    if (Constants.strUserId == "" || APIConfig.authToken == "") {
      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
      }
    }
    print(postId);
    print(Constants.strUserId);
    print("views addesd");
    APIServices().fetchpostviewStatus(postId, Constants.strUserId);
  }

  Future<void> apiCheckLikeStatus(String postId) async {
    likecount = int.tryParse(_postDetails!.like!) ?? 0;
    dislikecount = int.tryParse(_postDetails!.dislike!) ?? 0;
    commentcount = int.tryParse(_postDetails!.comment!) ?? 0;
    sharecount = int.tryParse(_postDetails!.share!) ?? 0;
    viewscount = int.tryParse(_postDetails!.views!) ?? 0;
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    PreferenceManager.getUserInfo();
    if (Constants.strUserId == "" || APIConfig.authToken == "") {
      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
      }
    }
    try {
      final response =
          await APIServices().fetchpostLikeStatus(postId, Constants.strUserId);
      if (!mounted) return; //
      if (response.success == true && context.mounted) {
        print(userviewed);
        setState(() {
          userLike = response.liked == true ? true : false;
          userdislike = response.disliked == true ? true : false;
          userviewed = response.view == true ? true : false;
          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  apiLikeNews(BuildContext buildContext, postid, String Actiontype) async {
    if (!Constants.isLoggedIn) {
      navigatePush(context, LoginLookit());
      return;
    }
    PreferenceManager.getUserInfo();
    var request = {
      'user_id': Constants.strUserId,
      'post_id': postid,
      'type': Actiontype,
    };

    try {
      final response = await APIServices().putpostLike(request);
      if (!mounted) return; //
      if (response.success == true && context.mounted) {
        setState(() {
          userLike = response.like == true ? true : false;
          userdislike = response.dislike == true ? true : false;

          likecount = response!.likesCount!;
          dislikecount = response!.dislikeCount!;
        });
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  final List<String> avatars = [
    "https://i.pravatar.cc/150?img=1",
    "https://i.pravatar.cc/150?img=2",
    "https://i.pravatar.cc/150?img=3",
    "https://i.pravatar.cc/150?img=4",
    "https://i.pravatar.cc/150?img=5",
  ];

  final Random _random = Random();

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  Future<void> _openWhatsApp(message) async {
    final encodedMessage = Uri.encodeComponent(message);
    final url = "whatsapp://send?text=$encodedMessage";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // WhatsApp not installed
      debugPrint("WhatsApp is not installed on this device.");
    }
  }

  final player = AudioPlayer();

  Future<void> _playCoinSound() async {
    try {
      await player.setAsset('assets/images/lookithome/likesound.mp3');
      await player.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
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
          child: Commentspost(id: postid),
        );
      },
    );

    if (result == true) {
      print("✅ User closed with back press");
      // fetchCommentlegth();
    } else {
      print("❌ Closed in some other way");
    }
  }

  String shortTimeAgoNoTilde(String date) {
    final Date = DateTime.tryParse(date);
    final formatted = timeago.format(Date!, locale: 'en_short');

    // remove any leading "~" and any leading whitespace
    return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchpostsharecountadd(postId);
  }

  String formatNumber(int number) {
    if (number >= 1000000000) {
      // 1B+
      return "${(number / 1000000000).toStringAsFixed(1)}B";
    } else if (number >= 1000000) {
      // 1M+
      return "${(number / 1000000).toStringAsFixed(1)}M";
    } else if (number >= 1000) {
      // 1K+
      return "${(number / 1000).toStringAsFixed(1)}K";
    } else {
      return number.toString();
    }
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
    final box = Hive.box('updatereaction');
    final loginbox = Hive.box('appBox');
    final bool loggedin = loginbox.get('isloggedin');

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("View Post",
              style: GoogleFonts.anekTamil(
                  color: AppColor.colorBlack,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          backgroundColor: Colors.transparent,
          // centerTitle: true,
          leading: IconButton(
              onPressed: () {
                navigatePop(context);
              },
              icon: Image.asset(
                AppImage.lookitnavback,
                height: 24,
                width: 24,
              )),
        ),
        body: isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [fullScreenLoader()],
              )
            : _postDetails == null
                ? formatcarosoulloading()
                : Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(vertical: 5.0, horizontal: 15.0),
                    padding: EdgeInsets.symmetric(horizontal: 5.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                                flex: 6,
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      child: Image.asset(
                                        'assets/images/categoryicon/profile.png',
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      _postDetails!.user!.name!,
                                      style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: AppColor.colorBlack),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      shortTimeAgoNoTilde(
                                          _postDetails!.createdAt!),
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: AppColor.colorTFFDisableBack,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      "•",
                                      style: GoogleFonts.poppins(
                                        color: AppColor.colorTFFDisableBack,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      "${viewscount.toString()} views",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: AppColor.colorTFFDisableBack,
                                      ),
                                    ),
                                  ],
                                )),
                            Expanded(
                                flex: 4,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    _postDetails!.categoryName != null
                                        ? Flexible(
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 8.0,
                                                  vertical: 3.0),
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  color: AppColor.colorPrimary
                                                      .withOpacity(0.1)),
                                              child: Text(
                                                _postDetails!.categoryName!,
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                                style: GoogleFonts.poppins(
                                                    fontSize: 10,
                                                    color:
                                                        AppColor.colorPrimary),
                                              ),
                                            ),
                                          )
                                        : SizedBox.shrink(),
                                    Icon(
                                      Icons.more_vert,
                                      color: AppColor.colorBlack,
                                      size: 20,
                                    )
                                  ],
                                ))
                          ],
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        if (_postDetails!.type == "VIDEO") ...[
                          GestureDetector(
                            onDoubleTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Posterviewerpage(
                                      postId: _postDetails!.id!,
                                      // categoryname: "",
                                    ),
                                  ));
                            },
                            child: ReelVideoWidget(
                              videoUrl: _postDetails!.video_url!,
                              thumbnailUrl: _postDetails!.image!,
                            ),
                          )
                        ],
                        if (_postDetails!.type == "image") ...[
                          GestureDetector(
                            onDoubleTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Posterviewerpage(
                                      postId: _postDetails!.id!,
                                      // categoryname: "",
                                    ),
                                  ));
                            },
                            child: CachedNetworkImage(
                              imageUrl: _postDetails!.image!,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => Shimmer.fromColors(
                                highlightColor: Colors.white,
                                baseColor: Colors.grey.shade400,
                                child: Container(
                                  height: 200,
                                  width: double.maxFinite,
                                  color: Colors.grey,
                                ),
                              ),
                              errorWidget: (context, url, error) => Image.asset(
                                'assets/images/lookithome/emptywebthumbnail.webp',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                        // CachedNetworkImage(
                        //   imageUrl: _postDetails!.image!,
                        //   fit: BoxFit.contain,
                        //   placeholder: (context, url) => Shimmer.fromColors(
                        //     highlightColor: Colors.white,
                        //     baseColor: Colors.grey.shade400,
                        //     child: Container(
                        //       height: 200,
                        //       width: double.maxFinite,
                        //       color: Colors.grey,
                        //     ),
                        //   ),
                        //   errorWidget: (context, url, error) => Image.asset(
                        //     'assets/images/lookithome/emptywebthumbnail.webp',
                        //     fit: BoxFit.contain,
                        //   ),
                        // ),
                        SizedBox(
                          height: 5,
                        ),
                        Container(
                          // padding: const EdgeInsets.symmetric(horizontal: .0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Container(
                                padding: EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    width: 0.5,
                                    color: AppColor.colorBlack.withOpacity(0.2),
                                  ),
                                ),
                                child: ValueListenableBuilder(
                                  valueListenable:
                                      box.listenable(keys: [widget.postId]),
                                  builder: (context, Box box, _) {
                                    final reaction = box.get(widget.postId);

                                    final isLiked = reaction == "like";
                                    final isDisliked = reaction == "dislike";

                                    return IntrinsicHeight(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          /// 👍 LIKE BUTTON
                                          LikeJumpSvg(
                                            assetPath: AppImage.ic_svglikeHeart,
                                            isliked: isLiked,
                                            size: 25,
                                            fontsize: 12,
                                            tilte: likecount.toString(),
                                            // tilte: likecount.toString(),
                                            isposter: false,
                                            onLiked: () async {
                                              await handleReaction(
                                                box: box,
                                                postId: widget.postId,
                                                newReaction: "like",
                                                context: context,
                                              );

                                              final current =
                                                  box.get(widget.postId);
                                              if (current == "like") {
                                                _playCoinSound();
                                              }
                                            },
                                          ),

                                          const SizedBox(
                                            width: 5,
                                            child: VerticalDivider(
                                                width: 1,
                                                color:
                                                    AppColor.colorbordercolor),
                                          ),

                                          LikeJumpSvg(
                                            assetPath:
                                                AppImage.ic_svgdislikeHeart,
                                            isliked: isDisliked,
                                            tilte: dislikecount.toString(),
                                            fontsize: 12,
                                            isposter: false,
                                            size: 25,
                                            onLiked: () async {
                                              await handleReaction(
                                                box: box,
                                                postId: widget.postId,
                                                newReaction: "dislike",
                                                context: context,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        width: 0.5,
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: InkWell(
                                  onTap: () {
                                    if (!Constants.isLoggedIn) {
                                      showLoginBottomSheet();
                                    } else {
                                      openComments(context, _postDetails!.id!);
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          AppImage.ic_svgcommenticon,
                                          color: AppColor.colorGrayDark,
                                          height: 25),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Container(
                                          // height: 40,
                                          alignment: Alignment.bottomCenter,
                                          child: RollingNumber(
                                            value: commentcount,
                                            style: GoogleFonts.poppins(
                                                fontSize: 13,
                                                color: AppColor.colorAppHint),
                                          ))
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.0, vertical: 6.0),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        width: 0.5,
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: InkWell(
                                  onTap: () async {
                                    apisharecountadd(_postDetails!.id!);
                                    // String slug =
                                    //     "${_postDetails!.}/${_postDetails!.seoTitle}" ??
                                    //         '';
                                    // String title =
                                    //     _postDetails!.title ?? 'No title';
                                    // String id = _postDetails!.id ?? "";
                                    // String desc = _postDetails!.description!;
                                    String? imageUrl = _postDetails!.image;
                                    // <-- make sure you have image

                                    // if (!slug.contains("https://www")) {
                                    //   slug = slug.replaceAll(
                                    //       "https://", "https://www.");
                                    // }
                                    // String trimdesc = desc.trim();
                                    // if (trimdesc.length > 50) {
                                    //   trimdesc = trimdesc.substring(0, 50) +
                                    //       "... " +
                                    //       "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                    // }
                                    // apisharecountadd(_postDetails!.id!);

                                    if (imageUrl != null &&
                                        imageUrl.isNotEmpty) {
                                      try {
                                        // download image and save locally
                                        final response =
                                            await http.get(Uri.parse(imageUrl));
                                        final bytes = response.bodyBytes;

                                        final tempDir =
                                            await getTemporaryDirectory();
                                        final file = File(
                                            '${tempDir.path}/shared_image.jpg');
                                        await file.writeAsBytes(bytes);

                                        // Share text + image
                                        await Share.shareXFiles(
                                          [XFile(file.path)],
                                          // text:
                                          //     "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                        );
                                      } catch (e) {
                                        debugPrint(
                                            "❌ Error sharing with image: $e");

                                        // fallback: share only text if image fails
                                        // await Share.share("$title\n\n$slug\n\n");
                                      }
                                    } else {
                                      // if no image available, just share text
                                      // await Share.share("$title\n\n$slug\n\n");
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                        key: ValueKey<bool>(userLike),
                                        AppImage.ic_share_post,
                                        color: AppColor.colorGrayDark,
                                        height: 20,
                                      ),
                                      Text(
                                          // "95",
                                          formatNumber(sharecount),
                                          style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 13,
                                              color: AppColor.colorAppHint)),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        width: 0.5,
                                        color: AppColor.colorBlack
                                            .withOpacity(0.2))),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    InkWell(
                                        onTap: () async {
                                          String link = _postDetails!.BlogURL!;

                                          // String title =
                                          //     _postDetails!.title ?? "No title";
                                          // String desc =
                                          //     _postDetails!.description ?? "";
                                          // String? imageUrl =
                                          //     _postDetails!.webThumbnail;

                                          // if (!slug.contains("https://www")) {
                                          //   slug = slug.replaceAll(
                                          //       "https://", "https://www.");
                                          // }

                                          await shareToWhatsApp(link);
                                        },
                                        child: Image.asset(
                                          AppImage.lookitwticon,
                                          height: 23,
                                        )),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 5),
                                      height: 26,
                                      width: 1,
                                      color:
                                          AppColor.colorBlack.withOpacity(0.1),
                                    ),
                                    InkWell(
                                        onTap: () async {
                                          // String slug =
                                          //     "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}" ??
                                          //         '';
                                          // String title =
                                          //     _postDetails!.title ?? 'No title';
                                          // String id = _postDetails!.id ?? "";
                                          // String desc = _postDetails!.description!;
                                          String? imageUrl =
                                              _postDetails!.image;
                                          // // <-- make sure you have image

                                          // if (!slug.contains("https://www")) {
                                          //   slug = slug.replaceAll(
                                          //       "https://", "https://www.");
                                          // }
                                          // String trimdesc = desc.trim();
                                          // if (trimdesc.length > 50) {
                                          //   trimdesc = trimdesc.substring(0, 50) +
                                          //       "... " +
                                          //       "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                          // }
                                          apisharecountadd(_postDetails!.id!);
                                          if (imageUrl != null &&
                                              imageUrl.isNotEmpty) {
                                            try {
                                              // download image and save locally
                                              final response = await http
                                                  .get(Uri.parse(imageUrl));
                                              final bytes = response.bodyBytes;

                                              final tempDir =
                                                  await getTemporaryDirectory();
                                              final file = File(
                                                  '${tempDir.path}/shared_image.jpg');
                                              await file.writeAsBytes(bytes);

                                              // Share text + image
                                              await Share.shareXFiles(
                                                [XFile(file.path)],
                                                // text:
                                                // "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                              );
                                            } catch (e) {
                                              debugPrint(
                                                  "❌ Error sharing with image: $e");

                                              // fallback: share only text if image fails
                                              await Share.share("sample"
                                                  // "$title\n\n$slug\n\n"
                                                  );
                                            }
                                          } else {
                                            // if no image available, just share text
                                            await Share.share("sample"
                                                // "$title\n\n$slug\n\n"
                                                );
                                          }
                                        },
                                        child: Image.asset(
                                          AppImage.lookitfbicon,
                                          height: 23,
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                      ],
                    ),
                  ));
  }
}

Future<void> shareToWhatsApp(String link) async {
  final message = "$link";
  final encoded = Uri.encodeComponent(message);
  final url = "whatsapp://send?text=$encoded";

  if (await canLaunchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  } else {
    debugPrint("❌ WhatsApp is not installed!");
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
                      "assets/images/categoryicon/profile.png",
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
