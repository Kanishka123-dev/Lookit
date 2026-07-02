import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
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
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/news/ResultComments.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/onboard/LoginScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Explore/Postviewpage.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:makkalcalendar/views/lookit/share/commentbutton.dart';
import 'package:makkalcalendar/views/lookit/share/likebutton.dart';
import 'package:makkalcalendar/views/lookit/PosterViewpage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

class Lookitlistpost extends StatefulWidget {
  final String categoryid;
  final String maincategory;
  final List<CategoryjsonModel> listcategory;

  const Lookitlistpost(
      {Key? key,
      required this.categoryid,
      required this.maincategory,
      required this.listcategory})
      : super(key: key);

  @override
  _LookitlistpostState createState() => _LookitlistpostState();
}

class _LookitlistpostState extends State<Lookitlistpost>
    with SingleTickerProviderStateMixin {
  List<CategoryjsonModel> alltabs = [];
  TabController? _tabController;

  // keep a key per tab so parent can call methods on child states
  List<GlobalKey<_LookitlistState>> _tabKeys = [];

  @override
  void initState() {
    super.initState();
    alltabs = List.from(widget.listcategory);
    _createKeys();
    _createController(initialIndex: 0);
  }

  void _createKeys() {
    _tabKeys = List.generate(
      alltabs.length,
      (_) => GlobalKey<_LookitlistState>(),
    );
  }

  void _createController({int initialIndex = 0}) {
    // cleanup old controller
    _tabController?.removeListener(_onTabChanged);
    _tabController?.dispose();

    if (alltabs.isEmpty) {
      _tabController = null;
      return;
    }

    final safeIndex = (initialIndex < alltabs.length) ? initialIndex : 0;
    _tabController = TabController(
      length: alltabs.length,
      vsync: this,
      initialIndex: safeIndex,
    );
    _tabController!.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!mounted || _tabController == null) return;
    if (_tabController!.indexIsChanging) return;
    final visibleIndex = _tabController!.index;
    if (visibleIndex >= 0 && visibleIndex < _tabKeys.length) {
      final key = _tabKeys[visibleIndex];
      key.currentState?.refresh(force: true);
    }
    setState(() {}); // ensure visuals update when index finishes changing
  }

  @override
  void didUpdateWidget(covariant Lookitlistpost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listcategory != widget.listcategory) {
      setState(() {
        alltabs = List.from(widget.listcategory);
        _createKeys();
        _createController(initialIndex: 0);
      });
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.maincategory,
          style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w500),
        ),
        leading: IconButton(
          onPressed: () {
            navigatePop(context);
          },
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
        ),
        bottom: alltabs.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(30),
                child: AnimatedBuilder(
                  // use animation when available so we can track fractional value during swipe
                  animation: _tabController?.animation ??
                      const AlwaysStoppedAnimation(0.0),
                  builder: (context, child) {
                    // if controller is null (edge case) return empty
                    if (_tabController == null) return const SizedBox.shrink();

                    final animValue = _tabController!.animation?.value ??
                        _tabController!.index.toDouble();

                    return TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.black,
                      padding: EdgeInsets.zero,
                      labelPadding: EdgeInsets.zero,
                      tabAlignment: TabAlignment.start,
                      indicator: const BoxDecoration(color: Colors.transparent),
                      tabs: List.generate(alltabs.length, (index) {
                        final t = alltabs[index];

                        final bool isSelected = animValue.round() == index;

                        return Tab(
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 50,
                            ),
                            margin: EdgeInsets.symmetric(horizontal: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 8),
                            decoration: isSelected
                                ? BoxDecoration(
                                    color: AppColor.colorPrimary
                                        .withOpacity(0.2), // active background
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColor.colorPrimary),
                                    // boxShadow: [
                                    //   BoxShadow(
                                    //     color: Colors.black26,
                                    //     blurRadius: 6,
                                    //     offset: Offset(0, 2),
                                    //   ),
                                    // ],
                                  )
                                : BoxDecoration(
                                    color: AppColor.colorBlack.withOpacity(
                                        0.05), // subtle fill or transparent
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      width: 1,
                                      color:
                                          AppColor.colorBlack.withOpacity(0.2),
                                    ),
                                  ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // If your asset supports tinting you can pass 'color'
                                // If not, keep it as-is.
                                index == 0
                                    ? SizedBox()
                                    : Image.asset(
                                        t.image,
                                        height: 20,
                                        width: 20,
                                        // color: isSelected ? Colors.white : AppColor.colorBlack.withOpacity(0.8),
                                        // Uncomment color if your asset is a single-color mask that supports tinting.
                                      ),
                                const SizedBox(width: 3),
                                Text(
                                  index == 0 ? "ALL" : t.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isSelected
                                        ? AppColor.colorPrimary
                                        : AppColor.colorBlack.withOpacity(0.8),
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
      ),
      body: alltabs.isEmpty
          ? Center(child: Text("No categories"))
          : TabBarView(
              controller: _tabController,
              children: List.generate(alltabs.length, (i) {
                final t = alltabs[i];
                return Lookitlist(
                  key: _tabKeys[i],
                  categoryname: t.id,
                );
              }),
            ),
    );
  }
}

