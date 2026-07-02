import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Dailyrasiviews.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/weeklyrasipalan.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class Yearlyrasipalan extends StatefulWidget {
  final String rasiid;
  final String date;
  final String title;

  const Yearlyrasipalan(
      {Key? key, required this.rasiid, required this.date, required this.title})
      : super(key: key);

  @override
  _YearlyrasipalanState createState() => _YearlyrasipalanState();
}

class _YearlyrasipalanState extends State<Yearlyrasipalan> {
  String date = "";
  // DateFormat(AppDateUtils.DatePattern9).format(DateTime.now());
  String duration = "daily";
  bool status = false;
  RasiLanguage? Englishmonthdata;
  RasiLanguage? tamilmonthdata;

  int intinitailindex = 0;
  bool isLoading = false;
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    setState(() {
      date = widget.date;
      // date = widget.date;
    });
    getAccessvideos(widget.rasiid, date);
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
  }

  getAccessvideos(
    String rasid,
    String date,
  ) async {
    setState(() {
      isLoading = true;
    });
    print("function triggered ${widget.rasiid} $date");

    final response =
        await APIServices().getAccessrasipalanyearlyapi(rasid, date);
    if (!mounted) return;

    setState(() {
      Englishmonthdata = response.data!.english;
      tamilmonthdata = response.data!.tamil;
      isLoading = false;
      print(widget.rasiid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          widget.title,
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          isLoading
              ? SizedBox.shrink()
              : InkWell(
                  onTap: () async {
                    String id = widget.rasiid;
                    String date = widget.date;
                    String rasiname =
                        "${Englishmonthdata!.name!} ராசி அன்பர்களே..!";
                    String monthname = status
                        ? "${Englishmonthdata!.date!}"
                        : "${tamilmonthdata!.yearName!}";

                    String slug = "https://readersmenu.com/rasi-details-yearly";
                    String imagePath = "assets/images/rasipalan/bgmain.webp";

                    if (!slug.contains("https://www")) {
                      slug = slug.replaceAll("https://", "https://www.");
                    }

                    // try {
                    // 🔹 Load image from assets
                    final ByteData data = await rootBundle.load(imagePath);
                    final Uint8List bytes = data.buffer.asUint8List();

                    // 🔹 Save to temp directory
                    final tempDir = await getTemporaryDirectory();
                    final file = File('${tempDir.path}/monthly_share.png');
                    await file.writeAsBytes(bytes);

                    // 🔹 Share image + text
                    await Share.shareXFiles(
                      [XFile(file.path)],
                      text: "🔮 **$rasiname\n\n"
                          "✨ $monthname வருட ராசிபலன்கள் பார்க்க 👇\n\n"
                          "🌐 $slug/$date/$id",
                    );
                  },
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImage.ic_share_post,
                        color: AppColor.colorGrayDark,
                        height: 20,
                      ),
                    ],
                  ),
                ),
        ],
      ),
      body: isLoading
          ? Column(
              children: [fullScreenLoader()],
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColor.colorGraydarkscale,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              status = true;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: status
                                  ? AppColor.colorPrimary
                                  : AppColor.colorGraydarkscale,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            padding: const EdgeInsets.all(3),
                            child: Center(
                              child: Text(
                                "தமிழ் வருடம்",
                                style: GoogleFonts.anekTamil(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: status
                                        ? AppColor.colorwhite
                                        : AppColor.colorBlack),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              status = false;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: !status
                                  ? AppColor.colorPrimary
                                  : AppColor.colorGraydarkscale,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            padding: const EdgeInsets.all(3),
                            child: Center(
                              child: Text(
                                "ஆங்கில வருடம்",
                                style: GoogleFonts.anekTamil(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: !status
                                        ? AppColor.colorwhite
                                        : AppColor.colorBlack),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                isLoading
                    ? fullScreenLoader()
                    : Expanded(
                        child: SingleChildScrollView(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              final beginOffset = status
                                  ? const Offset(1.0, 0.0)
                                  : const Offset(-1.0, 0.0);
                              final offsetAnimation = Tween<Offset>(
                                begin: beginOffset,
                                end: Offset.zero,
                              )
                                  .chain(CurveTween(curve: Curves.easeOut))
                                  .animate(animation);

                              return SlideTransition(
                                position: offsetAnimation,
                                child: FadeTransition(
                                    opacity: animation, child: child),
                              );
                            },
                            // Use different keys so AnimatedSwitcher can detect real changes
                            child: status
                                ? KeyedSubtree(
                                    key: const ValueKey('rasi'),
                                    child: _buildrasiSection(tamilmonthdata!),
                                  )
                                : KeyedSubtree(
                                    key: const ValueKey('star'),
                                    child: _buildStarSection(Englishmonthdata!),
                                  ),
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
            ),
    );
  }
}

Widget _buildrasiSection(RasiLanguage engmonth) {
  return Column(
    children: [
      Container(
        padding: EdgeInsets.symmetric(vertical: 5.0),
        alignment: Alignment.center,
        width: double.infinity,
        child: Text(
          "${engmonth.name} ராசி அன்பர்களே..!",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColor.colorBlack),
        ),
      ),
      Container(
        padding: EdgeInsets.symmetric(vertical: 5.0),
        width: double.infinity,
        alignment: Alignment.center,
        child: Text(
          "தமிழ் ${engmonth.yearName} வருட ராசிபலன்கள்",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFFD40000)),
        ),
      ),
      shimmerImageCard(engmonth.imageUrl ?? ""),
      formatTable("கிரக நிலைகள்", engmonth.rasi.kiraganam),
      SizedBox(
        height: 10,
      ),
      formatTable2("கிரக பார்வைகள்", engmonth.rasi.kiraganamEye,
          engmonth.rasi.kiraganamEye2!),
      SizedBox(
        height: 10,
      ),
      formatTable3("பலனிகள்", engmonth.rasi.predictions!)
    ],
  );
}

