import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
// import 'package:flutter_tts/flutter_tts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/ResultCategories.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Astromainscreen.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';
import 'package:makkalcalendar/views/lookit/Updates/Updatescreen.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';
import 'package:path/path.dart';
import 'package:shimmer/shimmer.dart';

class Informationsection extends StatefulWidget {
  final String object;
  final String categoryId;

  const Informationsection({
    Key? key,
    required this.object,
    required this.categoryId,
  }) : super(key: key);

  @override
  _InformationsectionState createState() => _InformationsectionState();
}

class _InformationsectionState extends State<Informationsection> {
  String categoryId = "";
  String categoryname = "";
  late CarouselController outerCarouselController;
  int outerCurrentPage = 0;
  bool isloading = false;
  bool isAPILoading = false;
  List<Menu> listMenus = [];
  List<ResPost> listastrovideos = [];
  List<ResPost> listastroshorts = [];

  List<ResContentSubCategory> listCategories = [];
  List<ResPost> listvideos = [];
  // List<YouTubevideos> listgovtvideos = [];
  // List<YouTubevideos> listbeautyvideos = [];
  List<Menu> listtipscategory = [
    Menu(
        title: "Mobile\nTips&Tricks",
        image: "assets/images/lookithome/mobiletips.png",
        object: "Mobile Tricks"),
    Menu(
        title: "Payment\nsecrets",
        image: "assets/images/lookithome/paymentssecrets.png",
        object: "Payment Apps Info"),
    Menu(
        title: "SocialMedia\nsecrets",
        image: "assets/images/lookithome/socialsecrets.png",
        object: "Social Media Settings"),
    Menu(
        title: "Smartphone\nTips",
        image: "assets/images/lookithome/smartphone.png",
        object: "Smart Phone"),
    Menu(
        title: "Gadget\ninformation",
        image: "assets/images/lookithome/gadegtssecrets.png",
        object: "Gadgets Info"),
  ];
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  int selectedTabIndex = 0;
  List<BannerItem> outerStyleImages = [];

