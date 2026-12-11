import 'dart:convert';
import 'dart:ffi';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ModelChandrastamam.dart';
import 'package:makkalcalendar/models/RasiModel.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Chandrastamamlayout extends StatefulWidget {
  Chandrastamamlayout({super.key});

  @override
  State<Chandrastamamlayout> createState() => _ChandrastamamlayoutState();
}

class _ChandrastamamlayoutState extends State<Chandrastamamlayout> {
  bool _isMonthLoading = false;
  bool status = true;
  bool isListLoading = false;
  List<RasiModel> rasiInfoList = [];
  List<RasiModel> nakInfoList = [];
  String dropdownvalue = AppDateUtils.getCurrentTime("yyyy");
  static const List<String> _dropdownItems = ['2024', '2025', '2026'];
  int cureentIndex = 0;
  String selectedRasi = 'மேஷம்';
  String selectedNak = 'அசுவினி';
  var curretnYear = DateTime.now().year;

  var dataChandrastamam = ModelChandrastamam(
    chandrastamamRasi: [],
    chandrastamamNak: [],
  );
  List<ChandrastamamRasi> listChandrastamamRasiData = [];
  List<ChandrastamamNak> listChandrastamamNakData = [];

  Future<void> loadChandrastamam(String year) async {
    listChandrastamamRasiData.clear();
    listChandrastamamNakData.clear();
    await rootBundle
        .loadString('assets/json/chandrastamamJson/chandrastamam.json')
        .then((value) {
          final String jsonString = value;
          final jsonData = json.decode(jsonString);
          dataChandrastamam = ModelChandrastamam.fromJson(jsonData);
          filterChandrastamamRasi(year);
          filterChandrastamamNak(year);
        });
  }

  filterChandrastamamRasi(String year) {
    setState(() {
      listChandrastamamRasiData.clear();

      listChandrastamamRasiData = dataChandrastamam.chandrastamamRasi
          .where(
            (item) =>
                (item.rashiName.toString().toLowerCase() ==
                    selectedRasi.toLowerCase() &&
                item.year.toString() == year),
          )
          .toList();
    });
  }

  filterChandrastamamNak(String year) {
    setState(() {
      listChandrastamamNakData.clear();

      listChandrastamamNakData = dataChandrastamam.chandrastamamNak
          .where(
            (item) =>
                (item.starName.toString().toLowerCase() ==
                    selectedNak.toLowerCase() &&
                item.year.toString() == year),
          )
          .toList();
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
    rasiInfoList = getFormatRasiList();
    nakInfoList = getFormatNakList();
    loadChandrastamam(dropdownvalue);
    _loadBannerAd();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "சந்திராஷ்டமம்",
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
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColor.colorGraydarkscale,
              borderRadius: BorderRadius.circular(5),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = true;
                      });
                    },
                    child: AnimatedContainer(
                      height: 35,
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: status
                            ? AppColor.calenderprimay
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: Text(
                          "சந்திராஷ்டமம் - ராசி",
                          style: GoogleFonts.anekTamil(
                            fontSize: 12,
                            color: status
                                ? AppColor.colorwhite
                                : AppColor.colorBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = false;
                      });
                    },
                    child: AnimatedContainer(
                      height: 35,
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: !status
                            ? AppColor.calenderprimay
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: Text(
                          "சந்திராஷ்டமம் - நட்சத்திரம்",
                          style: GoogleFonts.anekTamil(
                            fontSize: 10,
                            color: !status
                                ? AppColor.colorwhite
                                : AppColor.colorBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            width: double.infinity,
            child: Text(
              "(உங்கள் ராசி & நட்சத்திரத்துக்கு வரும் சந்திராஷ்டமம் - ஒரே பார்வையில்)",
              style: GoogleFonts.anekTamil(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 100),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeOut,
                transitionBuilder: (child, animation) {
                  final beginOffset = status
                      ? const Offset(1.0, 0.0)
                      : const Offset(1.0, 0.0);
                  final offsetAnimation = Tween<Offset>(
                    begin: beginOffset,
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOut)).animate(animation);

                  return SlideTransition(
                    position: offsetAnimation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                // Use different keys so AnimatedSwitcher can detect real changes
                child: status
                    ? KeyedSubtree(
                        key: const ValueKey('rasi'),
                        child: formatTab1(),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('star'),
                        child: formatTab2(),
                      ),
              ),
            ),
          ),
          if (_isBannerAdReady && _bannerAd != null)
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColor.colorbordercolor, width: 0.5),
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

    // Container(
    //     height: MediaQuery.of(context).size.height,
    //     color: AppColor.colorwhite,
    //     child:

    //      TabBarView(
    //         physics: const NeverScrollableScrollPhysics(),
    //         children: [
    //           formatTab1(),
    //           formatTab2(),
    //         ])
    //         )));
  }

