import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Readinghistory.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/Trendingpage.dart/TrendingPage.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/share/videoplayer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:just_audio/just_audio.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';

class FoldArticleViewer extends StatefulWidget {
  // final List<Sufflenews> articles;
  final int initialIndex;

  const FoldArticleViewer({
    super.key,
    // required this.articles,
    required this.initialIndex,
  });

  @override
  State<FoldArticleViewer> createState() => _FoldArticleViewerState();
}

class _FoldArticleViewerState extends State<FoldArticleViewer> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();

    _controller = PageController(
      initialPage: widget.initialIndex,
      viewportFraction: 1,
    );
  }

  bool isLoadTriggered = false;

  Future<void> handleViewarticle(String postId) async {
    final box = Hive.box('updateviews');

    List viewedPosts = box.get('articlepostviewes', defaultValue: []);

    if (!viewedPosts.contains(postId)) {
      viewedPosts.add(postId);
      print("not viwed $postId");
      await box.put('articlepostviewes', viewedPosts);

      // Call API to update server count
      APIServices().updateviewsarticeviews(postId);
    } else {
      print("Already viewed");
    }
  }

  Future<void> handleViewpost(String postId) async {
    APIServices().updateviewspostviews(
      postId,
    );
    // final box = Hive.box('updateviews');

    // List viewedPosts = box.get('updatepostviewes', defaultValue: []);

    // if (!viewedPosts.contains(postId)) {
    //   viewedPosts.add(postId);
    //   print("not viwed $postId");
    //   await box.put('updatepostviewes', viewedPosts);

    //   APIServices().updateviewspostviews(
    //     postId,
    //   );
    // } else {
    //   print("Already  viewed");
    // }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isdark = ThemeStore.isDark;
          return Scaffold(
            backgroundColor: isdark ? AppColor.colorBlack : AppColor.colorWhite,
            body: Consumer<HomeProvider>(
              builder: (context, p, child) {
                final articles = p.trendingNewsList;

                return PageView.builder(
                  scrollDirection: Axis.vertical,
                  controller: _controller,
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];

                    /// Trigger Provider Function at last -2
                    if (index >= articles.length - 3 &&
                        !p.isTrendingNewsLoading) {
                      print("load more");
                      print("load more");
                      print("load more");
                      print("load more");
                      Future.microtask(() {
                        p.fetchTrendingNews();
                      });
                    }

                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        double page = 0;

                        if (_controller.position.haveDimensions) {
                          page = (_controller.page ?? 0) - index;
                        }

                        page = page.clamp(-1.0, 1.0);

                        final translateY =
                            page * MediaQuery.of(context).size.height * 0.55;

                        final rotateX = page * 0.65;

                        final scale = 1 - page.abs() * 0.06;

                        return Transform(
                          alignment: page > 0
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0015)
                            ..translate(0.0, translateY)
                            ..rotateX(rotateX)
                            ..scale(scale),
                          child: Opacity(
                            opacity: (1 - page.abs() * 0.15).clamp(0.0, 1.0),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 18,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                        child: VisibilityDetector(
                          key: Key("article_${article.id}"),

                          /// VIEW COUNT
                          onVisibilityChanged: (visibilityInfo) {
                            final visiblePercentage =
                                visibilityInfo.visibleFraction * 100;

                            if (visiblePercentage > 70 &&
                                article.type == "article") {
                              handleViewarticle(article.id!);
                            }

                            if (visiblePercentage > 70 &&
                                article.type == "updates") {
                              handleViewpost(article.id!);
                            }
                          },
                          child: article.type == "article"
                              ? Foldpreviewpage(
                                  article: article,
                                  postId: article.id!,
                                )
                              : Foldpostpreviewpage(
                                  article: article,
                                  postId: article.id!,
                                ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        });
  }
}

class Foldpreviewpage extends StatefulWidget {
  final Sufflenews? article;
  final String postId;

  const Foldpreviewpage({Key? key, this.article, required this.postId})
      : super(key: key);

  @override
  _FoldpreviewpageState createState() => _FoldpreviewpageState();
}

class _FoldpreviewpageState extends State<Foldpreviewpage>
    with SingleTickerProviderStateMixin {
  bool userLike = false;
  bool userdislike = false;
  bool userviewed = false;
  bool isLoading = false;
  // int likecount = 0;
  // int dislikecount = 0;
  // int commentcount = 0;
  // int sharecount = 0;
  // int viewscount = 0;
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  Sufflenews? _postDetails;
  String? getCommond;
  final player = AudioPlayer();
  List<ResPost> relatedNews = [];

  @override
  void initState() {
    super.initState();

    fetcharticles();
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

    // Future.delayed(const Duration(seconds: 2), () {
    //   ReadingHistoryHiveService.saveHistory(_postDetails!, "article");
    // });
  }

  fetcharticles() async {
    setState(() => isLoading = true);

    _postDetails = widget.article;
    // likecount = int.tryParse(widget.article!.likesCount!) ?? 0;
    // dislikecount = int.tryParse(widget.article!.dislikeCount!) ?? 0;
    // commentcount = int.tryParse(widget.article!.commentCount!) ?? 0;
    // sharecount = int.tryParse(widget.article!.shareCount!) ?? 0;
    // viewscount = int.tryParse(widget.article!.viewCount!) ?? 0;
    // // await handleView(widget.postId);

    if (mounted) {
      setState(() => isLoading = false);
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

  //  Future<void> handleView({
  //   required String postId,
  //   required String postChannelId,
  // }) async {
  //   APIServices().fetcharticeliewStatus(postId);
  // final box = Hive.box('updateviews');
  // final myChannelId = "";
  // if (postChannelId.toString() == Constants.strUserId.toString()) {
  //   print("Own post, view not counted");
  //   return;
  // }
  // Map viewsMap = box.get('articlepostviews', defaultValue: {});
  // int currentCount = viewsMap[postId]?.toInt() ?? 0;
  // if (currentCount >= 10) {
  //   print("View limit reached for $postId");
  //   return;
  // }
  // currentCount++;
  // viewsMap[postId] = currentCount;

  // await box.put('articlepostviews', viewsMap);

  // print("View counted $postId count: $currentCount");

  // await APIServices().fetcharticeliewStatus(postId);
  // }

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
        "${APIConfig.appURL}comment-length-post?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        final commentcount = data["comment_count"];

        context
            .read<HomeProvider>()
            .updateCommentCount(articledid, commentcount.toString());
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
  }

  Future<void> _copy(BuildContext context, Sufflenews post) async {
    try {
      final String title = (post.title ?? 'No title').trim();
      final String desc = (post.description ?? '').trim();
      String trimdesc = desc;
      if (trimdesc.length > 50) {
        trimdesc = trimdesc.substring(0, 50) +
            "... \n\nமேலும் படிக்க 👇\n👉 Click the Link";
      }
      String blogUrl = "";
      String seo = "";
      blogUrl = blogUrl.trim().replaceAll(RegExp(r'\/+$'), '');
      seo = seo.trim().replaceAll(RegExp(r'^\/+'), '');
      String slug = blogUrl.isNotEmpty ? '$blogUrl/${seo}' : seo;

      if (slug.startsWith('http://') || slug.startsWith('https://')) {
        if (!slug.contains('www.')) {
          slug = slug.replaceFirst('https://', 'https://www.');
          slug = slug.replaceFirst('http://', 'http://www.');
        }
      } else if (slug.isNotEmpty) {
        slug = 'https://www.$slug';
      }

      final String clipboardText =
          "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$slug\n\n";

      await Clipboard.setData(ClipboardData(text: clipboardText));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied Successfully'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(milliseconds: 1400),
          ),
        );
      }
    } catch (e, st) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Copy failed: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _copylink(BuildContext context, Sufflenews post) async {
    try {
      final String clipboardText = post.blogUrl ?? "";

      await Clipboard.setData(ClipboardData(text: clipboardText));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied Link Successfully'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(milliseconds: 1400),
          ),
        );
      }
    } catch (e, st) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Copy failed: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _downloadWithGallerySaverPlus(
      BuildContext context, Sufflenews post) async {
    final String? imageUrl = post.webThumbnail;
    if (imageUrl == null || imageUrl.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No image found to download')));
      }
      return;
    }
    try {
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
        final String fileName = 'post_${DateTime.now().millisecondsSinceEpoch}';
        final result =
            await ImageGallerySaverPlus.saveImage(bytes, name: fileName);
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

  void showShareBottomSheet(BuildContext context, Sufflenews post) {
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
              const SizedBox(height: 10),
              ValueListenableBuilder(
                valueListenable:
                    Hive.box(SaveposterHiveService.boxName).listenable(),
                builder: (context, Box box, _) {
                  final isSaved = box.containsKey(widget.article!.id);

                  return ListTile(
                    dense: true,
                    leading: SvgPicture.asset(
                      isSaved ? AppImage.icfeedsavefill : AppImage.icfeedsave,
                      color: const Color.fromARGB(255, 0, 0, 0),
                      height: 30,
                      width: 30,
                    ),
                    title: Text(
                      isSaved ? "Saved" : "Save",
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () async {
                      if (isSaved) {
                        await SaveposterHiveService.removeSavedPoster(
                          widget.article!.id!,
                        );

                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Article",
                          "Article unsaved successfully",
                          "OK",
                          (_) {},
                        );
                      } else {
                        await SaveposterHiveService.savesuffleposter(
                          widget.article!,
                          "article",
                        );

                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Article",
                          "Article saved successfully",
                          "OK",
                          (_) {},
                        );
                      }
                    },
                  );
                },
              ),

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
                                    onPressed: () {
                                      if (formKey.currentState!.validate()) {
                                        print("Name: ${nameCtrl.text}");
                                        print("Message: ${msgCtrl.text}");
                                      }
                                    },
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
                _copylink(context, post!);
              }),
              // _optionItem(Icons.phone_iphone, "Share Via Mobile", () {}),

              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Widget _socialItem(String icon, String text) {
    return InkWell(
      onTap: () async {
        String slug = _postDetails!.blogUrl ?? "";
        String title = _postDetails!.title ?? 'No title';
        String id = _postDetails!.id ?? "";
        String desc = _postDetails!.description!;
        String? imageUrl = _postDetails!.webThumbnail;

        String trimdesc = desc.trim();
        if (trimdesc.length > 50) {
          trimdesc = trimdesc.substring(0, 50) +
              "... " +
              "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
        }

        // <-- make sure you have image

        // if (!slug.contains("https://www")) {
        //   slug = slug.replaceAll("https://", "https://www.");
        // }

        if (imageUrl != null && imageUrl.isNotEmpty) {
          try {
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

  Future<void> handlelikReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);
    print('vnnfv1');
    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        print("login like");
        apiLikeloginlike(context, postId, newReaction);
      } else {
        print("withoutlogin like");
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        print("login deletelike");
        apiLikeloginlike(context, postId, "deletelike");
      } else {
        print("withoutlogin deletelike");
        apiLikeNewsnew(context, postId, "", "");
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
        context.read<HomeProvider>().updateLikeDislikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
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
      context.read<HomeProvider>().updateLikeDislikeCount(postid,
          response!.likesCount.toString(), response!.dislikeCount.toString());
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('articlereaction');
    final store = context.read<FollowStore>();

    return isLoading
        ? fullScreenLoader()
        : _postDetails == null
            ? fullScreenLoader()
            : ValueListenableBuilder(
                valueListenable: ThemeStore.isDarkNotifier,
                builder: (context, value, child) {
                  final isDark = ThemeStore.isDark;
                  final bgColor =
                      isDark ? Color(0XFF0B0B0F) : const Color(0xFFFFFFFF);
                  final boxColor =
                      isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
                  final borderColor =
                      isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
                  final bannerborderColor =
                      isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
                  final TextColor =
                      isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
                  final highlihtColor =
                      isDark ? Color(0XFF555555) : const Color(0xFF555555);
                  return ValueListenableBuilder(
                      valueListenable: Hive.box(HiveBoxes.appBox).listenable(
                        keys: [AppSettingsHiveService.isLoggedIn],
                      ),
                      builder: (context, value, child) {
                        final bool loggedin =
                            AppSettingsHiveService.getLoggedIn();
                        return Container(
                          color: bgColor,
                          child: Column(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 35,
                                    ),
                                    _TopBar(
                                      isdarK: isDark,
                                      onmorevert: () {
                                        showShareBottomSheet(
                                            context, _postDetails!);
                                      },
                                      onBack: () {
                                        navigatePop(context);
                                      },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Padding(
                                      padding: EdgeInsetsGeometry.symmetric(
                                          horizontal: 10.0),
                                      child: Stack(
                                        children: [
                                          AspectRatio(
                                            aspectRatio: 16 /
                                                9, // YouTube thumbnail ratio
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      8), // optional
                                              child: _postDetails
                                                              ?.webThumbnail !=
                                                          null &&
                                                      _postDetails!
                                                          .webThumbnail!
                                                          .isNotEmpty
                                                  ? CachedNetworkImage(
                                                      imageUrl: _postDetails!
                                                          .webThumbnail!,
                                                      fit: BoxFit
                                                          .cover, // 🔥 fills like YouTube
                                                      placeholder: (context,
                                                              url) =>
                                                          Shimmer.fromColors(
                                                        baseColor: Colors
                                                            .grey.shade400,
                                                        highlightColor:
                                                            Colors.white,
                                                        child: Container(
                                                            color: Colors.grey),
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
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
                                          Positioned(
                                            top: 12,
                                            left: 12,
                                            child: Row(
                                              children: [
                                                if (_postDetails!.isBreaking! ==
                                                    "yes")
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 5,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                          width: 1,
                                                          color: AppColor
                                                              .colorbordercolor),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              30),
                                                      gradient:
                                                          const LinearGradient(
                                                        colors: [
                                                          Color(0xFFdb5e31),
                                                          Color(0xFFce2645),
                                                        ],
                                                      ),
                                                    ),
                                                    child: Text(
                                                      "Breaking",
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 8,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 5,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        width: 1,
                                                        color: AppColor
                                                            .colorbordercolor),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            30),
                                                    gradient:
                                                        const LinearGradient(
                                                      colors: [
                                                        Color(0xFF720A84),
                                                        Color(0xFFCA11EA),
                                                      ],
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _postDetails!
                                                            .categoryName ??
                                                        "",
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 8,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 40,
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    10),
                                                            topRight:
                                                                Radius.circular(
                                                                    10),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                    10)),
                                                    image: DecorationImage(
                                                        image: AssetImage(
                                                            "assets/images/categoryicon/followprofile.png"))),
                                              ),
                                              SizedBox(width: 5),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _postDetails!.channelName!,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 12,
                                                        color: isDark
                                                            ? AppColor
                                                                .colorlighthighlight
                                                            : AppColor
                                                                .colorBlack),
                                                  ),
                                                  SizedBox(height: 5),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        " ${shortTimeAgoNoTilde(_postDetails!.createdAt!)} ago",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? AppColor
                                                                  .colorlighthighlight
                                                              : AppColor
                                                                  .colorBlack,
                                                        ),
                                                      ),
                                                      SizedBox(width: 3),
                                                      SvgPicture.asset(
                                                        AppImage.ic_svgeye,
                                                        height: 9,
                                                        color: ThemeStore.isDark
                                                            ? AppColor
                                                                .colorlighthighlight
                                                            : AppColor
                                                                .colorBlack,
                                                      ),
                                                      SizedBox(width: 3),
                                                      Text(
                                                        "${widget.article!.viewCount!} views",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? AppColor
                                                                  .colorlighthighlight
                                                              : AppColor
                                                                  .colorBlack,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                            ],
                                          ),
                                          FollowButton(
                                            channelId: _postDetails!.channelId!,
                                            channelName:
                                                _postDetails!.channelName!,
                                            channelImageUrl: "image",
                                            authToken: "",
                                            ontap: () async {
                                              if (!loggedin) {
                                                showLoginBottomSheet();
                                              } else {
                                                store.toggleFollow(
                                                  channelId:
                                                      _postDetails!.channelId!,
                                                  channelName: _postDetails!
                                                      .channelName!,
                                                  channelImageUrl: _postDetails!
                                                      .profile_image,
                                                  authToken: "",
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(),
                                      width: double.infinity,
                                      child: MediaQuery(
                                        data: MediaQuery.of(context)
                                            .copyWith(textScaleFactor: 1.0),
                                        child: Text(
                                          _postDetails!.title!,
                                          textAlign: TextAlign.start,
                                          style: GoogleFonts.notoSans(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Container(
                                      height: 70,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: isDark
                                              ? AppColor.colordarkcontainer
                                              : AppColor.colorlightcontainer,
                                          border: Border.all(
                                              width: 0.8,
                                              color: isDark
                                                  ? AppColor.colordarkborder
                                                  : AppColor.colorlightborder)),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                        vertical: 5,
                                      ),
                                      child: IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: ValueListenableBuilder(
                                                valueListenable: likebox
                                                    .listenable(
                                                        keys: [widget.postId]),
                                                builder: (context, Box box, _) {
                                                  final reaction =
                                                      box.get(widget.postId);
                                                  final isLiked =
                                                      reaction == "like";

                                                  return Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      LikeJumpSvg(
                                                        assetPath: AppImage
                                                            .ic_svglikeHeart,
                                                        isliked: isLiked,
                                                        isdark:
                                                            ThemeStore.isDark,
                                                        size: 23,
                                                        fontsize: 12,
                                                        tilte: widget
                                                            .article!.likesCount
                                                            .toString(),
                                                        isposter: false,
                                                        onLiked: () async {
                                                          await handlelikReaction(
                                                            box: likebox,
                                                            postId:
                                                                widget.postId,
                                                            newReaction: "like",
                                                            context: context,
                                                          );

                                                          final current =
                                                              box.get(widget
                                                                  .postId);
                                                          if (current ==
                                                              "like") {
                                                            _playCoinSound();
                                                          }
                                                        },
                                                      ),
                                                      SizedBox(
                                                        height: 6,
                                                      ),
                                                      Text(
                                                        "like",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          fontSize: 12,
                                                        ),
                                                      )
                                                    ],
                                                  );
                                                },
                                              ),
                                            ),
                                            _divider(),

                                            /// COMMENT
                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                onTap: () {
                                                  if (!loggedin) {
                                                    showLoginBottomSheet();
                                                  } else {
                                                    openComments(
                                                      context,
                                                      _postDetails!.id!,
                                                    );
                                                  }
                                                },
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          AppImage
                                                              .ic_svgcommenticon,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          height: 24,
                                                        ),
                                                        const SizedBox(
                                                            width: 5),
                                                        RollingNumber(
                                                          value: int.parse(widget
                                                              .article!
                                                              .commentCount!),
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 13,
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? Color(
                                                                    0XFFBCBCBC)
                                                                : Color(
                                                                    0xFF7E7E7E),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 7,
                                                    ),
                                                    Text(
                                                      "Comment",
                                                      style:
                                                          GoogleFonts.poppins(
                                                        color: ThemeStore.isDark
                                                            ? Color(0XFFBCBCBC)
                                                            : Color(0xFF7E7E7E),
                                                        fontSize: 10,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),

                                            _divider(),

                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                onTap: () {
                                                  showShareBottomSheet(
                                                      context, _postDetails!);
                                                },
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          AppImage
                                                              .ic_share_post,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          height: 20,
                                                        ),
                                                        const SizedBox(
                                                            width: 5),
                                                        Text(
                                                          formatCount(int.parse(
                                                              widget.article!
                                                                  .shareCount!)),
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 13,
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? Color(
                                                                    0XFFBCBCBC)
                                                                : Color(
                                                                    0xFF7E7E7E),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Text(
                                                      "Share",
                                                      style:
                                                          GoogleFonts.poppins(
                                                        color: ThemeStore.isDark
                                                            ? Color(0XFFBCBCBC)
                                                            : Color(0xFF7E7E7E),
                                                        fontSize: 10,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),

                                            _divider(),

                                            /// MORE
                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                  onTap: () async {
                                                    String slug =
                                                        _postDetails!.blogUrl ??
                                                            '';
                                                    String title =
                                                        _postDetails!.title ??
                                                            "No title";
                                                    String desc = _postDetails!
                                                            .description ??
                                                        "";
                                                    String? imageUrl =
                                                        _postDetails!
                                                            .webThumbnail;

                                                    String trimdesc =
                                                        desc.trim();
                                                    if (trimdesc.length > 50) {
                                                      trimdesc = trimdesc
                                                              .substring(
                                                                  0, 50) +
                                                          "... " +
                                                          "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                    }

                                                    await shareToWhatsApp(
                                                        title: title,
                                                        desc: trimdesc,
                                                        slug: slug);
                                                  },
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Image.asset(
                                                        AppImage.lookitwticon,
                                                        height: 23,
                                                      ),
                                                      SizedBox(
                                                        height: 7,
                                                      ),
                                                      Text(
                                                        "WhatsApp",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          fontSize: 10,
                                                        ),
                                                      )
                                                    ],
                                                  )),
                                            ),

                                            _divider(),
                                            ValueListenableBuilder(
                                              valueListenable: Hive.box(
                                                      SaveposterHiveService
                                                          .boxName)
                                                  .listenable(),
                                              builder: (context, Box box, _) {
                                                final isSaved = box.containsKey(
                                                    widget.article!.id);

                                                return Expanded(
                                                  flex: 2,
                                                  child: GestureDetector(
                                                    onTap: () async {
                                                      if (isSaved) {
                                                        await SaveposterHiveService
                                                            .removeSavedPoster(
                                                          widget.article!.id!,
                                                        );

                                                        customAlertPopupcolorful(
                                                          context,
                                                          "Success",
                                                          "Article",
                                                          "Article unsaved  successfully",
                                                          "OK",
                                                          (_) {},
                                                        );
                                                      } else {
                                                        await SaveposterHiveService
                                                            .savesuffleposter(
                                                          widget.article!,
                                                          "article",
                                                        );

                                                        customAlertPopupcolorful(
                                                          context,
                                                          "Success",
                                                          "Article",
                                                          "Article saved successfully",
                                                          "OK",
                                                          (_) {},
                                                        );
                                                      }
                                                    },
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          isSaved
                                                              ? AppImage
                                                                  .icfeedsavefill
                                                              : AppImage
                                                                  .icfeedsave,
                                                          color: const Color(
                                                              0XFFA519BD),
                                                          height: 20,
                                                          width: 20,
                                                        ),
                                                        const SizedBox(
                                                            height: 7),
                                                        Text(
                                                          isSaved
                                                              ? "Saved"
                                                              : "Save",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? const Color(
                                                                    0XFFBCBCBC)
                                                                : const Color(
                                                                    0xFF7E7E7E),
                                                            fontSize: 10,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: Padding(
                                          padding: const EdgeInsets.all(10.0),
                                          child: ExpandableText(
                                            text: extractTextFromHtml(
                                                    _postDetails?.description ??
                                                        "No description") ??
                                                '',
                                            maxLines: 10,
                                            fontsize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Expanded(
                                    //   child: SingleChildScrollView(
                                    //     child: Padding(
                                    //       padding: const EdgeInsets.symmetric(
                                    //           horizontal: 10.0),
                                    //       child: Column(
                                    //         children: [
                                    //           const SizedBox(height: 5),

                                    //           // Container(
                                    //           //   // padding: const EdgeInsets.all(5),
                                    //           //   decoration: const BoxDecoration(
                                    //           //     borderRadius:
                                    //           //         BorderRadius.all(Radius.circular(10)),
                                    //           //   ),
                                    //           //   child: _postDetails?.description == null
                                    //           //       ? const Center(
                                    //           //           child: Text("Loading..."))
                                    //           //       : MediaQuery(
                                    //           //           data: MediaQuery.of(context)
                                    //           //               .copyWith(textScaleFactor: 1.0),
                                    //           //           child: Text(
                                    //           //             extractTextFromHtml(
                                    //           //                 _postDetails?.description ??
                                    //           //                     "No description"),
                                    //           //             maxLines: 10,
                                    //           //             style: GoogleFonts.anekTamil(
                                    //           //               fontSize: 16,
                                    //           //               fontWeight: FontWeight.w400,
                                    //           //               color: AppColor.colorBlack,
                                    //           //             ),
                                    //           //           ),
                                    //           //         ),
                                    //           // ),
                                    //         ],
                                    //       ),
                                    //     ),
                                    //   ),
                                    // ),
                                  ],
                                ),
                              ),
                              _isBannerAdReady && _bannerAd != null
                                  ? Container(
                                      alignment: Alignment.center,
                                      width: _bannerAd!.size.width.toDouble(),
                                      height: _bannerAd!.size.height.toDouble(),
                                      child: AdWidget(ad: _bannerAd!),
                                    )
                                  : Container(
                                      height: 50,
                                      width: double.maxFinite,
                                      color: AppColor.colorBlack,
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
                          ),
                        );
                      });
                });
  }
}

class Foldpostpreviewpage extends StatefulWidget {
  final Sufflenews? article;
  final String postId;

  const Foldpostpreviewpage({Key? key, this.article, required this.postId})
      : super(key: key);

  @override
  _FoldpostpreviewpageState createState() => _FoldpostpreviewpageState();
}

class _FoldpostpreviewpageState extends State<Foldpostpreviewpage>
    with SingleTickerProviderStateMixin {
  bool userLike = false;
  bool userdislike = false;
  bool userviewed = false;
  bool isLoading = false;
  // int likecount = 0;
  // int dislikecount = 0;
  // int commentcount = 0;
  // int sharecount = 0;
  // int viewscount = 0;
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  Sufflenews? _postDetails;
  String? getCommond;
  final player = AudioPlayer();
  List<ResPost> relatedNews = [];

  @override
  void initState() {
    super.initState();

    fetcharticles();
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
    // likecount = int.tryParse(widget.article!.likesCount!) ?? 0;
    // dislikecount = int.tryParse(widget.article!.dislikeCount!) ?? 0;
    // commentcount = int.tryParse(widget.article!.commentCount!) ?? 0;
    // sharecount = int.tryParse(widget.article!.shareCount!) ?? 0;
    // viewscount = int.tryParse(widget.article!.viewCount!) ?? 0;
    await handleView(widget.postId);

    if (mounted) {
      setState(() => isLoading = false);
    }

    Future.delayed(const Duration(seconds: 2), () {
      ReadingHistoryHiveService.saveHistory(_postDetails!, "update");
    });
  }

  Future<void> handleView(String postId) async {
    APIServices().updateviewspostviews(
      postId,
    );
    // final box = Hive.box('updateviews');

    // List viewedPosts = box.get('updatepostviewes', defaultValue: []);

    // if (!viewedPosts.contains(postId)) {
    //   viewedPosts.add(postId);
    //   print("not viwed $postId");
    //   await box.put('updatepostviewes', viewedPosts);

    //   APIServices().updateviewspostviews(
    //     postId,
    //   );
    // } else {
    //   print("Already  viewed");
    // }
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
          child: Commentspost(id: postid),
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
    final apiurl = "${APIConfig.appURL}comment-length?post_id=${articledid}";
    final response = await http.get(Uri.parse(apiurl));
    print(apiurl);
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final count = data["comment_count"];

        context
            .read<HomeProvider>()
            .updateCommentCount(articledid, count.toString());
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
    }
  }

  Future<void> _copy(BuildContext context, Sufflenews post) async {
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
      String blogUrl = "";
      // post.blogUrl ?? '';
      String seo = "";
      //  post.seoTitle ?? '';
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
      BuildContext context, Sufflenews post) async {
    final String? imageUrl = post.webThumbnail;
    if (imageUrl == null || imageUrl.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No image found to download')));
      }
      return;
    }
    try {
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

  void showShareBottomSheet(BuildContext context, Sufflenews post) {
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
              const SizedBox(height: 5),
              ValueListenableBuilder(
                valueListenable:
                    Hive.box(SaveposterHiveService.boxName).listenable(),
                builder: (context, Box box, _) {
                  final isSaved = box.containsKey(widget.article!.id);

                  return ListTile(
                    dense: true,
                    leading: SvgPicture.asset(
                      isSaved ? AppImage.icfeedsavefill : AppImage.icfeedsave,
                      color: const Color.fromARGB(255, 0, 0, 0),
                      height: 30,
                      width: 30,
                    ),
                    title: Text(
                      isSaved ? "Saved" : "Save",
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () async {
                      if (isSaved) {
                        await SaveposterHiveService.removeSavedPoster(
                          widget.article!.id!,
                        );

                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Update",
                          "Update unsaved successfully",
                          "OK",
                          (_) {},
                        );
                      } else {
                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Update",
                          "Update saved successfully",
                          "Save",
                          (_) async {
                            await SaveposterHiveService.savesuffleposter(
                              widget.article!,
                              "update",
                            );
                          },
                        );
                      }
                    },
                  );
                },
              ),
              // _optionItem(Icons.bookmark_border, "Save", () {
              //   customAlertPopupcolorful(context, "Success", "Article",
              //       "Save article Successfully", "Save", (context) {
              //     SaveposterHiveService.savesuffleposter(post, "update");
              //   });
              // }),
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
                                    onPressed: () {
                                      if (formKey.currentState!.validate()) {
                                        print("Name: ${nameCtrl.text}");
                                        print("Message: ${msgCtrl.text}");
                                      }
                                    },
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
        String slug = "";
        // "${_postDetails!.blogUrl}/${_postDetails!.seoTitle}" ?? '';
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

  void _openYouTube(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.inAppWebView,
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
    return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
  }

  Future<void> handlelikReaction({
    required Box box,
    required String postId,
    required String newReaction,
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);
    print(Constants.isLoggedIn);
    print('vnnfv1');
    if (currentReaction == null) {
      await box.put(postId, newReaction);

      if (Constants.isLoggedIn) {
        print("login like");
        apiLikeloginlike(context, postId, newReaction);
      } else {
        print("withoutlogin like");
        apiLikeNewsnew(context, postId, newReaction, "");
      }
    } else if (currentReaction == newReaction) {
      await box.delete(postId);
      if (Constants.isLoggedIn) {
        print("login deletelike");
        apiLikeloginlike(context, postId, "deletelike");
      } else {
        print("withoutlogin deletelike");
        apiLikeNewsnew(context, postId, "deletelike", "");
      }
    }
  }

  Future<void> apiLikeNewsnew(
    BuildContext buildContext,
    String postid,
    String increase,
    String decrease,
  ) async {
    var request = {
      'id': postid,
      'increment': increase,
      'decrement': decrease,
    };

    try {
      final response = await APIServices().putupdatelike(request);

      if (response.success == true && mounted) {
        context.read<HomeProvider>().updateLikeDislikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
        context.read<HomeProvider>().updateLikepostlikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
      }
    } catch (e) {
      print("Like update failed: $e");
    }
  }

  apiLikeloginlike(BuildContext buildContext, postid, action) async {
    var request = {'post_id': postid, 'type': action};

    try {
      final response = await APIServices().putupdateloginlike(request);
      if (response.success == true && context.mounted) {
        print("updates");
        context.read<HomeProvider>().updateLikeDislikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
        context.read<HomeProvider>().updateLikepostlikeCount(postid,
            response!.likesCount.toString(), response!.dislikeCount.toString());
      }
    } catch (e) {
      print("Like check failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('updatereaction');
    // final loginbox = Hive.box('appBox');
    // final bool loggedin = loginbox.get('isloggedin');
    final store = context.read<FollowStore>();

    return isLoading
        ? fullScreenLoader()
        : _postDetails == null
            ? fullScreenLoader()
            : ValueListenableBuilder(
                valueListenable: ThemeStore.isDarkNotifier,
                builder: (context, value, child) {
                  final isDark = ThemeStore.isDark;
                  final bgColor =
                      isDark ? Color(0XFF0B0B0F) : const Color(0xFFFFFFFF);
                  final boxColor =
                      isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
                  final borderColor =
                      isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
                  final bannerborderColor =
                      isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
                  final TextColor =
                      isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
                  final highlihtColor =
                      isDark ? Color(0XFF555555) : const Color(0xFF555555);
                  return ValueListenableBuilder(
                      valueListenable: Hive.box(HiveBoxes.appBox).listenable(
                        keys: [AppSettingsHiveService.isLoggedIn],
                      ),
                      builder: (context, value, child) {
                        final bool loggedin =
                            AppSettingsHiveService.getLoggedIn();
                        return Container(
                          color: bgColor,
                          child: Column(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 35,
                                    ),
                                    _TopBar(
                                      isdarK: isDark,
                                      onmorevert: () {
                                        showShareBottomSheet(
                                            context, _postDetails!);
                                      },
                                      onBack: () {
                                        navigatePop(context);
                                      },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    if (_postDetails!.up_type == "VIDEO") ...[
                                      Padding(
                                        padding: const EdgeInsets.all(15.0),
                                        child: CustomSquareVideoPlayer(
                                          videoUrl: _postDetails!.video_url!,
                                          context: context,
                                          autoPlay: AppSettingsHiveService
                                              .getAutoPlay(),
                                          thumbnailUrl: _postDetails!.image,
                                          size: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.50,
                                        ),
                                      )
                                    ],
                                    if (_postDetails!.up_type == "image") ...[
                                      Container(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.50,
                                        width: double.infinity,
                                        padding: EdgeInsetsGeometry.symmetric(
                                            horizontal: 10.0),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: ThemeStore.isDark
                                                  ? AppColor.colordarkborder
                                                  : AppColor.colorlightborder),
                                        ),
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: CachedNetworkImage(
                                            imageUrl: _postDetails!.image!,
                                            fit: BoxFit.contain,
                                            placeholder: (context, url) =>
                                                Shimmer.fromColors(
                                              highlightColor: Colors.white,
                                              baseColor: Colors.grey.shade400,
                                              child: Container(
                                                height: 200,
                                                width: double.maxFinite,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    Image.asset(
                                              'assets/images/lookithome/emptywebthumbnail.webp',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 40,
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    10),
                                                            topRight:
                                                                Radius.circular(
                                                                    10),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                    10)),
                                                    image: DecorationImage(
                                                        image: AssetImage(
                                                            "assets/images/categoryicon/followprofile.png"))),
                                              ),
                                              SizedBox(width: 5),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _postDetails!.channelName!,
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 12,
                                                        color: isDark
                                                            ? AppColor
                                                                .colorlighthighlight
                                                            : AppColor
                                                                .colorBlack),
                                                  ),
                                                  SizedBox(height: 5),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        " ${shortTimeAgoNoTilde(_postDetails!.createdAt!)} ago",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? AppColor
                                                                  .colorlighthighlight
                                                              : AppColor
                                                                  .colorBlack,
                                                        ),
                                                      ),
                                                      SizedBox(width: 3),
                                                      SvgPicture.asset(
                                                        AppImage.ic_svgeye,
                                                        height: 9,
                                                        color: ThemeStore.isDark
                                                            ? AppColor
                                                                .colorlighthighlight
                                                            : AppColor
                                                                .colorBlack,
                                                      ),
                                                      SizedBox(width: 3),
                                                      Text(
                                                        "${widget.article!.viewCount.toString()} views",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? AppColor
                                                                  .colorlighthighlight
                                                              : AppColor
                                                                  .colorBlack,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                            ],
                                          ),
                                          FollowButton(
                                            channelId: _postDetails!.channelId!,
                                            channelName:
                                                _postDetails!.channelName!,
                                            channelImageUrl: "image",
                                            authToken: "",
                                            ontap: () async {
                                              if (!loggedin) {
                                                showLoginBottomSheet();
                                              } else {
                                                store.toggleFollow(
                                                  channelId:
                                                      _postDetails!.channelId!,
                                                  channelName: _postDetails!
                                                      .channelName!,
                                                  channelImageUrl: _postDetails!
                                                      .profile_image,
                                                  authToken: "",
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(),
                                      width: double.infinity,
                                      child: MediaQuery(
                                        data: MediaQuery.of(context)
                                            .copyWith(textScaleFactor: 1.0),
                                        child: Text(
                                          _postDetails!.title!,
                                          textAlign: TextAlign.start,
                                          style: GoogleFonts.notoSans(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Container(
                                      height: 70,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: isDark
                                              ? AppColor.colordarkcontainer
                                              : AppColor.colorlightcontainer,
                                          border: Border.all(
                                              width: 0.8,
                                              color: isDark
                                                  ? AppColor.colordarkborder
                                                  : AppColor.colorlightborder)),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                        vertical: 5,
                                      ),
                                      child: IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: ValueListenableBuilder(
                                                valueListenable: likebox
                                                    .listenable(
                                                        keys: [widget.postId]),
                                                builder: (context, Box box, _) {
                                                  final reaction =
                                                      box.get(widget.postId);
                                                  final isLiked =
                                                      reaction == "like";

                                                  return Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      LikeJumpSvg(
                                                        assetPath: AppImage
                                                            .ic_svglikeHeart,
                                                        isliked: isLiked,
                                                        isdark:
                                                            ThemeStore.isDark,
                                                        size: 23,
                                                        fontsize: 12,
                                                        tilte: widget
                                                            .article!.likesCount
                                                            .toString(),
                                                        isposter: false,
                                                        onLiked: () async {
                                                          await handlelikReaction(
                                                            box: likebox,
                                                            postId:
                                                                widget.postId,
                                                            newReaction: "like",
                                                            context: context,
                                                          );

                                                          final current =
                                                              box.get(widget
                                                                  .postId);
                                                          if (current ==
                                                              "like") {
                                                            _playCoinSound();
                                                          }
                                                        },
                                                        // onLiked: () async {
                                                        //   await handleReaction(
                                                        //     box: likebox,
                                                        //     postId: widget.postId,
                                                        //     newReaction: "like",
                                                        //     context: context,
                                                        //   );

                                                        //   final current =
                                                        //       box.get(widget.postId);
                                                        //   if (current == "like") {
                                                        //     _playCoinSound();
                                                        //   }
                                                        // },
                                                      ),
                                                      SizedBox(
                                                        height: 6,
                                                      ),
                                                      Text(
                                                        "like",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          fontSize: 12,
                                                        ),
                                                      )
                                                    ],
                                                  );
                                                },
                                              ),
                                            ),
                                            _divider(),

                                            /// COMMENT
                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                onTap: () {
                                                  if (!loggedin) {
                                                    showLoginBottomSheet();
                                                  } else {
                                                    openComments(
                                                      context,
                                                      _postDetails!.id!,
                                                    );
                                                  }
                                                },
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          AppImage
                                                              .ic_svgcommenticon,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          height: 24,
                                                        ),
                                                        const SizedBox(
                                                            width: 5),
                                                        RollingNumber(
                                                          value: int.parse(widget
                                                              .article!
                                                              .commentCount!),
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 13,
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? Color(
                                                                    0XFFBCBCBC)
                                                                : Color(
                                                                    0xFF7E7E7E),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 7,
                                                    ),
                                                    Text(
                                                      "Comment",
                                                      style:
                                                          GoogleFonts.poppins(
                                                        color: ThemeStore.isDark
                                                            ? Color(0XFFBCBCBC)
                                                            : Color(0xFF7E7E7E),
                                                        fontSize: 10,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),

                                            _divider(),

                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                onTap: () async {
                                                  String title =
                                                      _postDetails!.title ??
                                                          'No title';
                                                  String desc = _postDetails!
                                                      .description!;
                                                  String? imageUrl =
                                                      _postDetails!.image;
                                                  String blogurl =
                                                      _postDetails!.blogUrl ??
                                                          "";
                                                  // <-- make sure you have image

                                                  if (!blogurl.contains(
                                                      "https://www")) {
                                                    blogurl =
                                                        blogurl.replaceAll(
                                                            "https://",
                                                            "https://www.");
                                                  }
                                                  String trimdesc = desc.trim();
                                                  if (trimdesc.length > 50) {
                                                    trimdesc = trimdesc
                                                            .substring(0, 50) +
                                                        "... " +
                                                        "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                  }

                                                  if (imageUrl != null &&
                                                      imageUrl.isNotEmpty) {
                                                    try {
                                                      final response =
                                                          await http.get(
                                                              Uri.parse(
                                                                  imageUrl));
                                                      final bytes =
                                                          response.bodyBytes;

                                                      final tempDir =
                                                          await getTemporaryDirectory();
                                                      final file = File(
                                                          '${tempDir.path}/shared_image.jpg');
                                                      await file
                                                          .writeAsBytes(bytes);

                                                      await Share.shareXFiles(
                                                        [XFile(file.path)],
                                                        text:
                                                            "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$blogurl\n\n",
                                                      );
                                                    } catch (e) {
                                                      debugPrint(
                                                          "❌ Error sharing with image: $e");

                                                      await Share.share(
                                                          "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$blogurl\n\n");
                                                    }
                                                  } else {
                                                    await Share.share(
                                                        "*📱$title*\n\n👉$trimdesc📰 \n  \n 🌏$blogurl\n\n");
                                                  }
                                                },
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          AppImage
                                                              .ic_share_post,
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          height: 20,
                                                        ),
                                                        const SizedBox(
                                                            width: 5),
                                                        Text(
                                                          formatCount(int.parse(
                                                              widget.article!
                                                                  .shareCount!)),
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 13,
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? Color(
                                                                    0XFFBCBCBC)
                                                                : Color(
                                                                    0xFF7E7E7E),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Text(
                                                      "Share",
                                                      style:
                                                          GoogleFonts.poppins(
                                                        color: ThemeStore.isDark
                                                            ? Color(0XFFBCBCBC)
                                                            : Color(0xFF7E7E7E),
                                                        fontSize: 10,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),

                                            _divider(),

                                            /// MORE
                                            Expanded(
                                              flex: 2,
                                              child: InkWell(
                                                  onTap: () async {
                                                    String slug =
                                                        _postDetails!.blogUrl ??
                                                            "";
                                                    String title =
                                                        _postDetails!.title ??
                                                            "No title";
                                                    String desc = _postDetails!
                                                            .description ??
                                                        "";

                                                    String trimdesc =
                                                        title.trim();
                                                    if (trimdesc.length > 50) {
                                                      trimdesc = trimdesc
                                                              .substring(
                                                                  0, 50) +
                                                          "... " +
                                                          "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                    }

                                                    await shareToWhatsApp(
                                                        title: title,
                                                        desc: trimdesc,
                                                        slug: slug);
                                                  },
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Image.asset(
                                                        AppImage.lookitwticon,
                                                        height: 23,
                                                      ),
                                                      SizedBox(
                                                        height: 7,
                                                      ),
                                                      Text(
                                                        "WhatsApp",
                                                        style:
                                                            GoogleFonts.poppins(
                                                          color: ThemeStore
                                                                  .isDark
                                                              ? Color(
                                                                  0XFFBCBCBC)
                                                              : Color(
                                                                  0xFF7E7E7E),
                                                          fontSize: 10,
                                                        ),
                                                      )
                                                    ],
                                                  )),
                                            ),

                                            _divider(),
                                            Expanded(
                                              flex: 2,
                                              child:
                                                  ValueListenableBuilder<Box>(
                                                valueListenable: Hive.box(
                                                        SaveposterHiveService
                                                            .boxName)
                                                    .listenable(),
                                                builder: (context, box, child) {
                                                  final id =
                                                      widget.article?.id ?? "";
                                                  final isSaved =
                                                      box.containsKey(id);

                                                  return InkWell(
                                                    onTap: () async {
                                                      if (isSaved) {
                                                        await SaveposterHiveService
                                                            .removeSavedPoster(
                                                                id);

                                                        customAlertPopupcolorful(
                                                          context,
                                                          "Success",
                                                          "Update",
                                                          "Update unsaved successfully",
                                                          "OK",
                                                          (_) {},
                                                        );
                                                      } else {
                                                        customAlertPopupcolorful(
                                                          context,
                                                          "Success",
                                                          "Update",
                                                          "Update saved successfully",
                                                          "Save",
                                                          (_) async {
                                                            await SaveposterHiveService
                                                                .savesuffleposter(
                                                              widget.article!,
                                                              "update",
                                                            );
                                                          },
                                                        );
                                                      }
                                                    },
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SvgPicture.asset(
                                                          height: 20,
                                                          width: 20,
                                                          isSaved
                                                              ? AppImage
                                                                  .icfeedsavefill
                                                              : AppImage
                                                                  .icfeedsave,
                                                          color: const Color(
                                                              0XFFA519BD),
                                                        ),
                                                        const SizedBox(
                                                            height: 7),
                                                        Text(
                                                          isSaved
                                                              ? "Saved"
                                                              : "Save",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            color: ThemeStore
                                                                    .isDark
                                                                ? const Color(
                                                                    0XFFBCBCBC)
                                                                : const Color(
                                                                    0xFF7E7E7E),
                                                            fontSize: 10,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _isBannerAdReady && _bannerAd != null
                                  ? Container(
                                      alignment: Alignment.center,
                                      width: _bannerAd!.size.width.toDouble(),
                                      height: _bannerAd!.size.height.toDouble(),
                                      child: AdWidget(ad: _bannerAd!),
                                    )
                                  : Container(
                                      height: 50,
                                      width: double.maxFinite,
                                      color: AppColor.colorBlack,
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
                          ),
                        );
                      });
                });
  }
}

Widget _divider() {
  return VerticalDivider(
    width: 1,
    endIndent: 2,
    thickness: 1,
    color: ThemeStore.isDark
        ? AppColor.colordarkborder
        : AppColor.colorlightborder,
  );
}

class _TopBar extends StatelessWidget {
  final bool isdarK;
  final VoidCallback onBack;
  final VoidCallback onmorevert;
  const _TopBar(
      {required this.isdarK, required this.onBack, required this.onmorevert});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      child: Container(
        color: isdarK ? Color(0XFF0B0B0F) : const Color(0xFFFFFFFF),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        width: 1.5,
                        color: isdarK ? Color(0xFF232330) : Color(0xFFEAEAEA)),
                    color: isdarK ? Color(0xFF0B0B0F) : Color(0xFFF6F6F6),
                  ),
                  child: Icon(Icons.chevron_left,
                      color: isdarK ? Color(0xFFB8B8C7) : Color(0xFF2D264B),
                      size: 24),
                ),
              ),
              GestureDetector(
                onTap: onmorevert,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        width: 1.5,
                        color: isdarK ? Color(0xFF232330) : Color(0xFFEAEAEA)),
                    color: isdarK ? Color(0xFF0B0B0F) : Color(0xFFF6F6F6),
                  ),
                  child: Icon(Icons.more_vert_outlined,
                      color: isdarK ? Color(0xFFB8B8C7) : Color(0xFF2D264B),
                      size: 24),
                ),
              ),
              // SunMoonToggle(isDark: ThemeStore.isDark, onToggle: ThemeStore.toggle),
            ]),
      ),
    );
  }
}
