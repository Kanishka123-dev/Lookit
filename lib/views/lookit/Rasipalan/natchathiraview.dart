import 'dart:convert';
import 'dart:ffi';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:shimmer/shimmer.dart';

class Natchathiraview extends StatefulWidget {
  String strName;
  String imgpath;
  String objectName;

  Natchathiraview({
    super.key,
    required this.strName,
    required this.imgpath,
    required this.objectName,
  });

  @override
  _NatchathiraviewState createState() => _NatchathiraviewState();
}

class _NatchathiraviewState extends State<Natchathiraview> {
  List<Menu> listMenus = [];
  String objectJson = '';
  String screenName = '';
  String imgpath = '';
  Map<String, dynamic>? jsonData;
  bool isLoading = false;

  List<Color> padhamColors = [
    Colors.purple.shade100,
    Colors.blue.shade100,
    Colors.green.shade100,
    Colors.orange.shade100
  ];

  double _fontSize1 = 14.0;
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;

  void _increaseFontSize() {
    setState(() {
      if (_fontSize1 < _maxFontSize) {
        _fontSize1 += 1.0;
        if (_fontSize1 > _maxFontSize) {
          _fontSize1 = _maxFontSize;
        }
      }
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize1 > _minFontSize) {
        _fontSize1 -= 2.0;
        if (_fontSize1 < _minFontSize) {
          _fontSize1 = _minFontSize;
        }
      }
    });
  }

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    objectJson = widget.objectName;
    screenName = widget.strName;
    imgpath = widget.imgpath;

    loadJsonData();
    _bannerAd = AdMobHelper.createBannerAdastrosection(
      onLoaded: () {
        setState(() {
          _isBannerAdReady = true;
        });
      },
      onFailed: (error) {
        debugPrint("Banner Failed: $error");
      },
    )..load();
    AdMobHelper.loadInterstitialastrosection();
  }

  Future<void> loadJsonData() async {
    setState(() {
      isLoading = true;
    });
    String data = await rootBundle
        .loadString('assets/json/2025YearJson/natchathira.json');
    Map<String, dynamic> decodedData = jsonDecode(data);

    // Checking if the given natchathiramType exists in JSON
    if (decodedData.containsKey(objectJson.toLowerCase())) {
      setState(() {
        jsonData = decodedData[objectJson.toLowerCase()];
        isLoading = false;
      });
    } else {
      setState(() {
        jsonData = null; // Handle invalid type
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        AdMobHelper.showInterstitialastrosection();
        return true; // Allow the pop (back navigation)
      },
      child: Scaffold(
        backgroundColor: AppColor.colorWhite,
        appBar: AppBar(
          title: Text("மக்கள் நாட்காட்டி",
              style: AppStyle.textStyleBold.copyWith(
                color: AppColor.colorPrimary,
                fontSize: 18,
              )),
          backgroundColor: Colors.white,
          // centerTitle: true,
          leading: IconButton(
              onPressed: () {
                AdMobHelper.showInterstitialastrosection();
                navigatePop(context);
              },
              icon: Image.asset(
                AppImage.lookitnavback,
                height: 24,
                width: 24,
              )),
          actions: [
            TextButton(
              onPressed: _increaseFontSize,
              child: const Text(
                'A+',
                style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
              ),
            ),
            TextButton(
              onPressed: _decreaseFontSize,
              child: const Text(
                'A-',
                style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
              ),
            ),
          ],
        ),
        // appBar: AppBar(
        //   backgroundColor: AppColor.colorWhite,
        //   shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        //   surfaceTintColor: AppColor.colorWhite,
        //   elevation: 3,
        //   leading: IconButton(
        //     icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
        //     onPressed: () {
        //       AdMobHelper.showInterstitialastrosection();
        //       navigatePop(context);
        //     },
        //   ),
        //   title: Text(
        //     "மக்கள் நாட்காட்டி",
        //     style: AppStyle.txtTitle
        //         .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        //   ),
        //   actions: [
        //     TextButton(
        //       onPressed: _increaseFontSize,
        //       child: const Text(
        //         'A+',
        //         style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
        //       ),
        //     ),
        //     TextButton(
        //       onPressed: _decreaseFontSize,
        //       child: const Text(
        //         'A-',
        //         style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
        //       ),
        //     ),
        //   ],
        // ),
        body: isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: fullScreenLoader()),
                ],
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(children: [
                        Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 5),
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                                color: Color(0xFFEEDBFF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color:
                                        AppColor.colorPrimary.withOpacity(0.5),
                                    width: 1)),
                            child: Center(
                              child: Text(
                                "பொதுப்பலன்",
                                style: GoogleFonts.anekTamil(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18,
                                    color: AppColor.colorPrimary),
                              ),
                            )),
                        formatPageHeader(screenName, imgpath),
                        formatPageHeadertitle("நட்சத்திர பலன்கள்"),
                        formatPagedescription(
                            jsonData!["description"] ?? "No Data", _fontSize1),
                        formatPagegrid(jsonData!, screenWidth, _fontSize1),
                        formatPageHeadertitle("பொதுவான குணங்கள்"),
                        ...jsonData!["padham"]
                            .asMap()
                            .entries
                            .map<Widget>((entry) {
                          int index = entry.key; // Get current index
                          var padham = entry.value; // Get padham data

                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                formatpatham(
                                    screenWidth,
                                    padham["name"],
                                    padham["desc"],
                                    padhamColors[index % padhamColors.length],
                                    _fontSize1)
                              ],
                            ),
                          );
                        }),
                        formatpatham(
                            screenWidth,
                            jsonData!["temples"]["title"],
                            jsonData!["temples"]["content"],
                            AppColor.colorlightpink,
                            _fontSize1)
                      ]),
                    ),
                  ),
                  _isBannerAdReady && _bannerAd != null
                      ? Container(
                          alignment: Alignment.center,
                          width: _bannerAd!.size.width.toDouble(),
                          height: _bannerAd!.size.height.toDouble(),
                          child: AdWidget(ad: _bannerAd!),
                        )
                      : SizedBox(),
                ],
              ),
      ),
    );
  }
}