  formatTab1() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: AppColor.colorwhite,
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                  text: "Select Year",
                  style: AppStyle.txtTitle.copyWith(fontSize: 18),
                ),
                Spacer(),
                Container(
                  height: 35,
                  color: AppColor.calenderprimay,
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(color: AppColor.colorwhite),
                    ),
                    underline: SizedBox.shrink(),
                    value: dropdownvalue,
                    selectedItemBuilder: (BuildContext context) {
                      return _dropdownItems.map((String value) {
                        return Container(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              value,
                              style: TextStyle(color: AppColor.colorWhite),
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _dropdownItems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Text(
                          items,
                          style: GoogleFonts.poppins(
                            color: AppColor.colorBlack,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        filterChandrastamamRasi(dropdownvalue);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 95,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: rasiInfoList.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            cureentIndex = index;
                            selectedRasi = rasiInfoList[index].name.toString();
                            filterChandrastamamRasi(dropdownvalue);
                          });
                        },
                        child: Container(
                          width: 80,
                          height: 80,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          padding: EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1,
                              color: AppColor.colorbordercolor,
                            ),
                            color: AppColor.colorboxcolor,
                            // color: (selectedRasi !=
                            //         rasiInfoList[index].name)
                            //     ? AppColor.silverLightB
                            //     : AppColor.colorfourthPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Image.asset(
                                (selectedRasi == rasiInfoList[index].name)
                                    ? rasiInfoList[index].activeImage.toString()
                                    : rasiInfoList[index].inActiveImage
                                          .toString(),
                                height: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                rasiInfoList[index].name.toString(),
                                style: GoogleFonts.anekTamil(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color:
                                      (selectedRasi == rasiInfoList[index].name)
                                      ? AppColor.colorBlack
                                      : Color(0xFF808080),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                if (listChandrastamamRasiData.length == 0) ...[
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.2,
                    ),
                    child: Text(
                      'No data found',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                  ),
                ],
                ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  itemCount: listChandrastamamRasiData.length,
                  itemBuilder: (context, index) {
                    final rasidata = listChandrastamamRasiData[index];
                    return Padding(
                      padding: const EdgeInsets.only(
                        top: 10,
                        left: 10,
                        right: 10,
                      ),
                      child: formatdatebox(rasidata),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  formatdatebox(ChandrastamamRasi rasidata) {
    return Container(
      decoration: BoxDecoration(
        // color: Color(0xFFE9F9B0).withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
      ),
      child: Column(
        children: [
          Container(
            height: 40,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Text(
              rasidata.month,
              style: GoogleFonts.anekTamil(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColor.colorwhite,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Container(
                  child: Column(
                    children: [
                      SizedBox(height: 3),
                      Text(
                        "தொடங்கும் நாள் நேரம்",
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFC55255),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        rasidata.startDate.toString(),
                        style: GoogleFonts.anekTamil(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColor.colorBlack,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        rasidata.startTime.toString(),
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                      ),
                      SizedBox(height: 3),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "முடியும் நாள் நேரம்",
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFC55255),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        rasidata.endDate.toString(),
                        style: GoogleFonts.anekTamil(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColor.colorBlack,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        rasidata.endTime.toString(),
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      //  Row(
      //   mainAxisAlignment: MainAxisAlignment.center,
      //   children: [
      // Container(
      //     width: 110,

      //     child: Center(
      //         child: Text(rasidata.month,
      //             // listChandrastamamRasiData[index]
      //             //     .month
      //             //     .toString()
      //             //     ,
      //             style: AppStyle.txtHeader.copyWith(
      //                 color: AppColor.colorWhite,
      //                 fontWeight: FontWeight.bold)))),
      // Expanded(
      //   child: Padding(
      //     padding: const EdgeInsets.all(3),
      //     child: Container(
      //         alignment: Alignment.center,
      //         child: Column(children: [
      //           Padding(
      //             padding: const EdgeInsets.symmetric(horizontal: 5),
      //             child: Row(children: [
      //               Expanded(
      //                 child: appTextWithImage(
      //                   text: rasidata.startDate.toString(),
      //                   style: AppStyle.txtFieldValue,
      //                   prefix: Padding(
      //                     padding: const EdgeInsets.only(right: 8.0),
      //                     child: Image.asset(AppImage.icon_date_fill,
      //                         height: 15, color: AppColor.colorsecondPrimary),
      //                   ),
      //                 ),
      //               ),
      //               Expanded(
      //                 child: appTextWithImage(
      //                   text: rasidata.startTime.toString(),
      //                   style: AppStyle.txtFieldValue,
      //                   prefix: Padding(
      //                     padding: const EdgeInsets.only(right: 8.0),
      //                     child: Image.asset(AppImage.ic_time,
      //                         height: 15, color: AppColor.colorsecondPrimary),
      //                   ),
      //                 ),
      //               )
      //             ]),
      //           ),
      //           Divider(),
      //           Padding(
      //             padding: const EdgeInsets.symmetric(horizontal: 5),
      //             child: Row(children: [
      //               Expanded(
      //                 child: appTextWithImage(
      //                   text: rasidata.endDate.toString(),
      //                   style: AppStyle.txtFieldValue,
      //                   prefix: Padding(
      //                     padding: const EdgeInsets.only(right: 8.0),
      //                     child: Image.asset(AppImage.icon_date_fill,
      //                         height: 15, color: AppColor.colorsecondPrimary),
      //                   ),
      //                 ),
      //               ),
      //               Expanded(
      //                 child: appTextWithImage(
      //                   text: rasidata.endTime.toString(),
      //                   style: AppStyle.txtFieldValue,
      //                   prefix: Padding(
      //                     padding: const EdgeInsets.only(right: 8.0),
      //                     child: Image.asset(AppImage.ic_time,
      //                         height: 15, color: AppColor.colorsecondPrimary),
      //                   ),
      //                 ),
      //               )
      //             ]),
      //           ),
      //         ])),
      //   ),
      // )
      // ]),
    );
  }

  formatTab2() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                  text: "Select Year",
                  style: AppStyle.txtTitle.copyWith(fontSize: 18),
                ),
                Spacer(),
                Container(
                  height: 35,
                  color: AppColor.calenderprimay,
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorWhite,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(color: AppColor.colorWhite),
                    ),
                    underline: SizedBox.shrink(),
                    value: dropdownvalue,
                    selectedItemBuilder: (BuildContext context) {
                      return _dropdownItems.map((String value) {
                        return Container(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              value,
                              style: GoogleFonts.poppins(
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _dropdownItems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Text(
                          items,
                          style: GoogleFonts.poppins(
                            color: AppColor.colorBlack,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        filterChandrastamamNak(dropdownvalue);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: nakInfoList.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            cureentIndex = index;
                            selectedNak = nakInfoList[index].name.toString();
                            filterChandrastamamNak(dropdownvalue);
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: (selectedNak != nakInfoList[index].name)
                                ? AppColor.silverLightB
                                : AppColor.calenderprimay,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Text(
                                nakInfoList[index].name.toString(),
                                style: AppStyle.txtFieldHeader.copyWith(
                                  fontSize: 13,
                                  color:
                                      (selectedNak == nakInfoList[index].name)
                                      ? AppColor.colorWhite
                                      : AppColor.colorBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                if (listChandrastamamNakData.length == 0) ...[
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.2,
                    ),
                    child: Text(
                      'No data found',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                  ),
                ],
                ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  itemCount: listChandrastamamNakData.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        top: 10,
                        left: 5,
                        right: 5,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFE9F9B0).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppColor.calenderprimay,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(5.0),
                                  topRight: Radius.circular(5.0),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  listChandrastamamNakData[index].month
                                      .toString(),
                                  style: AppStyle.txtHeader.copyWith(
                                    color: AppColor.colorWhite,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: AppColor.colorwhite,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(5.0),
                                  bottomRight: Radius.circular(5.0),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    child: appTextWithImage(
                                      text: listChandrastamamNakData[index].days
                                          .toString(),
                                      style: AppStyle.txtFieldHeader,
                                      prefix: Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8.0,
                                        ),
                                        child: Image.asset(
                                          AppImage.icon_date_fill,
                                          height: 20,
                                          color: AppColor.calenderprimay,
                                        ),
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
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
