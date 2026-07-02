import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_tts/flutter_tts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/Kuduthal/video/Videoloadingscree.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubeplayer.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class Youtubevideos extends StatefulWidget {
  const Youtubevideos({Key? key}) : super(key: key);

  @override
  _YoutubevideosState createState() => _YoutubevideosState();
}

class _YoutubevideosState extends State<Youtubevideos> {
  // late FlutterTts flutterTts;

  // Future<void> speak(String text) async {
  //   await flutterTts
  //       .setLanguage("ta-IN"); // Use "en-US" for English, "ta-IN" for Tamil
  //   await flutterTts.setPitch(1.0);
  //   await flutterTts.speak(text);
  // }
  late CarouselController outerCarouselController;

  bool isLoading = false;

  // List<Menu> listMenus = [];
  List<ResPost> listinformation = [];
  List<ResPost> listhealthtips = [];
  List<ResPost> listwomens = [];
  List<ResPost> listeducation = [];
  List<ResPost> listtechtips = [];
  List<ResPost> listlaws = [];
  List<ResPost> listentertaiment = [];
  List<ResPost> listhowtoapply = [];
  List<ResPost> listsuccesstory = [];
  List<ResPost> listmotivation = [];
  List<ResPost> listyoutubelist = [];
  List<ResPost> liststoryspot = [];
  List<ResPost> listchatgpt = [];
  List<ResPost> listsports = [];

  @override
  void initState() {
    outerCarouselController = CarouselController();
    super.initState();
    // formatMenuList();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      fetchDatabyarticle();
      // getAccesssrasipalan();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  fetchDatabyarticle() async {
    setState(() {
      isLoading = true;
    });

    print("function triggered");
    listinformation.clear();
    listwomens.clear();
    listhealthtips.clear();
    listeducation.clear();
    listtechtips.clear();
    listlaws.clear();
    listhowtoapply.clear();
    listsuccesstory.clear();
    listmotivation.clear();
    liststoryspot.clear();
    listchatgpt.clear();

    try {
      final response = await APIServices().getAccesstopvideos();
      final decodedData = response.trendingVideo;

      print("respose coming2");
      listinformation.addAll(decodedData["157"] ?? []);
      listhealthtips.addAll(decodedData["158"] ?? []);
      listwomens.addAll(decodedData["160"] ?? []);
      listeducation.addAll(decodedData["172"] ?? []);
      listtechtips.addAll(decodedData["178"] ?? []);
      listlaws.addAll(decodedData["185"] ?? []);
      liststoryspot.addAll(decodedData["190"] ?? []);
      listhowtoapply.addAll(decodedData["195"] ?? []);
      listchatgpt.addAll(decodedData["210"] ?? []);
      listsports.addAll(decodedData["214"] ?? []);
      listsuccesstory.addAll(decodedData["200"] ?? []);

      setState(() {
        setState(() {
          isLoading = false;
          ;
        });
      });
    } catch (e, stackTrace) {
      if (!mounted) return;
      print("Error fetching data: $e");
      print(stackTrace);
    }
    // }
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
          "Videos",
          style: GoogleFonts.anekTamil(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: AppColor.colorBlack),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: isLoading
            ? Column(
                children: [
                  formatloading(),
                  SizedBox(height: screenHeight * 0.02),
                  formatloading(),
                  SizedBox(height: screenHeight * 0.02),
                  formatloading(),
                  SizedBox(height: screenHeight * 0.02),
                  formatloading(),
                  SizedBox(height: screenHeight * 0.02),
                  formatloading(),
                ],
              )
            : Column(
                children: [
                  // if (listyoutubelist != null &&
                  //     // listyoutubelist.length >= 3 &&
                  //     listyoutubelist.isNotEmpty) ...[
                  //   formattopvideos1(
                  //     context,
                  //     screenWidth,
                  //     listyoutubelist,
                  //     "Top videos",
                  //   ),
                  // ],
                  if (listinformation != null && listinformation.isNotEmpty
                      // &&
                      // listinformation.length >= 3
                      ) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listinformation,
                      "Information",
                    ),
                  ],
                  if (listhealthtips != null && listhealthtips.isNotEmpty
                      // && listhealthtips.length >= 3
                      ) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listhealthtips,
                      "Health tips",
                    ),
                  ],
                  if (listwomens != null && listwomens.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listwomens,
                      "Women's choice",
                    ),
                  ],
                  if (listeducation != null && listeducation.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listeducation,
                      "Education",
                    ),
                  ],
                  if (listtechtips != null && listtechtips.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listtechtips,
                      "Tech tips",
                    ),
                  ],
                  if (listlaws != null && listlaws.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listlaws,
                      "Laws",
                    ),
                  ],
                  if (listentertaiment != null &&
                      listentertaiment.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listentertaiment,
                      "Entertainment",
                    ),
                  ],
                  if (listhowtoapply != null && listhowtoapply.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listhowtoapply,
                      "How to apply",
                    ),
                  ],
                  if (listsuccesstory != null &&
                      listsuccesstory.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      listsuccesstory,
                      "Success stories",
                    ),
                  ],
                  if (liststoryspot != null && liststoryspot.isNotEmpty) ...[
                    formattopvideos1(
                      context,
                      screenWidth,
                      liststoryspot,
                      "Story Spot",
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

Widget formattopvideos1(BuildContext context, double screenWidth,
    List<ResPost> listyoutube, String title) {
  // final isTablet = MediaQuery.of(context).size.width > 600;
  // final crossAxisCount = isTablet ? 3 : 2; // tablet shows 3 per row, mobile 2

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 5.0),
    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
                          )),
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
    child: ClipRRect(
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
  );
}

