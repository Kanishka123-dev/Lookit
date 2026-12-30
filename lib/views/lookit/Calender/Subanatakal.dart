import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';

import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/Modalsubaday.dart';

class Subanatakal extends StatefulWidget {
  const Subanatakal({Key? key}) : super(key: key);

  @override
  State<Subanatakal> createState() => _SubanatakalState();
}

class _SubanatakalState extends State<Subanatakal> {
  int currentIndex = 0;
  String objectJson = "All";
  String objectname = "ALL";
  String dropdownvalue = '2026';
  static const List<String> _dropdownItems = ['2025', '2026', '2027'];

  final String currentMonth = DateFormat('MMMM').format(DateTime.now());

  // ================= MONTH LISTS =================
  List<GrihaPravesh> jan = [];
  List<GrihaPravesh> feb = [];
  List<GrihaPravesh> mar = [];
  List<GrihaPravesh> apr = [];
  List<GrihaPravesh> may = [];
  List<GrihaPravesh> jun = [];
  List<GrihaPravesh> jul = [];
  List<GrihaPravesh> aug = [];
  List<GrihaPravesh> sep = [];
  List<GrihaPravesh> oct = [];
  List<GrihaPravesh> nov = [];
  List<GrihaPravesh> dec = [];

  List<GrihaPravesh> allData = [];

  // ================= MENU =================
  final List<Menu> menuList = [
    Menu.fromJson({
      "title": "ALL",
      "image": "assets/images/rasi/rasi/all.webp",
      "object": "All",
    }),
    Menu.fromJson({
      "title": "முகூர்த்தம்\nநாட்கள்",
      "image": "assets/images/rasi/rasi/mugurtham.webp",
      "object": "marriagedays",
    }),
    Menu.fromJson({
      "title": "வாஸ்து\nநாள்",
      "image": "assets/images/rasi/rasi/vaasthu.webp",
      "object": "vastunal",
    }),
    Menu.fromJson({
      "title": "கிரக\nபிரவேசம்",
      "image": "assets/images/rasi/rasi/inaguration.webp",
      "object": "GrihaPravesh",
    }),
    Menu.fromJson({
      "title": "நிலம் வீடு\nவாங்குவது",
      "image": "assets/images/rasi/rasi/house.webp",
      "object": "PropertyPurchase",
    }),
    Menu.fromJson({
      "title": "வாகனங்கள்\nவாங்குவது",
      "image": "assets/images/rasi/rasi/vehicle.webp",
      "object": "VehiclePurchase",
    }),
  ];