formatpatham(
  double screenwidth,
  String headline,
  String content,
  Color bgcolor,
  double fontsize,
) {
  return Column(
    children: [
      Container(
        width: screenwidth,
        // height: 100,
        margin: EdgeInsets.only(left: 8.0, right: 8.0, top: 4.0, bottom: 4.0),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          // color: bgcolor.withOpacity(0.6)
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              headline,
              style: AppStyle.textStyleSemiBold.copyWith(
                color: AppColor.colorfourthPrimary,
                fontSize: 15,
              ),
            ),
            Divider(
              color: AppColor.colorbordercolor,
              thickness: 1,
            ),
            Flexible(
                child: Text(
              content,
              style: AppStyle.textStyleMedium
                  .copyWith(color: AppColor.colorBlack, fontSize: fontsize),
            )),
          ],
        ),
      ),
    ],
  );
}

// formatPageHeader(String title, String imgpath) {
//   return Container(
//     width: double.maxFinite,
//     // height: 150,
//     decoration: BoxDecoration(),
//     child: Padding(
//       padding: EdgeInsets.symmetric(vertical: 10),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: double.maxFinite,
//             height: 100,
//             padding: EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 center: Alignment.center, // Center of the gradient
//                 radius: 0.8, // Controls the spread of the gradient
//                 colors: [
//                   AppColor.border2, // Inner color
//                   AppColor.colorfourthPrimary // Outer color
//                 ],
//                 stops: [0.3, 1.0], // Color stops
//               ),
//             ),
//             child: ClipOval(
//               child: CachedNetworkImage(
//                 imageUrl: imgpath.toString(),
//                 height: 50,
//                 width: 50,
//                 // height: 40,
//                 // width: 40,
//                 fit: BoxFit.cover,
//                 placeholder: (context, url) => Shimmer.fromColors(
//                   baseColor: Colors.grey.shade300,
//                   highlightColor: Colors.grey.shade100,
//                   child: Container(
//                     height: 40,
//                     width: 40,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 errorWidget: (context, url, error) => Image.asset(
//                   'assets/default_image.png', // fallback asset if network fails
//                   height: 40,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(
//             height: 10,
//           ),
//           //  Image.asset(
//           //   imgpath,
//           //   height: 80,
//           // )
//           Text(
//             textAlign: TextAlign.center,
//             title.replaceAll("\n", ""),
//             style: AppStyle.txtFieldHeader
//                 .copyWith(color: AppColor.colorBlack, fontSize: 15),
//           ),
//         ],
//       ),
//     ),
//   );
// }

