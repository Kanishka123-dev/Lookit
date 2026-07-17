import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:just_audio/just_audio.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Readinghistory.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/Followsection/follow_button.dart';
import 'package:makkalcalendar/views/NewsDetailsScreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:url_launcher/url_launcher.dart';

class Feeddesgin extends StatefulWidget {
  String feeddataid;

  Feeddesgin({Key? key, required this.feeddataid}) : super(key: key);

  @override
  _FeeddesginState createState() => _FeeddesginState();
}

class _FeeddesginState extends State<Feeddesgin> {
  bool isloading = false;
  bool userLike = false;
  bool userdislike = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      context.read<HomeProvider>().updatearticleid(widget.feeddataid);
      print(APIConfig.authToken);
    });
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
        apiLikeNewsnew(context, postId, "deletelike", "");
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
        context.read<HomeProvider>().updateArticleDislikeCount(postid,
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
      context.read<HomeProvider>().updateArticleDislikeCount(postid,
          response!.likesCount.toString(), response!.dislikeCount.toString());
    } catch (e) {
      print("Like check failed: $e");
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
      fetchCommentlegth(postid);
    } else {
      print("❌ Closed in some other way");
    }
  }

  Future<void> fetchCommentlegth(String postid) async {
    final articledid = postid;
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

  Future<void> shareToWhatsApp({
    required String title,
    required String desc,
    required String slug,
    required String id,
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
    apisharecountadd(id);

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint("❌ WhatsApp is not installed!");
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
                  final isSaved = box.containsKey(post.id);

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
                          post.id!,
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
                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Update",
                          "Article saved successfully",
                          "Save",
                          (_) async {
                            await SaveposterHiveService.savesuffleposter(
                              post,
                              "",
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
                CommonReportDialog.show(
                  context: context,
                  id: post.id!,
                  type: "article",
                );
                // showReportDialog(context, widget.feeddata);
              }),
              _optionItem(
                Icons.copy,
                "Copy text",
                () async {
                  await _copy(context, post);
                },
              ),
              // _optionItem(Icons.download_outlined, "Download", () {
              //   _downloadWithGallerySaverPlus(context, post);
              // }),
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

  Future<void> showReportDialog(BuildContext context, Sufflenews post) async {
    final formKey = GlobalKey<FormState>();

    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController msgCtrl = TextEditingController();

    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> submitReport() async {
              if (!formKey.currentState!.validate()) return;

              setState(() {
                isLoading = true;
              });

              final response = await APIServices().postcontentreport(
                id: post.id!,
                type: "article",
                tile: nameCtrl.text.trim(),
                content: msgCtrl.text.trim(),
              );

              if (response.code == 200) {
                successtoast("Report submitted successfully.");
                navigatePop(context);
                setState(() {
                  isLoading = true;
                });
              } else {
                successtoast("Report submitted failed");
                navigatePop(context);
                setState(() {
                  isLoading = true;
                });
              }
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: nameCtrl,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          labelText: "Name",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Enter your name";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: msgCtrl,
                        enabled: !isLoading,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: "Reason",
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Enter report reason";
                          }

                          if (value.trim().length < 10) {
                            return "Minimum 10 characters";
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 25),
                      if (isLoading)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 20),
                          child: CircularProgressIndicator(),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      Navigator.pop(dialogContext);
                                    },
                              child: const Text("Cancel"),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading ? null : submitReport,
                              child: Text(
                                isLoading ? "Submitting..." : "Submit",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchNewssharecountadd(postId);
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

      String blogUrl = post.blogUrl ?? '';
      String seo = post.seoSlug ?? '';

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

  final DraggableScrollableController sheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    sheetController.dispose();
    super.dispose();
  }

  Future<void> resetrelateditem(Sufflenews item) async {
    // setState(() {
    //   feedarticle = item;
    // });

    if (sheetController.isAttached) {
      sheetController.animateTo(
        0.65,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    context.read<HomeProvider>().updatearticleid(item.id!);
    // await context.read<HomeProvider>().fetchrelatedarticles();
    // handleView(item.id!);
  }

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('articlereaction');
    final store = context.read<FollowStore>();
    return Scaffold(
        backgroundColor: Colors.white,
        body: Consumer<HomeProvider>(builder: (_, p, __) {
          if (p.articlebyidLoading) {
            return ArticleDetailShimmer(isDark: ThemeStore.isDark);
          }

          if (p.articlebyid == null) {
            return ArticleDetailEmptyState(
              isDark: ThemeStore.isDark,
              onRefresh: () async {
                p.fetcharticlebyid(widget.feeddataid);
              },
            );
          }

          final feedarticle = p.articlebyid;

          return ValueListenableBuilder(
              valueListenable: ThemeStore.isDarkNotifier,
              builder: (context, value, child) {
                final isDark = ThemeStore.isDark;
                final bgColor =
                    isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
                final boxColor =
                    isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
                final borderColor =
                    isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
                final bannerborderColor =
                    isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
                final TextColor =
                    isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
                final desctextColor =
                    isDark ? Color(0XFFCBD5E1) : const Color(0xFF1B1B1B);
                final highlihtColor =
                    isDark ? Color(0XFF555555) : const Color(0xFF555555);
                final IconColor =
                    isDark ? Color(0XFF7E7E8F) : const Color(0XFF595151);
                return ValueListenableBuilder(
                    valueListenable: Hive.box(HiveBoxes.appBox).listenable(
                      keys: [AppSettingsHiveService.isLoggedIn],
                    ),
                    builder: (context, value, child) {
                      final bool loggedin =
                          AppSettingsHiveService.getLoggedIn();
                      return Stack(
                        children: [
                          /// Background Image
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: AspectRatio(
                              aspectRatio: 6 / 6,
                              child: CachedNetworkImage(
                                imageUrl: feedarticle?.webThumbnail ?? "",
                                width: double.infinity,
                                fit: BoxFit.fill,
                                placeholder: (context, url) => Container(
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                ),
                                errorWidget: (context, url, error) {
                                  return Image.asset(
                                    "assets/images/lookithome/emptywebthumbnail.webp",
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                            ),
                          ),

                          /// TOP FLOATING CATEGORY PILL
                          Positioned(
                            top: MediaQuery.of(context).size.height * 0.30,
                            left: 20,
                            child: IntrinsicWidth(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 1,
                                    color: AppColor.colorbordercolor,
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF720A84),
                                      Color(0xFFCA11EA),
                                    ],
                                  ),
                                ),
                                child: Text(
                                  feedarticle!.categoryName!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 50,
                            left: 0,
                            right: 0,
                            child: _TopBar(
                              isdarK: isDark,
                              onmorevert: () {
                                showShareBottomSheet(context, feedarticle!);
                              },
                              onBack: () {
                                navigatePop(context);
                              },
                            ),
                          ),

                          /// Draggable Sheet
                          DraggableScrollableSheet(
                            controller: sheetController,
                            initialChildSize: 0.65,
                            minChildSize: 0.65, // important
                            maxChildSize: 0.95,
                            builder: (context, scrollController) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(30),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),

                                    /// HANDLE
                                    Container(
                                      width: 45,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade400,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),

                                    const SizedBox(height: 15),

                                    /// HEADER
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: Row(
                                        children: [
                                          /// LEFT SIDE
                                          Expanded(
                                            flex: 2,
                                            child: Row(
                                              children: [
                                                ClipOval(
                                                  child: CachedNetworkImage(
                                                    imageUrl: feedarticle!
                                                        .profile_image!,
                                                    width: 40,
                                                    height: 40,
                                                    fit: BoxFit.cover,
                                                    placeholder: (_, __) =>
                                                        const CircularProgressIndicator(),
                                                    errorWidget: (_, __, ___) =>
                                                        const Icon(
                                                            Icons.person),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        feedarticle
                                                                .channelName ??
                                                            "User",
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: highlihtColor,
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          Text(
                                                            shortTimeAgoNoTilde(
                                                                feedarticle!
                                                                        .createdAt ??
                                                                    ""),
                                                            style: GoogleFonts
                                                                .poppins(
                                                              fontSize: 10,
                                                              color:
                                                                  highlihtColor,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 5),
                                                          SvgPicture.asset(
                                                            AppImage
                                                                .icworldcircle,
                                                            height: 12,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          /// RIGHT SIDE
                                          Row(
                                            children: [
                                              FollowButton(
                                                channelId:
                                                    feedarticle!.channelId!,
                                                channelName:
                                                    feedarticle!.channelName!,
                                                channelImageUrl: "image",
                                                authToken: "",
                                                compact: true,
                                                ontap: () async {
                                                  if (!loggedin) {
                                                    showLoginBottomSheet();
                                                  } else {
                                                    store.toggleFollow(
                                                      channelId: feedarticle!
                                                          .channelId!,
                                                      channelName: feedarticle!
                                                          .channelName!,
                                                      channelImageUrl: feedarticle!
                                                              .profile_image ??
                                                          "",
                                                      authToken: "",
                                                    );
                                                  }
                                                },
                                              ),
                                              const SizedBox(width: 6),
                                              ValueListenableBuilder(
                                                valueListenable: Hive.box(
                                                        SaveposterHiveService
                                                            .boxName)
                                                    .listenable(),
                                                builder: (context, Box box, _) {
                                                  final isSaved =
                                                      box.containsKey(
                                                          feedarticle.id);

                                                  return GestureDetector(
                                                    onTap: () async {
                                                      if (isSaved) {
                                                        await SaveposterHiveService
                                                            .removeSavedPoster(
                                                          feedarticle.id!,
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
                                                        await SaveposterHiveService
                                                            .savesuffleposter(
                                                          feedarticle,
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
                                                    child: Container(
                                                      height: 35,
                                                      width: 35,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              7),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        color: boxColor,
                                                        border: Border.all(
                                                          width: 1,
                                                          color: borderColor,
                                                        ),
                                                      ),
                                                      child: SvgPicture.asset(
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
                                                    ),
                                                  );
                                                },
                                              ),
                                              const SizedBox(width: 6),
                                              GestureDetector(
                                                onTap: () async {
                                                  String slug =
                                                      feedarticle!.blogUrl ??
                                                          "";
                                                  String title =
                                                      feedarticle!.title ??
                                                          "No title";
                                                  String desc = feedarticle!
                                                          .description ??
                                                      "";

                                                  String id =
                                                      feedarticle!.id ?? "";

                                                  String trimdesc =
                                                      title.trim();
                                                  if (trimdesc.length > 50) {
                                                    trimdesc = trimdesc
                                                            .substring(0, 50) +
                                                        "... " +
                                                        "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                  }

                                                  await shareToWhatsApp(
                                                      title: title,
                                                      desc: trimdesc,
                                                      slug: slug,
                                                      id: id);
                                                },
                                                child: Container(
                                                  height: 35,
                                                  width: 35,
                                                  padding:
                                                      const EdgeInsets.all(7),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    color: boxColor,
                                                    border: Border.all(
                                                      width: 1,
                                                      color: borderColor,
                                                    ),
                                                  ),
                                                  child: Image.asset(
                                                    AppImage.lookitwticon,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    Expanded(
                                      child: ListView(
                                        controller: scrollController,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        children: [
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            feedarticle?.title ?? "",
                                            style: GoogleFonts.notoSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: TextColor,
                                              height: 1,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          SizedBox(
                                            height: 20,
                                            child: Divider(
                                              indent: 2,
                                              endIndent: 2,
                                              height: 1,
                                              color: highlihtColor,
                                            ),
                                          ),
                                          IntrinsicHeight(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10.0),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                      child: Column(
                                                    children: [
                                                      SvgPicture.asset(
                                                        AppImage.icfeedviews,
                                                        color: IconColor,
                                                      ),
                                                      SizedBox(width: 3),
                                                      Text(
                                                        feedarticle.viewCount!,
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: IconColor,
                                                        ),
                                                      ),
                                                    ],
                                                  )),
                                                  VerticalDivider(),
                                                  Expanded(
                                                    child:
                                                        ValueListenableBuilder(
                                                      valueListenable: likebox
                                                          .listenable(keys: [
                                                        feedarticle!.id
                                                      ]),
                                                      builder: (context,
                                                          Box box, _) {
                                                        final reaction =
                                                            box.get(feedarticle!
                                                                .id);

                                                        final isLiked =
                                                            reaction == "like";
                                                        final isDisliked =
                                                            reaction ==
                                                                "dislike";

                                                        return Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            FeedlikeSvg(
                                                              assetPath: AppImage
                                                                  .icfeedlikes,
                                                              isliked: isLiked,
                                                              size: 25,
                                                              fontsize: 12,
                                                              tilte: feedarticle
                                                                  .likesCount!,
                                                              // widget
                                                              //     .feeddata
                                                              //     .likesCount
                                                              //     .toString(),
                                                              // tilte: likecount.toString(),
                                                              isposter: false,
                                                              onLiked:
                                                                  () async {
                                                                await handlelikReaction(
                                                                  box: likebox,
                                                                  postId:
                                                                      feedarticle
                                                                          .id!,
                                                                  newReaction:
                                                                      "like",
                                                                  context:
                                                                      context,
                                                                );

                                                                final current =
                                                                    box.get(
                                                                        feedarticle
                                                                            .id!);
                                                                if (current ==
                                                                    "like") {
                                                                  _playCoinSound();
                                                                }
                                                              },
                                                            )

                                                            /// 👍 LIKE BUTTON
                                                          ],
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  VerticalDivider(),
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        if (!loggedin) {
                                                          showLoginBottomSheet();
                                                          // showLockedAnimatedBottomPopup(context);
                                                        } else {
                                                          openComments(context,
                                                              feedarticle!.id!);
                                                        }
                                                      },
                                                      child: Column(
                                                        children: [
                                                          SvgPicture.asset(
                                                              AppImage
                                                                  .ic_svgcommenticon,
                                                              color: IconColor,
                                                              height: 25),
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                          Container(
                                                              // height: 40,
                                                              alignment: Alignment
                                                                  .bottomCenter,
                                                              child:
                                                                  RollingNumber(
                                                                value: int.parse(
                                                                    feedarticle
                                                                        .commentCount!),
                                                                style: GoogleFonts
                                                                    .poppins(
                                                                        fontSize:
                                                                            13,
                                                                        color:
                                                                            IconColor),
                                                              ))
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  VerticalDivider(),
                                                  Expanded(
                                                      child: GestureDetector(
                                                    onTap: () async {
                                                      String slug =
                                                          "${feedarticle!.blogUrl}" ??
                                                              '';
                                                      String title =
                                                          feedarticle!.title ??
                                                              'No title';
                                                      String id =
                                                          feedarticle!.id ?? "";
                                                      String desc = feedarticle!
                                                          .description!;
                                                      String? imageUrl =
                                                          feedarticle!
                                                              .webThumbnail;
                                                      // <-- make sure you have image

                                                      // if (!slug.contains("https://www")) {
                                                      //   slug = slug.replaceAll(
                                                      //       "https://", "https://www.");
                                                      // }
                                                      String trimdesc =
                                                          desc.trim();
                                                      if (trimdesc.length >
                                                          50) {
                                                        trimdesc = trimdesc
                                                                .substring(
                                                                    0, 50) +
                                                            "... " +
                                                            "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                      }
                                                      apisharecountadd(
                                                          feedarticle!.id!);

                                                      if (imageUrl != null &&
                                                          imageUrl.isNotEmpty) {
                                                        try {
                                                          // download image and save locally
                                                          final response =
                                                              await http.get(
                                                                  Uri.parse(
                                                                      imageUrl));
                                                          final bytes = response
                                                              .bodyBytes;

                                                          final tempDir =
                                                              await getTemporaryDirectory();
                                                          final file = File(
                                                              '${tempDir.path}/shared_image.jpg');
                                                          await file
                                                              .writeAsBytes(
                                                                  bytes);

                                                          // Share text + image
                                                          await Share
                                                              .shareXFiles(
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
                                                    child: Column(
                                                      children: [
                                                        SvgPicture.asset(
                                                          AppImage.icfeedshare,
                                                          color: IconColor,
                                                        ),
                                                        SizedBox(width: 3),
                                                        Text(
                                                          "Share",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 10,
                                                            color: IconColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ))
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 20,
                                          ),

                                          /// DESCRIPTION
                                          Text(
                                            extractTextFromHtml(
                                              feedarticle?.description ??
                                                  "No description",
                                            ),
                                            style: GoogleFonts.notoSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400,
                                              color: desctextColor,
                                              height: 1.3,
                                            ),
                                          ),

                                          const SizedBox(height: 30),
                                          ...p.relatedarticles
                                              .asMap()
                                              .entries
                                              .map((entry) {
                                            final index = entry.key;
                                            final item = entry.value;
                                            final isLast = index ==
                                                p.relatedarticles.length - 1;
                                            return Column(
                                              children: [
                                                GestureDetector(
                                                    onTap: () {
                                                      resetrelateditem(item);
                                                    },
                                                    child: _ArticleRowCard(
                                                      post: item,
                                                    )),
                                                if (!isLast)
                                                  SizedBox(
                                                    height: 20,
                                                    child: Divider(
                                                      color: highlihtColor,
                                                      height: 0.3,
                                                      indent: 5,
                                                      endIndent: 5,
                                                    ),
                                                  ),
                                              ],
                                            );
                                          }).toList(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    });
              });
        }));
  }
}

class _ArticleRowCard extends StatelessWidget {
  final Sufflenews post;
  const _ArticleRowCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  height: 120,
                  padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        post.title ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSansTamil(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: ThemeStore.isDark
                              ? Color(0xFFCBD5E1)
                              : AppColor.colorBlack,
                          height: 1.55,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            " ${shortTimeAgoNoTilde(post!.createdAt!)} ago",
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: ThemeStore.isDark
                                  ? AppColor.colorlighthighlight
                                  : AppColor.colorBlack,
                            ),
                          ),
                          SizedBox(width: 3),
                          SvgPicture.asset(
                            AppImage.ic_svgeye,
                            height: 9,
                            color: ThemeStore.isDark
                                ? AppColor.colorlighthighlight
                                : AppColor.colorBlack,
                          ),
                          SizedBox(width: 3),
                          Text(
                            "${post.viewCount.toString()} views",
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: ThemeStore.isDark
                                  ? AppColor.colorlighthighlight
                                  : AppColor.colorBlack,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                    imageUrl: post.webThumbnail ?? "",
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    errorWidget: (context, url, error) {
                      return Image.asset(
                        "assets/images/lookithome/withoutarticle1.png",
                        fit: BoxFit.cover,
                      );
                    }),
              )
            ],
          );
        });
  }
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
        // color: isdarK ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1),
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

class ArticleDetailShimmer extends StatelessWidget {
  const ArticleDetailShimmer({
    super.key,
    required this.isDark,
    this.relatedItemCount = 3,
  });

  final bool isDark;
  final int relatedItemCount;

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEAEAEA);

    // Shimmer base/highlight tuned for each mode.
    final baseColor =
        isDark ? const Color(0xFF1C1C22) : const Color(0xFFE9E4E0);
    final highlightColor =
        isDark ? const Color(0xFF2B2B33) : const Color(0xFFF8F5F2);

    return Container(
      color: bgColor,
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        period: const Duration(milliseconds: 1400),
        child: Stack(
          children: [
            Positioned(
              top: MediaQuery.of(context).size.height * 0.25,
              left: 25,
              child: Container(
                width: 90,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),

            /// Top bar placeholder (back + more)
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circle(36),
                    _circle(36),
                  ],
                ),
              ),
            ),

            /// Draggable sheet placeholder
            Positioned(
              top: MediaQuery.of(context).size.height * 0.35,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor.withOpacity(0.3),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),

                      /// Handle
                      Center(
                        child: Container(
                          width: 45,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      /// Header row: avatar + name + actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            _circle(40),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _bar(width: 110, height: 12),
                                  const SizedBox(height: 6),
                                  _bar(width: 70, height: 10),
                                ],
                              ),
                            ),
                            _pillButton(
                                width: 70,
                                height: 28,
                                boxColor: boxColor,
                                borderColor: borderColor),
                            const SizedBox(width: 6),
                            _squareIcon(
                                boxColor: boxColor, borderColor: borderColor),
                            const SizedBox(width: 6),
                            _squareIcon(
                                boxColor: boxColor, borderColor: borderColor),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// Stats row: views / like / comment / share
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            Expanded(child: _statPlaceholder()),
                            const _VDivider(),
                            Expanded(child: _statPlaceholder()),
                            const _VDivider(),
                            Expanded(child: _statPlaceholder()),
                            const _VDivider(),
                            Expanded(child: _statPlaceholder()),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// Title placeholder (2 lines)
                      _bar(width: double.infinity, height: 15),
                      const SizedBox(height: 8),
                      _bar(width: 220, height: 15),

                      const SizedBox(height: 20),

                      /// Description placeholder (several lines)
                      _bar(width: double.infinity, height: 12),
                      const SizedBox(height: 8),
                      _bar(width: double.infinity, height: 12),
                      const SizedBox(height: 8),
                      _bar(width: double.infinity, height: 12),
                      const SizedBox(height: 8),
                      _bar(width: 180, height: 12),

                      const SizedBox(height: 30),

                      /// Related article rows
                      ...List.generate(relatedItemCount, (index) {
                        final isLast = index == relatedItemCount - 1;
                        return Column(
                          children: [
                            _relatedArticleRow(),
                            if (!isLast)
                              const SizedBox(
                                height: 20,
                                child: Divider(
                                    height: 0.3, indent: 5, endIndent: 5),
                              ),
                          ],
                        );
                      }),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _bar({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _pillButton({
    required double width,
    required double height,
    required Color boxColor,
    required Color borderColor,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _squareIcon({required Color boxColor, required Color borderColor}) {
    return Container(
      height: 35,
      width: 35,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _statPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
        const SizedBox(height: 6),
        Container(
          width: 24,
          height: 10,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(4)),
        ),
      ],
    );
  }

  Widget _relatedArticleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 90,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(width: double.infinity, height: 12),
              const SizedBox(height: 8),
              _bar(width: double.infinity, height: 12),
              const SizedBox(height: 8),
              _bar(width: 100, height: 10),
            ],
          ),
        ),
      ],
    );
  }
}

class _VDivider extends StatelessWidget {
  const _VDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 40,
      child: VerticalDivider(width: 20),
    );
  }
}

class ArticleDetailEmptyState extends StatelessWidget {
  const ArticleDetailEmptyState({
    super.key,
    required this.isDark,
    required this.onRefresh,
    this.isRefreshing = false,
    this.title = "Something went wrong",
    this.message =
        "We couldn't load this article. Please check your connection and try again.",
  });

  final bool isDark;
  final VoidCallback onRefresh;
  final bool isRefreshing;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final titleColor =
        isDark ? const Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
    final messageColor =
        isDark ? const Color(0XFF9A9AA5) : const Color(0xFF6B6B6B);
    final iconColor =
        isDark ? const Color(0XFF7E7E8F) : const Color(0XFF595151);

    return Container(
      color: bgColor,
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: boxColor,
                  shape: BoxShape.circle,
                  border: Border.all(width: 1, color: borderColor),
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  color: iconColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: messageColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: isRefreshing ? null : onRefresh,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF720A84),
                        Color(0xFFCA11EA),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isRefreshing)
                        const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        const Icon(Icons.refresh_rounded,
                            color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        isRefreshing ? "Refreshing..." : "Retry",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
