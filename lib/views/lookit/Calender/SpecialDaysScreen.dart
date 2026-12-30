import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomMonthlyCalender.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../../core/utils/AppDateUtils.dart';
import '../../../core/utils/Support.dart';
import '../../../core/widgets/WidgetSupport.dart';
import '../../../core/widgets/WidgetText.dart';
import '../../../models/offline_viradham_festival_model.dart';

class SpecialDaysScreen extends StatefulWidget {
  final String name;
  final String object;

  const SpecialDaysScreen({
    super.key,
    required this.name,
    required this.object,
  });

  @override
  State<SpecialDaysScreen> createState() => _SpecialDaysScreenState();
}

class _SpecialDaysScreenState extends State<SpecialDaysScreen> {
  List<SpecialDaysData> listSpecialDays = [];
  List<ModelSpecialDaysFormatList> listFormatSpecialDays = [];
  List<ReligionFestivalData> offlineAllSpecialDaysList = [];
  String year = AppDateUtils.getCurrentTime("yyyy");
  String objectJson = '';
  String screenName = '';
  String dropdownvalue = '2026';

  Future<void> loadOfflineRashiInfo() async {
    final String response = await rootBundle.loadString(
      'assets/json/viradhamFestivalsJson/viradhamfestivals.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> religionBirthDayJson = data['birthdays'];
    final List<dynamic> religionSpecialDayJson = data['specialDays'];

    offlineAllSpecialDaysList.clear();
    setState(() {
      if (objectJson == "specialDays") {
        listSpecialDays = religionSpecialDayJson
            .map((json) => SpecialDaysData.fromJson(json))
            .toList();
      }
      if (objectJson == "birthdays") {
        listSpecialDays = religionBirthDayJson
            .map((json) => SpecialDaysData.fromJson(json))
            .toList();
      }
    });
    formatFilterData(year);
  }

  List<SpecialDaysData> listJan = [];
  List<SpecialDaysData> listFeb = [];
  List<SpecialDaysData> listMar = [];
  List<SpecialDaysData> listApr = [];
  List<SpecialDaysData> listMay = [];
  List<SpecialDaysData> listJun = [];
  List<SpecialDaysData> listJul = [];
  List<SpecialDaysData> listAug = [];
  List<SpecialDaysData> listSep = [];
  List<SpecialDaysData> listOct = [];
  List<SpecialDaysData> listNov = [];
  List<SpecialDaysData> listDec = [];

  formatFilterData(String year) {
    setState(() {
      // listFormatSpecialDays.clear();
      listJan.clear();
      listFeb.clear();
      listMar.clear();
      listApr.clear();
      listMay.clear();
      listJun.clear();
      listJul.clear();
      listAug.clear();
      listSep.clear();
      listOct.clear();
      listNov.clear();
      listDec.clear();

      for (int i = 0; i < listSpecialDays.length; i++) {
        if (listSpecialDays[i].month == "January") {
          listJan.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "February") {
          listFeb.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "March") {
          listMar.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "April") {
          listApr.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "May") {
          listMay.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "June") {
          listJun.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "July") {
          listJul.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "August") {
          listAug.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "September") {
          listSep.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "October") {
          listOct.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "November") {
          listNov.add(listSpecialDays[i]);
        }
        if (listSpecialDays[i].month == "December") {
          listDec.add(listSpecialDays[i]);
        }
      }
    });
  }

  int selectedMonthId = DateTime.now().month - 1;

  List<SpecialDaysData> selectedMonthList = [];

  void onMonthSelected(int monthId) {
    setState(() {
      selectedMonthId = monthId;
      selectedMonthList = getMonthList(monthId);
    });
  }

  List<SpecialDaysData> getMonthList(int monthId) {
    switch (monthId) {
      case 0:
        return listJan;
      case 1:
        return listFeb;
      case 2:
        return listMar;
      case 3:
        return listApr;
      case 4:
        return listMay;
      case 5:
        return listJun;
      case 6:
        return listJul;
      case 7:
        return listAug;
      case 8:
        return listSep;
      case 9:
        return listOct;
      case 10:
        return listNov;
      case 11:
        return listDec;
      default:
        return [];
    }
  }

  int selectedYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );
  late TabController tabController;
  int calenderMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int calenderYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );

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
    objectJson = widget.object;
    screenName = widget.name;
    selectedMonthId = DateTime.now().month - 1;
    selectedMonthList = getMonthList(selectedMonthId);
    loadOfflineRashiInfo();
    _loadBannerAd();
    super.initState();
  }

  static const List<String> _dropdownItems = ['2025', '2026', '2027'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.name,
          style: GoogleFonts.anekTamil(
            fontSize: 18,
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w600,
          ),
        ),

        // centerTitle: true,
        leading: IconButton(
          onPressed: () {
            navigatePop(context);
          },
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
        ),
      ),

      // appBar: AppBar(
      // backgroundColor: AppColor.colorWhite,
      // shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
      // surfaceTintColor: AppColor.colorWhite,
      // elevation: 3,
      // leading: IconButton(
      //     icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
      //     onPressed: () {
      //       Get.back();
      //     }),
      // title: SizedBox(
      //     child: Column(children: [
      //   Text("மக்கள் நாட்காட்டி",
      //       style: AppStyle.whithe14
      //           .copyWith(fontSize: 20, color: AppColor.colorPrimary)),
      // ]))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColor.calenderprimay,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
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
                            padding: EdgeInsets.symmetric(horizontal: 2),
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
                        child: Text(items, style: AppStyle.colorBlack12),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        formatFilterData(dropdownvalue);
                      });
                    },
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: Constants.MonthPickerData.map((month) {
                        final bool isSelected = selectedMonthId == month.id;

                        return GestureDetector(
                          onTap: () => onMonthSelected(month.id),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.calenderprimay
                                  : AppColor.colorWhite,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.calenderprimay
                                    : AppColor.colorbordercolor,
                              ),
                            ),
                            child: Text(
                              month.tmMonth, // ✅ Tamil month
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          selectedMonthList.isNotEmpty
              ? Container(
                  margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 25,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFF13294B),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      englishToTamilMonth(selectedMonthList[0].month!),
                      style: GoogleFonts.anekTamil(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              : SizedBox(),
          selectedMonthList.isEmpty
              ? const Center(child: Text("தகவல் இல்லை"))
              : Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) {
                      return SizedBox(height: 15);
                    },
                    padding: EdgeInsets.zero,
                    itemCount: selectedMonthList.length,
                    itemBuilder: (context, index) {
                      final listlength = selectedMonthList.length;
                      return virathamCard(
                        selectedMonthList[index],
                        dropdownvalue,
                      );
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
                  top: BorderSide(color: AppColor.colorbordercolor, width: 0.5),
                ),
              ),
              child: SizedBox(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            ),
          SizedBox(height: 45),
        ],
      ),
    );
  }

  Widget virathamCard(SpecialDaysData data, String dropdownvalue) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        color: AppColor.colorboxcolor,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 5.0,
              horizontal: 10.0,
            ),
            child: Text(
              " ${convertTamilDate(data.tamilEngText.toString())}-$dropdownvalue",
              style: GoogleFonts.anekTamil(
                color: AppColor.colortextcolor,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          dashBoardDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 10.0,
            ),
            child: Text(
              data.leaderName!,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                color: objectJson == "birthdays"
                    ? Color(0xFFC55255)
                    : AppColor.colorBlack,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (objectJson == "birthdays") ...[
            dashBoardDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 10.0,
                horizontal: 10.0,
              ),
              child: Text(
                data.leaderRole!,
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  color: AppColor.colorBlack,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String convertTamilDate(String input) {
  final parts = input.trim().split(RegExp(r'\s+'));
  if (parts.length != 2) return input;

  final day = parts[0].padLeft(2, '0');
  final monthTamil = parts[1];

  const tamilMonths = {
    "ஜனவரி": "01",
    "பிப்ரவரி": "02",
    "மார்ச்": "03",
    "ஏப்ரல்": "04",
    "மே": "05",
    "ஜூன்": "06",
    "ஜூலை": "07",
    "ஆகஸ்ட்": "08",
    "செப்டம்பர்": "09",
    "அக்டோபர்": "10",
    "நவம்பர்": "11",
    "டிசம்பர்": "12",
  };

  final month = tamilMonths[monthTamil] ?? "00";
  return "$day-$month";
}

String englishToTamilMonth(String engMonth) {
  const monthMap = {
    "January": "ஜனவரி",
    "February": "பிப்ரவரி",
    "March": "மார்ச்",
    "April": "ஏப்ரல்",
    "May": "மே",
    "June": "ஜூன்",
    "July": "ஜூலை",
    "August": "ஆகஸ்ட்",
    "September": "செப்டம்பர்",
    "October": "அக்டோபர்",
    "November": "நவம்பர்",
    "December": "டிசம்பர்",
  };

  return monthMap[engMonth] ?? engMonth;
}