Widget formatPageHeader(String title, String imgpath) {
  return Container(
    width: double.infinity, // safer than double.maxFinite
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center, // center align
        children: [
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Color(0xFFFFFFFF),
                Color.fromARGB(255, 236, 221, 197),
                Color(0xFFF0A020)
              ]),
            ),
            child: CachedNetworkImage(
              imageUrl: imgpath,
              fit: BoxFit.contain,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Image.asset(
                'assets/default_image.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            // <-- prevents overflow if long text
            child: Text(
              title.replaceAll("\n", ""),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis, // cut long text safely
              maxLines: 1,
              style: AppStyle.txtFieldHeader.copyWith(
                color: AppColor.colorBlack,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

formatPagegrid(
    Map<String, dynamic> jsonData, double screenWidth, double fontSize) {
  return Container(
    width: double.maxFinite,
    padding: EdgeInsets.all(5),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      formatcontainer(
          "கல்வி",
          jsonData["education"] ?? "No Data",
          "assets/images/rasipalan/natchathiram/education.png",
          AppColor.colorlightvioletgrey,
          screenWidth,
          fontSize),
      formatcontainer(
          "தொழில்",
          jsonData["work"] ?? "No Data",
          "assets/images/rasipalan/natchathiram/work.png",
          AppColor.colorlightpink,
          screenWidth,
          fontSize),
      formatcontainer(
          "ஆரோக்கியம்",
          jsonData["health"] ?? "No Data",
          "assets/images/rasipalan/natchathiram/health.png",
          AppColor.colorlightgreen,
          screenWidth,
          fontSize),
      formatcontainer(
          "குடும்பம்",
          jsonData["family"] ?? "No Data",
          "assets/images/rasipalan/natchathiram/family.png",
          AppColor.colorlightblue,
          screenWidth,
          fontSize),
    ]),
  );
}

formatcontainer(String title, String content, String imgath, Color color,
    double screenwith, double fontSize) {
  return Container(
    // height: 140,
    width: screenwith,
    margin: EdgeInsets.all(5),
    padding: EdgeInsets.all(5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      color: AppColor.colorwhite,
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: EdgeInsets.symmetric(vertical: 5.0),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Color(0xFF3765C6)),
            color: Color(0xFFD8E5FF)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.anekTamil(
                color: AppColor.colorBlack,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Image.asset(
              imgath,
              height: 25,
            )
          ],
        ),
      ),
      SizedBox(
        height: 10,
      ),
      Flexible(
        child: Text(
          content,
          style: AppStyle.textStyleMedium
              .copyWith(color: AppColor.colorBlack, fontSize: fontSize),
        ),
      )
    ]),
  );
}

formatPageHeadertitle(String title) {
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Color(0xFF3765C6)),
        color: Color(0xFFD8E5FF)),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            title.replaceAll("\n", ""),
            style: AppStyle.txtFieldHeader.copyWith(color: AppColor.colorBlack),
          ),
        ],
      ),
    ),
  );
}

formatPagedescription(String content, double textsize) {
  List<String> paragraphs = content.split('.');

  return Container(
    width: double.maxFinite,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: paragraphs.map((para) {
          return Padding(
            padding: EdgeInsets.only(bottom: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.star,
                  color: AppColor.Sliderbrown,
                  size: 20,
                ),
                Expanded(
                  child: Text(
                    '${para.trim()}.',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.anekTamil(
                        fontSize: 13,
                        color: AppColor.colorBlack,
                        fontWeight: FontWeight.w500),
                    softWrap: true,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ),
  );
}
