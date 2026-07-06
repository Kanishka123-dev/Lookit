import 'dart:convert';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:shimmer/shimmer.dart';
import 'package:timeago/timeago.dart' as timeago;

class CommentsSheet extends StatefulWidget {
  final String id;

  const CommentsSheet({Key? key, required this.id}) : super(key: key);

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet>
    with SingleTickerProviderStateMixin {
  late Future<List<Commentresponse>> _commentsFuture;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String username = "";
  final _loginFormKey = GlobalKey<FormState>();

  late AnimationController _animateController;
  late Animation<Alignment> _alignmentAnimation;
  late Animation<double> _rotationZAnimation;
  late Animation<double> _flipXAnimation;
  bool _toggled = false;

  @override
  void initState() {
    super.initState();
    _commentsFuture = fetchComments();

    // controller for the motion
    _animateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Alignments map to positions inside the input area (left/right, slightly up/down).
    // Alignment coordinates: (-1,-1) top-left .. (1,1) bottom-right.
    final Alignment startAlign = const Alignment(0.88, 0.6); // bottom-right-ish
    final Alignment upAlign = const Alignment(0.88, -0.6); // slightly up
    final Alignment leftAlign = const Alignment(-0.88, 0.6); // bottom-left-ish

    _alignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(begin: startAlign, end: upAlign)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(begin: upAlign, end: leftAlign)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(begin: leftAlign, end: startAlign)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(_animateController);

    // Z-rotation (2D spin-ish) in radians
    _rotationZAnimation = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: math.pi / 6)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 1),
      TweenSequenceItem(
          tween: Tween(begin: math.pi / 6, end: -math.pi / 6)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 2),
      TweenSequenceItem(
          tween: Tween(begin: -math.pi / 6, end: 0.0)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 2),
    ]).animate(_animateController);

    // X-rotation (3D horizontal tilt / flip feel)
    _flipXAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -math.pi / 10)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -math.pi / 10, end: math.pi / 10)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween(begin: math.pi / 10, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(_animateController);

    // auto-focus input when sheet opens
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  String shortTimeAgo(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return "";

    final result = timeago.format(parsedDate, locale: 'en_short');
    final cleaned = result.replaceFirst(RegExp(r'^[~\s]+'), '');

    return cleaned == "now" ? "now" : "$cleaned ago";
  }

  Future<List<Commentresponse>> fetchComments() async {
    await PreferenceManager.getUserInfo();
    setState(() {
      username = Constants.strUserName;
    });

    final response = await http.get(
        Uri.parse("${APIConfig.appURL}comments-list?post_id=${widget.id}"));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> commentsJson = data['data'] ?? [];
      return commentsJson.map((e) => Commentresponse.fromJson(e)).toList();
      // .reversed
      // .toList();
    } else {
      throw Exception("Failed to load comments");
    }
  }

  Future<void> postComment(String name, String text) async {
    PreferenceManager.getUserInfo();
    final id = widget.id;
    await http.post(
      Uri.parse("${APIConfig.appURL}user/saveComment"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "post_id": id,
        "user_id": Constants.strUserId,
        "username": Constants.strUserName,
        "comment": text
      }),
    );
  }

  void _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    await postComment(Constants.strUserName, text);
    _controller.clear();

    setState(() {
      _commentsFuture = fetchComments();
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void _animateButton() {
    if (_toggled) {
      _animateController.reverse();
    } else {
      _animateController.forward(from: 0.0);
    }
    _sendComment();
    _toggled = !_toggled;
  }

  String commentError = "";

  @override
  void dispose() {
    _animateController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double inputAreaHeight = 64.0;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true);
        return false;
      },
      child: SafeArea(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Column(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: FutureBuilder<List<Commentresponse>>(
                    future: _commentsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text("No comments yet"));
                      }

                      final comments = snapshot.data!;
                      return ListView.separated(
                        padding: const EdgeInsets.all(5),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = comments[index];
                          final avatarImage = item.profile_image;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipOval(
                                  child: Image.network(
                                    avatarImage ??
                                        "https://tnreaders.in/media/mpeoplesmedia/profile.png",
                                    height: 30,
                                    width: 30,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return Shimmer.fromColors(
                                        highlightColor: Colors.white,
                                        baseColor: Colors.grey,
                                        child: Container(
                                            color: Colors.grey,
                                            height: 30,
                                            width: 30),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 30,
                                        width: 30,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.person,
                                            size: 20, color: Colors.black45),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              item.userName!,
                                              style: GoogleFonts.poppins(
                                                  color: AppColor.colorBlack,
                                                  fontSize: 13),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            shortTimeAgo(item!.createdAt!),
                                            style: GoogleFonts.poppins(
                                              fontSize: 9,
                                              color:
                                                  AppColor.colorTFFDisableBack,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ExpandableText(
                                        text: item.content ?? '',
                                        maxLines: 2,
                                        fontsize: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Form(
                  key: _loginFormKey,
                  child: Container(
                    height: inputAreaHeight,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      border: const Border(top: BorderSide(color: Colors.grey)),
                    ),
                    child: Stack(
                      children: [
                        Row(
                          children: [
                            ClipOval(
                              child: Image.network(
                                Constants.profileiamge.isNotEmpty
                                    ? Constants.strprofileicon
                                    : "https://tnreaders.in/media/mpeoplesmedia/profile.png",
                                height: 40,
                                width: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                        child: Icon(Icons.person,
                                            size: 40, color: Colors.black45)),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                minLines: 1,
                                maxLines: 6,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return "Please enter your comment";
                                  }
                                  return null;
                                },
                                controller: _controller,
                                focusNode: _focusNode,

                                decoration: InputDecoration(
                                  hintText: "Write a comment...",
                                  border: InputBorder.none,
                                  errorText: commentError,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 0, horizontal: 0),
                                ),
                                // onFieldSubmitted: (_) {}
                              ),
                            ),
                          ],
                        ),
                        AnimatedBuilder(
                          animation: _animateController,
                          builder: (context, child) {
                            final align = _alignmentAnimation.value;
                            final zRot = _rotationZAnimation.value;
                            final xRot = _flipXAnimation.value;

                            return Align(
                              alignment: align,
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateX(xRot),
                                child: Transform.rotate(
                                  angle: zRot,
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(50),
                                    // shape: BoxShape.circle,
                                    child: InkResponse(
                                      // onTap: () async {
                                      //   FocusScope.of(context).unfocus();

                                      //   if (!_loginFormKey.currentState!
                                      //       .validate()) {
                                      //     await _animateController.forward();
                                      //     await _animateController.reverse();
                                      //     return;
                                      //   }

                                      //   _sendComment();
                                      //   _animateButton();
                                      // },
                                      onTap: () async {
                                        FocusScope.of(context).unfocus();

                                        if (_controller.text.trim().isEmpty) {
                                          setState(() {
                                            commentError =
                                                "Please enter your comment";
                                          });

                                          return;
                                        } else {
                                          setState(() {
                                            commentError = "";
                                          });

                                          _animateButton();
                                        }
                                      },
                                      radius: 28,
                                      splashFactory: InkRipple.splashFactory,
                                      child: Container(
                                        height: 40,
                                        width: 40,
                                        decoration: BoxDecoration(
                                          color: AppColor.colorWhite,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.2),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(Icons.send,
                                            color: AppColor.colorPrimary,
                                            size: 20),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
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

class Commentspost extends StatefulWidget {
  final String id;

  const Commentspost({Key? key, required this.id}) : super(key: key);

  @override
  State<Commentspost> createState() => _CommentspostState();
}

class _CommentspostState extends State<Commentspost>
    with SingleTickerProviderStateMixin {
  late Future<List<Commentresponse>> _commentsFuture;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String userid = "";
  String commentError = "";
  late AnimationController _animateController;
  late Animation<Alignment> _alignmentAnimation;
  late Animation<double> _rotationZAnimation;
  late Animation<double> _flipXAnimation;
  bool _toggled = false;

  @override
  void initState() {
    super.initState();

    _commentsFuture = fetchComments();

    // controller for the motion
    _animateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    final Alignment startAlign = const Alignment(0.88, 0.6);
    final Alignment upAlign = const Alignment(0.88, -0.6);
    final Alignment leftAlign = const Alignment(-0.88, 0.6);

    _alignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(begin: startAlign, end: upAlign)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(begin: upAlign, end: leftAlign)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(begin: leftAlign, end: startAlign)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(_animateController);

    // Z-rotation (2D spin-ish) in radians
    _rotationZAnimation = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: math.pi / 6)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 1),
      TweenSequenceItem(
          tween: Tween(begin: math.pi / 6, end: -math.pi / 6)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 2),
      TweenSequenceItem(
          tween: Tween(begin: -math.pi / 6, end: 0.0)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 2),
    ]).animate(_animateController);

    // X-rotation (3D horizontal tilt / flip feel)
    _flipXAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -math.pi / 10)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -math.pi / 10, end: math.pi / 10)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween(begin: math.pi / 10, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(_animateController);

    // auto-focus input when sheet opens
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  String shortTimeAgo(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return "";

    final result = timeago.format(parsedDate, locale: 'en_short');
    final cleaned = result.replaceFirst(RegExp(r'^[~\s]+'), '');

    return cleaned == "now" ? "now" : "$cleaned ago";
  }

  Future<List<Commentresponse>> fetchComments() async {
    final response = await http.get(Uri.parse(
        "${APIConfig.appURL}post-comment-list?post_id=${widget.id}"
        // "https://tnreaders.in/mobile/post-comment-list?post_id=${widget.id}"
        ));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> commentsJson = data['data'] ?? [];
      return commentsJson.map((e) => Commentresponse.fromJson(e)).toList();
      // .reversed
      // .toList();
    } else {
      throw Exception("Failed to load comments");
    }
  }

  Future<void> postComment2(String name, String text) async {
    PreferenceManager.getUserInfo();
    final id = widget.id;
    await http.post(
      Uri.parse("${APIConfig.appURL}/article/comment"),
      // Uri.parse("https://tnreaders.in/api/user/saveComment"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "post_id": id,
        "user_id": Constants.strUserId,
        "username": Constants.strUserName,
        "content": text
      }),
    );
  }

  postComment(String postid, String content) async {
    var request = {'post_id': postid, 'content': content};

    try {
      final response = await APIServices().putupdatelogincomment(request);
      // if (response.success == true && context.mounted) {
      // setState(() {
      //   likecount = response!.likesCount!;
      //   dislikecount = response!.dislikeCount!;
      // });
      // }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  void _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final id = widget.id;

    await postComment(id, text);
    _controller.clear();

    setState(() {
      _commentsFuture = fetchComments();
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void _animateButton() {
    if (_toggled) {
      _animateController.reverse();
    } else {
      _animateController.forward(from: 0.0);
    }
    _sendComment();
    _toggled = !_toggled;
  }

  @override
  void dispose() {
    _animateController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // input area height — used for stack size
    const double inputAreaHeight = 64.0;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true); // ✅ Always return true to parent
        return false; // prevent default pop since we handle it
      },
      child: SafeArea(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Column(
              children: [
                // Comments list area
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: FutureBuilder<List<Commentresponse>>(
                    future: _commentsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text("No comments yet"));
                      }

                      final comments = snapshot.data!;
                      return ListView.separated(
                        padding: const EdgeInsets.all(5),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = comments[index];
                          final avatarImage = item.profile_image;
                          // (Constants.profileiamge.isNotEmpty)
                          //     ? Constants.profileiamge[
                          //         index % Constants.profileiamge.length]
                          //     : null;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipOval(
                                  child: Image.network(
                                    avatarImage ??
                                        "https://tnreaders.in/media/mpeoplesmedia/profile.png",
                                    height: 30,
                                    width: 30,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return Shimmer.fromColors(
                                        highlightColor: Colors.white,
                                        baseColor: Colors.grey,
                                        child: Container(
                                            color: Colors.grey,
                                            height: 30,
                                            width: 30),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 30,
                                        width: 30,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.person,
                                            size: 20, color: Colors.black45),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              item.userName!,
                                              style: GoogleFonts.poppins(
                                                  color: AppColor.colorBlack,
                                                  fontSize: 13),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            shortTimeAgo(item!.createdAt!),
                                            style: AppStyle.textStyleNormal
                                                .copyWith(
                                              fontSize: 9,
                                              color:
                                                  AppColor.colorTFFDisableBack,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ExpandableText(
                                        text: item.content ?? '',
                                        maxLines: 2,
                                        fontsize: 12,
                                      ),

                                      // Text(
                                      //   item.content!,
                                      //   maxLines: 2,
                                      //   overflow: TextOverflow.ellipsis,
                                      //   style:
                                      //       GoogleFonts.anekTamil(fontSize: 11),
                                      // ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Input area: Stack so the animated button can move freely over it.
                Container(
                  height: inputAreaHeight,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: const Border(top: BorderSide(color: Colors.grey)),
                  ),
                  child: Stack(
                    children: [
                      Row(
                        children: [
                          ClipOval(
                            child: Image.network(
                              Constants.strprofileicon ?? "",
                              height: 40,
                              width: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Center(
                                      child: Icon(Icons.person,
                                          size: 40, color: Colors.black45)),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Text field occupies remaining space except reserved area on the right
                          Expanded(
                            child: TextFormField(
                              minLines: 1, // 🔹 minimum 1 line
                              maxLines: 6,
                              controller: _controller,
                              focusNode: _focusNode,

                              decoration: InputDecoration(
                                hintText: "Write a comment...",
                                border: InputBorder.none,
                                isDense: true,
                                errorText: commentError,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 0),
                              ),
                              // onFieldSubmitted: (_) => _sendComment(),
                            ),
                          ),
                          // reserved space for animated button + send icon
                        ],
                      ),

                      // // Send icon positioned on the right edge
                      // Positioned(
                      //   right: 6,
                      //   top: 8,
                      //   bottom: 8,
                      //   child: SizedBox(
                      //     width: 48,
                      //     child: IconButton(
                      //       padding: EdgeInsets.zero,
                      //       icon: const Icon(Icons.send, color: Colors.blue),
                      //       onPressed: _sendComment,
                      //     ),
                      //   ),
                      // ),

                      // Animated comment button (on top of everything, moves along alignmentAnimation)
                      AnimatedBuilder(
                        animation: _animateController,
                        builder: (context, child) {
                          // get animation values
                          final align = _alignmentAnimation.value;
                          final zRot = _rotationZAnimation.value;
                          final xRot = _flipXAnimation.value;

                          // We use a small FAB-like circle but use Transform for 3D tilt (rotationX)
                          return Align(
                            alignment: align,
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001) // perspective
                                ..rotateX(xRot),
                              child: Transform.rotate(
                                angle: zRot,
                                child: Material(
                                  borderRadius: BorderRadius.circular(50),
                                  color: Colors.transparent,
                                  child: InkResponse(
                                      onTap: () async {
                                        FocusScope.of(context).unfocus();

                                        if (_controller.text.trim().isEmpty) {
                                          setState(() {
                                            commentError =
                                                "Please enter your comment";
                                          });

                                          return;
                                        } else {
                                          setState(() {
                                            commentError = "";
                                          });

                                          _animateButton();
                                        }
                                      },
                                      // onTap: () => _animateButton(),
                                      radius: 28,
                                      splashFactory: InkRipple.splashFactory,
                                      child: Container(
                                        height: 40,
                                        width: 40,
                                        decoration: BoxDecoration(
                                          color: AppColor.colorWhite,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.2),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(Icons.send,
                                            color: AppColor.colorPrimary,
                                            size: 20),
                                      )),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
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

class ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  final double fontsize;

  const ExpandableText(
      {super.key,
      required this.text,
      this.maxLines = 2,
      required this.fontsize});

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textSpan = TextSpan(
          text: widget.text,
          style: GoogleFonts.anekTamil(fontSize: 11),
        );

        final textPainter = TextPainter(
          text: textSpan,
          maxLines: widget.maxLines,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: constraints.maxWidth);

        final isOverflowing = textPainter.didExceedMaxLines;

        return ValueListenableBuilder(
            valueListenable: ThemeStore.isDarkNotifier,
            builder: (context, value, child) {
              final isDark = ThemeStore.isDark;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.text,
                    maxLines: isExpanded ? null : widget.maxLines,
                    overflow: isExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: GoogleFonts.notoSans(
                      color: isDark ? Color(0xFFCBD5E1) : Color(0xFF585252),
                      fontSize: widget.fontsize,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (isOverflowing)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isExpanded = !isExpanded;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          isExpanded ? "Read Less" : "Read More",
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            });
      },
    );
  }
}

class ExpandabledescText extends StatefulWidget {
  final String text;
  final double fontSize;

  const ExpandabledescText({
    super.key,
    required this.text,
    this.fontSize = 16,
  });

  @override
  State<ExpandabledescText> createState() => _ExpandabledescTextState();
}

class _ExpandabledescTextState extends State<ExpandabledescText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final style = GoogleFonts.anekTamil(
          fontSize: widget.fontSize,
          color: Colors.black,
        );

        final textSpan = TextSpan(text: widget.text, style: style);

        final tp = TextPainter(
          text: textSpan,
          maxLines: null,
          textDirection: TextDirection.ltr,
        );

        tp.layout(maxWidth: constraints.maxWidth);

        // 🔥 Calculate how many lines fit in available height
        final lineHeight = tp.preferredLineHeight;
        final maxLinesThatFit = (constraints.maxHeight / lineHeight).floor();

        if (_expanded) {
          return Text(
            widget.text,
            style: style,
          );
        }

        final trimPainter = TextPainter(
          text: textSpan,
          maxLines: maxLinesThatFit,
          textDirection: TextDirection.ltr,
        );

        trimPainter.layout(maxWidth: constraints.maxWidth);

        if (!trimPainter.didExceedMaxLines) {
          return Text(widget.text, style: style);
        }

        // 🔥 Trim text manually
        int endIndex = trimPainter
            .getPositionForOffset(
                Offset(constraints.maxWidth, trimPainter.height))
            .offset;

        String visibleText = widget.text.substring(0, endIndex).trim();

        return GestureDetector(
          onTap: () {
            setState(() {
              _expanded = true;
            });
          },
          child: RichText(
            text: TextSpan(
              style: style,
              children: [
                TextSpan(text: "$visibleText... "),
                TextSpan(
                  text: "மேலும்",
                  style: style.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class Commentresponse {
  String? id;
  String? postId;
  String? userName;
  String? content;
  String? createdAt;
  String? profile_image;

  Commentresponse(
      {this.id,
      this.postId,
      this.userName,
      this.content,
      this.createdAt,
      this.profile_image});

  factory Commentresponse.fromJson(Map<String, dynamic> json) =>
      Commentresponse(
        id: formatResponseData(json["id"].toString()),
        postId: formatResponseData(json["post_id"].toString()),
        userName: formatResponseData(json["user_name"].toString()),
        content: formatResponseData(json["content"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        profile_image: formatResponseData(json["profile_image"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "post_id": postId,
        "user_name": userName,
        "content": content,
        "created_at": createdAt,
        "profile_image": profile_image
      };
}
