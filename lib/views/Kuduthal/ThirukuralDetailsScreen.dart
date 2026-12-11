import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../core/widgets/app_loader.dart';
import '../../models/offline_common_data_model.dart';

class ThirukuralDetailsScreen extends StatefulWidget {
  const ThirukuralDetailsScreen({super.key});

  @override
  State<ThirukuralDetailsScreen> createState() =>
      _ThirukuralDetailsScreenState();
}

class _ThirukuralDetailsScreenState extends State<ThirukuralDetailsScreen> {
  DateTime selectedDate = DateTime.now();
  bool isLoading = false;

  List<ThirukuralDetailData> offlineThirukuralInfoList = [];
  List<ThirukuralDetailData> filterThirukuralInfoList = [];
  final _txtSearchController = TextEditingController();
  final _txtIdController = TextEditingController();

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle.loadString(
      'assets/json/commonDataJson/common_data.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> thirukuralDetailsJson = data['thirukuralDetail'];

    setState(() {
      offlineThirukuralInfoList = thirukuralDetailsJson
          .map((json) => ThirukuralDetailData.fromJson(json))
          .toList();
      loadFilter();
      isLoading = false;
    });
  }

  String filterType = "2";
  String selectedCategory = "";
  String searchNoHint = "Search (1-1330)";
  String strFilterNo = "";
  String strFilter = "";
  List<String> listCategories = [
    "",
    "அறத்துப்பால்",
    "பொருட்பால்",
    "காமத்துப்பால்",
  ];