Widget _buildStarSection(RasiLanguage engmonth) {
  return Column(
    children: [
      Container(
        padding: EdgeInsets.symmetric(vertical: 5.0),
        alignment: Alignment.center,
        width: double.infinity,
        child: Text(
          "${engmonth.name} ராசி அன்பர்களே..!",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColor.colorBlack),
        ),
      ),
      Container(
        padding: EdgeInsets.symmetric(vertical: 5.0),
        width: double.infinity,
        alignment: Alignment.center,
        child: Text(
          "ஆங்கில வருட ராசிபலன்கள்",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFFD40000)),
        ),
      ),
      shimmerImageCard(engmonth.imageUrl ?? ""),
      SizedBox(
        height: 10,
      ),
      formatTable("கிரக நிலைகள்", engmonth.rasi.kiraganam!),
      SizedBox(
        height: 10,
      ),
      formatTable2("கிரக பார்வைகள்", engmonth.rasi.kiraganamEye!,
          engmonth.rasi.kiraganamEye2!),
      SizedBox(
        height: 10,
      ),
      formatTable3("பலனிகள்", engmonth.rasi.predictions!)
    ],
  );
}

Widget formatTable(String title, List<RasiItem> items) {
  return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                color: AppColor.calenderprimay,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5), topRight: Radius.circular(5))),
            height: 40,

            width: double.infinity,
            // margin: EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorwhite,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          // Items list
          ...items.map(
            (e) => Container(
                // margin: const EdgeInsets.symmetric(vertical: 5),
                child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                // borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  // Title
                  Expanded(
                    child: Container(
                      child: Text(
                        e.title ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.anekTamil(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                  ),

                  // Divider |

                  // Value
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                          border: Border(
                        left: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      )
                          // color: Colors.grey.shade100,
                          ),
                      child: Text(
                        e.value ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.anekTamil(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ),
        ],
      ));
}

Widget formatTable2(String title, List<RasiItem> items, List<RasiItem> items2) {
  return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                color: AppColor.calenderprimay,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5), topRight: Radius.circular(5))),
            height: 40,

            width: double.infinity,
            // margin: EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorwhite,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          // Items list
          Container(
            width: double.maxFinite,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 0.8),
            ),
            child: Center(
              child: Text("குரு பார்வையிடும் இடங்கள்"),
            ),
          ),
          Container(
            // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              // borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300, width: 0.8),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                    child: Container(
                  decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1,
                  ))),
                  child: box(items[0]),
                )),
                Expanded(
                    child: Container(
                  decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1,
                  ))),
                  child: box(items[1]),
                )),
                Expanded(
                    child: Container(
                  child: box(items[2]),
                )),
              ],
            ),
          ),
          // Items list
          Container(
            width: double.maxFinite,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: Text("சனி பார்வையிடும் இடங்கள்"),
            ),
          ),
          Container(
            // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              // borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300, width: 0.8),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                    child: Container(
                  decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1,
                  ))),
                  child: box(items2[0]),
                )),
                Expanded(
                    child: Container(
                  decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1,
                  ))),
                  child: box(items2[1]),
                )),
                Expanded(
                    child: Container(
                  child: box(items2[2]),
                )),
              ],
            ),
          ),
          //
        ],
      ));
}

