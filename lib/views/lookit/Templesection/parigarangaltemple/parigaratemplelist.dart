import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/function/parigarangal.dart';
import 'package:makkalcalendar/models/rasipalanmodals/parigaratemple.dart';
import 'package:makkalcalendar/views/Screen2025/ScreenDetails2025.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigramtempleview.dart';
import 'package:path/path.dart';

class Parigaratemplelist extends StatefulWidget {
  final String parigarameng;
  final String parigaramtam;

  const Parigaratemplelist({
    super.key,
    required this.parigarameng,
    required this.parigaramtam,
  });

  @override
  State<Parigaratemplelist> createState() => _ParigaratemplelistState();
}

class _ParigaratemplelistState extends State<Parigaratemplelist> {
  String parigrameng = '';
  bool isLoading = false;
  List<Parigarangaltemple> templeData = [];

  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  void _loadBannerAd() {
    _bannerAd = AdMobHelper.createBannerAd3(
      onLoaded: () {
        if (!mounted) return;

        setState(() {
          _isBannerAdReady = true;
        });

        debugPrint("Calendar Home Banner Ad Loaded");
      },
      onFailed: (error) {
        debugPrint("Calendar Home Banner Failed: $error");

        if (!mounted) return;

        setState(() {
          _isBannerAdReady = false;
          _bannerAd = null;
        });
      },
    );

    _bannerAd!.load();
  }

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    setState(() {
      parigrameng = widget.parigarameng;
    });
    getAccessstemplemenulist();
    // loadJsonData();
  }

  getAccessstemplemenulist() async {
    setState(() {
      isLoading = true;
    });

    // print("Function triggered");
    // print(parigrameng);

    APIServices().getparigaram().then((response) {
      // print("Response: $response");
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey(parigrameng)) {
        List<dynamic> selectedDateData = decodedData[parigrameng];
        // print("selectedDateData: $selectedDateData");
        setState(() {
          templeData = selectedDateData
              .map((item) => Parigarangaltemple.fromJson(item))
              .toList();
          isLoading = false;
        });
        // print("godbytemple: $templeData");
      } else {
        setState(() {
          templeData = []; // Handle invalid type
        });
      }
    });
  }

  // Future<void> loadJsonData() async {
  //   setState(() {
  //     isLoading = true;
  //   });

  //   try {
  //     print("Function triggered");
  //     String data = await rootBundle
  //         .loadString('assets/json/extraJson/parigaratemplelist.json');
  //     Map<String, dynamic> jsonData = jsonDecode(data);
  //     print(parigrameng);
  //     List<dynamic> parigaramList = jsonData[parigrameng] ?? [];
  //     print(parigaramList);
  //     setState(() {
  //       templeData =
  //           parigaramList.map((item) => ChildBlessing.fromJson(item)).toList();
  //       print(templeData);
  //     });
  //   } catch (e) {
  //     print("Error loading JSON: $e");
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: GoogleFonts.anekTamil(
            fontSize: 15,
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppColor.colorPrimary),
            )
          : templeData.isEmpty
          ? Center(
              child: Text(
                "தகவல் இல்லை",
                style: AppStyle.textStyleSemiBold.copyWith(
                  color: AppColor.colorBlack,
                  fontSize: 15,
                ),
              ),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  padding: EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: Color(0xFFEEDBFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColor.colorPrimary.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      widget.parigaramtam,
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: templeData.length,
                    itemBuilder: (context, index) {
                      var item = templeData[index];
                      return formatcontainertemplist(context, item);
                    },
                  ),
                ),
                SizedBox(height: 15),
                if (_isBannerAdReady && _bannerAd != null)
                  Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(
                          color: AppColor.colorbordercolor,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: _bannerAd!.size.width.toDouble(),
                      height: _bannerAd!.size.height.toDouble(),
                      child: AdWidget(ad: _bannerAd!),
                    ),
                  ),
                SizedBox(height: 40),
              ],
            ),
    );
  }
}

formatPageHeadertitle2(String title) {
  return Container(
    width: double.maxFinite,
    decoration: BoxDecoration(color: AppColor.brownyellow),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            title,
            style: AppStyle.textStyleSemiBold.copyWith(
              color: AppColor.colorBlack,
              fontSize: 15,
            ),
          ),
        ],
      ),
    ),
  );
}

formatcontainertemplist(BuildContext context, Parigarangaltemple item) {
  String templename = item.kovilname ?? "";
  String location = item.location ?? "";
  return InkWell(
    onTap: () {
      navigatePush(context, Parigramtempleview(item: item));
    },
    child: Container(
      width: double.maxFinite,
      margin: EdgeInsets.all(10),

      // padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColor.colorboxcolor,
        border: Border.all(color: AppColor.colorbordercolor, width: 1.0),
        borderRadius: BorderRadius.circular(5),
      ),
      // height: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.maxFinite,
            height: 60,
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(3),
                topRight: Radius.circular(3),
              ),
            ),
            child: Center(
              child: Text(
                templename,
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  color: AppColor.colorwhite,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          Container(
            height: 40,
            width: double.maxFinite,
            padding: const EdgeInsets.only(
              left: 10,
              right: 10,
              top: 5,
              bottom: 5,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon(
                      //   Icons.location_pin,
                      //   color: AppColor.colorRed,
                      //   size: 18,
                      // ),
                      Text(
                        location,
                        style: GoogleFonts.anekTamil(
                          color: Color(0xFFC55255),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  // padding: EdgeInsets.all(5.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    color: AppColor.colorboxcolor,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