  @override
  void initState() {
    outerCarouselController = CarouselController();

    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      setState(() {
        categoryId = widget.categoryId;
        categoryname = widget.object;
      });
      eventfuction();
    });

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

  eventfuction() {
    apiAccessCalendarCategoryList();
    // getAccesssrasipalan();
    getAccessvideos();
    getAccesssshorts();
    print("object ${widget.object}");
  }

  apiAccessCalendarCategoryList() {
    setState(() {
      isAPILoading = true;
    });
    // showProgress(context);
    APIServices().getAccessCalendarsubCategories(categoryId).then((response) {
      listCategories = response;
      // hideProgress(context);
      // loadStateCityList();
      setState(() {
        isAPILoading = false;
      });
    });
  }

  // getAccesssrasipalan() async {
  //   if (!mounted) return;

  //   setState(() {
  //     isloading = true;
  //   });

  //   print("function triggered");

  //   try {
  //     final response = await APIServices().getAccessmaincategory();
  //     if (!mounted) return;

  //     final decodedData = response.data as Map<String, dynamic>;

  //     if (decodedData.containsKey(widget.object)) {
  //       final List<dynamic> rawList = decodedData[categoryname];
  //       final List<String> selectedDateData =
  //           rawList.map((e) => e.toString()).toList();

  //       print("lll${selectedDateData.length}");

  //       if (mounted) {
  //         setState(() {
  //           outerStyleImages = selectedDateData;
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print('❌ Error in getAccesssrasipalan: $e');
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         isloading = false;
  //       });
  //     }
  //   }
  // }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  getAccessvideos() async {
    print("function triggered");

    final response =
        await APIServices().getAccesscategorybyvideos(categoryname);
    if (!mounted) return;
    setState(() {
      listastrovideos = response.data;
    });

    print("listastrovideos length: ${listastrovideos.length}");
  }

  getAccesssshorts() async {
    print("function triggered");

    final response =
        await APIServices().getAccesscategorybyshorts(categoryname);
    if (!mounted) return;
    setState(() {
      listastroshorts = response.data;
    });
    print("listastroshorts length: ${listastroshorts.length}");
  }

  void showdialog() {}

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
              backgroundColor: Colors.white,
              title: Text(
                categoryname,
                style: AppStyle.textStyleSemiBold
                    .copyWith(fontSize: 16, color: AppColor.colorBlack),
              ),
              leading: IconButton(
                onPressed: () {
                  navigatePop(context);
                },
                icon:
                    Image.asset(AppImage.lookitnavback, height: 24, width: 24),
              )),
          body: SingleChildScrollView(
            child: isAPILoading
                ? formatcarosoulloading(context, screenHeight)
                : Column(
                    children: [
                      outerStyleImages.isEmpty
                          ? SizedBox()
                          : OuterBannerSlider(
                              outerCarouselController: outerCarouselController,
                              outerStyleImages: outerStyleImages,
                              radio: 4,
                              okCallBack: (Context) => null,
                            ),
                      // SizedBox(
                      //   height: 5,
                      // ),
                      // widget.category.isNotEmpty
                      //     ? SingleChildScrollView(
                      //         scrollDirection: Axis.horizontal,
                      //         child: Row(
                      //           children: List.generate(widget.category.length,
                      //               (index) {
                      //             final tab = widget.category[index];
                      //             final isSelected = selectedTabIndex == index;

                      //             return InkWell(
                      //               onTap: () {
                      //                 setState(() {
                      //                   selectedTabIndex = index;
                      //                   categoryId = tab.id!;
                      //                   categoryname = tab.name!;
                      //                 });
                      //                 eventfuction();
                      //               },
                      //               child: Padding(
                      //                 padding: const EdgeInsets.symmetric(
                      //                     horizontal: 2, vertical: 1),
                      //                 child: Column(
                      //                   mainAxisSize: MainAxisSize.min,
                      //                   children: [
                      //                     // Image.asset(
                      //                     //   tab.image,
                      //                     //   height: 30,
                      //                     //   width: 30,
                      //                     //   color: isSelected ? Colors.blue : Colors.grey,
                      //                     // ),
                      //                     // Image.asset(
                      //                     //   tab.fullImgPath!,
                      //                     //   height: 25,
                      //                     //   width: 30,
                      //                     // ),

                      //                     Image.network(
                      //                       tab.fullImgPath!,
                      //                       height: 80,
                      //                       loadingBuilder: (BuildContext context,
                      //                           Widget child,
                      //                           ImageChunkEvent?
                      //                               loadingProgress) {
                      //                         if (loadingProgress == null) {
                      //                           return child;
                      //                         } else {
                      //                           return Shimmer.fromColors(
                      //                             baseColor: Colors.grey.shade300,
                      //                             highlightColor:
                      //                                 Colors.grey.shade100,
                      //                             child: Container(
                      //                               color: Colors.white,
                      //                               width: 50,
                      //                               height: 50,
                      //                             ),
                      //                           );
                      //                         }
                      //                       },
                      //                       errorBuilder:
                      //                           (context, error, stackTrace) {
                      //                         return Image.asset(
                      //                           'assets/images/lookithome/logo.png',
                      //                           fit: BoxFit.cover,
                      //                           width: 70,
                      //                           height: 70,
                      //                         );
                      //                       },
                      //                     ),
                      //                     const SizedBox(height: 4),
                      //                     Container(
                      //                       width: 60,
                      //                       child: Text(
                      //                         tab.name!,
                      //                         textAlign: TextAlign.center,
                      //                         style: AppStyle.textStyleSemiBold
                      //                             .copyWith(
                      //                           fontSize: isSelected ? 8 : 8,
                      //                           color: isSelected
                      //                               ? AppColor.colorBlack
                      //                               : AppColor.colorBlack
                      //                                   .withOpacity(0.8),
                      //                           fontWeight: isSelected
                      //                               ? FontWeight.bold
                      //                               : FontWeight.normal,
                      //                         ),
                      //                       ),
                      //                     ),
                      //                     if (isSelected)
                      //                       Container(
                      //                         decoration: BoxDecoration(
                      //                             color: AppColor.colorPrimary,
                      //                             borderRadius: BorderRadius.only(
                      //                                 topLeft: Radius.circular(5),
                      //                                 topRight:
                      //                                     Radius.circular(5))),
                      //                         margin:
                      //                             const EdgeInsets.only(top: 4),
                      //                         height: 3,
                      //                         width: 30,
                      //                       ),
                      //                     Divider(
                      //                       color: AppColor.colorAppHint,
                      //                     )
                      //                   ],
                      //                 ),
                      //               ),
                      //             );
                      //           }),
                      //         ),
                      //       )
                      //     : SizedBox(),

                      //  _outerBannerSlider(
                      //     outerStyleImages, outerCarouselController),
                      SizedBox(
                        height: 8,
                      ),
                      if (categoryname != "Tech Tips")
                        Container(
                          // padding: EdgeInsets.only(top: 10),
                          child: Wrap(
                              children:
                                  List.generate(listCategories.length, (index) {
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration:
                                  Duration(milliseconds: 300 + index * 100),
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.scale(
                                    scale: value,
                                    // offset: Offset(0, (1 - value) * 20),
                                    child: GestureDetector(
                                      onTap: () {},
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: buildGridViewLayout(
                                  context, listCategories[index], screenWidth),
                            );
                          })),
                        ),

                      if (categoryname == "Tech Tips" &&
                          listtipscategory != null &&
                          listtipscategory.isNotEmpty) ...[
                        formattipscategory(
                            context, screenWidth, listtipscategory)
                      ],

                      if (listastrovideos != null &&
                          listastrovideos.length >= 1 &&
                          listastrovideos.isNotEmpty) ...[
                        formattopvideos1(
                          context,
                          screenWidth,
                          listastrovideos,
                          "${widget.object} Videos",
                        ),
                      ],
                      if (listastroshorts != null &&
                          listastroshorts.isNotEmpty &&
                          listastroshorts.length >= 1) ...[
                        formattopvideos1(
                          context,
                          screenWidth,
                          listastroshorts,
                          "${widget.object} Shorts",
                        ),
                      ],
                    ],
                  ),
          ),
          bottomNavigationBar: _isBannerAdReady && _bannerAd != null
              ? Container(
                  alignment: Alignment.center,
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                )
              : SizedBox()),
    );
  }

  formatcarosoulloading(BuildContext context, double screenWidth) {
    return Shimmer.fromColors(
      highlightColor: Colors.white,
      baseColor: Colors.grey,
      child: Column(
        children: [
          Container(
            height: 100,
            width: screenWidth,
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
          SizedBox(
            height: 8,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorAppHint, shape: BoxShape.circle),
                  height: 60,
                  width: 60,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorAppHint, shape: BoxShape.circle),
                  height: 60,
                  width: 60,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorAppHint, shape: BoxShape.circle),
                  height: 60,
                  width: 60,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorAppHint, shape: BoxShape.circle),
                  height: 60,
                  width: 60,
                )
              ],
            ),
          ),
          formatarticleloading(context, screenWidth, "Shorts"),
          formatarticleloading(context, screenWidth, "videos"),
        ],
      ),
    );
  }

  formatarticleloading(BuildContext context, double screenWidth, String title) {
    return Shimmer.fromColors(
      highlightColor: Colors.white,
      baseColor: Colors.grey,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: formatoptitle(
                context: context,
                title: title,
                subtitle: "View all",
                callback: () {
                  // navigatePush(context, Youtubevideos());
                }),
          ),

          SizedBox(
            height: 180,
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 2 items per row
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.7, // square shape
              ),
              itemCount: 3, // total 3 containers
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300, // just to see it
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black26),
                  ),
                );
              },
              padding: EdgeInsets.all(12),
            ),
          ),
          // ),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          //   children: [
          //     Container(
          //       height: 120,
          //       width: screenWidth / 4,
          //       margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
          //       decoration: BoxDecoration(
          //           color: Colors.grey,
          //           borderRadius: BorderRadius.all(Radius.circular(10))),
          //       child: ClipRRect(
          //         borderRadius: BorderRadius.all(Radius.circular(10)),
          //         child: Container(
          //           color: Colors.grey,
          //         ),
          //       ),
          //     ),
          //     Container(
          //       height: 120,
          //       width: screenWidth / 2,
          //       margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
          //       decoration: BoxDecoration(
          //           color: Colors.grey,
          //           borderRadius: BorderRadius.all(Radius.circular(10))),
          //       child: ClipRRect(
          //         borderRadius: BorderRadius.all(Radius.circular(10)),
          //         child: AspectRatio(
          //           aspectRatio: 16 / 9,
          //           child: Container(
          //             color: Colors.grey,
          //           ),
          //         ),
          //       ),
          //     ),
          //     Container(
          //       height: 120,
          //       width: screenWidth / 4,
          //       margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
          //       decoration: BoxDecoration(
          //           color: Colors.grey,
          //           borderRadius: BorderRadius.all(Radius.circular(10))),
          //       child: ClipRRect(
          //         borderRadius: BorderRadius.all(Radius.circular(10)),
          //         child: AspectRatio(
          //           aspectRatio: 16 / 9,
          //           child: Container(
          //             color: Colors.grey,
          //           ),
          //         ),
          //       ),
          //     )
          // ],
          // ),
        ],
      ),
    );
  }

  Widget formatcategorybuttontype(double screenWidth) {
    return Container(
      height: 50,
      width: 50,
    );
  }
}

