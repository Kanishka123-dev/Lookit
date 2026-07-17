import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lottie/lottie.dart';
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

class Monthlyrasipalan extends StatefulWidget {
  final String rasiid;
  final String date;
  final String title;

  const Monthlyrasipalan(
      {Key? key, required this.rasiid, required this.date, required this.title})
      : super(key: key);

  @override
  _MonthlyrasipalanState createState() => _MonthlyrasipalanState();
}

class _MonthlyrasipalanState extends State<Monthlyrasipalan> {
  String date = "";
  // DateFormat(AppDateUtils.DatePattern9).format(DateTime.now());
  String duration = "daily";
  bool status = false;
  English? Englishmonthdata;
  English? tamilmonthdata;
  Rasi? rasidatamain;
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

  Future<void> getAccessvideos(String rasid, String date) async {
    setState(() {
      isLoading = true;
    });

    print("function triggered $rasid $date");

    try {
      final value =
          await APIServices().getAccessrasipalanmonthlyapi(rasid, date);

      print("bbb");

      if (!mounted) return;

      if (value != null && value.success == true && value.data != null) {
        setState(() {
          Englishmonthdata = value.data?.english;
          tamilmonthdata = value.data?.tamil;
          isLoading = false;
        });
      } else {
        setState(() {
          Englishmonthdata = null;
          tamilmonthdata = null;
          isLoading = false;
        });
      }
    } catch (e) {
      print("getAccessvideos error: $e");

      if (!mounted) return;

      setState(() {
        Englishmonthdata = null;
        tamilmonthdata = null;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenheight = MediaQuery.of(context).size.height;
    final screenwidth = MediaQuery.of(context).size.width;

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
                        : "${tamilmonthdata!.date!}";

                    String slug = "https://lookitapp.in/rasi-details-monthly";
                    String imagePath =
                        "assets/images/rasipalan/monthlyshare.webp";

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
                          "✨ $monthname மாத ராசிபலன்கள் பார்க்க 👇\n\n"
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
          ? Center(
              child: Container(
                  height: 250,
                  width: 250,
                  child: Center(
                      child: Lottie.asset("assets/lottie/rasipalanloading.json",
                          width: MediaQuery.of(context).size.width * 0.50,
                          height: MediaQuery.of(context).size.width * 0.50,
                          repeat: false))),
            )
          : (Englishmonthdata == null || tamilmonthdata == null)
              ? Center(
                  child: Container(
                    // color: AppColor.calenderprimay,
                    height: screenwidth * 0.60,
                    width: screenwidth * 0.80,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                              height: 150,
                              width: 150,
                              child: Center(
                                  child: Lottie.asset(
                                      "assets/lottie/Astrologyold.json",
                                      width: MediaQuery.of(context).size.width *
                                          0.50,
                                      height:
                                          MediaQuery.of(context).size.width *
                                              0.50,
                                      repeat: false))),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Text(
                            "🌟 ${widget.title} தகவல் இல்லை 🌟",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.anekTamil(
                              fontSize: 12,
                              height: 1.3,
                              color: AppColor.colorBlack,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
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
                                    "தமிழ் மாதம்",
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
                                    "ஆங்கில மாதம்",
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
                                        child: tamilmonthdata != null
                                            ? Center(
                                                child: Container(
                                                  // color: AppColor.calenderprimay,
                                                  height: screenwidth * 0.60,
                                                  width: screenwidth * 0.80,
                                                  child: Stack(
                                                    children: [
                                                      Align(
                                                        alignment:
                                                            Alignment.center,
                                                        child: Container(
                                                            height: 150,
                                                            width: 150,
                                                            child: Center(
                                                                child: Lottie.asset(
                                                                    "assets/lottie/Astrologyold.json",
                                                                    width: MediaQuery.of(context)
                                                                            .size
                                                                            .width *
                                                                        0.50,
                                                                    height: MediaQuery.of(context)
                                                                            .size
                                                                            .width *
                                                                        0.50,
                                                                    repeat:
                                                                        false))),
                                                      ),
                                                      Align(
                                                        alignment: Alignment
                                                            .bottomCenter,
                                                        child: Text(
                                                          "🌟 ${widget.title} தகவல் இல்லை 🌟",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: GoogleFonts
                                                              .anekTamil(
                                                            fontSize: 12,
                                                            height: 1.3,
                                                            color: AppColor
                                                                .colorBlack,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : _buildrasiSection(
                                                tamilmonthdata!),
                                      )
                                    : KeyedSubtree(
                                        key: const ValueKey('star'),
                                        child: Englishmonthdata != null
                                            ? Center(
                                                child: Container(
                                                  // color: AppColor.calenderprimay,
                                                  height: screenwidth * 0.60,
                                                  width: screenwidth * 0.80,
                                                  child: Stack(
                                                    children: [
                                                      Align(
                                                        alignment:
                                                            Alignment.center,
                                                        child: Container(
                                                            height: 150,
                                                            width: 150,
                                                            child: Center(
                                                                child: Lottie.asset(
                                                                    "assets/lottie/Astrologyold.json",
                                                                    width: MediaQuery.of(context)
                                                                            .size
                                                                            .width *
                                                                        0.50,
                                                                    height: MediaQuery.of(context)
                                                                            .size
                                                                            .width *
                                                                        0.50,
                                                                    repeat:
                                                                        false))),
                                                      ),
                                                      Align(
                                                        alignment: Alignment
                                                            .bottomCenter,
                                                        child: Text(
                                                          "🌟 ${widget.title} தகவல் இல்லை 🌟",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: GoogleFonts
                                                              .anekTamil(
                                                            fontSize: 12,
                                                            height: 1.3,
                                                            color: AppColor
                                                                .colorBlack,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : _buildStarSection(
                                                Englishmonthdata!),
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

Widget _buildrasiSection(English engmonth) {
  return engmonth.isBlank!
      ? Column(
          children: [Text("No data")],
        )
      : Column(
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
                "${engmonth.date} மாத ராசிபலன்கள்",
                style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD40000)),
              ),
            ),
            shimmerImageCard(engmonth.imageUrl ?? ""),
            SizedBox(
              height: 5,
            ),
            formatTable("கிரக அமைப்புகள்", engmonth.kiraganam!),
            SizedBox(
              height: 5,
            ),
            formatTable("வழிபாடு", engmonth.prayers!),
            SizedBox(
              height: 50,
            )
          ],
        );
}

Widget _buildStarSection(English engmonth) {
  return Column(
    children: [
      if (engmonth.name != null) ...[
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
      ],
      if (engmonth.date != null) ...[
        Container(
          padding: EdgeInsets.symmetric(vertical: 5.0),
          width: double.infinity,
          alignment: Alignment.center,
          child: Text(
            "${engmonth.date} மாத ராசிபலன்கள்",
            style: GoogleFonts.anekTamil(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFFD40000)),
          ),
        ),
      ],
      shimmerImageCard(engmonth.imageUrl ?? ""),
      SizedBox(
        height: 5,
      ),
      if (engmonth.kiraganam != null) ...[
        formatTable("கிரக அமைப்புகள்", engmonth.kiraganam!),
      ],
      SizedBox(
        height: 5,
      ),
      if (engmonth.prayers != null) ...[
        formatTable("வழிபாடு", engmonth.prayers!),
      ],
      SizedBox(
        height: 50,
      )
    ],
  );
}

Widget formatTable(String title, String desc) {
  return Container(
    alignment: Alignment.center,
    margin: EdgeInsets.symmetric(horizontal: 15),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "${title}: ",
            style: GoogleFonts.anekTamil(
              color: Color(0xFFD40000),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: desc,
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    ),
  );
}

class Monthlyrasipalanmodal {
  bool? success;
  String? message;
  Data? data;

  Monthlyrasipalanmodal({
    this.success,
    this.message,
    this.data,
  });

  factory Monthlyrasipalanmodal.fromJson(Map<String, dynamic> json) =>
      Monthlyrasipalanmodal(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data,
      };
}

class Data {
  English? tamil;
  English? english;

  Data({
    this.tamil,
    this.english,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        tamil: json["tamil"] != null
            ? English.fromJson(json["tamil"])
            : English.fromJson({}),
        english: json["english"] != null
            ? English.fromJson(json["english"])
            : English.fromJson({}),
      );

  Map<String, dynamic> toJson() => {
        "tamil": tamil?.toJson(),
        "english": english?.toJson(),
      };
}

class English {
  String? rasiId;
  String? name;
  String? kiraganam;
  String? prayers;
  String? imageUrl;
  String? date;

  English({
    this.rasiId,
    this.name,
    this.kiraganam,
    this.prayers,
    this.imageUrl,
    this.date,
  });

  factory English.fromJson(Map<String, dynamic> json) => English(
        rasiId: formatResponseData(json["rasiId"].toString()),
        name: formatResponseData(json["name"].toString()),
        kiraganam: formatResponseData(json["kiraganam"].toString()),
        prayers: formatResponseData(json["prayers"].toString()),
        imageUrl: formatResponseData(json["imageUrl"].toString()),
        date: formatResponseData(json["date"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "rasiId": rasiId,
        "name": name,
        "kiraganam": kiraganam,
        "prayers": prayers,
        "imageUrl": imageUrl,
        "date": date,
      };
}
