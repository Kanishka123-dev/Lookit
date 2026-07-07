import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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
  Sufflenews feeddata;
  int index;
  List<Sufflenews> listdata;

  Feeddesgin(
      {Key? key,
      required this.feeddata,
      required this.listdata,
      required this.index})
      : super(key: key);

  @override
  _FeeddesginState createState() => _FeeddesginState();
}

class _FeeddesginState extends State<Feeddesgin> {
  bool isloading = false;
  Sufflenews? feedarticle;
  bool userLike = false;
  bool userdislike = false;
  // int likecount = 0;
  // int dislikecount = 0;
  // int commentcount = 0;
  // int sharecount = 0;
  // int viewscount = 0;

  @override
  void initState() {
    super.initState();
    feedarticle = widget.feeddata;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      updateinsights();
      context.read<HomeProvider>().updatearticleid(feedarticle!.id!);

      Future.delayed(const Duration(seconds: 2), () {
        ReadingHistoryHiveService.saveHistory(feedarticle!, "article");
      });
    });
  }

  updateinsights() {
    // likecount = int.tryParse(feedarticle!.likesCount!) ?? 0;
    // dislikecount = int.tryParse(feedarticle!.dislikeCount!) ?? 0;
    // commentcount = int.tryParse(feedarticle!.commentCount!) ?? 0;
    // sharecount = int.tryParse(feedarticle!.shareCount!) ?? 0;
    // viewscount = int.tryParse(feedarticle!.viewCount!) ?? 0;
    handleView(feedarticle!.id!);
  }

  Future<void> handleView(String postId) async {
    APIServices().updateviewsarticeviews(postId);
    print("viewsadded");
  }

  // Future<void> handleReaction({
  //   required Box box,
  //   required String postId,
  //   required String newReaction, // "like" or "dislike"
  //   required BuildContext context,
  // }) async {
  //   final currentReaction = box.get(postId);
  //   print(Constants.isLoggedIn);

  //   if (currentReaction == null) {
  //     // First time reaction
  //     await box.put(postId, newReaction);

  //     if (Constants.isLoggedIn) {
  //       apiLikeloginlike(context, postId, newReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, "");
  //     }
  //   } else if (currentReaction == newReaction) {
  //     // Remove same reaction
  //     await box.delete(postId);
  //     if (Constants.isLoggedIn) {
  //       apiLikeloginlike(context, postId, newReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, "", newReaction);
  //     }
  //   } else if (currentReaction != "like") {
  //     // Switching reaction
  //     await box.put(postId, newReaction);
  //     if (Constants.isLoggedIn) {
  //       apiLikeloginlike(context, postId, newReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     }
  //   } else if (currentReaction != "dislike") {
  //     // Switching reaction
  //     await box.put(postId, newReaction);
  //     print(APIConfig.authToken);
  //     if (Constants.isLoggedIn) {
  //       apiLikeloginlike(context, postId, newReaction);
  //     } else {
  //       apiLikeNewsnew(context, postId, newReaction, currentReaction);
  //     }
  //   }
  // }

  // apiLikeloginlike(BuildContext buildContext, postid, action) async {
  //   PreferenceManager.getUserInfo();
  //   var request = {
  //     'user_id': Constants.strUserId,
  //     'post_id': postid,
  //     'action': action,
  //   };

  //   try {
  //     final response = await APIServices().postArticleLike(request);
  //     if (!mounted) return; //
  //     if (response.success == true && context.mounted) {
  //       setState(() {
  //         userLike = response.like == true ? true : false;
  //         userdislike = response.dislike == true ? true : false;
  //         likecount = response!.likesCount!;
  //         dislikecount = response!.dislikeCount!;
  //       });
  //     }
  //   } catch (e) {
  //     print("Like check failed: $e");
  //   }
  // }

  // apiLikeNewsnew(BuildContext buildContext, postid, String increase,
  //     String decrease) async {
  //   var request = {'id': postid, 'increment': increase, 'decrement': decrease};

  //   try {
  //     final response = await APIServices().putarticlelike(request);
  //     if (response.success == true && context.mounted) {
  //       setState(() {
  //         likecount = response!.likesCount!;
  //         dislikecount = response!.dislikeCount!;
  //       });
  //     }
  //   } catch (e) {
  //     print("Like check failed: $e");
  //   }
  // }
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

  Future<void> fetchCommentlegth() async {
    final articledid = widget.feeddata.id;
    final response = await http.get(Uri.parse(
        "${APIConfig.appURL}comment-length-post?post_id=${articledid}"));
    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data["comment_count"]);
        final commentcount = data["comment_count"];

        context
            .read<HomeProvider>()
            .updateArticlecommentCount(articledid!, commentcount.toString());
      } else {
        throw Exception("Failed to load comments");
      }
    } catch (e) {
      print("Error parsing JSON: $e");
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

  // Future<void> fetchCommentlegth() async {
  //   final articledid = feedarticle!.id;
  //   final response = await http.get(Uri.parse(
  //       "https://tnreaders.in/api/comment-length?post_id=${articledid}"));
  //   try {
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       print(data["comment_count"]);
  //       setState(() {
  //         commentcount = data["comment_count"];
  //       });
  //     } else {
  //       throw Exception("Failed to load comments");
  //     }
  //   } catch (e) {
  //     print("Error parsing JSON: $e");
  //   }
  // }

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
                  final isSaved = box.containsKey(widget.feeddata!.id);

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
                          widget.feeddata!.id!,
                        );

                        customAlertPopupcolorful(
                          context,
                          "Success",
                          "Update",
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
                              widget.feeddata!,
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

      // Build slug safely from fields of `post`
      String blogUrl = post.blogUrl ?? '';
      String seo = post.seoSlug ?? '';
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
        String slug = "${feedarticle!.blogUrl}" ?? '';
        String title = feedarticle!.title ?? 'No title';
        String id = feedarticle!.id ?? "";
        String desc = feedarticle!.description!;
        String? imageUrl = feedarticle!.webThumbnail;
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

  final DraggableScrollableController sheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    sheetController.dispose();
    super.dispose();
  }

  Future<void> resetrelateditem(Sufflenews item) async {
    setState(() {
      feedarticle = item;
    });

    if (sheetController.isAttached) {
      sheetController.animateTo(
        0.65,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    context.read<HomeProvider>().updatearticleid(item.id!);
    await context.read<HomeProvider>().fetchrelatedarticles();
    handleView(item.id!);
  }

  @override
  Widget build(BuildContext context) {
    final likebox = Hive.box('articlereaction');
    final store = context.read<FollowStore>();
    return Scaffold(
        backgroundColor: Colors.white,
        body: feedarticle == null
            ? Center(child: CircularProgressIndicator())
            : Consumer<HomeProvider>(builder: (_, p, __) {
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
                          valueListenable:
                              Hive.box(HiveBoxes.appBox).listenable(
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
                                      fit: BoxFit.cover,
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
                                  top:
                                      MediaQuery.of(context).size.height * 0.30,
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
                                      showShareBottomSheet(
                                          context, feedarticle!);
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
                                              borderRadius:
                                                  BorderRadius.circular(20),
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
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl: feedarticle!
                                                              .profile_image!,
                                                          width: 40,
                                                          height: 40,
                                                          fit: BoxFit.cover,
                                                          placeholder: (_,
                                                                  __) =>
                                                              const CircularProgressIndicator(),
                                                          errorWidget: (_, __,
                                                                  ___) =>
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
                                                              feedarticle!
                                                                  .channelName!,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: GoogleFonts
                                                                  .poppins(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color:
                                                                    highlihtColor,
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
                                                                    fontSize:
                                                                        10,
                                                                    color:
                                                                        highlihtColor,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 5),
                                                                SvgPicture
                                                                    .asset(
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
                                                      channelId: feedarticle!
                                                          .channelId!,
                                                      channelName: feedarticle!
                                                          .channelName!,
                                                      channelImageUrl: "image",
                                                      authToken: "",
                                                      compact: true,
                                                      ontap: () async {
                                                        if (!loggedin) {
                                                          showLoginBottomSheet();
                                                        } else {
                                                          store.toggleFollow(
                                                            channelId:
                                                                feedarticle!
                                                                    .channelId!,
                                                            channelName:
                                                                feedarticle!
                                                                    .channelName!,
                                                            channelImageUrl:
                                                                feedarticle!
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
                                                      builder: (context,
                                                          Box box, _) {
                                                        final isSaved = box
                                                            .containsKey(widget
                                                                .feeddata!.id);

                                                        return GestureDetector(
                                                          onTap: () async {
                                                            if (isSaved) {
                                                              await SaveposterHiveService
                                                                  .removeSavedPoster(
                                                                widget.feeddata!
                                                                    .id!,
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
                                                                widget
                                                                    .feeddata!,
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
                                                                const EdgeInsets
                                                                    .all(7),
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                              color: boxColor,
                                                              border:
                                                                  Border.all(
                                                                width: 1,
                                                                color:
                                                                    borderColor,
                                                              ),
                                                            ),
                                                            child: SvgPicture
                                                                .asset(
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
                                                            feedarticle!
                                                                    .blogUrl ??
                                                                "";
                                                        String title =
                                                            feedarticle!
                                                                    .title ??
                                                                "No title";
                                                        String desc = feedarticle!
                                                                .description ??
                                                            "";

                                                        String id =
                                                            feedarticle!.id ??
                                                                "";

                                                        String trimdesc =
                                                            title.trim();
                                                        if (trimdesc.length >
                                                            50) {
                                                          trimdesc = trimdesc
                                                                  .substring(
                                                                      0, 50) +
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
                                                            const EdgeInsets
                                                                .all(7),
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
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
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10.0),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                            child: Column(
                                                          children: [
                                                            SvgPicture.asset(
                                                              AppImage
                                                                  .icfeedviews,
                                                              color: IconColor,
                                                            ),
                                                            SizedBox(width: 3),
                                                            Text(
                                                              "${widget.feeddata.viewCount.toString()}",
                                                              style: GoogleFonts
                                                                  .poppins(
                                                                fontSize: 10,
                                                                color:
                                                                    IconColor,
                                                              ),
                                                            ),
                                                          ],
                                                        )),
                                                        VerticalDivider(),
                                                        Expanded(
                                                          child:
                                                              ValueListenableBuilder(
                                                            valueListenable:
                                                                likebox
                                                                    .listenable(
                                                                        keys: [
                                                                  feedarticle!
                                                                      .id
                                                                ]),
                                                            builder: (context,
                                                                Box box, _) {
                                                              final reaction =
                                                                  box.get(
                                                                      feedarticle!
                                                                          .id);

                                                              final isLiked =
                                                                  reaction ==
                                                                      "like";
                                                              final isDisliked =
                                                                  reaction ==
                                                                      "dislike";

                                                              return Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  FeedlikeSvg(
                                                                    assetPath:
                                                                        AppImage
                                                                            .icfeedlikes,
                                                                    isliked:
                                                                        isLiked,
                                                                    size: 25,
                                                                    fontsize:
                                                                        12,
                                                                    tilte: widget
                                                                        .listdata![
                                                                            widget.index!]
                                                                        .likesCount!,
                                                                    // widget
                                                                    //     .feeddata
                                                                    //     .likesCount
                                                                    //     .toString(),
                                                                    // tilte: likecount.toString(),
                                                                    isposter:
                                                                        false,
                                                                    onLiked:
                                                                        () async {
                                                                      await handlelikReaction(
                                                                        box:
                                                                            likebox,
                                                                        postId: widget
                                                                            .feeddata
                                                                            .id!,
                                                                        newReaction:
                                                                            "like",
                                                                        context:
                                                                            context,
                                                                      );

                                                                      final current = box.get(widget
                                                                          .feeddata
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
                                                                openComments(
                                                                    context,
                                                                    feedarticle!
                                                                        .id!);
                                                              }
                                                            },
                                                            child: Column(
                                                              children: [
                                                                SvgPicture.asset(
                                                                    AppImage
                                                                        .ic_svgcommenticon,
                                                                    color:
                                                                        IconColor,
                                                                    height: 25),
                                                                const SizedBox(
                                                                  width: 5,
                                                                ),
                                                                Container(
                                                                    // height: 40,
                                                                    alignment:
                                                                        Alignment
                                                                            .bottomCenter,
                                                                    child:
                                                                        RollingNumber(
                                                                      value: int
                                                                          .parse(
                                                                        widget
                                                                            .listdata![widget.index!]
                                                                            .commentCount!,
                                                                      ),
                                                                      style: GoogleFonts.poppins(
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
                                                            child:
                                                                GestureDetector(
                                                          onTap: () async {
                                                            String slug =
                                                                "${feedarticle!.blogUrl}" ??
                                                                    '';
                                                            String title =
                                                                feedarticle!
                                                                        .title ??
                                                                    'No title';
                                                            String id =
                                                                feedarticle!
                                                                        .id ??
                                                                    "";
                                                            String desc =
                                                                feedarticle!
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
                                                            if (trimdesc
                                                                    .length >
                                                                50) {
                                                              trimdesc = trimdesc
                                                                      .substring(
                                                                          0,
                                                                          50) +
                                                                  "... " +
                                                                  "\n மேலும் படிக்க💁💁 \n *👉Click the Link*";
                                                            }
                                                            apisharecountadd(
                                                                feedarticle!
                                                                    .id!);

                                                            if (imageUrl !=
                                                                    null &&
                                                                imageUrl
                                                                    .isNotEmpty) {
                                                              try {
                                                                // download image and save locally
                                                                final response =
                                                                    await http.get(
                                                                        Uri.parse(
                                                                            imageUrl));
                                                                final bytes =
                                                                    response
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
                                                                  [
                                                                    XFile(file
                                                                        .path)
                                                                  ],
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
                                                                AppImage
                                                                    .icfeedshare,
                                                                color:
                                                                    IconColor,
                                                              ),
                                                              SizedBox(
                                                                  width: 3),
                                                              Text(
                                                                "Share",
                                                                style:
                                                                    GoogleFonts
                                                                        .poppins(
                                                                  fontSize: 10,
                                                                  color:
                                                                      IconColor,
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
                                                      p.relatedarticles.length -
                                                          1;
                                                  return Column(
                                                    children: [
                                                      GestureDetector(
                                                          onTap: () {
                                                            resetrelateditem(
                                                                item);
                                                          },
                                                          child:
                                                              _ArticleRowCard(
                                                            post: item,
                                                          )),
                                                      if (!isLast)
                                                        SizedBox(
                                                          height: 20,
                                                          child: Divider(
                                                            color:
                                                                highlihtColor,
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
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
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