Widget formattipscategory(
  BuildContext context,
  double screenWidth,
  List<Menu> listtipscategry,
  // String title,
  // Function speak,
) {
  double smallWidth = screenWidth / 3.5;
  double largeWidth = screenWidth / 1.7;

  return Container(
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   title,
        //   style: Theme.of(context).textTheme.titleLarge,
        // ),
        // const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 5,
          children: List.generate(listtipscategry.length.clamp(0, 6), (index) {
            final item = listtipscategry[index];
            final isFirst = index == 1;
            final itemWidth = isFirst ? largeWidth : smallWidth;
            final itemHeight = 110.0;

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + index * 100),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.9 + (0.1 * value),
                    child: InkWell(
                      onTap: () {
                        // Uri strURL = Uri.parse(item.youtubeLink);
                        // launchURL(strURL);
                      },
                      child: GestureDetector(
                        onTap: () {},
                        child: buildStaggeredItem(item, itemWidth, itemHeight
                            // speak,
                            ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    ),
  );
}

Widget buildStaggeredItem(
  Menu item,
  double width,
  double height,
  // Function speak,
) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: Colors.grey.shade200,
    ),
    clipBehavior: Clip.hardEdge,
    child: Image.asset(
      item.image ?? '',
      fit: BoxFit.cover,
    ),
  );
}

