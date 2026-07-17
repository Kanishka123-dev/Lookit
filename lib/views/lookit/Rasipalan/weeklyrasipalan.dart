import 'dart:io';
import 'dart:typed_data';
import 'package:lottie/lottie.dart';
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
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Dailyrasiviews.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class Weeklyrasipalan extends StatefulWidget {
  final String rasiid;
  final String date;
  final String title;

  const Weeklyrasipalan(
      {Key? key, required this.rasiid, required this.date, required this.title})
      : super(key: key);

  @override
  _WeeklyrasipalanState createState() => _WeeklyrasipalanState();
}

class _WeeklyrasipalanState extends State<Weeklyrasipalan> {
  String date = "";
  // DateFormat(AppDateUtils.DatePattern9).format(DateTime.now());
  String duration = "daily";
  // List<Rasii> rasidata = [];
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

    await APIServices().getAccessrasipalanweeklyapi(rasid, date).then(((value) {
      if (value.success == true && value.data.isNotEmpty) {
        setState(() {
          rasidatamain = value.data[0].rasi[0];

          // rasidatamain = rasidata[intinitailindex];
          isLoading = false;
          print(widget.rasiid);
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }));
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
          rasidatamain == null
              ? SizedBox.shrink()
              : InkWell(
                  onTap: () async {
                    String id = widget.rasiid;
                    String date = widget.date;
                    String rasiname =
                        "${rasidatamain!.name!} ராசி அன்பர்களே..!";
                    String monthname =
                        "${widget.date.split("==")[0]} முதல்${widget.date.split("==")[1]} வரை";

                    String slug = "https://readersmenu.com/rasi-details-weekly";
                    String imagePath = "assets/images/rasipalan/weekshare.webp";

                    if (!slug.contains("https://www")) {
                      slug = slug.replaceAll("https://", "https://www.");
                    }

                    // try {
                    // 🔹 Load image from assets
                    final ByteData data = await rootBundle.load(imagePath);
                    final Uint8List bytes = data.buffer.asUint8List();

                    // 🔹 Save to temp directory
                    final tempDir = await getTemporaryDirectory();
                    final file = File('${tempDir.path}/weeklyshare.png');
                    await file.writeAsBytes(bytes);

                    // 🔹 Share image + text
                    await Share.shareXFiles(
                      [XFile(file.path)],
                      text: "🔮 **$rasiname\n\n"
                          "✨ $monthname ராசிபலன்கள் பார்க்க 👇\n\n"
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
          : rasidatamain == null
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
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(vertical: 5.0),
                              alignment: Alignment.center,
                              width: double.infinity,
                              child: Text(
                                "${rasidatamain!.name!} ராசி அன்பர்களே..!",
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
                                "${widget.date.split("==")[0]} முதல்${widget.date.split("==")[1]} வரை",
                                style: GoogleFonts.anekTamil(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFD40000)),
                              ),
                            ),
                            shimmerImageCard(rasidatamain!.imageUrl ?? ""),
                            SizedBox(
                              height: 5,
                            ),
                            rasidatamain!.kiraganam!.isNotEmpty
                                ? formatTable(
                                    "கிரக அமைப்புகள்", rasidatamain!.kiraganam!)
                                : SizedBox(),
                            SizedBox(
                              height: 5,
                            ),
                            rasidatamain!.weeklyKiraganam!.isNotEmpty
                                ? formatTable("இந்த வார கிரக மாற்றம்",
                                    rasidatamain!.weeklyKiraganam!)
                                : SizedBox(),
                            SizedBox(
                              height: 5,
                            ),
                            formatTable("பலன்கள்", rasidatamain!.advantages!),
                            SizedBox(
                              height: 5,
                            ),
                            formatTable("வழிபாடு", rasidatamain!.prayers!),
                            SizedBox(
                              height: 50,
                            )
                          ],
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

Widget formatTable(String title, String desc) {
  return Container(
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

class Weeklyrasipalanmodal {
  final bool success;
  final String message;
  final List<Datum> data;

  Weeklyrasipalanmodal({
    required this.success,
    required this.message,
    required this.data,
  });

  factory Weeklyrasipalanmodal.fromJson(Map<String, dynamic> json) {
    return Weeklyrasipalanmodal(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data:
          (json["data"] as List?)?.map((x) => Datum.fromJson(x)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class Datum {
  final int id;
  final String date;
  final List<Rasi> rasi;

  Datum({
    required this.id,
    required this.date,
    required this.rasi,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json["id"] ?? 0,
      date: json["date"] ?? "",
      rasi:
          (json["rasi"] as List?)?.map((x) => Rasi.fromJson(x)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "date": date,
        "rasi": rasi.map((x) => x.toJson()).toList(),
      };
}

class Rasi {
  String? rasiId;
  String? name;
  String? kiraganam;
  String? weeklyKiraganam;
  String? advantages;
  String? prayers;
  String? imageUrl;

  Rasi({
    this.rasiId,
    this.name,
    this.kiraganam,
    this.weeklyKiraganam,
    this.advantages,
    this.prayers,
    this.imageUrl,
  });

  factory Rasi.fromJson(Map<String, dynamic> json) {
    return Rasi(
      rasiId: formatResponseData(json["rasiId"].toString()),
      name: formatResponseData(json["name"].toString()),
      kiraganam: formatResponseData(json["kiraganam"].toString()),
      weeklyKiraganam: formatResponseData(json["weekly_kiraganam"].toString()),
      advantages: formatResponseData(json["advantages"].toString()),
      prayers: formatResponseData(json["prayers"].toString()),
      imageUrl: formatResponseData(json["imageUrl"].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        "rasiId": rasiId,
        "name": name,
        "kiraganam": kiraganam,
        "weekly_kiraganam": weeklyKiraganam,
        "advantages": advantages,
        "prayers": prayers,
        "imageUrl": imageUrl,
      };
}
