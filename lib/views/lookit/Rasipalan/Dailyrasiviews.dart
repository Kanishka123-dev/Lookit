import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/Rasipalanmodal.dart';
import 'package:shimmer/shimmer.dart';

class Dailyrasiviews extends StatefulWidget {
  final Rasiid data;
  final String date;

  const Dailyrasiviews({Key? key, required this.data, required this.date})
      : super(key: key);

  @override
  _DailyrasiviewsState createState() => _DailyrasiviewsState();
}

class _DailyrasiviewsState extends State<Dailyrasiviews> {
  String month = "";
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print(widget.data.imageUrl);
    month = tamilEnglishMonth(widget.date.split("-")[1]);
    print(month);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          "இன்றைய ராசிபலன்",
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
      ),
      body: Column(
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
                      "${widget.data.name!} ராசி அன்பர்களே..!",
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
                      " ${month} ${widget.date.split("-")[2]} ${widget.date.split("-")[0]}",
                      style: GoogleFonts.anekTamil(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFD40000)),
                    ),
                  ),
                  widget.data.imageUrl! == null
                      ? SizedBox()
                      : shimmerImageCard(widget.data.imageUrl!),
                  SizedBox(
                    height: 10,
                  ),
                  widget.data.summary!.isNotEmpty
                      ? Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          child: Text(
                            widget.data.summary!,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.anekTamil(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColor.colorBlack),
                          ),
                        )
                      : SizedBox(),
                  widget.data!.isBlank! ? SizedBox() : TabelCard(widget.data),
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

Widget shimmerImageCard(String url) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 15),
    // height: 350,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
    ),
    child: CachedNetworkImage(
      imageUrl: url,
      memCacheWidth: 1080,
      fit: BoxFit.cover,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(color: Colors.grey.shade300),
      ),
      errorWidget: (context, url, error) =>
          Image.asset("assets/images/calenderimage/rasikattam.webp"),
    ),
    // child: Image.network(
    //   url,
    //   fit: BoxFit.contain,
    //   loadingBuilder: (context, child, loadingProgress) {
    //     if (loadingProgress == null) return child; // Image loaded

    //     return Shimmer.fromColors(
    //       baseColor: Colors.grey.shade300,
    //       highlightColor: Colors.grey.shade100,
    //       child: Container(
    //         color: Colors.grey.shade300,
    //       ),
    //     );
    //   },
    //   errorBuilder: (context, error, stackTrace) {
    //     return Container(
    //       color: Colors.grey.shade300,
    //       child: const Icon(Icons.broken_image, size: 40),
    //     );
    //   },
    // ),
  );
}

Widget TabelCard(Rasiid data) {
  return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      // height: 300,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // SizedBox(
          //   height: 10,
          // ),
          Container(
            // height: 300,
            height: 35,
            width: double.infinity,

            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            ),
            child: Center(
              child: Text(
                "மேலும் தகவல்கள்",
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColor.colorwhite),
              ),
            ),
          ),
          Tabelrow("அதிர்ஷ்ட திசை", data.luckyDr!),
          dashBoardDivider(),
          Tabelrow("அதிர்ஷ்ட எண்", data.luckyNumbers!),
          dashBoardDivider(),
          Tabelrow("அதிர்ஷ்ட நிறம் ", data.luckyColor!)
        ],
      ));
}

dashBoardDivider() {
  return Row(
    children: List.generate(
        150 ~/ 1,
        (index) => Expanded(
              child: Container(
                color: index % 2 == 0
                    ? Colors.transparent
                    : AppColor.colorbordercolor,
                height: 1,
              ),
            )),
  );
}

Widget Tabelrow(String title, String summary) {
  return Container(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      // margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),

      // height: 300,
      // width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFFD40000)),
          ),
          Text(
            summary,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColor.colorBlack),
          ),
        ],
      ));
}

String tamilEnglishMonth(String month) {
  switch (month) {
    case "01":
      return "ஜனவரி";
    case "02":
      return "பிப்ரவரி";
    case "03":
      return "மார்ச்";
    case "04":
      return "ஏப்ரல்";
    case "05":
      return "மே";
    case "06":
      return "ஜூன்";
    case "07":
      return "ஜூலை";
    case "08":
      return "ஆகஸ்ட்";
    case "09":
      return "செப்டம்பர்";
    case "10":
      return "அக்டோபர்";
    case "11":
      return "நவம்பர்";
    case "12":
      return "டிசம்பர்";

    default:
      return "";
  }
}
