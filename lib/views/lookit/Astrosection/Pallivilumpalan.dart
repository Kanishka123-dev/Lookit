import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';

class Pallivilumpalan extends StatefulWidget {
  const Pallivilumpalan({Key? key}) : super(key: key);

  @override
  _PallivilumpalanState createState() => _PallivilumpalanState();
}

class _PallivilumpalanState extends State<Pallivilumpalan> {
  bool isLoading = false;
  List<Pallivilumpalanmodal> maniyadilengthdata = [];

  String imageString = '';

  Future<void> loadOfflineCommonInfo() async {
    setState(() {
      isLoading = true;
    });

    final String response = await rootBundle.loadString(
      'assets/json/manaiyadivilakkam.json',
    );
    final Map<String, dynamic> data = json.decode(response);
    print(data);
    final List<dynamic> horoAttributesJson = data['pallivilumpalankal'];

    // final imgstring = data['maniyadiimages'];

    setState(() {
      maniyadilengthdata = horoAttributesJson
          .map((json) => Pallivilumpalanmodal.fromJson(json))
          .toList();
      isLoading = false;
    });
  }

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
    loadOfflineCommonInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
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
          ? Center(child: fullScreenLoader())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    // height: 200,
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 15),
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
                              "பல்லி விழும் பலன்கள்",
                              style: GoogleFonts.anekTamil(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: AppColor.colorPrimary,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// ✅ ListView inside ScrollView
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                width: 0.5,
                                color: AppColor.colorbordercolor,
                              ),
                            ),
                          ),
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColor.calenderprimay,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(10),
                                    ),
                                    border: Border(
                                      top: BorderSide(
                                        width: 1,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      left: BorderSide(
                                        width: 1,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      right: BorderSide(
                                        width: 0.5,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    "பாகம்",
                                    textAlign: TextAlign.center,
                                    // overflow: TextOverflow.,
                                    style: GoogleFonts.anekTamil(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.colorwhite,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColor.calenderprimay,
                                    border: Border(
                                      top: BorderSide(
                                        width: 1,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      right: BorderSide(
                                        width: 0.5,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      left: BorderSide(
                                        width: 0.5,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    "இடப்பக்கம்",
                                    textAlign: TextAlign.center,
                                    // overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.anekTamil(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.colorwhite,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColor.calenderprimay,
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(10),
                                    ),
                                    border: Border(
                                      top: BorderSide(
                                        width: 1,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      right: BorderSide(
                                        width: 1,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      left: BorderSide(
                                        width: 0.5,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    "வலப்பக்கம்",
                                    textAlign: TextAlign.center,
                                    // overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.anekTamil(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.colorwhite,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                width: 1,
                                color: AppColor.colorbordercolor,
                              ),
                              top: BorderSide(
                                width: 1,
                                color: AppColor.colorbordercolor,
                              ),
                            ),
                          ),
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: maniyadilengthdata.length,
                            separatorBuilder: (context, index) {
                              return dashBoardDivider();
                            },
                            itemBuilder: (context, index) {
                              final item = maniyadilengthdata[index];
                              return formattable(item);
                            },
                          ),
                        ),
                      ],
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
            ),
    );
  }
}

formattable(Pallivilumpalanmodal item) {
  return Row(
    children: [
      Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(width: 1, color: AppColor.colorbordercolor),
              right: BorderSide(width: 0.5, color: AppColor.colorbordercolor),
            ),
          ),
          child: Text(
            item.partname!,
            textAlign: TextAlign.center,
            // overflow: TextOverflow.,
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColor.colorBlack,
            ),
          ),
        ),
      ),
      Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(width: 0.5, color: AppColor.colorbordercolor),
              left: BorderSide(width: 0.5, color: AppColor.colorbordercolor),
            ),
          ),
          child: Text(
            item.left!,
            textAlign: TextAlign.center,
            // overflow: TextOverflow.ellipsis,
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.colortextcolor,
            ),
          ),
        ),
      ),
      Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(width: 1, color: AppColor.colorbordercolor),
              left: BorderSide(width: 0.5, color: AppColor.colorbordercolor),
            ),
          ),
          child: Text(
            item.right!,
            textAlign: TextAlign.center,
            // overflow: TextOverflow.ellipsis,
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.colortextcolor,
            ),
          ),
        ),
      ),
    ],
  );
}

class Pallivilumpalanmodal {
  String? partname;
  String? left;
  String? right;

  Pallivilumpalanmodal({this.partname, this.left, this.right});

  factory Pallivilumpalanmodal.fromJson(Map<String, dynamic> json) =>
      Pallivilumpalanmodal(
        partname: json["partname"],
        left: json["left"],
        right: json["right"],
      );

  Map<String, dynamic> toJson() => {
    "partname": partname,
    "left": left,
    "right": right,
  };
}
