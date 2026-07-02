import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitlistpost.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';
import 'package:makkalcalendar/views/lookit/youtube/Shortsscreen.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubeplayer.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class Lookitsubcategory extends StatefulWidget {
  final String categoryid;
  final String categoryname;
  final CategoryjsonModel object;

  const Lookitsubcategory(
      {Key? key,
      required this.categoryid,
      required this.categoryname,
      required this.object})
      : super(key: key);

  @override
  _LookitsubcategoryState createState() => _LookitsubcategoryState();
}

class _LookitsubcategoryState extends State<Lookitsubcategory> {
  bool isLoading = false;
  List<CategoryjsonModel> offlinejsoncateegoryList = [];
  List<Bannersliders> outerStyleImages = [];
  late CarouselController outerCarouselController;
  List<ResPost> listastrovideos = [];
  List<ResPost> listastroshorts = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadOfflineCommonInfo();
    outerCarouselController = CarouselController();

    // print(widget.categoryid);
    getAccessvideos();
    getAccesssshorts();
    getAccesssrasipalan();
  }

  Future<void> getAccesssrasipalan() async {
    setState(() => isLoading = true);
    // debugPrint("getAccesssrasipalan triggered");

    try {
      final result =
          await APIServices().getAccesscategorybanner(widget.categoryid);
      print(result.banner);

      setState(() {
        outerStyleImages = result.banner ?? [];
      });
    } catch (e, stack) {
      debugPrint("📌 Error: $e");
      debugPrint("📌 StackTrace: $stack");

      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> loadOfflineCommonInfo() async {
    setState(() {
      isLoading = true;
    });

    final String response =
        await rootBundle.loadString('assets/data/categoryjson.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> horoAttributesJson = data[widget.categoryid];
    // final List<dynamic> horoAttributesInfoJson = data['horoAttributesInfo'];

    setState(() {
      offlinejsoncateegoryList = horoAttributesJson
          .map((json) => CategoryjsonModel.fromJson(json))
          .toList();
      // print(offlinejsoncateegoryList.length);
      // print(offlinejsoncateegoryList[0].image);
      isLoading = false;
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  getAccessvideos() async {
    print("function ");

    final response =
        await APIServices().getAccesscategorybyvideosbyid(widget.categoryid);
    if (!mounted) return;
    setState(() {
      listastrovideos = response.data;
    });

    // print("listastrovideos length: ${listastrovideos.length}");
  }

  getAccesssshorts() async {
    print("function triggered");

    final response =
        await APIServices().getAccesscategorybyshortsbyid(widget.categoryid);
    if (!mounted) return;
    setState(() {
      listastroshorts = response.data;
    });
    // print("listastroshorts length: ${listastroshorts.length}");
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            backgroundColor: Colors.white,
            title: Text(
              widget.categoryname,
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
            )),
        body: SingleChildScrollView(
            child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              outerStyleImages.isEmpty
                  ? Shimmer.fromColors(
                      highlightColor: Colors.white,
                      baseColor: Colors.grey.shade400,
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(10)),
                            width: double.infinity,
                            height: 60,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              double size = 8;
                              Color color = Colors.grey.shade400;
                              return AnimatedContainer(
                                width: size,
                                height: 8,
                                margin: EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(40),
                                ),
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.ease,
                              );
                            }),
                          ),
                        ],
                      ))
                  : OuterBannercategorySlider(
                      outerStyleImages: outerStyleImages,
                      outerCarouselController: outerCarouselController,
                      radio: 3,
                      okCallBack: (Context) => null,
                    ),
              const SizedBox(height: 10),
              Container(
                // padding: EdgeInsets.only(top: 10),
                child: Wrap(
                    children:
                        List.generate(offlinejsoncateegoryList.length, (index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 300 + index * 100),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: value,
                          // offset: Offset(0, (1 - value) * 20),
                          child: GestureDetector(
                            onTap: () {
                              final List<CategoryjsonModel> allcategory = [];
                              allcategory.add(widget.object);
                              allcategory.addAll(offlinejsoncateegoryList);
                              navigatePush(
                                context,
                                Lookitlistpost(
                                  maincategory: widget.categoryname,
                                  categoryid: "",
                                  listcategory: allcategory,
                                ),
                              );
                            },
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: buildGridViewLayout(
                        context, offlinejsoncateegoryList[index], screenWidth),
                  );
                })),
              ),
              SizedBox(
                height: 10,
              ),
              if (listastrovideos != null &&
                  listastrovideos.length >= 1 &&
                  listastrovideos.isNotEmpty) ...[
                formattopvideos1(
                  context,
                  screenWidth,
                  listastrovideos,
                  "${widget.categoryname} Videos",
                ),
              ],
              if (listastroshorts != null &&
                  listastroshorts.isNotEmpty &&
                  listastroshorts.length >= 1) ...[
                formattopshorts1(
                  context,
                  screenWidth,
                  listastroshorts,
                  "${widget.categoryname} Shorts",
                ),
              ],
            ],
          ),
        )));
  }

  Widget formattopvideos1(BuildContext context, double screenWidth,
      List<ResPost> listyoutube, String title) {
    return Container(
      // margin: const EdgeInsets.symmetric(vertical: 5.0),
      // padding: const EdgeInsets.symmetric(vertical: 5.0),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(8.0),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.2),
        //     spreadRadius: 2,
        //     blurRadius: 5,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: formatoptitle(
              context: context,
              title: title,
              subtitle: "",
              callback: () {
                // navigatePush(context, Youtubevideos());
              },
            ),
          ),
          const SizedBox(height: 10),

          // ✅ GridView for videos
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listyoutube.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              final item = listyoutube[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => FullWidthYoutubePlayer(
                              youtubeUrl: item.youtubeUrl!,
                            )

                        // youtubevideoplayer(
                        //   videoUrlOrId: item.youtubeUrl!,
                        //   title: item.title!,
                        // ),
                        ),
                  );
                },
                child: formatvideocategory(
                  item.appThumbnail!,
                  item.title!,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget formattopshorts1(BuildContext context, double screenWidth,
      List<ResPost> listyoutube, String title) {
    return Container(
      // margin: const EdgeInsets.symmetric(vertical: 5.0),
      // padding: const EdgeInsets.symmetric(vertical: 5.0),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(8.0),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.2),
        //     spreadRadius: 2,
        //     blurRadius: 5,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: formatoptitle(
              context: context,
              title: title,
              subtitle: "",
              callback: () {
                // navigatePush(context, Youtubevideos());
              },
            ),
          ),
          const SizedBox(height: 10),

          // ✅ GridView for videos
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listyoutube.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              final item = listyoutube[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => YoutubeShortsScreen(
                              shortsUrl: item.youtubeUrl!,
                            )

                        // youtubevideoplayer(
                        //   videoUrlOrId: item.youtubeUrl!,
                        //   title: item.title!,
                        // ),
                        ),
                  );
                },
                child: formatvideocategory(
                  item.appThumbnail!,
                  item.title!,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  formatvideocategory(String imgpath, String title) {
    return Container(
      padding: EdgeInsets.all(3.0),
      // width: screenWidth / len,
      child: Stack(
        children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: imgpath,
                fit: BoxFit.cover,
                width: double.infinity,
                // height: 140,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    color: Colors.white,
                    width: double.infinity,
                    height: 140,
                  ),
                ),
                errorWidget: (context, url, error) => Image.asset(
                  'assets/default_image.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  // height: 140,
                ),
              )),
          Align(
            alignment: Alignment.center,
            child: Image.asset(
              AppImage.lookitvvideoicon,
              height: 30,
              width: 30,
            ),
          )
        ],
      ),
    );
  }
}

