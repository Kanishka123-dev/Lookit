import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:location/location.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Providers/TimetrackProvider.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetTextFormField.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultLikes.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';

import 'package:makkalcalendar/views/lookit/youtube/Youtubeplayer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

class Articlepreviewpage extends StatefulWidget {
  final ResPost? article;
  final String postId;

  const Articlepreviewpage({Key? key, this.article, required this.postId})
      : super(key: key);

  @override
  _ArticlepreviewpageState createState() => _ArticlepreviewpageState();
}

class _ArticlepreviewpageState extends State<Articlepreviewpage>
    with SingleTickerProviderStateMixin {
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  int likecount = 0;
  int dislikecount = 0;
  int commentcount = 0;
  int sharecount = 0;
  int viewscount = 0;

  String audioFilepath = '';
  ResPost? _postDetails;
  String? getCommond;
  final player = AudioPlayer();
  List<ResPost> relatedNews = [];
  List<Map<String, dynamic>> audioFiles = [];
  List<Map<String, dynamic>> videoFiles = [];

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _postDetails = widget.article;
    likecount = int.tryParse(widget.article!.likesCount!) ?? 0;
    commentcount = int.tryParse(widget.article!.commentCount!) ?? 0;
    sharecount = int.tryParse(widget.article!.shareCount!) ?? 0;
    viewscount = int.tryParse(widget.article!.viewsCount!) ?? 0;
    fetcharticles();
    print(widget.article!.title!);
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
  }

  fetcharticles() async {
    setState(() => isLoading = true);

    _postDetails = widget.article;
    likecount = int.tryParse(widget.article!.likesCount!) ?? 0;
    dislikecount = int.tryParse(widget.article!.dislikeCount!) ?? 0;
    commentcount = int.tryParse(widget.article!.commentCount!) ?? 0;
    sharecount = int.tryParse(widget.article!.shareCount!) ?? 0;
    viewscount = int.tryParse(widget.article!.viewsCount!) ?? 0;
    await handleView(widget.postId);

    if (mounted) {
      setState(() => isLoading = false);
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

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    PreferenceManager.getUserInfo();
    var request = {
      'user_id': Constants.strUserId,
      'post_id': postid,
      'action': action,
    };

    try {
      final response = await APIServices().postArticleLike(request);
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

  apiLikeNewsnew(BuildContext buildContext, postid, String increase,
      String decrease) async {
    var request = {'id': postid, 'increment': increase, 'decrement': decrease};

    try {
      final response = await APIServices().putarticlelike(request);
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

  Future<void> handleView(String postId) async {
    final box = Hive.box('updateviews');

    List viewedPosts = box.get('articlepostviewes', defaultValue: []);

    if (!viewedPosts.contains(postId)) {
      viewedPosts.add(postId);
      print("not viwed $postId");
      await box.put('articlepostviewes', viewedPosts);

      // Call API to update server count
      APIServices().fetcharticeliewStatus(postId);
    }
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchNewssharecountadd(postId);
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
    apisharecountadd(_postDetails!.id!);

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint("❌ WhatsApp is not installed!");
    }
  }

  String? safeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasAbsolutePath) return null;
    return url;
  }

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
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

  Future<void> fetchCommentlegth() async {
    final articledid = widget.postId;
    final response = await http.get(Uri.parse(
        "https://tnreaders.in/api/comment-length?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        setState(() {
          commentcount = data["comment_count"];
        });
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
  }

  Future<void> _copy(BuildContext context, ResPost post) async {
    try {
      // Use the passed `post` (not some other field)
      final String title = (post.title ?? 'No title').trim();
      final String desc = (post.description ?? '').trim();

      // Build trimmed description
      String trimdesc = desc;
      if (trimdesc.length > 50) {
        trimdesc = trimdesc.substring(0, 50) +
            "... \n\nமேலும் படிக்க 👇\n👉 Click the Link";
      }

      // Build slug safely from fields of `post`
      String blogUrl = post.blogUrl ?? '';
      String seo = post.seoTitle ?? '';
      // Remove accidental extra slashes
      blogUrl = blogUrl.trim().replaceAll(RegExp(r'\/+$'), '');
      seo = seo.trim().replaceAll(RegExp(r'^\/+'), '');
      String slug = blogUrl.isNotEmpty ? '$blogUrl/${seo}' : seo;

      // Ensure scheme and www where appropriate
      if (slug.startsWith('http://') || slug.startsWith('https://')) {
        if (!slug.contains('www.')) {
          slug = slug.replaceFirst('https://', 'https://www.');
          slug = slug.replaceFirst('http://', 'http://www.');
        }
      } else if (slug.isNotEmpty) {
        slug = 'https://www.$slug'; // fallback if user stored only domain/path
      }

      final String clipboardText =
          "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n";

      // Copy and await
      await Clipboard.setData(ClipboardData(text: clipboardText));

      // Show success snackbar
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied Successfully'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(milliseconds: 1400),
          ),
        );
      }

      // Optional debug print
      // print('Copied text: $clipboardText');
    } catch (e, st) {
      // If copy fails, show error to user and log
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Copy failed: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      // print('Copy error: $e\n$st');
    }
  }

  Future<void> _downloadWithGallerySaverPlus(
      BuildContext context, ResPost post) async {
    final String? imageUrl = post.webThumbnail;
    if (imageUrl == null || imageUrl.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No image found to download')));
      }
      return;
    }

    try {
      // Request permission: on Android this maps to MANAGE/READ/WRITE appropriately,
      // on iOS it will ask for photo library add access.
      final perm = await Permission.photos.request();
      if (!perm.isGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Permission denied')));
        }
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Downloading...')));
      }

      // Download image bytes
      final dio = Dio();
      final response = await dio.get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Uint8List bytes = Uint8List.fromList(response.data!);

        // Use image_gallery_saver_plus to save bytes to gallery
        // You can set a filename (without extension) or let the plugin pick one
        final String fileName = 'post_${DateTime.now().millisecondsSinceEpoch}';
        final result =
            await ImageGallerySaverPlus.saveImage(bytes, name: fileName);

        // result may be a bool or a map depending on platform/version; handle both
        final bool saved = (result == true) ||
            (result is Map &&
                (result['isSuccess'] == true || result['success'] == true));

        if (saved) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved to gallery')));
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to save image')));
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Download failed: ${response.statusCode}')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void showShareBottomSheet(BuildContext context, ResPost post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Social Share Icons Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _socialItem(
                      "assets/images/gallery/whatsapp.png",
                      "WhatsApp",
                    ),
                    _socialItem("assets/images/gallery/sms.png", "SMS"),
                    _socialItem(
                        "assets/images/gallery/facebook.png", "Facebook"),
                    _socialItem(
                        "assets/images/gallery/instagram.png", "Instagram"),
                    _socialItem(
                        "assets/images/gallery/telegram.png", "Snapchat"),
                  ],
                ),
              ),
              const SizedBox(height: 5),

              Divider(thickness: 1, color: Colors.grey.shade300),
              const SizedBox(height: 5),

              // Option List Items
              _optionItem(Icons.notifications_none, "Post Notification", () {}),
              _optionItem(Icons.bookmark_border, "Save", () {
                customAlertPopupcolorful(context, "Success", "Article",
                    "Save article Successfully", "Save", (context) {
                  SaveposterHiveService.saverespostposter(post, "article");
                });
              }),
              _optionItem(Icons.flag_outlined, "Report", () {
                showDialog(
                  context: context,
                  builder: (context) {
                    TextEditingController nameCtrl = TextEditingController();
                    TextEditingController msgCtrl = TextEditingController();
                    final formKey = GlobalKey<FormState>();

                    return Dialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Report Content",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                controller: nameCtrl,
                                decoration: InputDecoration(
                                  labelText: "Name",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? "Enter your name"
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: msgCtrl,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: "Message",
                                  alignLabelWithHint: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? "Enter your message"
                                    : null,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    child: const Text("Cancel"),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    child: const Text("Submit"),
                                    onPressed: () => Navigator.pop(context),
                                    // onPressed: () {

                                    //   if (formKey.currentState!.validate()) {
                                    //     print("Name: ${nameCtrl.text}");
                                    //     print("Message: ${msgCtrl.text}");

                                    // customAlertPopupcolorful(
                                    //     context,
                                    //     "Success",
                                    //     "Article",
                                    //     "Save article Successfully",
                                    //     "Save",
                                    //     (Context) => null

                                    // SavedArticlesService.save(
                                    //   ResPostHive.fromResPost(
                                    //       _postDetails!),
                                    // );
                                    // );

                                    // ScaffoldMessenger.of(context)
                                    //     .showSnackBar(
                                    //   const SnackBar(
                                    //       content:
                                    //           Text("Feedback submitted")),
                                    // );
                                    // }
                                    // },
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
              _optionItem(
                Icons.copy,
                "Copy text",
                () async {
                  await _copy(context, post);
                },
              ),

              _optionItem(Icons.download_outlined, "Download", () {
                _downloadWithGallerySaverPlus(context, post);
              }),
              _optionItem(Icons.link, "Copy Link", () {
                _copylink(context, post.blogUrl!);
              }),
              _optionItem(Icons.phone_iphone, "Share Via Mobile", () {}),

              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copylink(BuildContext context, String text) async {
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

  Widget _socialItem(String icon, String text) {
    return InkWell(
      onTap: () async {
        String slug =
            "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}" ?? '';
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
            final response = await http.get(Uri.parse(imageUrl));
            final bytes = response.bodyBytes;

            final tempDir = await getTemporaryDirectory();
            final file = File('${tempDir.path}/shared_image.jpg');
            await file.writeAsBytes(bytes);

            // Share text + image
            await Share.shareXFiles(
              [XFile(file.path)],
              text: "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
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
      child: Column(
        children: [
          Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                icon,
                height: 45,
                width: 45,
              )),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 12, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _optionItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: Colors.black87,
        size: 30,
      ),
      title: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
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
                // navigatePush(
                //     context,
                //     YouTubeWithAdScreen(
                //         videotype: _postDetails!.contentType!,
                //         videoId: _postDetails!.youtubeUrl.toString()));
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

  String shortTimeAgoNoTilde(String date) {
    final Date = DateTime.tryParse(date);
    final formatted = timeago.format(Date!, locale: 'en_short');

    // remove any leading "~" and any leading whitespace
    return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('articlereaction');
    final loginbox = Hive.box('appBox');
    final bool loggedin = loginbox.get('isloggedin');
    return isLoading
        ? fullScreenLoader()
        : _postDetails == null
            ? fullScreenLoader()
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Row(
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
                                          _postDetails!.user_name!,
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
                                        _postDetails!.category.name != null
                                            ? Flexible(
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 8.0,
                                                      vertical: 3.0),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: AppColor
                                                          .colorPrimary
                                                          .withOpacity(0.1)),
                                                  child: Text(
                                                    _postDetails!
                                                        .category.name!,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 10,
                                                        color: AppColor
                                                            .colorPrimary),
                                                  ),
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        InkWell(
                                          onTap: () {
                                            showShareBottomSheet(
                                                context, _postDetails!);
                                          },
                                          child: Icon(
                                            Icons.more_vert,
                                            color: AppColor.colorBlack,
                                            size: 25,
                                          ),
                                        )
                                      ],
                                    ))
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 8,
                          ),
                          Padding(
                            padding:
                                EdgeInsetsGeometry.symmetric(horizontal: 10.0),
                            child: AspectRatio(
                              aspectRatio: 16 / 9, // YouTube thumbnail ratio
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(8), // optional
                                child: _postDetails?.webThumbnail != null &&
                                        _postDetails!.webThumbnail!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: _postDetails!.webThumbnail!,
                                        fit: BoxFit
                                            .cover, // 🔥 fills like YouTube
                                        placeholder: (context, url) =>
                                            Shimmer.fromColors(
                                          baseColor: Colors.grey.shade400,
                                          highlightColor: Colors.white,
                                          child: Container(color: Colors.grey),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            Image.asset(
                                          'assets/images/lookithome/emptywebthumbnail.webp',
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Image.asset(
                                        'assets/images/lookithome/emptywebthumbnail.webp',
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 8,
                          ),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      width: 0.5,
                                      color:
                                          AppColor.colorBlack.withOpacity(0.2),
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
                                              assetPath:
                                                  AppImage.ic_svglikeHeart,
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
                                                  color: AppColor
                                                      .colorbordercolor),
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
                                      if (!loggedin) {
                                        showLoginBottomSheet();
                                        // showLockedAnimatedBottomPopup(context);
                                      } else {
                                        openComments(
                                            context, _postDetails!.id!);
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
                                                  // fontWeight: FontWeight.bold,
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
                                      String slug =
                                          "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                              '';
                                      String title =
                                          _postDetails!.title ?? 'No title';
                                      String id = _postDetails!.id ?? "";
                                      String desc = _postDetails!.description!;
                                      String? imageUrl =
                                          _postDetails!.webThumbnail;
                                      // <-- make sure you have image

                                      // if (!slug.contains("https://www")) {
                                      //   slug = slug.replaceAll(
                                      //       "https://", "https://www.");
                                      // }
                                      String trimdesc = desc.trim();
                                      if (trimdesc.length > 50) {
                                        trimdesc = trimdesc.substring(0, 50) +
                                            "... " +
                                            "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                      }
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
                                            text:
                                                "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                          );
                                        } catch (e) {
                                          debugPrint(
                                              "❌ Error sharing with image: $e");

                                          // fallback: share only text if image fails
                                          await Share.share(
                                              "$title\n\n$slug\n\n");
                                        }
                                      } else {
                                        // if no image available, just share text
                                        await Share.share(
                                            "$title\n\n$slug\n\n");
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
                                            String slug =
                                                "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                                    '';
                                            String title =
                                                _postDetails!.title ??
                                                    "No title";
                                            String desc =
                                                _postDetails!.description ?? "";
                                            String? imageUrl =
                                                _postDetails!.webThumbnail;

                                            // if (!slug.contains("https://www")) {
                                            //   slug = slug.replaceAll(
                                            //       "https://", "https://www.");
                                            // }

                                            await shareToWhatsApp(
                                                title: title,
                                                desc: desc,
                                                slug: slug);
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
                                        color: AppColor.colorBlack
                                            .withOpacity(0.1),
                                      ),
                                      InkWell(
                                          onTap: () async {
                                            String slug =
                                                "${_postDetails!.blogUrl}/${_postDetails!.seoSlug}" ??
                                                    '';
                                            String title =
                                                _postDetails!.title ??
                                                    'No title';
                                            String id = _postDetails!.id ?? "";
                                            String desc =
                                                _postDetails!.description!;
                                            String? imageUrl =
                                                _postDetails!.webThumbnail;
                                            // <-- make sure you have image

                                            // if (!slug.contains("https://www")) {
                                            //   slug = slug.replaceAll(
                                            //       "https://", "https://www.");
                                            // }
                                            String trimdesc = desc.trim();
                                            if (trimdesc.length > 50) {
                                              trimdesc = trimdesc.substring(
                                                      0, 50) +
                                                  "... " +
                                                  "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                            }
                                            apisharecountadd(_postDetails!.id!);
                                            if (imageUrl != null &&
                                                imageUrl.isNotEmpty) {
                                              try {
                                                // download image and save locally
                                                final response = await http
                                                    .get(Uri.parse(imageUrl));
                                                final bytes =
                                                    response.bodyBytes;

                                                final tempDir =
                                                    await getTemporaryDirectory();
                                                final file = File(
                                                    '${tempDir.path}/shared_image.jpg');
                                                await file.writeAsBytes(bytes);

                                                // Share text + image
                                                await Share.shareXFiles(
                                                  [XFile(file.path)],
                                                  text:
                                                      "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n",
                                                );
                                              } catch (e) {
                                                debugPrint(
                                                    "❌ Error sharing with image: $e");

                                                // fallback: share only text if image fails
                                                await Share.share(
                                                    "$title\n\n$slug\n\n");
                                              }
                                            } else {
                                              // if no image available, just share text
                                              await Share.share(
                                                  "$title\n\n$slug\n\n");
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
                          const SizedBox(height: 5),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                          width: 1, color: AppColor.colorWhite),
                                    ),
                                  ),
                                  width: double.infinity,
                                  child: MediaQuery(
                                    data: MediaQuery.of(context)
                                        .copyWith(textScaleFactor: 1.0),
                                    child: Text(
                                      _postDetails!.title!,
                                      textAlign: TextAlign.start,
                                      style: GoogleFonts.anekTamil(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.colorBlack,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  // padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                  ),
                                  child: _postDetails?.description == null
                                      ? const Center(child: Text("Loading..."))
                                      : MediaQuery(
                                          data: MediaQuery.of(context)
                                              .copyWith(textScaleFactor: 1.0),
                                          child: Text(
                                            extractTextFromHtml(
                                                _postDetails?.description ??
                                                    "No description"),
                                            style: GoogleFonts.anekTamil(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400,
                                              color: AppColor.colorBlack,
                                            ),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                      : SizedBox(
                          height: 50,
                          child: Center(
                            child: Text(
                              "advertisement",
                              style: GoogleFonts.poppins(
                                  color: AppColor.colorbordercolor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                ],
              );
  }
}
