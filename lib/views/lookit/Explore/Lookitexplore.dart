import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/ui/Cornershape.dart';
import 'package:makkalcalendar/core/ui/dashedline.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/offline_common_data_model.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';

class Lookitexplore extends StatefulWidget {
  const Lookitexplore({Key? key}) : super(key: key);

  @override
  _LookitexploreState createState() => _LookitexploreState();
}

class _LookitexploreState extends State<Lookitexplore> {
  bool isLoading = false;
  List<CategoryjsonModel> offlinejsoncateegoryList = [];
  List<Bannersliders> outerStyleImages = [];
  late CarouselController outerCarouselController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadOfflineCommonInfo();
    outerCarouselController = CarouselController();
    getAccesssrasipalan();
  }

  Future<void> getAccesssrasipalan() async {
    setState(() => isLoading = true);
    debugPrint("getAccesssrasipalan triggered");

    try {
      final response = await APIServices().getAccesscategorybanner("157");
      if (mounted) {
        setState(() {
          outerStyleImages = response.banner;
          setState(() => isLoading = false);
        });
      }
    } catch (e, stack) {
      debugPrint("📌 StackTrace: $stack");
    }
  }

  Future<void> loadOfflineCommonInfo() async {
    setState(() {
      isLoading = true;
    });

    final String response =
        await rootBundle.loadString('assets/data/categoryjson.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> horoAttributesJson = data['maincategories'];
    // final List<dynamic> horoAttributesInfoJson = data['horoAttributesInfo'];

    setState(() {
      offlinejsoncateegoryList = horoAttributesJson
          .map((json) => CategoryjsonModel.fromJson(json))
          .toList();
      print(offlinejsoncateegoryList.length);
      print(offlinejsoncateegoryList[0].image);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColor.colorwhite,
        body: isLoading
            ? fullScreenLoader()
            : SingleChildScrollView(
                // make it scrollable
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // const SizedBox(height: 50),
                    // const SizedBox(height: 10),
                    toptile("Lookit Product Zone"),
                    // const SizedBox(height: 5),
                    topbox(),
                    // const SizedBox(height: 10),
                    toptile("Anbudan - Lookit Categories"),
                    Row(
                      children: [
                        Expanded(
                            child:
                                box(context, offlinejsoncateegoryList[0], 70)),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                box(context, offlinejsoncateegoryList[1], 70)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // SECOND ROW — wrap the left column in a fixed-height Container
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              box(context, offlinejsoncateegoryList[2], 70),
                              const SizedBox(height: 10),
                              box(context, offlinejsoncateegoryList[4], 70),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child:
                              box2(context, offlinejsoncateegoryList[3], 150),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // THIRD ROW
                    // repeat — use SizedBox with fixed heights instead of Expanded
                    Row(
                      children: [
                        Expanded(
                            flex: 4,
                            child: smallbox(
                                context, offlinejsoncateegoryList[5], 70)),
                        const SizedBox(width: 10),
                        Expanded(
                            flex: 6,
                            child: largebox(
                                context, offlinejsoncateegoryList[6], 70)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // FOURTH ROW
                    Row(
                      children: [
                        Expanded(
                            child:
                                ebox(context, offlinejsoncateegoryList[7], 70)),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                ebox(context, offlinejsoncateegoryList[8], 70))
                      ],
                    ),
                    const SizedBox(height: 10),
                    outerStyleImages.isEmpty
                        ? SizedBox()
                        : OuterBannercategorySlider(
                            outerStyleImages: outerStyleImages,
                            outerCarouselController: outerCarouselController,
                            radio: 3,
                            okCallBack: (Context) => null,
                          ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child:
                                box(context, offlinejsoncateegoryList[9], 70)),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                ebox(context, offlinejsoncateegoryList[10], 70))
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child:
                                box(context, offlinejsoncateegoryList[11], 70)),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                box(context, offlinejsoncateegoryList[12], 70)),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
      ),
    );
  }
}

Widget toptile(title) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 10),
    alignment: Alignment.centerLeft,
    child: Text(
      title,
      style: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColor.colorBlack,
          fontWeight: FontWeight.w600),
    ),
  );
}

Widget topbox() {
  return Container(
    // padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    decoration: BoxDecoration(
      color: const Color.fromARGB(255, 181, 114, 245).withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      border:
          Border.all(width: 1, color: AppColor.colorPrimary.withOpacity(0.3)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Expanded(
          flex: 2,
          child: setupbox(
              "Today",
              "Talks",
              "Jobs",
              "assets/images/categoryicon/todaytalks.webp",
              "assets/images/categoryicon/todayjobs.webp",
              "https://todaytalks.in",
              "https://todayjobs.vercel.app"),
        ),
        Container(
          color: AppColor.colorBlack.withOpacity(0.3),
          height: 70,
          width: 1,
        ),
        Expanded(
          flex: 2,
          child: setupbox(
              "Readersmenu",
              "Facebook",
              "Youtube",
              "assets/images/categoryicon/readerfb.webp",
              "assets/images/categoryicon/readeryt.webp",
              "https://www.facebook.com/profile.php?id=61563438916723",
              "https://youtube.com/@readers_menu?si=PpaBxSaqr7HJBJAE"),
        )
      ],
    ),
  );
}