buildGridViewLayout(
    BuildContext context, CategoryjsonModel subMenu, double screenWidth) {
  return formatcategorystatic(
      subMenu.image, subMenu.title, 4, screenWidth, 4.3);
}

formatcategorystatic(String imgpath, String title, double fontsize,
    double screenWidth, double len) {
  return Container(
    // color: AppColor.appbartitlecolor,
    width: screenWidth / len,
    // height: 60,
    // margin: EdgeInsets.symmetric(horizontal: 5.0),
    child: Container(
      padding: EdgeInsets.all(5.0),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
                color: Color(0xFFF6F6F6),
                border: Border.all(
                    width: 1, color: AppColor.colorBlack.withOpacity(0.1)),
                shape: BoxShape.circle),
            padding: EdgeInsets.all(8),
            child: Center(
              child: Image.asset(
                imgpath,
                // height: 30,
                // width: 30,
              ),
            ),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack.withOpacity(0.6),
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

class Categorybanner {
  final bool status;
  final List<Bannersliders> banner;

  Categorybanner({
    required this.status,
    required this.banner,
  });

  factory Categorybanner.fromJson(Map<String, dynamic> json) {
    return Categorybanner(
      status: json['status'] == true,
      banner: (json['data'] as List)
          .map((e) => Bannersliders.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {"status": status, "data": banner};
}

class Bannersliders {
  final int id;
  final String bannerUrl;
  final String urlLink;

  Bannersliders({
    required this.id,
    required this.bannerUrl,
    required this.urlLink,
  });

  factory Bannersliders.fromJson(Map<String, dynamic> json) {
    return Bannersliders(
      id: json['id'],
      bannerUrl: json['banner_url'],
      urlLink: json['url_link'],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "banner_url": bannerUrl,
        "url_link": urlLink,
      };
}