class Lookitlist extends StatefulWidget {
  final String categoryname;
  const Lookitlist({Key? key, required this.categoryname}) : super(key: key);

  @override
  _LookitlistState createState() => _LookitlistState();
}

class _LookitlistState extends State<Lookitlist>
    with AutomaticKeepAliveClientMixin<Lookitlist> {
  final ScrollController _scrollController = ScrollController();
  List<ResPost> listeducation = [];
  late String id;
  int currentPage = 1;
  final int perpage = 5;
  bool isLoading = false;
  bool ismainloaing = false;
  bool hasMore = true;
  bool _didInitialFetch = false;

  @override
  void initState() {
    super.initState();
    id = widget.categoryname;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_didInitialFetch) {
        _didInitialFetch = true;
        _fetchNotifications();
      }
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        currentPage++;
        _fetcmorehNotifications();
      }
    });
  }

  // Public method parent can call
  Future<void> refresh({bool force = false}) async {
    // If already loaded and not forced, skip
    if (!force && listeducation.isNotEmpty) return;

    setState(() {
      listeducation.clear();
      currentPage = 1;
      hasMore = true;
      isLoading = false;
    });

    // ensure context is ready for showDialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchNotifications();
    });
  }

  Future<void> _fetchNotifications() async {
    setState(() => isLoading = true);
    const String apiUrl = 'https://tnreaders.in/api/user/getPostsByID?';
    final uriString = '${apiUrl}id=${id}&page=$currentPage&perpage=$perpage';
    try {
      final response = await http.get(Uri.parse(uriString));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['posts'] ?? [];
        setState(() {
          if (newItems.isNotEmpty) {
            listeducation.addAll(
                newItems.map((item) => ResPost.fromJson(item)).toList());
          } else {
            hasMore = false;
          }
        });
      } else {
        // handle error
        debugPrint('Fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _fetcmorehNotifications() async {
    setState(() => ismainloaing = true);
    const String apiUrl = 'https://tnreaders.in/api/user/getPostsByID?';
    final uriString = '${apiUrl}id=${id}&page=$currentPage&perpage=$perpage';
    try {
      final response = await http.get(Uri.parse(uriString));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> newItems = jsonData['posts'] ?? [];
        setState(() {
          if (newItems.isNotEmpty) {
            listeducation.addAll(
                newItems.map((item) => ResPost.fromJson(item)).toList());
          } else {
            hasMore = false;
          }
          ismainloaing = false;
        });
      } else {
        // handle error
        debugPrint('Fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return isLoading
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [fullScreenpageLoader()],
          )
        : (listeducation.isEmpty)
            ? Center(
                child: Text("No Articles"),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      key: PageStorageKey("scroll-${widget.categoryname}"),
                      controller: _scrollController,
                      itemCount: listeducation.length + (isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        // if (index == listeducation.length) {
                        //   return Expanded(child: fullScreenpageLoader());
                        // }
                        final item = listeducation[index];
                        return InkWell(
                          onTap: () {
                            navigatePush(
                                context,
                                Postviewpage(
                                  articles: listeducation,
                                  initialIndex: index,
                                  categoryname: item.category.name!,
                                ));
                          },
                          child: Samplepage(
                            articles: item,
                            postId: item.id.toString(),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => SizedBox(
                        height: 5,
                        child: Divider(
                          height: 1,
                          color: AppColor.colorBlack.withOpacity(0.2),
                        ),
                      ),
                    ),
                  ),
                  if (ismainloaing)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                ],
              );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

class Samplepage extends StatefulWidget {
  final ResPost articles;
  final String postId;

  const Samplepage({Key? key, required this.articles, required this.postId})
      : super(key: key);

  @override
  _SamplepageState createState() => _SamplepageState();
}

class _SamplepageState extends State<Samplepage> {
  final _commentformkey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  bool userLike = false;
  bool userdislike = false;
  bool isLoading = false;
  ResPost? _postDetails;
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
    setState(() => isLoading = true);

    _postDetails = widget.articles;
    likecount = int.tryParse(widget.articles!.likesCount!) ?? 0;
    dislikecount = int.tryParse(widget.articles!.dislikeCount!) ?? 0;
    commentcount = int.tryParse(widget.articles!.commentCount!) ?? 0;
    sharecount = int.tryParse(widget.articles!.shareCount!) ?? 0;
    viewscount = int.tryParse(widget.articles!.viewsCount!) ?? 0;
    await handleView(widget.postId);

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

  Future<void> handleReaction({
    required Box box,
    required String postId,
    required String newReaction, // "like" or "dislike"
    required BuildContext context,
  }) async {
    final currentReaction = box.get(postId);

    if (currentReaction == null) {
      // First time reaction
      await box.put(postId, newReaction);

      apiLikeNewsnew(context, postId, newReaction, "");
    } else if (currentReaction == newReaction) {
      // Remove same reaction
      await box.delete(postId);
      apiLikeNewsnew(context, postId, "", newReaction);
    } else if (currentReaction != "like") {
      // Switching reaction
      await box.put(postId, newReaction);
      apiLikeNewsnew(context, postId, newReaction, currentReaction);
    } else if (currentReaction != "dislike") {
      // Switching reaction
      await box.put(postId, newReaction);

      apiLikeNewsnew(context, postId, newReaction, currentReaction);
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
          // _isLoading = false;
        });
      } else {
        // setState(() => _isLoading = false);

        print('Failed to load post: ${response.statusCode}');
      }
    } catch (e) {
      // setState(() => _isLoading = false);
      print('Error fetching post: $e');
    }
  }

  // Avatar list (can be network images or local assets)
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

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('articlereaction');
    final loginbox = Hive.box('appBox');
    final bool loggedin = loginbox.get('isloggedin');
    return isLoading
        ? formatcarosoulloading()
        : _postDetails == null
            ? formatcarosoulloading()
            : Container(
                color: Colors.white,
                margin: EdgeInsets.symmetric(vertical: 5.0),
                // padding: EdgeInsets.symmetric(horizontal: 15.0),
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
                                  _postDetails!.user_name!,
                                  style: GoogleFonts.poppins(
                                      fontSize: 10, color: AppColor.colorBlack),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  shortTimeAgoNoTilde(_postDetails!.createdAt!),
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
                                // Container(
                                //   padding: EdgeInsets.symmetric(
                                //       horizontal: 8.0, vertical: 3.0),
                                //   decoration: BoxDecoration(
                                //       borderRadius: BorderRadius.circular(10),
                                //       color: AppColor.colorPrimary
                                //           .withOpacity(0.1)),
                                //   child: Text(
                                //     _postDetails!.category.name!,
                                //     style: GoogleFonts.poppins(
                                //         fontSize: 10,
                                //         color: AppColor.colorPrimary),
                                //   ),
                                // ),
                                Flexible(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8.0, vertical: 3.0),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: AppColor.colorPrimary
                                            .withOpacity(0.1)),
                                    child: Text(
                                      _postDetails!.category.name!,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppColor.colorPrimary),
                                    ),
                                  ),
                                ),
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
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 1.0),
                      child: AspectRatio(
                        aspectRatio: 16 / 9, // YouTube thumbnail ratio
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8), // optional
                          child: _postDetails?.webThumbnail != null &&
                                  _postDetails!.webThumbnail!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: _postDetails!.webThumbnail!,
                                  fit: BoxFit.cover, // 🔥 fills like YouTube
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
                      height: 5,
                    ),
                    Container(
                      decoration: BoxDecoration(),
                      width: double.infinity,
                      child: Text(
                        _postDetails!.title!,
                        textAlign: TextAlign.start,
                        style: GoogleFonts.anekTamil(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      _postDetails!.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.anekTamil(
                        color: AppColor.colorBlack,
                        fontSize: 14,
                      ),
                    ),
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                            color: AppColor.colorbordercolor),
                                      ),

                                      LikeJumpSvg(
                                        assetPath: AppImage.ic_svgdislikeHeart,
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
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
                            child: InkWell(
                              onTap: () {
                                if (!loggedin) {
                                  showLoginBottomSheet();
                                  // showLockedAnimatedBottomPopup(context);
                                } else {
                                  openComments(context, _postDetails!.id!);
                                }
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(AppImage.ic_svgcommenticon,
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
                                      )
                                      // Text(
                                      // formatNumber(commentcount),
                                      //   style: GoogleFonts.poppins(
                                      //       fontSize: 10,
                                      //       fontWeight: FontWeight.w500,
                                      //       color: AppColor.colorAppHint))
                                      // )
                                      )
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
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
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
                                    formatCount(sharecount),
                                    style: GoogleFonts.poppins(
                                        // fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                        color: AppColor.colorAppHint)),
                              ],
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
                                    color:
                                        AppColor.colorBlack.withOpacity(0.2))),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppImage.lookitwticon,
                                  height: 23,
                                ),
                                Container(
                                  margin: EdgeInsets.symmetric(horizontal: 5),
                                  height: 26,
                                  width: 1,
                                  color: AppColor.colorBlack.withOpacity(0.1),
                                ),
                                Image.asset(
                                  AppImage.lookitfbicon,
                                  height: 23,
                                ),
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
              );
  }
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