Widget setupbox(String title, String subtitle1, String subtitle2, String image1,
    String image2, String url1, String url2) {
  return Container(
    // margin: EdgeInsets.symmetric(horizontal: 2),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 5,
        ),
        Text(
          title,
          style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColor.colorPrimary,
              fontWeight: FontWeight.w700),
        ),
        // const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                final url = Uri.parse(url1);
                launchURL(url);
              },
              child: formatcategorystatic(image1, subtitle1, 10),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/categoryicon/dashline.png",
                  height: 40,
                  width: 30,
                ),
                SizedBox(
                  height: 35,
                )
              ],
            ),
            GestureDetector(
                onTap: () {
                  final url = Uri.parse(url2);
                  launchURL(url);
                },
                child: formatcategorystatic(image2, subtitle2, 10))
          ],
        )
      ],
    ),
  );
}

formatcategorystatic(String imgpath, String title, double fontsize) {
  return Container(
    // width: 60,
    // height: 60,
    // margin: EdgeInsets.symmetric(horizontal: 5.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
              color: AppColor.colorwhite,
              border: Border.all(
                  width: 1, color: AppColor.colorBlack.withOpacity(0.1)),
              shape: BoxShape.circle),
          padding: EdgeInsets.all(10),
          child: Center(
            child: Image.asset(
              imgpath,
              height: 25,
              width: 25,
            ),
          ),
        ),
        SizedBox(height: 3),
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
  );
}

Widget box(BuildContext context, CategoryjsonModel item, double height) {
  return GestureDetector(
    onTap: () {
      navigatePush(
          context,
          Lookitsubcategory(
            categoryid: item.id,
            categoryname: item.title,
            object: item,
          ));
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.colorBlack),
                  ),
                  SizedBox(
                    height: 1,
                  ),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColor.colorBlack.withOpacity(0.4)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              // alignment: Alignment.bottomRight,
              child: Image.asset(
                item.image,
                // width: 50,
                // height: 50,
                // fit: BoxFit.contain,
              ),
            ),
          )
        ],
      ),
    ),
  );
}

Widget ebox(BuildContext context, CategoryjsonModel item, double height) {
  return GestureDetector(
    onTap: () {
      navigatePush(
          context,
          Lookitsubcategory(
            categoryid: item.id,
            categoryname: item.title,
            object: item,
          ));
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 3.0, horizontal: 3.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.colorBlack),
                  ),
                  SizedBox(
                    height: 3,
                  ),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 8,
                        color: AppColor.colorBlack.withOpacity(0.4)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.bottomRight,
              child: ClipRRect(
                borderRadius:
                    BorderRadius.only(bottomRight: Radius.circular(10)),
                child: Image.asset(
                  item.image,
                  // width: 90,
                  // height: 90,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          )
        ],
      ),
    ),
  );
}

Widget smallbox(BuildContext context, CategoryjsonModel item, double height) {
  return GestureDetector(
    onTap: () {
      navigatePush(
          context,
          Lookitsubcategory(
            categoryid: item.id,
            categoryname: item.title,
            object: item,
          ));
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.colorBlack),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColor.colorBlack.withOpacity(0.2)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Image.asset(
              item.image,
              // width: 50,
              // height: 50,
              // fit: BoxFit.contain,
            ),
          )
        ],
      ),
    ),
  );
}

Widget largebox(BuildContext context, CategoryjsonModel item, double height) {
  return GestureDetector(
    onTap: () {
      navigatePush(
          context,
          Lookitsubcategory(
            categoryid: item.id,
            categoryname: item.title,
            object: item,
          ));
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.colorBlack),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColor.colorBlack.withOpacity(0.2)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Image.asset(
              item.image,
              // width: 50,
              // height: 50,
              // fit: BoxFit.contain,
            ),
          )
        ],
      ),
    ),
  );
}

Widget box2(BuildContext context, CategoryjsonModel item, double height) {
  return GestureDetector(
    onTap: () {
      navigatePush(
          context,
          Lookitsubcategory(
            categoryid: item.id,
            categoryname: item.title,
            object: item,
          ));
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      padding: const EdgeInsets.only(top: 5, left: 8, right: 8),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  item.subtitle,
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColor.colorBlack.withOpacity(0.2)),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 7,
            child: Image.asset(
              item.image,
              // width: 50,

              // fit: BoxFit.cover,
            ),
          )
        ],
      ),
    ),
  );
}
