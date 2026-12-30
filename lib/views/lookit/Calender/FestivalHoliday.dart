import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/models/ModelHolidaysList.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:makkalcalendar/models/ModelVirathaDhinamList.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../../core/utils/AppDateUtils.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Support.dart';
import '../../../core/widgets/WidgetSupport.dart';
import '../../../core/widgets/WidgetText.dart';
import '../../DayCalendarScreen.dart';

class FestivalHoliday extends StatefulWidget {
  final String name;
  final String object;

  const FestivalHoliday({super.key, required this.name, required this.object});

  @override
  State<FestivalHoliday> createState() => _FestivalHolidayState();
}

class _FestivalHolidayState extends State<FestivalHoliday> {
  List<ModelHolidays> listHolidays = [];
  List<ModelHolidaysFormatList> listFormatHolidays = [];
  String objectJson = '';
  String screenName = '';
  String dropdownvalue = '2026';
  static const List<String> _dropdownItems = ['2025', '2026', '2027'];

  ModelHolidaysList jsonResponse = ModelHolidaysList(
    govtHolidays: [],
    hinduFestivals: [],
    christian: [],
    muslim: [],
    tamilFestivals: [],
    bankHolidays: [],
    muhuratham: [],
    nationalHoliday: [],
  );

  Future<void> loadOfflineRashiInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/2025YearJson/Festivals2025.json',
    );

    jsonResponse = ModelHolidaysList.fromJson(json.decode(jsonString));
    if (objectJson == "HinduFestivals") {
      listHolidays = jsonResponse.hinduFestivals;
    }
    if (objectJson == "Christian") {
      listHolidays = jsonResponse.christian;
    }
    if (objectJson == "Muslim") {
      listHolidays = jsonResponse.muslim;
    }

    if (objectJson == "BankHolidays") {
      listHolidays = jsonResponse.bankHolidays;
    }
    if (objectJson == "NationalHoliday") {
      listHolidays = jsonResponse.nationalHoliday;
    }
    if (objectJson == "GovtHolidays") {
      listHolidays = jsonResponse.govtHolidays;
    }
    if (objectJson == "TamilFestivals") {
      listHolidays = jsonResponse.tamilFestivals;
    }
    if (objectJson == "Muhuratham") {
      listHolidays = jsonResponse.muhuratham;
    }
    formatFilterData(dropdownvalue);
  }

  List<ModelHolidays> listJan = [];
  List<ModelHolidays> listFeb = [];
  List<ModelHolidays> listMar = [];
  List<ModelHolidays> listApr = [];
  List<ModelHolidays> listMay = [];
  List<ModelHolidays> listJun = [];
  List<ModelHolidays> listJul = [];
  List<ModelHolidays> listAug = [];
  List<ModelHolidays> listSep = [];
  List<ModelHolidays> listOct = [];
  List<ModelHolidays> listNov = [];
  List<ModelHolidays> listDec = [];

  formatFilterData(String year) {
    setState(() {
      // listFormatHolidays.clear();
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

      for (int i = 0; i < listHolidays.length; i++) {
        if (listHolidays[i].mysqlDateFormat.startsWith(year)) {
          if (listHolidays[i].engmonth == "January") {
            listJan.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "February") {
            listFeb.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "March") {
            listMar.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "April") {
            listApr.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "May") {
            listMay.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "June") {
            listJun.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "July") {
            listJul.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "August") {
            listAug.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "September") {
            listSep.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "October") {
            listOct.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "November") {
            listNov.add(listHolidays[i]);
          }
          if (listHolidays[i].engmonth == "December") {
            listDec.add(listHolidays[i]);
          }
        }
      }
      selectedMonthList = getMonthList(selectedMonthId);
    });
  }

  int selectedMonthId = DateTime.now().month - 1;

  List<ModelHolidays> selectedMonthList = [];

  void onMonthSelected(int monthId) {
    setState(() {
      selectedMonthId = monthId;
      selectedMonthList = getMonthList(monthId);
    });
  }

  List<ModelHolidays> getMonthList(int monthId) {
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
    super.initState();
    objectJson = widget.object;
    screenName = widget.name;
    loadOfflineRashiInfo();
    selectedMonthId = DateTime.now().month - 1;
    selectedMonthList = getMonthList(selectedMonthId);
    _loadBannerAd();
  }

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

      // backgroundColor: AppColor.colorWhite,
      // appBar: AppBar(
      //     backgroundColor: AppColor.colorWhite,
      //     shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
      //     surfaceTintColor: AppColor.colorWhite,
      //     elevation: 3,
      //     leading: IconButton(
      //         icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
      //         onPressed: () {
      //           Get.back();
      //         }),
      //     title: SizedBox(
      //         child: Column(children: [
      //       Text("மக்கள் நாட்காட்டி",
      //           style: AppStyle.whithe14
      //               .copyWith(fontSize: 20, color: AppColor.colorPrimary)),
      //     ]))),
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
                              horizontal: 10,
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
          selectedMonthList.isEmpty
              ? const Center(child: Text("தகவல் இல்லை"))
              : Expanded(
                  child: ListView.builder(
                    // shrinkWrap: true,
                    // physics: const NeverScrollableScrollPhysics(),
                    itemCount: selectedMonthList.length,
                    itemBuilder: (context, index) {
                      final listlength = selectedMonthList.length;
                      return buildDayCard(selectedMonthList[index]);
                    },
                  ),
                ),
          const SizedBox(height: 15),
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
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ================= DAY CARD =================
Widget buildDayCard(ModelHolidays item) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(width: 1, color: AppColor.colorbordercolor),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        SizedBox(height: 5),
        Text(
          item.description,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.anekTamil(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFFC55255),
          ),
        ),
        SizedBox(height: 5),
        dashBoardDivider(),
        SizedBox(height: 5),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${item.englishDay} - ",
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  item.tamilMonth,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  "${item.tamilDay} - ",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  item.tamiltranslation,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              item.mysqlDateFormat,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color.fromARGB(255, 43, 40, 40),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
