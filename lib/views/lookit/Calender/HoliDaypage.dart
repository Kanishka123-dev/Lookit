import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/ModelHolidaysList.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Support.dart';

class Holidayspage extends StatefulWidget {
  final String name;
  final String object;

  const Holidayspage({super.key, required this.name, required this.object});

  @override
  State<Holidayspage> createState() => _HolidayspageState();
}

class _HolidayspageState extends State<Holidayspage> {
  int currentIndex = 0;
  String objectJson = "All";
  String objectname = "ALL";
  String dropdownvalue = '2026';
  static const List<String> _dropdownItems = ['2025', '2026', '2027'];

  final String currentMonth = DateFormat('MMMM').format(DateTime.now());

  // ================= MONTH LISTS =================
  List<ModelHolidays> jan = [];
  List<ModelHolidays> feb = [];
  List<ModelHolidays> mar = [];
  List<ModelHolidays> apr = [];
  List<ModelHolidays> may = [];
  List<ModelHolidays> jun = [];
  List<ModelHolidays> jul = [];
  List<ModelHolidays> aug = [];
  List<ModelHolidays> sep = [];
  List<ModelHolidays> oct = [];
  List<ModelHolidays> nov = [];
  List<ModelHolidays> dec = [];

  List<ModelHolidays> allData = [];

  // ================= MENU =================
  final List<Menu> menuList = [
    Menu.fromJson({
      "title": "ALL",
      "image": "assets/images/rasi/rasi/all.png",
      "object": "All",
    }),
    Menu.fromJson({
      "title": "வங்கி\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/bank.png",
      "object": "BankingHoliday",
    }),
    Menu.fromJson({
      "title": "இந்திய\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/india.png",
      "object": "NationalHoliday",
    }),
    Menu.fromJson({
      "title": "தமிழ்நாடு\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/tamilnadu.png",
      "object": "GovernmentHoliday",
    }),
  ];