  final List<Menu> filtermenuList = [
    Menu.fromJson({
      "title": "முகூர்த்தம்\nநாட்கள்",
      "image": "assets/images/rasi/rasi/mugurtham.webp",
      "object": "marriagedays",
    }),
    Menu.fromJson({
      "title": "வாஸ்து\nநாள்",
      "image": "assets/images/rasi/rasi/vaasthu.webp",
      "object": "vastunal",
    }),
    Menu.fromJson({
      "title": "கிரக\nபிரவேசம்",
      "image": "assets/images/rasi/rasi/inaguration.webp",
      "object": "GrihaPravesh",
    }),
    Menu.fromJson({
      "title": "நிலம் வீடு\nவாங்குவது",
      "image": "assets/images/rasi/rasi/house.webp",
      "object": "PropertyPurchase",
    }),
    Menu.fromJson({
      "title": "வாகனங்கள்\nவாங்குவது",
      "image": "assets/images/rasi/rasi/vehicle.webp",
      "object": "VehiclePurchase",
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
      'assets/json/2025YearJson/specialday2025.json',
    );

    final jsonData = json.decode(jsonString);
    final data = Modalsubathinam.fromJson(jsonData);

    allData.clear();

    if (objectJson == "All") {
      allData.clear();
      if (selectedCategories.isEmpty || selectedCategories.contains("All")) {
        allData.addAll(data.marriagedays);
        allData.addAll(data.vasthunal);
        allData.addAll(data.grihaPravesh);
        allData.addAll(data.vehiclePurchase);
        allData.addAll(data.propertyPurchase);
      } else {
        if (selectedCategories.contains("marriagedays")) {
          allData.addAll(data.marriagedays);
        }
        if (selectedCategories.contains("vastunal")) {
          allData.addAll(data.vasthunal);
        }
        if (selectedCategories.contains("GrihaPravesh")) {
          allData.addAll(data.grihaPravesh);
        }
        if (selectedCategories.contains("VehiclePurchase")) {
          allData.addAll(data.vehiclePurchase);
        }
        if (selectedCategories.contains("PropertyPurchase")) {
          allData.addAll(data.propertyPurchase);
        }
      }

      // ================= SORT BY DATE =================
      allData.sort((a, b) {
        return DateTime.parse(
          a.dBdateformat,
        ).compareTo(DateTime.parse(b.dBdateformat));
      });
    } else if (objectJson == "marriagedays") {
      allData = data.marriagedays;
    } else if (objectJson == "vastunal") {
      allData = data.vasthunal;
    } else if (objectJson == "GrihaPravesh") {
      allData = data.grihaPravesh;
    } else if (objectJson == "VehiclePurchase") {
      allData = data.vehiclePurchase;
    } else if (objectJson == "PropertyPurchase") {
      allData = data.propertyPurchase;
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
      final year = item.dBdateformat.split('-')[0];
      if (year != dropdownvalue) continue; // ✅ year filter

      switch (item.engMonth) {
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

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "சுப நாட்கள்",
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
                  decoration: BoxDecoration(
                    color: AppColor.calenderprimay,
                    borderRadius: BorderRadius.circular(5),
                  ),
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
          SizedBox(height: 10),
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
            margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: Row(
              children: [
                Text(
                  "Apply Filter",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColor.colorBlack,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    openMonthFilter(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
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
                      if (showMonth("January")) buildMonthSection("ஜனவரி", jan),
                      if (showMonth("February"))
                        buildMonthSection("பிப்ரவரி", feb),
                      if (showMonth("March")) buildMonthSection("மார்ச்", mar),
                      if (showMonth("April")) buildMonthSection("ஏப்ரல்", apr),
                      if (showMonth("May")) buildMonthSection("மே", may),
                      if (showMonth("June")) buildMonthSection("ஜூன்", jun),
                      if (showMonth("July")) buildMonthSection("ஜூலை", jul),
                      if (showMonth("August")) buildMonthSection("ஆகஸ்ட்", aug),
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
  }

  // ================= MONTH SECTION =================
  Widget buildMonthSection(String month, List<GrihaPravesh> list) {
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
  Widget buildDayCard(GrihaPravesh item) {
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
                  formatImageicon(item.type),
                  height: 25,
                  width: 25,
                ),
              ),
              SizedBox(width: 5),
              Text(
                item.description,
                style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFFC55255),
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
                    "${item.monthTranslation} - ",
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      color: AppColor.colorBlack,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    item.tamDayName,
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
                item.dBdateformat,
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
          if (item.timing != "") ...[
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
                  item.timing,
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

String formatImageicon(String value) {
  switch (value) {
    case "All":
      return "assets/images/rasi/rasi/all.webp";

    case "marriagedays":
      return "assets/images/rasi/rasi/mugurtham.webp";

    case "vastunal":
      return "assets/images/rasi/rasi/vaasthu.webp";

    case "Griha Praveshm":
      return "assets/images/rasi/rasi/inaguration.webp";

    case "Property Purchase":
      return "assets/images/rasi/rasi/house.webp";

    case "Vehicle Purchase":
      return "assets/images/rasi/rasi/vehicle.webp";

    default:
      return "assets/images/rasi/rasi/all.webp";
  }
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
      ),
    ),
  );
}