Widget formatTable3(String title, List<RasiItem> items) {
  return Column(
    children: [
      ...items.map(
        (e) => Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              )
              // color: Colors.grey.shade100,
              ),
          margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          child: Column(
            children: [
              // Title
              Container(
                decoration: BoxDecoration(
                    color: AppColor.calenderprimay,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(5),
                        topRight: Radius.circular(5))),
                height: 40,

                width: double.infinity,
                // margin: EdgeInsets.symmetric(horizontal: 10),
                child: Center(
                  child: Text(
                    e.title ?? "",
                    style: GoogleFonts.anekTamil(
                        fontSize: 15,
                        color: AppColor.colorwhite,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              // Divider |

              // Value
              Container(
                padding: EdgeInsets.all(10),
                child: Text(
                  e.value ?? "",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColor.colorBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SizedBox(
        height: 10,
      )
    ],
  );
}

box(RasiItem e) {
  return Column(
    children: [
      // Title
      Container(
        padding: EdgeInsets.symmetric(
          vertical: 5,
        ),
        alignment: Alignment.center,
        width: double.maxFinite,
        decoration: BoxDecoration(color: AppColor.colorbordercolor),
        child: Text(
          e.title ?? "",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.anekTamil(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColor.colorBlack,
          ),
        ),
      ),

      // Divider |

      // Value
      Container(
        padding: EdgeInsets.symmetric(
          vertical: 5,
        ),
        decoration: BoxDecoration(

            // color: Colors.grey.shade100,
            ),
        child: Text(
          e.value ?? "",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: GoogleFonts.anekTamil(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColor.colorBlack,
          ),
        ),
      ),
    ],
  );
}

class YearlyRasiResponse {
  final bool success;
  final String message;
  final RasiLanguageData data;

  YearlyRasiResponse({
    this.success = false,
    this.message = "",
    required this.data,
  });

  factory YearlyRasiResponse.fromJson(Map<String, dynamic>? json) {
    return YearlyRasiResponse(
      success: json?["success"] ?? false,
      message: json?["message"] ?? "",
      data: RasiLanguageData.fromJson(json?["data"]),
    );
  }
}

class RasiLanguageData {
  final RasiLanguage tamil;
  final RasiLanguage english;

  RasiLanguageData({
    required this.tamil,
    required this.english,
  });

  factory RasiLanguageData.fromJson(Map<String, dynamic>? json) {
    return RasiLanguageData(
      tamil: RasiLanguage.fromJson(json?["tamil"]),
      english: RasiLanguage.fromJson(json?["english"]),
    );
  }
}

class RasiLanguage {
  final String rasiId;
  final String name;
  final String imageUrl;
  final String date;
  final int status;
  final String yearName;
  final RasiDetail rasi;

  RasiLanguage({
    this.rasiId = "",
    this.name = "",
    this.imageUrl = "",
    this.date = "",
    this.status = 0,
    this.yearName = "",
    required this.rasi,
  });

  factory RasiLanguage.fromJson(Map<String, dynamic>? json) {
    return RasiLanguage(
      rasiId: json?["rasiId"]?.toString() ?? "",
      name: json?["name"] ?? "",
      imageUrl: json?["imageUrl"] ?? "",
      date: json?["date"] ?? "",
      status: json?["status"] ?? 0,
      yearName: json?["yearName"] ?? "",
      rasi: RasiDetail.fromJson(json?["rasi"]),
    );
  }
}

class RasiDetail {
  final List<RasiItem> kiraganam;
  final List<RasiItem> kiraganamEye;
  final List<RasiItem> kiraganamEye2;
  final List<RasiItem> predictions;

  RasiDetail({
    this.kiraganam = const [],
    this.kiraganamEye = const [],
    this.kiraganamEye2 = const [],
    this.predictions = const [],
  });

  factory RasiDetail.fromJson(Map<String, dynamic>? json) {
    return RasiDetail(
      kiraganam: _parseList(json?["kiraganam"]),
      kiraganamEye: _parseList(json?["kiraganam_eye"]),
      kiraganamEye2: _parseList(json?["kiraganam_eye_2"]),
      predictions: _parseList(json?["predictions"]),
    );
  }

  static List<RasiItem> _parseList(dynamic list) {
    if (list is List) {
      return list.map((e) => RasiItem.fromJson(e)).toList();
    }
    return [];
  }
}

class Rasi {
  String? rasiId;
  String? name;
  String? imageUrl;
  // String? advantages;

  List<RasiItem>? kiraganam;
  List<RasiItem>? kiraganamEye;
  List<RasiItem>? kiraganamEye2;
  List<RasiItem>? palanigal;

  Rasi({
    this.rasiId,
    this.name,
    this.imageUrl,
    // this.advantages,
    this.kiraganam,
    this.kiraganamEye,
    this.kiraganamEye2,
    this.palanigal,
  });

  factory Rasi.fromJson(Map<String, dynamic> json) {
    return Rasi(
      rasiId: formatResponseData(json['rasiId'].toString()),
      name: formatResponseData(json['name']),
      imageUrl: formatResponseData(json['imageUrl']),
      // advantages: formatResponseData(json['advantages'] ?? json['நன்மைகள்']),
      kiraganam: _parseList(
        json['kiraganam'],
      ),
      kiraganamEye: _parseList(
        json['kiraganam_eye_2'],
      ),
      kiraganamEye2: _parseList(
        json['kiraganam_eye_2'],
      ),
      palanigal: _parseList(
        json['predictions'],
      ),
    );
  }

  static List<RasiItem> _parseList(dynamic value) {
    if (value is List) {
      return value.map((e) => RasiItem.fromJson(e)).toList();
    }
    return [];
  }
}

class RasiItem {
  final String title;
  final String value;

  RasiItem({
    required this.title,
    required this.value,
  });

  factory RasiItem.fromJson(Map<String, dynamic> json) {
    return RasiItem(
      title: json['title'] ?? '',
      value: json['value'] ?? '',
    );
  }
}