  final List<Menu> filtermenuList = [
    Menu.fromJson({
      "title": "வங்கி\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/bank.png",
      "object": "BankingHoliday",
    }),
    Menu.fromJson({
      "title": "இந்திய\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/india.png",
      "object": "NationalHoliday",
    }),
    Menu.fromJson({
      "title": "தமிழ்நாடு\nவிடுமுறை",
      "image": "assets/images/rasi/rasi/tamilnadu.png",
      "object": "GovernmentHoliday",
    }),
  ];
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

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    loadData();
    _loadBannerAd();
  }

  bool isloading = false;

  // ================= LOAD JSON =================
  Future<void> loadData() async {
    setState(() {
      isloading = true;
    });
    final jsonString = await rootBundle.loadString(
      'assets/json/2025YearJson/Festivals2025.json',
    );

    final jsonData = json.decode(jsonString);
    final data = ModelHolidaysList.fromJson(jsonData);

    allData.clear();

    if (objectJson == "All") {
      if (selectedCategories.isEmpty || selectedCategories.contains("All")) {
        allData.addAll(data.bankHolidays);
        allData.addAll(data.nationalHoliday);
        allData.addAll(data.govtHolidays);
      } else {
        if (selectedCategories.contains("BankingHoliday")) {
          allData.addAll(data.bankHolidays);
        }
        if (selectedCategories.contains("NationalHoliday")) {
          allData.addAll(data.nationalHoliday);
        }
        if (selectedCategories.contains("GovernmentHoliday")) {
          allData.addAll(data.govtHolidays);
        }
      }

      // ================= SORT BY DATE =================
      allData.sort((a, b) {
        return DateTime.parse(
          a.mysqlDateFormat,
        ).compareTo(DateTime.parse(b.mysqlDateFormat));
      });
    } else if (objectJson == "BankingHoliday") {
      allData = data.bankHolidays;
    } else if (objectJson == "NationalHoliday") {
      allData = data.nationalHoliday;
    } else if (objectJson == "GovernmentHoliday") {
      allData = data.govtHolidays;
    }

    await groupByMonth();
    setState(() {
      isloading = false;
    });
  }

  // ================= GROUP BY MONTH =================
  groupByMonth() {
    jan.clear();
    feb.clear();
    mar.clear();
    apr.clear();
    may.clear();
    jun.clear();
    jul.clear();
    aug.clear();
    sep.clear();
    oct.clear();
    nov.clear();
    dec.clear();

    for (final item in allData) {
      final year = item.mysqlDateFormat.split('-')[0];
      if (year != dropdownvalue) continue; // ✅ year filter

      switch (item.engmonth) {
        case "January":
          jan.add(item);
          break;
        case "February":
          feb.add(item);
          break;
        case "March":
          mar.add(item);
          break;
        case "April":
          apr.add(item);
          break;
        case "May":
          may.add(item);
          break;
        case "June":
          jun.add(item);
          break;
        case "July":
          jul.add(item);
          break;
        case "August":
          aug.add(item);
          break;
        case "September":
          sep.add(item);
          break;
        case "October":
          oct.add(item);
          break;
        case "November":
          nov.add(item);
          break;
        case "December":
          dec.add(item);
          break;
      }
    }
  }

  // // ================= MONTH VISIBILITY =================
  // bool showMonth(String month) {
  //   // First tab (ALL) → show only current month
  //   if (currentIndex == 0) {
  //     return month == currentMonth;
  //   }
  //   // Other tabs → show all months
  //   return true;
  // }

  bool showMonth(String month) {
    if (selectedMonths.isEmpty) return true;
    return selectedMonths.contains(month);
  }

  Set<String> selectedMonths = {};
  Set<String> selectedCategories = {};

  Set<String> tempSelectedCategories = {};

  // ================= FILTER BOTTOM SHEET =================
  void openMonthFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        // temp values (important)
        int tempCategoryIndex = currentIndex;
        Set<String> tempSelectedMonths = {...selectedMonths};

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: AppColor.colorwhite,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: Row(
                      children: [
                        Text(
                          "Apply Filter",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                        InkWell(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: Image.asset(
                            AppImage.lookitnavcancel,
                            height: 25,
                            width: 25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  /// ================= BODY =================
                  Expanded(
                    child: Row(
                      children: [
                        /// ===== LEFT : CATEGORY =====
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            width: 90,
                            child: ListView.builder(
                              itemCount: filtermenuList.length,
                              itemBuilder: (context, index) {
                                final item = filtermenuList[index];
                                final isSelected = tempSelectedCategories
                                    .contains(item.object);

                                return _categoryItem(
                                  setModalState,
                                  tempSelectedCategories,
                                  item,
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 5),

                        /// ===== RIGHT : MONTHS =====
                        Expanded(
                          flex: 7,
                          child: Column(
                            children: [
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "January",
                                "ஜனவரி",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "February",
                                "பிப்ரவரி",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "March",
                                "மார்ச்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "April",
                                "ஏப்ரல்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "May",
                                "மே",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "June",
                                "ஜூன்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "July",
                                "ஜூலை",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "August",
                                "ஆகஸ்ட்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "September",
                                "செப்டம்பர்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "October",
                                "அக்டோபர்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "November",
                                "நவம்பர்",
                              ),
                              _monthItem(
                                setModalState,
                                tempSelectedMonths,
                                "December",
                                "டிசம்பர்",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// ================= ACTIONS =================
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempSelectedMonths.clear();
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 5),
                            margin: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.colorboxcolor,
                              border: Border.all(
                                color: AppColor.colorbordercolor,
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Clear",
                                style: GoogleFonts.anekTamil(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColor.colorBlack,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            setState(() {
                              selectedCategories = tempSelectedCategories;
                              selectedMonths = tempSelectedMonths;
                            });

                            await loadData();
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 5),
                            margin: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.calenderprimay,
                              border: Border.all(
                                color: AppColor.colorbordercolor,
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Apply",
                                style: GoogleFonts.anekTamil(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColor.colorwhite,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 50),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _categoryItem(
    StateSetter setModalState,
    Set<String> tempSelectedCategories,
    Menu item,
  ) {
    final isSelected = tempSelectedCategories.contains(item.object);

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            tempSelectedCategories.remove(item.object);
          } else {
            tempSelectedCategories.add(item.object);
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(width: 1, color: AppColor.colorbordercolor),
            bottom: BorderSide(width: 1, color: AppColor.colorbordercolor),
            right: BorderSide(width: 1, color: AppColor.colorbordercolor),
          ),
        ),
        child: Container(
          height: 60,
          width: 60,
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: isSelected
                ? Border.all(color: AppColor.calenderprimay, width: 2)
                : Border.all(color: AppColor.colorbordercolor, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(item.image),
          ),
        ),
      ),
    );
  }

  Widget _monthItem(
    StateSetter setModalState,
    Set<String> tempSelectedMonths,
    String key,
    String label,
  ) {
    final isSelected = tempSelectedMonths.contains(key);

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            tempSelectedMonths.remove(key);
          } else {
            tempSelectedMonths.add(key);
          }
        });
      },
      child: Container(
        height: 30,
        margin: EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              height: 25,
              width: 25,
              decoration: BoxDecoration(
                color: isSelected ? AppColor.calenderprimay : Colors.white,
                // boxShadow: isSelected
                //     ? [
                //         BoxShadow(
                //           color: Colors.blue.withOpacity(0.4),
                //           blurRadius: 6,
                //           spreadRadius: 2,
                //           offset: Offset(0, 3),
                //         )
                //       ]
                //     : [],
                border: isSelected
                    ? Border.all(color: AppColor.calenderprimay, width: 2)
                    : Border.all(color: Colors.black, width: 1),
              ),
              child: isSelected
                  ? Icon(Icons.check, color: AppColor.colorWhite)
                  : SizedBox(),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
              padding: const EdgeInsets.all(3),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.blue : Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            widget.name,
            style: GoogleFonts.anekTamil(
              color: AppColor.colorBlack,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: Colors.transparent,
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
            Container(
              margin: EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  appText(
                    text: "Select Year",
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                  Spacer(),
                  Container(
                    height: 30,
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
                          groupByMonth();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ================= CATEGORY MENU =================
            SizedBox(
              height: 85,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: menuList.length,
                itemBuilder: (context, index) {
                  final isSelected = index == currentIndex;

                  return GestureDetector(
                    onTap: () async {
                      setState(() {
                        currentIndex = index;
                        objectname = menuList[index].title;
                        objectJson = menuList[index].object;
                      });
                      await loadData();
                    },
                    child: Column(
                      children: [
                        Container(
                          // duration: const Duration(milliseconds: 250),
                          height: 40,
                          width: 40,
                          margin: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 5,
                          ),
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColor.colorwhite,
                            boxShadow: currentIndex == index
                                ? [
                                    BoxShadow(
                                      color: Color(0xFFffefc4),
                                      blurRadius: 4,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 0),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Image.asset(
                            menuList[index].image,
                            height: 35,
                            width: 35,
                          ),
                        ),
                        // const SizedBox(height: 5),
                        SizedBox(
                          width: 80,
                          child: Text(
                            menuList[index].title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.anekTamil(
                              fontSize: 11,
                              fontWeight: currentIndex == index
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: currentIndex == index
                                  ? AppColor.colorPrimary
                                  : AppColor.colorBlack,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 15, vertical: 3),
              child: Row(
                children: [
                  Text(
                    "Apply Filter",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                  ),
                  Spacer(),
                  InkWell(
                    onTap: () {
                      openMonthFilter(context);
                    },
                    child: Container(
                      child: Image.asset(
                        "assets/images/lookithome/filter.png",
                        height: 20,
                        width: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ================= LIST =================
            isloading
                ? fullScreenLoader()
                : Expanded(
                    child: ListView(
                      children: [
                        if (showMonth("January"))
                          buildMonthSection("ஜனவரி", jan),
                        if (showMonth("February"))
                          buildMonthSection("பிப்ரவரி", feb),
                        if (showMonth("March"))
                          buildMonthSection("மார்ச்", mar),
                        if (showMonth("April"))
                          buildMonthSection("ஏப்ரல்", apr),
                        if (showMonth("May")) buildMonthSection("மே", may),
                        if (showMonth("June")) buildMonthSection("ஜூன்", jun),
                        if (showMonth("July")) buildMonthSection("ஜூலை", jul),
                        if (showMonth("August"))
                          buildMonthSection("ஆகஸ்ட்", aug),
                        if (showMonth("September"))
                          buildMonthSection("செப்டம்பர்", sep),
                        if (showMonth("October"))
                          buildMonthSection("அக்டோபர்", oct),
                        if (showMonth("November"))
                          buildMonthSection("நவம்பர்", nov),
                        if (showMonth("December"))
                          buildMonthSection("டிசம்பர்", dec),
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
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ================= MONTH SECTION =================
  Widget buildMonthSection(String month, List<ModelHolidays> list) {
    if (list.isEmpty) return const SizedBox();

    final bool isCurrent = month == currentMonth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColor.calenderprimay,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Center(
            child: Text(
              month,
              style: GoogleFonts.anekTamil(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        ...list.map(buildDayCard).toList(),
      ],
    );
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(3.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.colorboxcolor,
                  border: Border.all(
                    width: 1,
                    color: AppColor.colorbordercolor,
                  ),
                ),
                child: Image.asset(
                  formatImage(item.type),
                  height: 25,
                  width: 25,
                ),
              ),
              SizedBox(width: 5),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.4,
                child: Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFFC55255),
                  ),
                ),
              ),
            ],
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
                    "${item.tamilMonth} - ",
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      color: AppColor.colorBlack,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    item.tamilDayName,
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
                    item.tamilMonth,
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
          SizedBox(height: 5),
          dashBoardDivider(),
          SizedBox(height: 5),
          // if (item.timing != "") ...[
          //   Row(
          //     mainAxisAlignment: MainAxisAlignment.center,
          //     children: [
          //       Container(
          //         padding: EdgeInsets.all(3.0),
          //         decoration: BoxDecoration(
          //             shape: BoxShape.circle,
          //             color: AppColor.colorboxcolor,
          //             border: Border.all(
          //                 width: 1, color: AppColor.colorbordercolor)),
          //         child: Image.asset(
          //           "assets/images/calenderimage/valarpiraimoon.png",
          //           height: 25,
          //           width: 25,
          //         ),
          //       ),
          //       SizedBox(
          //         width: 5,
          //       ),
          //       Text(
          //         item.,
          //         style: GoogleFonts.anekTamil(
          //             fontWeight: FontWeight.w600,
          //             fontSize: 14,
          //             color: Color(0xFFC55255)),
          //       )
          //     ],
          //   ),
          // ],
          if (item.englishDay != "") ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(5.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.colorboxcolor,
                    border: Border.all(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                  child: Image.asset(
                    "assets/images/calenderimage/timingclock.png",
                    height: 20,
                    width: 20,
                  ),
                ),
                SizedBox(width: 5),
                Text(
                  item.englishDay,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                    color: AppColor.colorBlack,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
          ],
        ],
      ),
    );
  }
}

String formatImage(String value) {
  switch (value) {
    case "All":
      return "assets/images/rasi/rasi/all.png";

    case "BankingHoliday":
      return "assets/images/rasi/rasi/bank.png";

    case "NationalHoliday":
      return "assets/images/rasi/rasi/india.png";

    case "GovernmentHoliday":
      return "assets/images/rasi/rasi/tamilnadu.png";

    default:
      return "assets/images/rasi/rasi/all.webp";
  }
}

final List<Menu> filtermenuList = [
  Menu.fromJson({
    "title": "வங்கி\nவிடுமுறை",
    "image": "assets/images/rasi/rasi/bank.png",
    "object": "BankingHoliday",
  }),
  Menu.fromJson({
    "title": "இந்திய\nவிடுமுறை",
    "image": "assets/images/rasi/rasi/india.png",
    "object": "NationalHoliday",
  }),
  Menu.fromJson({
    "title": "தமிழ்நாடு\nவிடுமுறை",
    "image": "assets/images/rasi/rasi/tamilnadu.png",
    "object": "GovernmentHoliday",
  }),
];