//

Widget formattopvideos(
  BuildContext context,
  double screenWidth,
  List<ResPost> listyoutube,
  String title,
  // Function speak,
) {
  return Container(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          children: List.generate(
            listyoutube.length.clamp(0, 6),
            (index) {
              final item = listyoutube[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 300 + index * 100),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: value,
                      // offset: Offset(0, (1 - value) * 20),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArticleSwipePage(
                                articles: listyoutube,
                                initialIndex: index,
                                categoryname: listyoutube[index].category.name!,
                              ),
                            ),
                          );
                          // Uri strURL = Uri.parse(
                          //     listyoutube[index].youtubeUrl.toString());
                          // launchURL(strURL);
                        },
                        child: child,
                      ),
                    ),
                  );
                },
                child: buildGridvideo(item, screenWidth),
              );
            },
          ),
        ),
      ],
    ),
  );
}

buildGridvideo(ResPost subMenu, double screenWidth) {
  return formatvideocategory(
    subMenu.appThumbnail!,
    subMenu.title!,
  );
}

formatvideocategory2(String imgpath, String title) {
  return Container(
    padding: EdgeInsets.all(3.0),
    // width: screenWidth / len,
    child: ClipRRect(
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
  );
}

Widget formatloading() {
  return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              return Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 100,
                  height: 130,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 16,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 12,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              return Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 100,
                  height: 130,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 16,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 12,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ));
}

// Widget formatvideocategory(double screenWidth, String imgpath, String title) {
//   return Container(
//     width: screenWidth / 3.5,
//     height: 140,
//     margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(10),
//     ),
//     clipBehavior: Clip.hardEdge,
//     child: Image.network(
//       imgpath,
//       fit: BoxFit.cover,
//       loadingBuilder: (BuildContext context, Widget child,
//           ImageChunkEvent? loadingProgress) {
//         if (loadingProgress == null) {
//           return child;
//         } else {
//           return Shimmer.fromColors(
//             baseColor: Colors.grey.shade300,
//             highlightColor: Colors.grey.shade100,
//             child: Container(
//               color: Colors.white,
//               width: double.infinity,
//               height: 140,
//             ),
//           );
//         }
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/default_image.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: 140,
//         );
//       },
//     ),
//   );
// }

// class YouTubevideos {
//   final int id;
//   final String notificationType;
//   final String seoSlug;
//   final String notificationTitle;
//   final String notificationContent;
//   final String notifyDate;
//   final String category;
//   final String fullImagePath;
//   final String youtubeLink;

//   YouTubevideos({
//     required this.id,
//     required this.notificationType,
//     required this.seoSlug,
//     required this.notificationTitle,
//     required this.notificationContent,
//     required this.notifyDate,
//     required this.category,
//     required this.fullImagePath,
//     required this.youtubeLink,
//   });

//   factory YouTubevideos.fromJson(Map<String, dynamic> json) {
//     return YouTubevideos(
//       id: json['id'],
//       notificationType: json['notification_type'],
//       seoSlug: json['seo_slug'],
//       notificationTitle: json['notification_title'],
//       notificationContent: json['notification_content'],
//       notifyDate: json['notify_date'],
//       category: json['category'],
//       fullImagePath: json['FullImagePath'],
//       youtubeLink: json['youtubelink'],
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'notification_type': notificationType,
//       'seo_slug': seoSlug,
//       'notification_title': notificationTitle,
//       'notification_content': notificationContent,
//       'notify_date': notifyDate,
//       'category': category,
//       'FullImagePath': fullImagePath,
//       'youtubelink': youtubeLink,
//     };
//   }
// }