buildGridViewLayout(
    BuildContext context, ResContentSubCategory subMenu, double screenWidth) {
  return formatcategorybuttontype(
      context, screenWidth, subMenu.fullImgPath!, subMenu.name!, 4, 10);
}

buildGridViewLayout2(BuildContext context, Menu subMenu, double screenWidth) {
  return formatcategoryroundstaticbuttontype(
      context, screenWidth, subMenu.image!, subMenu.title!, 4, 10);
}

// formatcategorytop(BuildContext context, String title, String object) {
//   return Container(
//     padding: EdgeInsets.symmetric(vertical: 10),
//     // margin: EdgeInsets.symmetric(vertical: 10),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: AppStyle.textStyleSemiBold.copyWith(fontSize: 15),
//         ),
//         GestureDetector(
//           onTap: () {},
//           child: Text(
//             "View all",
//             style: AppStyle.textStyleSemiBold
//                 .copyWith(fontSize: 12, color: AppColor.colorGray),
//           ),
//         )
//       ],
//     ),
//   );
// }

//
// Widget formatarticleshow(String imgpath, String title) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.center,
//     children: [
//       Container(
//         height: 100,
//         width: double.infinity,
//         clipBehavior: Clip.hardEdge,
//         decoration: BoxDecoration(
//           color: AppColor.colorGrayLight,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Image.network(
//           imgpath,
//           fit: BoxFit.cover,
//           loadingBuilder: (BuildContext context, Widget child,
//               ImageChunkEvent? loadingProgress) {
//             if (loadingProgress == null) {
//               return child;
//             } else {
//               return Shimmer.fromColors(
//                 baseColor: Colors.grey.shade300,
//                 highlightColor: Colors.grey.shade100,
//                 child: Container(
//                   color: Colors.white,
//                   width: double.infinity,
//                   height: 100,
//                 ),
//               );
//             }
//           },
//           errorBuilder: (context, error, stackTrace) {
//             return Image.asset(
//               'assets/default_image.png',
//               fit: BoxFit.cover,
//               width: double.infinity,
//               height: 100,
//             );
//           },
//         ),
//       ),
//       const SizedBox(height: 5),
//       Text(
//         title,
//         textAlign: TextAlign.left,
//         maxLines: 2,
//         overflow: TextOverflow.ellipsis,
//         style: AppStyle.textStyleSemiBold.copyWith(
//           fontSize: 12,
//         ),
//       ),
//     ],
//   );
// }

formatcaresoulloading() {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        // Line 1 - Two Containers Side by Side
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBox("Box 1"),
            _buildBox("Box 2"),
            _buildBox("Box 3"),
          ],
        ),
        SizedBox(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBox("Box 3"),
            _buildBox("Box 1"),
            _buildBox("Box 2"),
          ],
        ),
        SizedBox(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBox("Box 3"),
            _buildBox("Box 1"),
            _buildBox("Box 2"),
          ],
        ),
      ],
    ),
  );
}

Widget _buildBox(String label) {
  return Container(
    width: 150,
    height: 100,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.teal.shade100,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(child: Text(label, style: const TextStyle(fontSize: 16))),
  );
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
            subtitle: "View all",
            callback: () {
              navigatePush(context, Youtubevideos());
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
                    builder: (_) => ArticleSwipePage(
                      articles: listyoutube,
                      initialIndex: index,
                      categoryname: item.category.name!,
                    ),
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
