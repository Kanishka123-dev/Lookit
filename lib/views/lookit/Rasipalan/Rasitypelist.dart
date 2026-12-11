import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Monthlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Yearlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/rasicommon.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/weeklyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Templesection/luckyrasitemple.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/sanipeyarchi.dart';

class Rasitypelist extends StatefulWidget {
  final String pagetitle;
  final String Rasitypelist3;

  Rasitypelist({
    super.key,
    required this.pagetitle,
    required this.Rasitypelist3,
  });

  @override
  _RasitypelistState createState() => _RasitypelistState();
}

class _RasitypelistState extends State<Rasitypelist> {
  String rasipalantype = "";

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    rasipalantype = widget.Rasitypelist3;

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

  String getWeeklyDateRange() {
    DateTime now = DateTime.now();
    DateTime startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    DateTime endOfWeek = startOfWeek.add(Duration(days: 6));

    String formattedStart = DateFormat('yyyy-MM-dd').format(startOfWeek);
    String formattedEnd = DateFormat('yyyy-MM-dd').format(endOfWeek);

    print("$formattedStart==$formattedEnd");
    return "$formattedStart==$formattedEnd";
  }

  @override
  void dispose() {
    super.dispose();
    _bannerAd.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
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
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10),
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
                widget.pagetitle,
                style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColor.colorPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    // margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    padding: EdgeInsets.only(top: 10),
                    child: Wrap(
                      children: List.generate(Constants.listRasiMenus.length, (
                        index,
                      ) {
                        return InkWell(
                          onTap: () {
                            String mainDate;

                            if (rasipalantype == "daily") {
                              mainDate = AppDateUtils.getCurrentTime(
                                AppDateUtils.DatePattern20,
                              );
                            } else if (rasipalantype == "monthly") {
                              mainDate = AppDateUtils.getCurrentTime(
                                AppDateUtils.DatePattern21,
                              );
                            } else if (rasipalantype == "weekly") {
                              mainDate = getWeeklyDateRange();
                            } else if (rasipalantype == "yearly") {
                              mainDate = AppDateUtils.getCurrentTime(
                                AppDateUtils.DatePattern23, // ✅ YEAR format
                              );
                            } else {
                              mainDate = AppDateUtils.getCurrentTime(
                                AppDateUtils.DatePattern13,
                              );
                            }

                            if (rasipalantype == "monthly") {
                              // Monthly
                              navigatePush(
                                context,
                                Monthlyrasipalan(
                                  date: mainDate,
                                  rasiid: Constants.listRasiMenus[index].object,
                                  title: widget.pagetitle,
                                ),
                              );
                            } else if (widget.Rasitypelist3 == "sani") {
                              navigatePush(context, Sanipeyarchi(id: index));
                            } else if (widget.Rasitypelist3 == "rasicommon") {
                              navigatePush(context, Rasicommon(id: index));
                            } else if (widget.Rasitypelist3 == "rasitemple") {
                              navigatePush(
                                context,
                                Luckyrasitempleview(zodiacsign: index),
                              );
                            } else if (widget.Rasitypelist3 == "weekly") {
                              navigatePush(
                                context,
                                Weeklyrasipalan(
                                  date: mainDate,
                                  rasiid: Constants.listRasiMenus[index].object,
                                  title: widget.pagetitle,
                                ),
                              );
                            } else if (widget.Rasitypelist3 == "yearly") {
                              navigatePush(
                                context,
                                Yearlyrasipalan(
                                  date: mainDate,
                                  rasiid: Constants.listRasiMenus[index].object,
                                  title: widget.pagetitle,
                                ),
                              );
                            }
                          },
                          child: buildGridViewLayout(
                            Constants.listRasiMenus[index],
                            screenWidth,
                            3,
                          ),
                        );
                      }),
                    ),
                  ),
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
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
          // SizedBox(height: 15),
          // if (_isBannerAdReady && _bannerAd != null)
          //   Container(
          //     width: double.infinity,
          //     alignment: Alignment.center,
          //     padding: const EdgeInsets.symmetric(vertical: 5),
          //     decoration: BoxDecoration(
          //       color: Colors.white,
          //       border: Border(
          //         top: BorderSide(color: AppColor.colorbordercolor, width: 0.5),
          //       ),
          //     ),
          //     child: SizedBox(
          //       width: _bannerAd!.size.width.toDouble(),
          //       height: _bannerAd!.size.height.toDouble(),
          //       child: AdWidget(ad: _bannerAd!),
          //     ),
          //   ),
          SizedBox(height: 40),
        ],
      ),
    );
  }
}

buildGridViewLayout(Menu subMenu, double screenWidth, int len) {
  return Container(
    width: (screenWidth) / len,

    // height: 115,
    child: Container(
      // padding: EdgeInsets.all(),
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      padding: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
      ),
      child: Column(
        children: [
          Image.asset(subMenu.image.toString(), height: 50, width: 50),
          SizedBox(height: 5),
          Text(
            subMenu.title.toString(),
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

class LuckyStoneResponse {
  final Map<String, LuckyStoneModel> luckystone;

  LuckyStoneResponse({required this.luckystone});

  factory LuckyStoneResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, LuckyStoneModel> data = {};
    json['luckystone'].forEach((key, value) {
      data[key] = LuckyStoneModel.fromJson(value);
    });
    return LuckyStoneResponse(luckystone: data);
  }
}

class LuckyStoneModel {
  final String luckystone;
  final String luckycolor;
  final String luckyday;
  final String luckynumber;

  LuckyStoneModel({
    required this.luckystone,
    required this.luckycolor,
    required this.luckyday,
    required this.luckynumber,
  });

  factory LuckyStoneModel.fromJson(Map<String, dynamic> json) {
    return LuckyStoneModel(
      luckystone: json['luckystone'] ?? '',
      luckycolor: json['luckycolor'] ?? '',
      luckyday: json['luckyday'] ?? '',
      luckynumber: json['luckynumber'] ?? '',
    );
  }
}