  loadFilter() {
    setState(() {
      if (filterType == "1") {
        if (strFilter == "") {
          filterThirukuralInfoList.clear();
          filterThirukuralInfoList.addAll(offlineThirukuralInfoList);
        } else {
          filterThirukuralInfoList = offlineThirukuralInfoList
              .where(
                (item) =>
                    (item.number.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    ) ||
                    item.line1.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    ) ||
                    item.line2.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    ) ||
                    item.chapter.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    ) ||
                    item.section.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    ) ||
                    item.unit.toString().toLowerCase().contains(
                      strFilter.toLowerCase(),
                    )),
              )
              .toList();
        }
      } else {
        List<ThirukuralDetailData> filterCategory = [];
        if (selectedCategory == "") {
          filterCategory.clear();
          filterCategory.addAll(offlineThirukuralInfoList);
        } else {
          filterCategory = offlineThirukuralInfoList
              .where(
                (item) => (item.section.toString().toLowerCase().contains(
                  selectedCategory.toLowerCase(),
                )),
              )
              .toList();
        }

        if (strFilterNo == "") {
          filterThirukuralInfoList.clear();
          filterThirukuralInfoList.addAll(filterCategory);
        } else {
          filterThirukuralInfoList = filterCategory
              .where(
                (item) => (item.number.toString().toLowerCase().contains(
                  strFilterNo.toLowerCase(),
                )),
              )
              .toList();
        }
      }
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
    loadOfflineCommonInfo();
    _loadBannerAd();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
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
          ? const AppLoader()
          : Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 5),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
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
                      "திருக்குறள்",
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
                Container(
                  color: AppColor.colorwhite,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: RadioListTile(
                                activeColor: AppColor.colorPrimary,
                                contentPadding: EdgeInsets.zero,
                                visualDensity: zeroVisualDensity(),
                                title: appText(
                                  text: "குறள்",
                                  style: AppStyle.txtFieldValue.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                                value: "1",
                                groupValue: filterType,
                                onChanged: (value) {
                                  setState(() {
                                    filterType = value!;
                                    selectedCategory = "";
                                    searchNoHint = "Search (1-1330)";
                                    strFilterNo = "";
                                    strFilter = "";
                                    loadFilter();
                                  });
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile(
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppColor.colorPrimary,
                                visualDensity: zeroVisualDensity(),
                                title: appText(
                                  text: "முப்பால் (பிரிவு)",
                                  style: AppStyle.txtFieldValue.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                                value: "2",
                                groupValue: filterType,
                                onChanged: (value) {
                                  setState(() {
                                    filterType = value!;
                                    selectedCategory = "";
                                    searchNoHint = "";
                                    strFilterNo = "";
                                    strFilter = "";
                                    loadFilter();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      Visibility(
                        visible: (filterType == "1"),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: _txtSearchController,
                            decoration: AppStyle.textFieldDecoration.copyWith(
                              labelText: 'Search',
                              hintText: 'Search',
                            ),
                            onChanged: (value) {
                              strFilter = value;
                              loadFilter();
                            },
                          ),
                        ),
                      ),
                      Visibility(
                        visible: (filterType == "2"),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField(
                                  validator: (value) {
                                    if (value == null) {
                                      return "Please select the category";
                                    } else if (value == "0" || value == "") {
                                      return "Please select the category";
                                    } else {
                                      return null;
                                    }
                                  },
                                  isExpanded: true,
                                  decoration: AppStyle.dropdownDecoration
                                      .copyWith(
                                        hintText: "Category",
                                        labelText: "Category",
                                      ),
                                  items: listCategories
                                      .map<DropdownMenuItem<String>>((
                                        String value,
                                      ) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: appText(
                                            text: value == ""
                                                ? "அனைத்தும்"
                                                : value,
                                            style: AppStyle.txtFieldValue,
                                          ),
                                        );
                                      })
                                      .toList(),
                                  value: selectedCategory,
                                  onChanged: (newValue) {
                                    selectedCategory = newValue!;
                                    setState(() {
                                      if (selectedCategory == "") {
                                        searchNoHint = "Search (1-1330)";
                                      } else if (selectedCategory ==
                                          "அறத்துப்பால்") {
                                        searchNoHint = "Search (1-380)";
                                      } else if (selectedCategory ==
                                          "பொருட்பால்") {
                                        searchNoHint = "Search (381-1080)";
                                      } else if (selectedCategory ==
                                          "காமத்துப்பால்") {
                                        searchNoHint = "Search (1081-1330)";
                                      }
                                    });
                                    strFilterNo = "";
                                    loadFilter();
                                  },
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _txtIdController,
                                  decoration: AppStyle.textFieldDecoration
                                      .copyWith(
                                        labelText: searchNoHint,
                                        hintText: searchNoHint,
                                      ),
                                  onChanged: (value) {
                                    strFilterNo = value;
                                    loadFilter();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filterThirukuralInfoList.length,
                    itemBuilder: (item, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            children: [
                              Container(
                                margin: EdgeInsets.only(bottom: 5),
                                decoration: BoxDecoration(
                                  color: Color(0xFFeedbff),
                                  border: Border.all(
                                    color: AppColor.colorPrimary,
                                  ),
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(5),
                                    top: Radius.circular(5),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      child: Center(
                                        child: Text(
                                          filterThirukuralInfoList[index].number
                                              .toString(),
                                          style: GoogleFonts.anekTamil(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 18,
                                            color: AppColor.colorPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              filterThirukuralInfoList[index]
                                                      .section
                                                      .toString() +
                                                  " - " +
                                                  filterThirukuralInfoList[index]
                                                      .chapter
                                                      .toString(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.anekTamil(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                                color: AppColor.colorPrimary,
                                              ),
                                            ),
                                            Text(
                                              filterThirukuralInfoList[index]
                                                  .unit
                                                  .toString(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.anekTamil(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                                color: AppColor.colorPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Container(
                              //   height: 1,
                              //   color: AppColor.colorPrimary,
                              // ),
                              Container(
                                width: double.maxFinite,
                                // padding: const EdgeInsets.only(
                                //   left: 2,
                                //   right: 2,
                                //   top: 16.0,
                                // ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    width: 1,
                                    color: AppColor.colorbordercolor,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 70,
                                      width: double.maxFinite,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2.0,
                                      ),
                                      color: AppColor.calenderprimay,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            filterThirukuralInfoList[index]
                                                .line1
                                                .toString(),
                                            style: GoogleFonts.anekTamil(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                              color: AppColor.colorwhite,
                                            ),
                                          ),
                                          Text(
                                            filterThirukuralInfoList[index]
                                                .line2
                                                .toString(),
                                            style: GoogleFonts.anekTamil(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                              color: AppColor.colorwhite,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(height: 1, color: Colors.grey),
                                    Container(
                                      color: AppColor.colorboxcolor,
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              filterThirukuralInfoList[index].mv
                                                  .toString(),
                                              style: GoogleFonts.anekTamil(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(height: 1, color: Colors.grey),
                                    Container(
                                      color: AppColor.colorboxcolor,
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              filterThirukuralInfoList[index].sp
                                                  .toString(),
                                              style: GoogleFonts.anekTamil(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(height: 1, color: Colors.grey),
                                    Container(
                                      color: AppColor.colorboxcolor,
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              filterThirukuralInfoList[index].mk
                                                  .toString(),
                                              style: GoogleFonts.anekTamil(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              //Second Row
                            ],
                          ),
                        ),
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
