// ignore_for_file: prefer_const_literals_to_create_immutables

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import 'core/utils/AppDateUtils.dart';
import 'core/utils/Constants.dart';
import 'core/utils/Support.dart';
import 'core/utils/WidgetCustomCalender.dart';
import 'core/utils/WidgetCustomMonthlyCalender.dart';
import 'core/widgets/WidgetSupport.dart';
import 'core/widgets/WidgetText.dart';
import 'models/ModelCalendar.dart';

class Panjangamscreen extends StatefulWidget {
  final int? selectedTabIndex;
  final bool? showBottom;

  const Panjangamscreen({
    super.key,
    required this.title,
    this.selectedTabIndex,
    this.showBottom,
  });

  final String title;

  @override
  State<Panjangamscreen> createState() => _PanjangamscreenState();
}

class _PanjangamscreenState extends State<Panjangamscreen>
    with TickerProviderStateMixin {
  String selectedDate = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10);
  List<Map<String, dynamic>> mukurthamData = [];
  List<Map<String, dynamic>> categoryData = [];
  List<Map<String, dynamic>> panjangamadditionldata = [];
  List<Map<String, dynamic>> sunmoonpanjangam = [];
  List<Map<String, dynamic>> hindusanthiradata = [];
  List<Map<String, dynamic>> mangalaneram = [];
  List<Map<String, dynamic>> thisishu = [];
  List<Map<String, dynamic>> santhirapalam = [];
  List<dynamic> dayInfo = [];
  List<dynamic> eveningInfo = [];
  List<dynamic> horaigaldayInfo = [];
  List<dynamic> horaigaleveningInfo = [];
  bool _isLoading = false;

  int _selectedTabIndex = 0;
  late DateTime calendarDateTime;

  //added
  bool isShareLoading = false;

  DateTime _currentYear = DateTime.now();
  String mukurtham = '';
  String muhurtham = '';

  int selectmonth = 0;
  String currentyear = '';

  String selectedMonthName = '';
  late int currentYear;

  String todaydate = '';
  String currentmonth = '';

  String selectedMonth = '';

  int? selectedDateIndex;

  DailyInfo? dailyInfo;
  HomedateDate? offlineHomedates;
  PanchangamInfoData? offlinePanchangamInfo;
  SunmoonData? offlineSunmoon;
  CustomDataData? offlineCustomData;
  InaspiciousDay? inaspiciousDay;
  PanchangamData? offlinePanchangam;
  ChandrastamamRasiData? offlienChandrastamamRasi;
  List<ChandrastamamData> offlineChandrastamamList = [];
  List<RasiDailyData> offlineRasiDailyList = [];
  List<PanchangamDetailInfo> offlinePanchangamList = [];
  List<PanchangamDetailInfo> offlineMangalaNeramList = [];
  List<PanchangamDetailInfo> offlineDishaiList = [];
  List<PanchangamDetailInfo> offlineMoonList = [];
  List<HoraInfoData> offlineHoraNightInfo = [];
  List<HoraInfoData> offlineHoraDayInfo = [];
  List<HoraInfoData> offlineGpanchangamDay = [];
  List<HoraInfoData> offlineGpanchangamNight = [];
  List<String> offlineMughurthamDaysList = [];
  bool isDataFound = true;

  Future<void> loadOfflineDateWiseHomeInfo({required String date}) async {
    setState(() {
      selectedDate = date;
      _isLoading = true;
    });
    bool isFound = await assetExists(
      'assets/json/homeScreenJson/$date-Home.json',
    );
    if (isFound) {
      final String response = await rootBundle.loadString(
        'assets/json/homeScreenJson/$date-Home.json',
      );
      final Map<String, dynamic> data = jsonDecode(response);

      final List<dynamic> rasidailyJson = data['rasiDaily'];
      final List<dynamic> chandrastamamJson = data['chandrastamam'];
      final List<dynamic> panchangamJson =
          data['panchangamDetail']['Panchangam'];
      final List<dynamic> mangalaNeramdataJson =
          data['panchangamDetail']['MangalaNeram'];
      final List<dynamic> dishaiJson = data['panchangamDetail']['Dishai'];
      final List<dynamic> moonJson = data['panchangamDetail']['Moon'];
      final List<dynamic> horaDayJson = data['horaDay'];
      final List<dynamic> horaNightJson = data['horaNight'];
      final List<dynamic> offlineGpanchangamDays = data['gpanchangamDay'];
      final List<dynamic> offlineGpanchangamNights = data['gpanchangamNight'];

      offlineRasiDailyList.clear();
      offlinePanchangamList.clear();
      offlineMangalaNeramList.clear();
      offlineDishaiList.clear();
      offlineMoonList.clear();
      offlineHoraNightInfo.clear();
      offlineHoraDayInfo.clear();
      offlineGpanchangamDay.clear();
      offlineGpanchangamNight.clear();

      setState(() {
        isDataFound = true;
        offlineSunmoon = SunmoonData.fromJson(data['sunmoon']);
        offlinePanchangamInfo = PanchangamInfoData.fromJson(
          data['panchangamInfo'],
        );
        dailyInfo = DailyInfo.fromJson(data['dailyInfo']);
        offlineHomedates = HomedateDate.fromJson(data['homedates']);
        offlineCustomData = CustomDataData.fromJson(data['customData']);
        inaspiciousDay = InaspiciousDay.fromJson(data['inaspiciousDay']);
        offlinePanchangam = PanchangamData.fromJson(data['panchangam']);
        if (data['chandrastamamRasi'].toString() != "[]") {
          offlienChandrastamamRasi = ChandrastamamRasiData.fromJson(
            data['chandrastamamRasi'],
          );
        }

        offlineHoraNightInfo = horaNightJson
            .map((json) => HoraInfoData.fromJson(json))
            .toList();
        log(offlineHoraNightInfo[0].horaName.toString());
        offlineHoraDayInfo = horaDayJson
            .map((json) => HoraInfoData.fromJson(json))
            .toList();
        offlineGpanchangamDay = offlineGpanchangamDays
            .map((json) => HoraInfoData.fromJson(json))
            .toList();
        offlineGpanchangamNight = offlineGpanchangamNights
            .map((json) => HoraInfoData.fromJson(json))
            .toList();

        offlinePanchangamList = panchangamJson
            .map((json) => PanchangamDetailInfo.fromJson(json))
            .toList();
        offlineMangalaNeramList = mangalaNeramdataJson
            .map((json) => PanchangamDetailInfo.fromJson(json))
            .toList();
        offlineDishaiList = dishaiJson
            .map((json) => PanchangamDetailInfo.fromJson(json))
            .toList();
        offlineMoonList = moonJson
            .map((json) => PanchangamDetailInfo.fromJson(json))
            .toList();

        offlineChandrastamamList = chandrastamamJson
            .map((json) => ChandrastamamData.fromJson(json))
            .toList();
        offlineRasiDailyList = rasidailyJson
            .map((json) => RasiDailyData.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        isDataFound = false;
        offlineRasiDailyList.clear();
        offlinePanchangamList.clear();
        offlineMangalaNeramList.clear();
        offlineDishaiList.clear();
        offlineMoonList.clear();
        offlineHoraNightInfo.clear();
        offlineHoraDayInfo.clear();
        offlineGpanchangamDay.clear();
        offlineGpanchangamNight.clear();
        _isLoading = false;
      });
    }
  }

  Future<void> loadOfflineMonthData(String month, String year) async {
    try {
      _isLoading = true;

      bool isFound = await assetExists(
        'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
      );
      if (isFound) {
        final String monthData = await rootBundle.loadString(
          'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
        );
        final Map<String, dynamic> data = jsonDecode(monthData);
        final String mughurthamDayJson = data['mughurthamDays'];

        offlineMughurthamDaysList.clear();
        setState(() {
          offlineMughurthamDaysList = mughurthamDayJson
              .split(',')
              .map((day) => day.trim())
              .toList();

          if (_selectedTabIndex == 2) {
            currentyear = year;
            if (offlineMughurthamDaysList.length > 0) {
              selectedDateIndex = 0;
              var month = (calenderMonthId + 1).toString().padLeft(2, '0');
              loadOfflineDateWiseHomeInfo(
                date:
                    "${currentyear.toString()}-$month-${offlineMughurthamDaysList[0].toString().padLeft(2, '0')}",
              );
            } else {
              selectedDateIndex = -1;
            }
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          if (_selectedTabIndex == 2) {
            selectedDateIndex = -1;
          }
          offlineMughurthamDaysList.clear();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading data=====> for $month: $e');
    }
  }

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    selectedDateIndex = 0;
    todaydate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    currentyear = DateFormat('yyyy').format(DateTime.now());
    currentmonth = DateFormat('MMMM').format(DateTime.now());
    currentYear = DateTime.now().year;

    String thisMonth = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern18);
    for (int i = 0; i < Constants.calendarData.length; i++) {
      if (thisMonth == Constants.calendarData[i].monthName) {
        Constants.currentMonthIndex = i;
      }
    }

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

    if (_selectedTabIndex != 2) {
      loadOfflineDateWiseHomeInfo(date: selectedDate);
    }
    loadOfflineMonthData(DateFormat('MMM').format(DateTime.now()), currentyear);

    initializeDateFormatting();

    setState(() {
      _selectedTabIndex = widget.selectedTabIndex == null
          ? 0
          : widget.selectedTabIndex!;
    });
  }

  int selectedMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int selectedYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );
  bool isExpanded = true;
  final ScreenshotController _screenshotController = ScreenshotController();

  String selectedMonth1 = DateFormat('MMMM').format(DateTime.now());
  int selectedYear1 = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );
  bool isLoading = false;
  late TabController tabController;
  int calenderMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int calenderYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: _selectedTabIndex,
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle.copyWith(
              fontSize: 20,
              color: AppColor.colorPrimary,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
            onPressed: () {
              navigatePop(context);
            },
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColor.colorPrimary,
            onTap: (value) {
              setState(() {
                _selectedTabIndex = value;
                selectedDate = AppDateUtils.getCurrentTime(
                  AppDateUtils.DatePattern10,
                );
                String thisMonth = AppDateUtils.getCurrentTime(
                  AppDateUtils.DatePattern18,
                );
                for (int i = 0; i < Constants.calendarData.length; i++) {
                  if (thisMonth == Constants.calendarData[i].monthName) {
                    Constants.currentMonthIndex = i;
                  }
                }
              });
              if (_selectedTabIndex != 2) {
                loadOfflineDateWiseHomeInfo(date: selectedDate);
              }
              loadOfflineMonthData(
                DateFormat('MMM').format(DateTime.now()),
                currentyear,
              );
            },
            tabs: [
              const Tab(
                child: Text(
                  "பஞ்சாங்கம்",
                  style: TextStyle(
                    fontFamily: 'Bamini,Sans-serif',
                    color: AppColor.colorsecondPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Tab(
                child: Text(
                  "ராசி பலன்",
                  style: TextStyle(
                    fontFamily: 'Bamini,Sans-serif',
                    color: AppColor.colorsecondPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // const Tab(
              //   child: Text(
              //     "சுபமுகூர்த்தம்",
              //     style: TextStyle(
              //       fontFamily: 'Bamini,Sans-serif',
              //       color: AppColor.colorSecondary,
              //       fontSize: 14,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ),
              // ),
              // const Tab(
              //   child: Text(
              //     "கௌரி பஞ்சாங்கம்",
              //     style: TextStyle(
              //       fontFamily: 'Bamini,Sans-serif',
              //       color: AppColor.colorSecondary,
              //       fontSize: 14,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ),
              // ),
              // const Tab(
              //   child: Text(
              //     "ஹோரை",
              //     style: TextStyle(
              //       fontFamily: 'Bamini,Sans-serif',
              //       color: AppColor.colorSecondary,
              //       fontSize: 14,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              // height: MediaQuery.of(context).size.height,
              // color: Colors.transparent,
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  formatTab1Data(),

                  //Tab 2
                  //ராசி பலன்
                  formatTab2Data(),

                  //Tab 31
                  //சுபமுகூர்த்தம்
                  Container(
                    color: const Color(0xFFf6f6e8),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          loadCustomMonthCalender(
                            context: context,
                            calType: 'tm',
                            selectedMonth: calenderMonthId,
                            selectedYear: calenderYear,
                            onSelectMonth:
                                (BuildContext context, int monthId, int year) {
                                  setState(() {
                                    selectedDateIndex = 0;
                                    calenderMonthId = monthId;
                                    calenderYear = year;
                                    selectedYear1 = year;
                                    if (monthId != -1) {
                                      selectedMonth1 = Constants
                                          .MonthPickerData[monthId]
                                          .enMonth;
                                      loadOfflineMonthData(
                                        Constants.enMonthName[monthId]
                                            .toLowerCase(),
                                        calenderYear.toString(),
                                      );
                                    } else {
                                      selectedMonth1 = "All";
                                    }
                                  });
                                },
                            onChangeYear: (BuildContext context, int year) {
                              setState(() {
                                setState(() {
                                  selectedDateIndex = 0;
                                });
                                calenderYear = year;
                                loadOfflineMonthData(
                                  Constants.enMonthName[calenderMonthId]
                                      .toLowerCase(),
                                  calenderYear.toString(),
                                );
                              });
                            },
                            isNeedAll: false,
                          ),
                          Screenshot(
                            controller: _screenshotController,
                            child: Container(
                              color: const Color(0xFFf6f6e8),
                              child: Column(
                                children: [
                                  if (offlineMughurthamDaysList.length > 0) ...[
                                    Container(
                                      margin: const EdgeInsets.all(10.0),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: AppColor.colorBlack,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.orange[900],
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(
                                                      15,
                                                    ),
                                                    topRight: Radius.circular(
                                                      15,
                                                    ),
                                                  ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                      ),
                                                  child: Image.asset(
                                                    'assets/calendar.png',
                                                    width: 50,
                                                    height: 50,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                Text(
                                                  "Dates",
                                                  style: AppStyle.txtFieldHeader
                                                      .copyWith(
                                                        color: Colors.white,
                                                      ),
                                                  textAlign: TextAlign.center,
                                                ),
                                                const Spacer(),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    CircleAvatar(
                                                      backgroundColor:
                                                          AppColor.colorWhite,
                                                      radius: 17,
                                                      child: IconButton(
                                                        onPressed: () {
                                                          setState(() {
                                                            isShareLoading =
                                                                true;
                                                          });
                                                          captureShare(
                                                            screenshotController:
                                                                _screenshotController,
                                                          );
                                                        },
                                                        icon: const Icon(
                                                          Icons.share,
                                                          color: AppColor
                                                              .colorPrimary,
                                                          size: 15,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              bottom: 10,
                                            ),
                                            child: SizedBox(
                                              height: 50,
                                              child: ListView.builder(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                itemCount:
                                                    offlineMughurthamDaysList
                                                        .length,
                                                itemBuilder: (context, index) {
                                                  return InkWell(
                                                    onTap: () {
                                                      setState(() {
                                                        selectedDateIndex =
                                                            index;
                                                      });
                                                      var month =
                                                          (calenderMonthId + 1)
                                                              .toString()
                                                              .padLeft(2, '0');
                                                      loadOfflineDateWiseHomeInfo(
                                                        date:
                                                            "${currentyear.toString()}-$month-${offlineMughurthamDaysList[index].toString().padLeft(2, '0')}",
                                                      );
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColor.colorWhite,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5,
                                                            ),
                                                        border: Border.all(
                                                          width: 1,
                                                          color:
                                                              index ==
                                                                  selectedDateIndex
                                                              ? AppColor
                                                                    .colorPrimary
                                                              : AppColor
                                                                    .colorGray,
                                                        ),
                                                      ),
                                                      margin:
                                                          const EdgeInsets.all(
                                                            5,
                                                          ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 15,
                                                            ),
                                                        child: Center(
                                                          child: Text(
                                                            offlineMughurthamDaysList[index],
                                                            style: TextStyle(
                                                              color:
                                                                  index ==
                                                                      selectedDateIndex
                                                                  ? AppColor
                                                                        .colorPrimary
                                                                  : AppColor
                                                                        .colorBlack,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 18,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (selectedDateIndex != -1) ...[
                                    Column(
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: AppColor.colorPrimary,
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                          ),
                                          width: double.maxFinite,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                '${offlineHomedates?.engMonth}'
                                                ' - '
                                                ' ${offlineHomedates?.tamilWeekDay}',
                                                textAlign: TextAlign.center,
                                                style: AppStyle.textAppStyle
                                                    .copyWith(
                                                      color:
                                                          AppColor.colorWhite,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              Text(
                                                AppDateUtils.formatDateFromString(
                                                  selectedDate,
                                                  AppDateUtils.DatePattern9,
                                                ),
                                                style: AppStyle.textAppStyle
                                                    .copyWith(
                                                      color: Colors.white,
                                                      fontSize: 34,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        loadContainer1(),
                                        loadContainer2(),
                                        loadContainer9(),
                                        loadContainer3(),
                                        loadContainer4(),
                                        //loadContainer5(),
                                        loadContainer6(),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  formatTab4Data(),

                  formatTab5Data(),
                ],
              ),
            ),
            _isBannerAdReady && _bannerAd != null
                ? Container(
                    alignment: Alignment.center,
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  )
                : SizedBox(),
          ],
        ),
      ),
    );
  }

  formatTab1Data() {
    return Column(
      children: [
        SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColor.colorthirdPrimary,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          width: double.maxFinite,
          child: Row(
            children: [
              const SizedBox(width: 10),
              InkWell(
                onTap: () {
                  setState(() {
                    selectedDate = AppDateUtils.getSub1Date(selectedDate);
                    loadOfflineDateWiseHomeInfo(date: selectedDate);
                  });
                },
                child: Container(
                  height: 35,
                  width: 35,
                  child: Center(
                    child: Image.asset(
                      'assets/leftarrrow.png',
                      color: AppColor.colorsecondPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: (offlineHomedates == null)
                    ? Container()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                            textAlign: TextAlign.center,
                            style: AppStyle.textAppStyle.copyWith(
                              color: AppColor.colorsecondPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            AppDateUtils.formatDateFromString(
                              selectedDate,
                              AppDateUtils.DatePattern9,
                            ),
                            style: AppStyle.textAppStyle.copyWith(
                              color: AppColor.colorsecondPrimary,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          appText(
                            text:
                                '${offlinePanchangamInfo!.tdate} ${offlinePanchangamInfo!.tmonth} , ${offlinePanchangamInfo!.tyear}',
                            textAlign: TextAlign.center,
                            style: AppStyle.textAppStyle.copyWith(
                              color: AppColor.colorsecondPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    selectedDate = AppDateUtils.getAdd1Date(selectedDate);
                    loadOfflineDateWiseHomeInfo(date: selectedDate);
                  });
                },
                child: Container(
                  height: 35,
                  width: 35,
                  child: Center(
                    child: Image.asset(
                      'assets/rightarrow.png',
                      color: AppColor.colorsecondPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
            ],
          ),
        ),
        SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Container(
              child: isDataFound
                  ? Column(
                      children: [
                        // loadContainer1(),
                        // loadContainer2(),
                        // loadContainer9(),
                        loadContainer3(),
                        loadContainer4(),
                        loadContainer5(),
                        loadContainer6(),
                        loadContainer8(),
                        if (offlinePanchangamList.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColor.colorBlack,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Container(
                                        decoration: const BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                          color: Color(0xFFDD9E37),
                                        ),
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  "இன்றைக்கு பஞ்சாங்கம்",
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        children: offlinePanchangamList.map((
                                          item,
                                        ) {
                                          return Column(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.only(
                                                  top: 5.0,
                                                  bottom: 5,
                                                  left: 10,
                                                  right: 10,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        item.name.toString(),
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: AppColor
                                                                  .colorPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        item.value.toString(),
                                                        style: AppStyle
                                                            .txtFieldValue,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (offlinePanchangamList.last !=
                                                  item) ...[
                                                Divider(),
                                              ],
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                        if (offlineMangalaNeramList.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColor.colorBlack,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Container(
                                        decoration: const BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                          color: Color(0xFFDD9E37),
                                        ),
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  "மங்கள நேரம்",
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        children: offlineMangalaNeramList.map((
                                          item,
                                        ) {
                                          return Column(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.only(
                                                  top: 5.0,
                                                  bottom: 5,
                                                  left: 10,
                                                  right: 10,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        item.name.toString(),
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: AppColor
                                                                  .colorPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        item.value.toString(),
                                                        style: AppStyle
                                                            .txtFieldValue,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (offlineMangalaNeramList
                                                      .last !=
                                                  item) ...[
                                                Divider(),
                                              ],
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                        if (offlineDishaiList.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColor.colorBlack,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Container(
                                        decoration: const BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                          color: Color(0xFFDD9E37),
                                        ),
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  "திஷ ஸூல",
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        children: offlineDishaiList.map((item) {
                                          return Column(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.only(
                                                  top: 5.0,
                                                  bottom: 5,
                                                  left: 10,
                                                  right: 10,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        item.name.toString(),
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: AppColor
                                                                  .colorPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        item.value.toString(),
                                                        style: AppStyle
                                                            .txtFieldValue,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (offlineDishaiList.last !=
                                                  item) ...[
                                                Divider(),
                                              ],
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                        if (offlineMoonList.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColor.colorBlack,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Container(
                                        decoration: const BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                          color: Color(0xFFDD9E37),
                                        ),
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  "சந்திரபலம் மற்றும் தரபலம்",
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        children: offlineMoonList.map((item) {
                                          return Column(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.only(
                                                  top: 5.0,
                                                  bottom: 5,
                                                  left: 10,
                                                  right: 10,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        item.name.toString(),
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: AppColor
                                                                  .colorPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        item.value.toString(),
                                                        style: AppStyle
                                                            .txtFieldValue,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (offlineMoonList.last !=
                                                  item) ...[
                                                Divider(),
                                              ],
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                        if (offlineGpanchangamDay.isNotEmpty ||
                            offlineGpanchangamNight.isNotEmpty) ...[
                          Container(
                            margin: EdgeInsets.only(left: 10, right: 10),
                            child: Column(
                              children: [
                                Container(
                                  height: 50.0,
                                  decoration: BoxDecoration(
                                    color: AppColor.colorPrimary,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(15),
                                      topRight: Radius.circular(15),
                                    ),
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: appText(
                                        text: 'கௌரி பஞ்சாங்கம்',
                                        style: AppStyle.txtFieldHeader.copyWith(
                                          color: AppColor.colorWhite,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFFEC9E),
                                            border: Border(
                                              left: BorderSide(
                                                color: Colors.grey,
                                              ),
                                              right: BorderSide(
                                                color: Colors.grey,
                                                width: 0.5,
                                              ),
                                            ),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0,
                                              ),
                                              child: appText(
                                                text: 'காலை',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: AppColor
                                                          .colorSecondary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              right: BorderSide(
                                                color: Colors.grey,
                                              ),
                                              left: BorderSide(
                                                color: Colors.grey,
                                              ),
                                            ),
                                            color: Color(0xFFFFEC9E),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0,
                                              ),
                                              child: appText(
                                                text: 'இரவு',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: AppColor
                                                          .colorSecondary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Table(
                                  border: TableBorder.all(
                                    color: Colors.black26,
                                  ),
                                  children: [
                                    TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (var item
                                                  in offlineGpanchangamDay)
                                                Container(
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColor.colorWhite,
                                                        border: Border(
                                                          left: BorderSide(
                                                            color: Colors.grey,
                                                          ),
                                                          bottom: BorderSide(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                  width: 300,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 6.0,
                                                          bottom: 6.0,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal:
                                                                    25.0,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                item.horaName ==
                                                                    'சோரம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : item.horaName ==
                                                                      'ரோகம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : (item.horaName ==
                                                                          'விஷம்'
                                                                      ? AppColor
                                                                            .pinkColors
                                                                      : AppColor
                                                                            .greenColor),
                                                            borderRadius:
                                                                const BorderRadius.only(
                                                                  bottomLeft:
                                                                      Radius.circular(
                                                                        16,
                                                                      ),
                                                                  topRight:
                                                                      Radius.circular(
                                                                        16,
                                                                      ),
                                                                ),
                                                          ),
                                                          child: Text(
                                                            '${item.horaName}',
                                                            style: AppStyle
                                                                .txtFieldHeader
                                                                .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                        Text(
                                                          '${item.horaTime}',
                                                          style: AppStyle.txtFieldValue.copyWith(
                                                            color:
                                                                item.horaName ==
                                                                    'சோரம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : item.horaName ==
                                                                      'ரோகம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : (item.horaName ==
                                                                          'விஷம்'
                                                                      ? AppColor
                                                                            .pinkColors
                                                                      : AppColor
                                                                            .greenColor),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (var item
                                                  in offlineGpanchangamNight)
                                                Container(
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColor.colorWhite,
                                                        border: Border(
                                                          right: BorderSide(
                                                            color: Colors.grey,
                                                          ),
                                                          bottom: BorderSide(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                  width: 300,
                                                  // color: AppColor.colorWhite,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 6.0,
                                                          bottom: 6.0,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal:
                                                                    25.0,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                item.horaName ==
                                                                    'சோரம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : item.horaName ==
                                                                      'ரோகம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : (item.horaName ==
                                                                          'விஷம்'
                                                                      ? AppColor
                                                                            .pinkColors
                                                                      : AppColor
                                                                            .greenColor),
                                                            borderRadius:
                                                                const BorderRadius.only(
                                                                  bottomLeft:
                                                                      Radius.circular(
                                                                        16,
                                                                      ),
                                                                  topRight:
                                                                      Radius.circular(
                                                                        16,
                                                                      ),
                                                                ),
                                                          ),
                                                          child: Text(
                                                            '${item.horaName}',
                                                            style: AppStyle
                                                                .txtFieldHeader
                                                                .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                        Text(
                                                          '${item.horaTime}',
                                                          style: AppStyle.txtFieldValue.copyWith(
                                                            color:
                                                                item.horaName ==
                                                                    'சோரம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : item.horaName ==
                                                                      'ரோகம்'
                                                                ? AppColor
                                                                      .pinkColors
                                                                : (item.horaName ==
                                                                          'விஷம்'
                                                                      ? AppColor
                                                                            .pinkColors
                                                                      : AppColor
                                                                            .greenColor),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                              bottomLeft: Radius.circular(5),
                                            ),
                                            color: Color(0xFFFFEC9E),
                                            border: Border(
                                              bottom: BorderSide(
                                                color: Colors.grey,
                                                width: 1.0,
                                              ),
                                              left: BorderSide(
                                                color: Colors.grey,
                                                width: 1.0,
                                              ),
                                              right: BorderSide(
                                                color: Colors.grey,
                                                width: 0.5,
                                              ),
                                            ),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 8.0,
                                                  ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 20.0,
                                                    height: 20.0,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColor.greenColor,
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: Colors.white,
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8.0),
                                                  Text(
                                                    'சுப',
                                                    style: AppStyle
                                                        .txtFieldHeader
                                                        .copyWith(
                                                          color: Color(
                                                            0xFF60439A,
                                                          ),
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                              bottomRight: Radius.circular(5),
                                            ),
                                            color: Color(0xFFFFEC9E),
                                            border: Border(
                                              bottom: BorderSide(
                                                color: Colors.grey,
                                                width: 1.0,
                                              ),
                                              left: BorderSide(
                                                color: Colors.grey,
                                                width: 0.5,
                                              ),
                                              right: BorderSide(
                                                color: Colors.grey,
                                                width: 1.0,
                                              ),
                                            ),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 8.0,
                                                  ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 20.0,
                                                    height: 20.0,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColor.pinkColors,
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: Colors.white,
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8.0),
                                                  Text(
                                                    'அசுபமானது',
                                                    style: AppStyle
                                                        .txtFieldHeader
                                                        .copyWith(
                                                          color: Color(
                                                            0xFF60439A,
                                                          ),
                                                        ),
                                                  ),
                                                ],
                                              ),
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
                        ],
                        if (offlineHoraDayInfo.isNotEmpty ||
                            offlineHoraDayInfo.isNotEmpty) ...[
                          Container(
                            margin: EdgeInsets.only(
                              top: 10,
                              left: 10,
                              right: 10,
                            ),
                            child: Column(
                              children: [
                                Container(
                                  height: 50.0,
                                  decoration: BoxDecoration(
                                    color: AppColor.colorPrimary,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(15),
                                      topRight: Radius.circular(15),
                                    ),
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: appText(
                                        text: 'ஹோரை',
                                        style: AppStyle.txtFieldHeader.copyWith(
                                          color: AppColor.colorWhite,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFFEC9E),
                                            border: Border(
                                              left: BorderSide(
                                                color: Colors.grey,
                                              ),
                                              right: BorderSide(
                                                color: Colors.grey,
                                                width: 0.5,
                                              ),
                                            ),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0,
                                              ),
                                              child: appText(
                                                text: 'காலை',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: AppColor
                                                          .colorSecondary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              right: BorderSide(
                                                color: Colors.grey,
                                              ),
                                              left: BorderSide(
                                                color: Colors.grey,
                                              ),
                                            ),
                                            color: Color(0xFFFFEC9E),
                                          ),
                                          height: 50.0,
                                          child: Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0,
                                              ),
                                              child: appText(
                                                text: 'இரவு',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: AppColor
                                                          .colorSecondary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Table(
                                  border: TableBorder.all(
                                    color: Colors.black26,
                                  ),
                                  children: [
                                    TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (var item
                                                  in offlineHoraDayInfo)
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    3.0,
                                                  ),
                                                  child: Container(
                                                    width: 300,
                                                    color: const Color(
                                                      0xFFDCE9E5,
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 6.0,
                                                            bottom: 6.0,
                                                          ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      25.0,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  item.horaName ==
                                                                      'செவ்வாய்'
                                                                  ? const Color(
                                                                      0xFFBD081C,
                                                                    )
                                                                  : item.horaName ==
                                                                        'நிலா'
                                                                  ? Colors.black
                                                                  : item.horaName ==
                                                                        'சூரியன்'
                                                                  ? Colors.black
                                                                  : (item.horaName ==
                                                                            'வியாழன்'
                                                                        ? Colors
                                                                              .black
                                                                        : Colors
                                                                              .green[800]),
                                                              borderRadius:
                                                                  const BorderRadius.only(
                                                                    bottomLeft:
                                                                        Radius.circular(
                                                                          16,
                                                                        ),
                                                                    topRight:
                                                                        Radius.circular(
                                                                          16,
                                                                        ),
                                                                  ),
                                                            ),
                                                            child: appText(
                                                              text:
                                                                  '${item.horaName}',
                                                              style: AppStyle
                                                                  .txtFieldHeader
                                                                  .copyWith(
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 5,
                                                          ),
                                                          Text(
                                                            '${item.horaTime}',
                                                            style: AppStyle.txtFieldValue.copyWith(
                                                              color:
                                                                  item.horaName ==
                                                                      'செவ்வாய்'
                                                                  ? const Color(
                                                                      0xFFBD081C,
                                                                    )
                                                                  : item.horaName ==
                                                                        'நிலா'
                                                                  ? Colors.black
                                                                  : item.horaName ==
                                                                        'சூரியன்'
                                                                  ? Colors.black
                                                                  : (item.horaName ==
                                                                            'வியாழன்'
                                                                        ? Colors
                                                                              .black
                                                                        : Colors
                                                                              .green[800]),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (var item
                                                  in offlineHoraNightInfo)
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    3.0,
                                                  ),
                                                  child: Container(
                                                    width: 300,
                                                    color: const Color(
                                                      0xFFDCE9E5,
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 6.0,
                                                            bottom: 6.0,
                                                          ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      25.0,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  item.horaName ==
                                                                      'செவ்வாய்'
                                                                  ? const Color(
                                                                      0xFFBD081C,
                                                                    )
                                                                  : item.horaName ==
                                                                        'நிலா'
                                                                  ? Colors.black
                                                                  : item.horaName ==
                                                                        'சூரியன்'
                                                                  ? Colors.black
                                                                  : (item.horaName ==
                                                                            'வியாழன்'
                                                                        ? Colors
                                                                              .black
                                                                        : Colors
                                                                              .green[800]),
                                                              borderRadius:
                                                                  const BorderRadius.only(
                                                                    bottomLeft:
                                                                        Radius.circular(
                                                                          16,
                                                                        ),
                                                                    topRight:
                                                                        Radius.circular(
                                                                          16,
                                                                        ),
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              '${item.horaName}',
                                                              style: AppStyle
                                                                  .txtFieldHeader
                                                                  .copyWith(
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 5,
                                                          ),
                                                          appText(
                                                            text:
                                                                '${item.horaTime}',
                                                            style: AppStyle.txtFieldValue.copyWith(
                                                              color:
                                                                  item.horaName ==
                                                                      'செவ்வாய்'
                                                                  ? const Color(
                                                                      0xFFBD081C,
                                                                    )
                                                                  : item.horaName ==
                                                                        'நிலா'
                                                                  ? Colors.black
                                                                  : item.horaName ==
                                                                        'சூரியன்'
                                                                  ? Colors.black
                                                                  : (item.horaName ==
                                                                            'வியாழன்'
                                                                        ? Colors
                                                                              .black
                                                                        : Colors
                                                                              .green[800]),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Container(
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFFFEC9E),
                                                border: Border(
                                                  right: BorderSide(
                                                    color: Colors.white,
                                                    width: 1.0,
                                                  ),
                                                ),
                                              ),
                                              height: 50.0,
                                              child: Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 8.0,
                                                      ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Container(
                                                        width: 20.0,
                                                        height: 20.0,
                                                        decoration:
                                                            BoxDecoration(
                                                              color: Colors
                                                                  .green[900],
                                                              shape: BoxShape
                                                                  .circle,
                                                              border: Border.all(
                                                                color: Colors
                                                                    .white,
                                                                width: 1.0,
                                                              ),
                                                            ),
                                                      ),
                                                      const SizedBox(
                                                        width: 8.0,
                                                      ),
                                                      appText(
                                                        text: 'சுப',
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: Color(
                                                                0xFF60439A,
                                                              ),
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
                                            child: Container(
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFFFEC9E),
                                                border: Border(
                                                  right: BorderSide(
                                                    color: Colors.white,
                                                    width: 1.0,
                                                  ),
                                                ),
                                              ),
                                              height: 50.0,
                                              child: Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 8.0,
                                                      ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Container(
                                                        width: 20.0,
                                                        height: 20.0,
                                                        decoration:
                                                            BoxDecoration(
                                                              color:
                                                                  const Color(
                                                                    0xFFBD081C,
                                                                  ),
                                                              shape: BoxShape
                                                                  .circle,
                                                              border: Border.all(
                                                                color: Colors
                                                                    .white,
                                                                width: 1.0,
                                                              ),
                                                            ),
                                                      ),
                                                      const SizedBox(
                                                        width: 8.0,
                                                      ),
                                                      Text(
                                                        'அசுபமானது',
                                                        style: AppStyle
                                                            .txtFieldHeader
                                                            .copyWith(
                                                              color: Color(
                                                                0xFF60439A,
                                                              ),
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 10),
                      ],
                    )
                  : Center(
                      child: Text(
                        'No data found',
                        style: AppStyle.txtFieldHeader.copyWith(
                          color: AppColor.colorPrimary,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  // formatTab1Data() {
  //   return SingleChildScrollView(
  //     child: Column(
  //       children: [
  //         // loadCustomCalender(
  //         //   context: context,
  //         //   monthController: PageController(
  //         //     initialPage: Constants.currentMonthIndex,
  //         //   ),
  //         //   selectedDate: selectedDate,
  //         //   onSelectDate: (BuildContext context, String returnDate,
  //         //       List<SpecialDay> specialDay) {
  //         //     setState(() {
  //         //       selectedDate = returnDate;
  //         //       loadOfflineDateWiseHomeInfo(date: selectedDate);
  //         //     });
  //         //   },
  //         //   onMonthChange: (BuildContext context, int month, String monthName,
  //         //       String year) {},
  //         // ),
  //         if (isDataFound) ...[
  //           Column(
  //             children: [
  //               //View Status
  //               SizedBox(height: 10),
  //               Container(
  //                 margin: const EdgeInsets.symmetric(horizontal: 10),
  //                 padding: const EdgeInsets.all(5),
  //                 decoration: BoxDecoration(
  //                     color: AppColor.colorPrimary,
  //                     borderRadius: const BorderRadius.all(Radius.circular(10))),
  //                 width: double.maxFinite,
  //                 child: Row(
  //                   children: [
  //                     const SizedBox(width: 10),
  //                     InkWell(
  //                       onTap: () {
  //                         setState(() {
  //                           selectedDate = AppDateUtils.getSub1Date(selectedDate);
  //                           loadOfflineDateWiseHomeInfo(date: selectedDate);
  //                         });
  //                       },
  //                       child: Container(
  //                         height: 35,
  //                         width: 35,
  //                         child: Center(
  //                           child: Image.asset(
  //                             'assets/leftarrrow.png',
  //                             color: AppColor.colorWhite,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                     Expanded(
  //                         child: (offlineHomedates == null)
  //                             ? Container()
  //                             : Column(
  //                           mainAxisAlignment: MainAxisAlignment.center,
  //                           children: [
  //                               Text(
  //                                 '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
  //                                 textAlign: TextAlign.center,
  //                                 style: AppStyle.textAppStyle.copyWith(
  //                                     color: AppColor.colorWhite,
  //                                     fontSize: 14,
  //                                     fontWeight: FontWeight.w700),
  //                               ),
  //                             Text(
  //                               AppDateUtils.formatDateFromString(
  //                                   selectedDate, AppDateUtils.DatePattern9),
  //                               style: AppStyle.textAppStyle.copyWith(
  //                                 color: Colors.white,
  //                                 fontSize: 34,
  //                                 fontWeight: FontWeight.bold,
  //                               ),
  //                             ),
  //                               appText(
  //                                 text:
  //                                 '${offlinePanchangamInfo!.tdate} ${offlinePanchangamInfo!.tmonth} , ${offlinePanchangamInfo!.tyear}',
  //                                 textAlign: TextAlign.center,
  //                                 style: AppStyle.textAppStyle.copyWith(
  //                                   color: AppColor.colorWhite,
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w700,
  //                                 ),
  //                               )
  //
  //                           ],
  //                         )),
  //                     InkWell(
  //                       onTap: () {
  //                         setState(() {
  //                           selectedDate = AppDateUtils.getAdd1Date(selectedDate);
  //                           loadOfflineDateWiseHomeInfo(date: selectedDate);
  //                         });
  //                       },
  //                       child: Container(
  //                         height: 35,
  //                         width: 35,
  //                         child: Center(
  //                           child: Image.asset(
  //                             'assets/rightarrow.png',
  //                             color: AppColor.colorWhite,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                     SizedBox(width: 10),
  //                   ],
  //                 ),
  //               ),
  //               // Container(
  //               //   margin: const EdgeInsets.symmetric(horizontal: 10),
  //               //   padding: const EdgeInsets.all(5),
  //               //   decoration: BoxDecoration(
  //               //       color: AppColor.colorPrimary,
  //               //       borderRadius:
  //               //           const BorderRadius.all(Radius.circular(10))),
  //               //   width: double.maxFinite,
  //               //   child: Column(
  //               //     mainAxisAlignment: MainAxisAlignment.center,
  //               //     children: [
  //               //       Text(
  //               //         '${offlineHomedates?.engMonth}'
  //               //         ' - '
  //               //         ' ${offlineHomedates?.tamilWeekDay}',
  //               //         textAlign: TextAlign.center,
  //               //         style: AppStyle.textAppStyle.copyWith(
  //               //             color: AppColor.colorWhite,
  //               //             fontSize: 14,
  //               //             fontWeight: FontWeight.w700),
  //               //       ),
  //               //       Text(
  //               //         AppDateUtils.formatDateFromString(
  //               //             selectedDate, AppDateUtils.DatePattern9),
  //               //         style: AppStyle.textAppStyle.copyWith(
  //               //           color: Colors.white,
  //               //           fontSize: 34,
  //               //           fontWeight: FontWeight.bold,
  //               //         ),
  //               //       ),
  //               //     ],
  //               //   ),
  //               // ),
  //               SizedBox(height: 10),
  //               // loadContainer1(),
  //               // loadContainer2(),
  //               // loadContainer9(),
  //               // loadContainer3(),
  //               // loadContainer4(),
  //               //loadContainer5(),
  //               // loadContainer6(),
  //               // loadContainer8(),
  //               if (offlinePanchangamList.isNotEmpty) ...[
  //                 Container(
  //                   margin: const EdgeInsets.only(left: 10, right: 10),
  //                   decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(10),
  //                       border:
  //                           Border.all(color: AppColor.colorBlack, width: 1)),
  //                   child: Row(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           children: [
  //                             Container(
  //                               decoration: const BoxDecoration(
  //                                 borderRadius: BorderRadius.only(
  //                                   topLeft: Radius.circular(10),
  //                                   topRight: Radius.circular(10),
  //                                 ),
  //                                 color: Color(0xFFDD9E37),
  //                               ),
  //                               child: Center(
  //                                   child: Padding(
  //                                 padding:
  //                                     const EdgeInsets.symmetric(vertical: 10),
  //                                 child: Column(
  //                                   children: [
  //                                     Text(
  //                                       "இன்றைக்கு பஞ்சாங்கம்",
  //                                       style: AppStyle.txtFieldHeader,
  //                                     ),
  //                                   ],
  //                                 ),
  //                               )),
  //                             ),
  //                             Column(
  //                               children: offlinePanchangamList.map((item) {
  //                                 return Column(
  //                                   children: [
  //                                     Container(
  //                                       padding: const EdgeInsets.only(
  //                                           top: 5.0,
  //                                           bottom: 5,
  //                                           left: 10,
  //                                           right: 10),
  //                                       child: Row(
  //                                         mainAxisAlignment:
  //                                             MainAxisAlignment.spaceBetween,
  //                                         children: [
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.name.toString(),
  //                                               style: AppStyle.txtFieldHeader
  //                                                   .copyWith(
  //                                                       color: AppColor
  //                                                           .colorPrimary),
  //                                             ),
  //                                           ),
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.value.toString(),
  //                                               style: AppStyle.txtFieldValue,
  //                                             ),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                     if (offlinePanchangamList.last !=
  //                                         item) ...[Divider()]
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 SizedBox(height: 10),
  //               ],
  //
  //               if (offlineMangalaNeramList.isNotEmpty) ...[
  //                 Container(
  //                   margin: const EdgeInsets.only(left: 10, right: 10),
  //                   decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(10),
  //                       border:
  //                           Border.all(color: AppColor.colorBlack, width: 1)),
  //                   child: Row(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           children: [
  //                             Container(
  //                               decoration: const BoxDecoration(
  //                                 borderRadius: BorderRadius.only(
  //                                   topLeft: Radius.circular(10),
  //                                   topRight: Radius.circular(10),
  //                                 ),
  //                                 color: Color(0xFFDD9E37),
  //                               ),
  //                               child: Center(
  //                                   child: Padding(
  //                                 padding:
  //                                     const EdgeInsets.symmetric(vertical: 10),
  //                                 child: Column(
  //                                   children: [
  //                                     Text(
  //                                       "மங்கள நேரம்",
  //                                       style: AppStyle.txtFieldHeader,
  //                                     ),
  //                                   ],
  //                                 ),
  //                               )),
  //                             ),
  //                             Column(
  //                               children: offlineMangalaNeramList.map((item) {
  //                                 return Column(
  //                                   children: [
  //                                     Container(
  //                                       padding: const EdgeInsets.only(
  //                                           top: 5.0,
  //                                           bottom: 5,
  //                                           left: 10,
  //                                           right: 10),
  //                                       child: Row(
  //                                         mainAxisAlignment:
  //                                             MainAxisAlignment.spaceBetween,
  //                                         children: [
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.name.toString(),
  //                                               style: AppStyle.txtFieldHeader
  //                                                   .copyWith(
  //                                                       color: AppColor
  //                                                           .colorPrimary),
  //                                             ),
  //                                           ),
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.value.toString(),
  //                                               style: AppStyle.txtFieldValue,
  //                                             ),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                     if (offlineMangalaNeramList.last !=
  //                                         item) ...[Divider()]
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 SizedBox(height: 10),
  //               ],
  //
  //               if (offlineDishaiList.isNotEmpty) ...[
  //                 Container(
  //                   margin: const EdgeInsets.only(left: 10, right: 10),
  //                   decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(10),
  //                       border:
  //                           Border.all(color: AppColor.colorBlack, width: 1)),
  //                   child: Row(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           children: [
  //                             Container(
  //                               decoration: const BoxDecoration(
  //                                 borderRadius: BorderRadius.only(
  //                                   topLeft: Radius.circular(10),
  //                                   topRight: Radius.circular(10),
  //                                 ),
  //                                 color: Color(0xFFDD9E37),
  //                               ),
  //                               child: Center(
  //                                   child: Padding(
  //                                 padding:
  //                                     const EdgeInsets.symmetric(vertical: 10),
  //                                 child: Column(
  //                                   children: [
  //                                     Text(
  //                                       "திஷ ஸூல",
  //                                       style: AppStyle.txtFieldHeader,
  //                                     ),
  //                                   ],
  //                                 ),
  //                               )),
  //                             ),
  //                             Column(
  //                               children: offlineDishaiList.map((item) {
  //                                 return Column(
  //                                   children: [
  //                                     Container(
  //                                       padding: const EdgeInsets.only(
  //                                           top: 5.0,
  //                                           bottom: 5,
  //                                           left: 10,
  //                                           right: 10),
  //                                       child: Row(
  //                                         mainAxisAlignment:
  //                                             MainAxisAlignment.spaceBetween,
  //                                         children: [
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.name.toString(),
  //                                               style: AppStyle.txtFieldHeader
  //                                                   .copyWith(
  //                                                       color: AppColor
  //                                                           .colorPrimary),
  //                                             ),
  //                                           ),
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.value.toString(),
  //                                               style: AppStyle.txtFieldValue,
  //                                             ),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                     if (offlineDishaiList.last != item) ...[
  //                                       Divider()
  //                                     ]
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 SizedBox(height: 10),
  //               ],
  //
  //               if (offlineMoonList.isNotEmpty) ...[
  //                 Container(
  //                   margin: const EdgeInsets.only(left: 10, right: 10),
  //                   decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(10),
  //                       border:
  //                           Border.all(color: AppColor.colorBlack, width: 1)),
  //                   child: Row(
  //                     crossAxisAlignment: CrossAxisAlignment.center,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           children: [
  //                             Container(
  //                               decoration: const BoxDecoration(
  //                                 borderRadius: BorderRadius.only(
  //                                   topLeft: Radius.circular(10),
  //                                   topRight: Radius.circular(10),
  //                                 ),
  //                                 color: Color(0xFFDD9E37),
  //                               ),
  //                               child: Center(
  //                                   child: Padding(
  //                                 padding:
  //                                     const EdgeInsets.symmetric(vertical: 10),
  //                                 child: Column(
  //                                   children: [
  //                                     Text(
  //                                       "சந்திரபலம் மற்றும் தரபலம்",
  //                                       style: AppStyle.txtFieldHeader,
  //                                     ),
  //                                   ],
  //                                 ),
  //                               )),
  //                             ),
  //                             Column(
  //                               children: offlineMoonList.map((item) {
  //                                 return Column(
  //                                   children: [
  //                                     Container(
  //                                       padding: const EdgeInsets.only(
  //                                           top: 5.0,
  //                                           bottom: 5,
  //                                           left: 10,
  //                                           right: 10),
  //                                       child: Row(
  //                                         mainAxisAlignment:
  //                                             MainAxisAlignment.spaceBetween,
  //                                         children: [
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.name.toString(),
  //                                               style: AppStyle.txtFieldHeader
  //                                                   .copyWith(
  //                                                       color: AppColor
  //                                                           .colorPrimary),
  //                                             ),
  //                                           ),
  //                                           Expanded(
  //                                             child: Text(
  //                                               item.value.toString(),
  //                                               style: AppStyle.txtFieldValue,
  //                                             ),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                     if (offlineMoonList.last != item) ...[
  //                                       Divider()
  //                                     ]
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 SizedBox(height: 10),
  //               ],
  //
  //               // formatRasiTable(
  //               //     context,
  //               //     selectedDate,
  //               //     offlinePanchangamInfo!.tyear.toString(),
  //               //     offlinePanchangamInfo!.tmonth.toString(),
  //               //     offlinePanchangamInfo!.tdate.toString()),
  //             ],
  //           )
  //         ],
  //         if (offlineGpanchangamDay.isNotEmpty ||
  //             offlineGpanchangamNight.isNotEmpty) ...[
  //           Container(
  //             margin: EdgeInsets.only(left: 10, right: 10),
  //             child: Column(
  //               children: [
  //                 Container(
  //                   height: 50.0,
  //                   decoration: BoxDecoration(
  //                     color: AppColor.colorPrimary,
  //                     borderRadius: const BorderRadius.only(
  //                       topLeft: Radius.circular(15),
  //                       topRight: Radius.circular(15),
  //                     ),
  //                   ),
  //                   child: Center(
  //                     child: Padding(
  //                       padding: EdgeInsets.symmetric(vertical: 8.0),
  //                       child: appText(
  //                         text: 'கௌரி பஞ்சாங்கம்',
  //                         style: AppStyle.txtFieldHeader
  //                             .copyWith(color: AppColor.colorWhite),
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //                 Padding(
  //                   padding: const EdgeInsets.all(0),
  //                   child: Row(
  //                     children: [
  //                       Expanded(
  //                         flex: 1,
  //                         child: Container(
  //                           decoration: const BoxDecoration(
  //                             color: Color(0xFFFFEC9E),
  //                             border: Border(
  //                               left: BorderSide(color: Colors.grey),
  //                               right: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 0.5,
  //                               ),
  //                             ),
  //                           ),
  //                           height: 50.0,
  //                           child: Center(
  //                             child: Padding(
  //                               padding: EdgeInsets.symmetric(vertical: 8.0),
  //                               child: appText(
  //                                 text: 'காலை',
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: AppColor.colorSecondary),
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                       Expanded(
  //                         flex: 1,
  //                         child: Container(
  //                           decoration: const BoxDecoration(
  //                             border: Border(
  //                                 right: BorderSide(color: Colors.grey),
  //                                 left: BorderSide(color: Colors.grey)),
  //                             color: Color(0xFFFFEC9E),
  //                           ),
  //                           height: 50.0,
  //                           child: Center(
  //                             child: Padding(
  //                               padding: EdgeInsets.symmetric(vertical: 8.0),
  //                               child: appText(
  //                                 text: 'இரவு',
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: AppColor.colorSecondary),
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 Table(
  //                   border: TableBorder.all(color: Colors.black26),
  //                   children: [
  //                     TableRow(
  //                       children: [
  //                         Padding(
  //                           padding: const EdgeInsets.symmetric(horizontal: 0),
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               for (var item in offlineGpanchangamDay)
  //                                 Container(
  //                                   decoration: const BoxDecoration(
  //                                       color: AppColor.colorWhite,
  //                                       border: Border(
  //                                           left:
  //                                           BorderSide(color: Colors.grey),
  //                                           bottom: BorderSide(
  //                                               color: Colors.grey))),
  //                                   width: 300,
  //                                   child: Padding(
  //                                     padding: const EdgeInsets.only(
  //                                         top: 6.0, bottom: 6.0),
  //                                     child: Column(
  //                                       crossAxisAlignment:
  //                                       CrossAxisAlignment.center,
  //                                       children: [
  //                                         const SizedBox(height: 5),
  //                                         Container(
  //                                           padding: const EdgeInsets.symmetric(
  //                                               horizontal: 25.0),
  //                                           decoration: BoxDecoration(
  //                                             color: item.horaName == 'சோரம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : item.horaName == 'ரோகம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : (item.horaName ==
  //                                                 'விஷம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : AppColor
  //                                                 .greenColor),
  //                                             borderRadius:
  //                                             const BorderRadius.only(
  //                                               bottomLeft: Radius.circular(16),
  //                                               topRight: Radius.circular(16),
  //                                             ),
  //                                           ),
  //                                           child: Text(
  //                                             '${item.horaName}',
  //                                             style: AppStyle.txtFieldHeader
  //                                                 .copyWith(
  //                                               color: Colors.white,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                         const SizedBox(height: 5),
  //                                         Text(
  //                                           '${item.horaTime}',
  //                                           style:
  //                                           AppStyle.txtFieldValue.copyWith(
  //                                             color: item.horaName == 'சோரம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : item.horaName == 'ரோகம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : (item.horaName ==
  //                                                 'விஷம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : AppColor
  //                                                 .greenColor),
  //                                           ),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ),
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                         Padding(
  //                           padding: const EdgeInsets.symmetric(horizontal: 0),
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               for (var item in offlineGpanchangamNight)
  //                                 Container(
  //                                   decoration: const BoxDecoration(
  //                                       color: AppColor.colorWhite,
  //                                       border: Border(
  //                                           right:
  //                                           BorderSide(color: Colors.grey),
  //                                           bottom: BorderSide(
  //                                               color: Colors.grey))),
  //                                   width: 300,
  //                                   // color: AppColor.colorWhite,
  //                                   child: Padding(
  //                                     padding: const EdgeInsets.only(
  //                                         top: 6.0, bottom: 6.0),
  //                                     child: Column(
  //                                       crossAxisAlignment:
  //                                       CrossAxisAlignment.center,
  //                                       children: [
  //                                         const SizedBox(height: 5),
  //                                         Container(
  //                                           padding: const EdgeInsets.symmetric(
  //                                               horizontal: 25.0),
  //                                           decoration: BoxDecoration(
  //                                             color: item.horaName == 'சோரம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : item.horaName == 'ரோகம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : (item.horaName ==
  //                                                 'விஷம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : AppColor
  //                                                 .greenColor),
  //                                             borderRadius:
  //                                             const BorderRadius.only(
  //                                               bottomLeft: Radius.circular(16),
  //                                               topRight: Radius.circular(16),
  //                                             ),
  //                                           ),
  //                                           child: Text(
  //                                             '${item.horaName}',
  //                                             style: AppStyle.txtFieldHeader
  //                                                 .copyWith(
  //                                               color: Colors.white,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                         const SizedBox(height: 5),
  //                                         Text(
  //                                           '${item.horaTime}',
  //                                           style:
  //                                           AppStyle.txtFieldValue.copyWith(
  //                                             color: item.horaName == 'சோரம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : item.horaName == 'ரோகம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : (item.horaName ==
  //                                                 'விஷம்'
  //                                                 ? AppColor.pinkColors
  //                                                 : AppColor
  //                                                 .greenColor),
  //                                           ),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ),
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //                 Padding(
  //                   padding: const EdgeInsets.all(0),
  //                   child: Row(
  //                     children: [
  //                       Expanded(
  //                         flex: 1,
  //                         child: Container(
  //                           decoration: const BoxDecoration(
  //                             borderRadius: BorderRadius.only(
  //                                 bottomLeft: Radius.circular(5)),
  //                             color: Color(0xFFFFEC9E),
  //                             border: Border(
  //                               bottom: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 1.0,
  //                               ),
  //                               left: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 1.0,
  //                               ),
  //                               right: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 0.5,
  //                               ),
  //                             ),
  //                           ),
  //                           height: 50.0,
  //                           child: Center(
  //                             child: Padding(
  //                               padding:
  //                               const EdgeInsets.symmetric(vertical: 8.0),
  //                               child: Row(
  //                                 mainAxisSize: MainAxisSize.min,
  //                                 children: [
  //                                   Container(
  //                                     width: 20.0,
  //                                     height: 20.0,
  //                                     decoration: BoxDecoration(
  //                                       color: AppColor.greenColor,
  //                                       shape: BoxShape.circle,
  //                                       border: Border.all(
  //                                         color: Colors.white,
  //                                         width: 1.0,
  //                                       ),
  //                                     ),
  //                                   ),
  //                                   const SizedBox(width: 8.0),
  //                                   Text(
  //                                     'சுப',
  //                                     style: AppStyle.txtFieldHeader.copyWith(
  //                                       color: Color(0xFF60439A),
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                       Expanded(
  //                         flex: 1,
  //                         child: Container(
  //                           decoration: const BoxDecoration(
  //                             borderRadius: BorderRadius.only(
  //                                 bottomRight: Radius.circular(5)),
  //                             color: Color(0xFFFFEC9E),
  //                             border: Border(
  //                               bottom: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 1.0,
  //                               ),
  //                               left: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 0.5,
  //                               ),
  //                               right: BorderSide(
  //                                 color: Colors.grey,
  //                                 width: 1.0,
  //                               ),
  //                             ),
  //                           ),
  //                           height: 50.0,
  //                           child: Center(
  //                             child: Padding(
  //                               padding:
  //                               const EdgeInsets.symmetric(vertical: 8.0),
  //                               child: Row(
  //                                 mainAxisSize: MainAxisSize.min,
  //                                 children: [
  //                                   Container(
  //                                     width: 20.0,
  //                                     height: 20.0,
  //                                     decoration: BoxDecoration(
  //                                       color: AppColor.pinkColors,
  //                                       shape: BoxShape.circle,
  //                                       border: Border.all(
  //                                         color: Colors.white,
  //                                         width: 1.0,
  //                                       ),
  //                                     ),
  //                                   ),
  //                                   const SizedBox(width: 8.0),
  //                                   Text(
  //                                     'அசுபமானது',
  //                                     style: AppStyle.txtFieldHeader
  //                                         .copyWith(color: Color(0xFF60439A)),
  //                                   ),
  //                                 ],
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           )
  //         ],
  //         if (!isDataFound) ...[
  //           Center(
  //             child: Text(
  //               'No data found',
  //               style: AppStyle.txtFieldHeader.copyWith(
  //                 color: AppColor.colorPrimary,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ],
  //     ),
  //   );
  // }

  formatTab2Data() {
    return SingleChildScrollView(
      child: Stack(
        children: [
          Column(
            children: [
              loadCustomCalender(
                context: context,
                monthController: PageController(
                  initialPage: Constants.currentMonthIndex,
                ),
                selectedDate: selectedDate,
                onSelectDate:
                    (
                      BuildContext context,
                      String returnDate,
                      List<SpecialDay> specialDay,
                    ) {
                      setState(() {
                        selectedDate = returnDate;
                        loadOfflineDateWiseHomeInfo(date: selectedDate);
                      });
                    },
                onMonthChange:
                    (
                      BuildContext context,
                      int month,
                      String monthName,
                      String year,
                    ) {},
              ),
              const SizedBox(height: 10),
              if (isDataFound) ...[
                Container(
                  margin: EdgeInsets.only(left: 10, right: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColor.colorBlack, width: 1),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(9),
                            topRight: Radius.circular(9),
                          ),
                          color: AppColor.colorsecondPrimary,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                Text(
                                  "ராசி பலன்",
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorthirdPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[0]),
                              formatRasiPalan(offlineRasiDailyList[1]),
                            ],
                          ),
                          Divider(height: 5),
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[2]),
                              formatRasiPalan(offlineRasiDailyList[3]),
                            ],
                          ),
                          Divider(height: 5),
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[4]),
                              formatRasiPalan(offlineRasiDailyList[5]),
                            ],
                          ),
                          Divider(height: 5),
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[6]),
                              formatRasiPalan(offlineRasiDailyList[7]),
                            ],
                          ),
                          Divider(height: 5),
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[8]),
                              formatRasiPalan(offlineRasiDailyList[9]),
                            ],
                          ),
                          Divider(height: 5),
                          Row(
                            children: [
                              formatRasiPalan(offlineRasiDailyList[10]),
                              formatRasiPalan(offlineRasiDailyList[11]),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                formatRasiTable(
                  context,
                  selectedDate,
                  offlinePanchangamInfo!.tyear.toString(),
                  offlinePanchangamInfo!.tmonth.toString(),
                  offlinePanchangamInfo!.tdate.toString(),
                  isBannerAdReady: _isBannerAdReady,
                  bannerAd: _bannerAd,
                ),
              ],
              if (!isDataFound) ...[
                Center(
                  child: Text(
                    'No data found',
                    style: AppStyle.txtFieldHeader.copyWith(
                      color: AppColor.colorPrimary,
                    ),
                  ),
                ),
              ],
              SizedBox(height: 25),
            ],
          ),
        ],
      ),
    );
  }

  formatTab4Data() {
    return SingleChildScrollView(
      child: Column(
        children: [
          loadCustomCalender(
            context: context,
            monthController: PageController(
              initialPage: Constants.currentMonthIndex,
            ),
            selectedDate: selectedDate,
            onSelectDate:
                (
                  BuildContext context,
                  String returnDate,
                  List<SpecialDay> specialDay,
                ) {
                  setState(() {
                    selectedDate = returnDate;
                    loadOfflineDateWiseHomeInfo(date: selectedDate);
                  });
                },
            onMonthChange:
                (
                  BuildContext context,
                  int month,
                  String monthName,
                  String year,
                ) {},
          ),
          const SizedBox(height: 10),
          if (offlineGpanchangamDay.isNotEmpty ||
              offlineGpanchangamNight.isNotEmpty) ...[
            Container(
              margin: EdgeInsets.only(left: 10, right: 10),
              child: Column(
                children: [
                  Container(
                    height: 50.0,
                    decoration: BoxDecoration(
                      color: AppColor.colorPrimary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: appText(
                          text: 'கௌரி பஞ்சாங்கம்',
                          style: AppStyle.txtFieldHeader.copyWith(
                            color: AppColor.colorWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFEC9E),
                              border: Border(
                                left: BorderSide(color: Colors.grey),
                                right: BorderSide(
                                  color: Colors.grey,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: appText(
                                  text: 'காலை',
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(color: Colors.grey),
                                left: BorderSide(color: Colors.grey),
                              ),
                              color: Color(0xFFFFEC9E),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: appText(
                                  text: 'இரவு',
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Table(
                    border: TableBorder.all(color: Colors.black26),
                    children: [
                      TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var item in offlineGpanchangamDay)
                                  Container(
                                    decoration: const BoxDecoration(
                                      color: AppColor.colorWhite,
                                      border: Border(
                                        left: BorderSide(color: Colors.grey),
                                        bottom: BorderSide(color: Colors.grey),
                                      ),
                                    ),
                                    width: 300,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 6.0,
                                        bottom: 6.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          const SizedBox(height: 5),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 25.0,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.horaName == 'சோரம்'
                                                  ? AppColor.pinkColors
                                                  : item.horaName == 'ரோகம்'
                                                  ? AppColor.pinkColors
                                                  : (item.horaName == 'விஷம்'
                                                        ? AppColor.pinkColors
                                                        : AppColor.greenColor),
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    bottomLeft: Radius.circular(
                                                      16,
                                                    ),
                                                    topRight: Radius.circular(
                                                      16,
                                                    ),
                                                  ),
                                            ),
                                            child: Text(
                                              '${item.horaName}',
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(
                                                    color: Colors.white,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '${item.horaTime}',
                                            style: AppStyle.txtFieldValue
                                                .copyWith(
                                                  color:
                                                      item.horaName == 'சோரம்'
                                                      ? AppColor.pinkColors
                                                      : item.horaName == 'ரோகம்'
                                                      ? AppColor.pinkColors
                                                      : (item.horaName ==
                                                                'விஷம்'
                                                            ? AppColor
                                                                  .pinkColors
                                                            : AppColor
                                                                  .greenColor),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var item in offlineGpanchangamNight)
                                  Container(
                                    decoration: const BoxDecoration(
                                      color: AppColor.colorWhite,
                                      border: Border(
                                        right: BorderSide(color: Colors.grey),
                                        bottom: BorderSide(color: Colors.grey),
                                      ),
                                    ),
                                    width: 300,
                                    // color: AppColor.colorWhite,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 6.0,
                                        bottom: 6.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          const SizedBox(height: 5),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 25.0,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.horaName == 'சோரம்'
                                                  ? AppColor.pinkColors
                                                  : item.horaName == 'ரோகம்'
                                                  ? AppColor.pinkColors
                                                  : (item.horaName == 'விஷம்'
                                                        ? AppColor.pinkColors
                                                        : AppColor.greenColor),
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    bottomLeft: Radius.circular(
                                                      16,
                                                    ),
                                                    topRight: Radius.circular(
                                                      16,
                                                    ),
                                                  ),
                                            ),
                                            child: Text(
                                              '${item.horaName}',
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(
                                                    color: Colors.white,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '${item.horaTime}',
                                            style: AppStyle.txtFieldValue
                                                .copyWith(
                                                  color:
                                                      item.horaName == 'சோரம்'
                                                      ? AppColor.pinkColors
                                                      : item.horaName == 'ரோகம்'
                                                      ? AppColor.pinkColors
                                                      : (item.horaName ==
                                                                'விஷம்'
                                                            ? AppColor
                                                                  .pinkColors
                                                            : AppColor
                                                                  .greenColor),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(5),
                              ),
                              color: Color(0xFFFFEC9E),
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey,
                                  width: 1.0,
                                ),
                                left: BorderSide(
                                  color: Colors.grey,
                                  width: 1.0,
                                ),
                                right: BorderSide(
                                  color: Colors.grey,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 20.0,
                                      height: 20.0,
                                      decoration: BoxDecoration(
                                        color: AppColor.greenColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'சுப',
                                      style: AppStyle.txtFieldHeader.copyWith(
                                        color: Color(0xFF60439A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                bottomRight: Radius.circular(5),
                              ),
                              color: Color(0xFFFFEC9E),
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey,
                                  width: 1.0,
                                ),
                                left: BorderSide(
                                  color: Colors.grey,
                                  width: 0.5,
                                ),
                                right: BorderSide(
                                  color: Colors.grey,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 20.0,
                                      height: 20.0,
                                      decoration: BoxDecoration(
                                        color: AppColor.pinkColors,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'அசுபமானது',
                                      style: AppStyle.txtFieldHeader.copyWith(
                                        color: Color(0xFF60439A),
                                      ),
                                    ),
                                  ],
                                ),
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
          ],
          if (!isDataFound) ...[
            Center(
              child: Text(
                'No data found',
                style: AppStyle.txtFieldHeader.copyWith(
                  color: AppColor.colorPrimary,
                ),
              ),
            ),
          ],
          SizedBox(height: 25),
        ],
      ),
    );
  }

  formatTab5Data() {
    return SingleChildScrollView(
      child: Column(
        children: [
          loadCustomCalender(
            context: context,
            monthController: PageController(
              initialPage: Constants.currentMonthIndex,
            ),
            selectedDate: selectedDate,
            onSelectDate:
                (
                  BuildContext context,
                  String returnDate,
                  List<SpecialDay> specialDay,
                ) {
                  setState(() {
                    selectedDate = returnDate;
                    loadOfflineDateWiseHomeInfo(date: selectedDate);
                  });
                },
            onMonthChange:
                (
                  BuildContext context,
                  int month,
                  String monthName,
                  String year,
                ) {},
          ),
          const SizedBox(height: 10),
          if (offlineHoraDayInfo.isNotEmpty ||
              offlineHoraDayInfo.isNotEmpty) ...[
            Container(
              margin: EdgeInsets.only(left: 10, right: 10),
              child: Column(
                children: [
                  Container(
                    height: 50.0,
                    decoration: BoxDecoration(
                      color: AppColor.colorPrimary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: appText(
                          text: 'ஹோரை',
                          style: AppStyle.txtFieldHeader.copyWith(
                            color: AppColor.colorWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFEC9E),
                              border: Border(
                                left: BorderSide(color: Colors.grey),
                                right: BorderSide(
                                  color: Colors.grey,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: appText(
                                  text: 'காலை',
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(color: Colors.grey),
                                left: BorderSide(color: Colors.grey),
                              ),
                              color: Color(0xFFFFEC9E),
                            ),
                            height: 50.0,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: appText(
                                  text: 'இரவு',
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Table(
                    border: TableBorder.all(color: Colors.black26),
                    children: [
                      TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var item in offlineHoraDayInfo)
                                  Padding(
                                    padding: const EdgeInsets.all(3.0),
                                    child: Container(
                                      width: 300,
                                      color: const Color(0xFFDCE9E5),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          top: 6.0,
                                          bottom: 6.0,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 25.0,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    item.horaName == 'செவ்வாய்'
                                                    ? const Color(0xFFBD081C)
                                                    : item.horaName == 'நிலா'
                                                    ? Colors.black
                                                    : item.horaName == 'சூரியன்'
                                                    ? Colors.black
                                                    : (item.horaName ==
                                                              'வியாழன்'
                                                          ? Colors.black
                                                          : Colors.green[800]),
                                                borderRadius:
                                                    const BorderRadius.only(
                                                      bottomLeft:
                                                          Radius.circular(16),
                                                      topRight: Radius.circular(
                                                        16,
                                                      ),
                                                    ),
                                              ),
                                              child: appText(
                                                text: '${item.horaName}',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: Colors.white,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '${item.horaTime}',
                                              style: AppStyle.txtFieldValue
                                                  .copyWith(
                                                    color:
                                                        item.horaName ==
                                                            'செவ்வாய்'
                                                        ? const Color(
                                                            0xFFBD081C,
                                                          )
                                                        : item.horaName ==
                                                              'நிலா'
                                                        ? Colors.black
                                                        : item.horaName ==
                                                              'சூரியன்'
                                                        ? Colors.black
                                                        : (item.horaName ==
                                                                  'வியாழன்'
                                                              ? Colors.black
                                                              : Colors
                                                                    .green[800]),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var item in offlineHoraNightInfo)
                                  Padding(
                                    padding: const EdgeInsets.all(3.0),
                                    child: Container(
                                      width: 300,
                                      color: const Color(0xFFDCE9E5),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          top: 6.0,
                                          bottom: 6.0,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 25.0,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    item.horaName == 'செவ்வாய்'
                                                    ? const Color(0xFFBD081C)
                                                    : item.horaName == 'நிலா'
                                                    ? Colors.black
                                                    : item.horaName == 'சூரியன்'
                                                    ? Colors.black
                                                    : (item.horaName ==
                                                              'வியாழன்'
                                                          ? Colors.black
                                                          : Colors.green[800]),
                                                borderRadius:
                                                    const BorderRadius.only(
                                                      bottomLeft:
                                                          Radius.circular(16),
                                                      topRight: Radius.circular(
                                                        16,
                                                      ),
                                                    ),
                                              ),
                                              child: Text(
                                                '${item.horaName}',
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                      color: Colors.white,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            appText(
                                              text: '${item.horaTime}',
                                              style: AppStyle.txtFieldValue
                                                  .copyWith(
                                                    color:
                                                        item.horaName ==
                                                            'செவ்வாய்'
                                                        ? const Color(
                                                            0xFFBD081C,
                                                          )
                                                        : item.horaName ==
                                                              'நிலா'
                                                        ? Colors.black
                                                        : item.horaName ==
                                                              'சூரியன்'
                                                        ? Colors.black
                                                        : (item.horaName ==
                                                                  'வியாழன்'
                                                              ? Colors.black
                                                              : Colors
                                                                    .green[800]),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFEC9E),
                                  border: Border(
                                    right: BorderSide(
                                      color: Colors.white,
                                      width: 1.0,
                                    ),
                                  ),
                                ),
                                height: 50.0,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20.0,
                                          height: 20.0,
                                          decoration: BoxDecoration(
                                            color: Colors.green[900],
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8.0),
                                        appText(
                                          text: 'சுப',
                                          style: AppStyle.txtFieldHeader
                                              .copyWith(
                                                color: Color(0xFF60439A),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFEC9E),
                                  border: Border(
                                    right: BorderSide(
                                      color: Colors.white,
                                      width: 1.0,
                                    ),
                                  ),
                                ),
                                height: 50.0,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 20.0,
                                          height: 20.0,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFBD081C),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8.0),
                                        Text(
                                          'அசுபமானது',
                                          style: AppStyle.txtFieldHeader
                                              .copyWith(
                                                color: Color(0xFF60439A),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (offlineHoraDayInfo.isEmpty || offlineHoraDayInfo.isEmpty) ...[
            Center(
              child: Text(
                'No data found',
                style: AppStyle.txtFieldHeader.copyWith(
                  color: AppColor.colorPrimary,
                ),
              ),
            ),
          ],
          SizedBox(height: 25),
        ],
      ),
    );
  }

  captureShare({ScreenshotController? screenshotController}) {
    screenshotController!
        .capture(delay: const Duration(milliseconds: 10))
        .then((capturedImage) async {
          String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
          String baseURL =
              'http://play.google.com/store/apps/details?id=com.makkal.calendar';
          try {
            Uint8List? capturedImage = await screenshotController.capture(
              delay: const Duration(milliseconds: 10),
            );

            if (capturedImage != null) {
              final directory = await getTemporaryDirectory();
              final imagePath = await File(
                '${directory.path}/captured_widget.png',
              ).create();
              await imagePath.writeAsBytes(capturedImage);
              setState(() {
                isShareLoading = false;
              });
              Share.shareXFiles(
                [XFile(imagePath.path, mimeType: 'image/png')],
                text: '$appName\n$baseURL',
                subject: 'மக்கள் நாட்காட்டி',
              );
            }
          } catch (e) {
            print("Error capturing image: $e");
          }
        })
        .catchError((onError) {
          print(onError);
        });
  }

  loadContainer1() {
    return Container(
      padding: EdgeInsets.all(2),
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xff527980),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25.0),
            child: appText(
              text: '${offlinePanchangamInfo!.tyear}',
              style: AppStyle.textAppStyle.copyWith(
                color: AppColor.colorWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 80,
                decoration: BoxDecoration(
                  color: AppColor.colorWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: appText(
                  text: '${offlinePanchangamInfo!.tdate}',
                  textAlign: TextAlign.center,
                  style: AppStyle.textAppStyle.copyWith(
                    color: AppColor.colorPrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 25.0),
            child: appText(
              text: '${offlinePanchangamInfo!.tmonth}',
              style: AppStyle.textAppStyle.copyWith(
                color: AppColor.colorWhite,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  loadContainer2() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [Color(0xFFFFA585), Color(0xFFFFEDA0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dailyInfo!.mainDays != "-") ...[
                Expanded(
                  child: Text(
                    dailyInfo!.mainDays.toString(),
                    style: AppStyle.textAppStyle.copyWith(
                      color: AppColor.colorBlack,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (offlinePanchangamInfo!.thithiimages
                  .toString()
                  .isNotEmpty) ...[
                formatDayType(
                  offlinePanchangamInfo!.thithiimages.toString(),
                  muhurtham,
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(10),
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [Color(0xFFFFA585), Color(0xFFFFEDA0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            children: [
              if (dailyInfo!.dayDetails.toString() != "") ...[
                appText(
                  text: dailyInfo!.dayDetails,
                  style: AppStyle.txtFieldHeader.copyWith(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
              if (dailyInfo!.subDays != "") ...[
                Divider(height: 16, color: AppColor.colorWhite, thickness: 1),
                appText(
                  text: dailyInfo!.subDays,
                  textAlign: TextAlign.center,
                  style: AppStyle.txtFieldHeader.copyWith(fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  loadContainer3() {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: formatNerams(
                  "நல்ல நேரம்",
                  "காலை: " + formatNeramTime(offlinePanchangamInfo!.nneramMrg),
                  "மாலை: " + formatNeramTime(offlinePanchangamInfo!.nneramEve),
                  AppColor.colorWhite,
                  Color(0xFF05783B),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: formatNerams(
                  "கௌரி நல்ல நேரம்",
                  "காலை: " + formatNeramTime(offlinePanchangamInfo!.gneramMrg),
                  "மாலை: " + formatNeramTime(offlinePanchangamInfo!.gneramEve),
                  AppColor.colorWhite,
                  Color(0xFF05783B),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: formatNerams1(
                  "இராகு",
                  inaspiciousDay!.ragu.toString(),
                  AppColor.colorWhite,
                  Color(0xFF515839),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: formatNerams1(
                  "குளிகை",
                  inaspiciousDay!.kuligai.toString(),
                  AppColor.colorWhite,
                  Color(0xFFFFB607),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: formatNerams1(
                  "எமகண்டம்",
                  inaspiciousDay!.yama.toString(),
                  AppColor.colorWhite,
                  Color(0xFF981414),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  loadContainer4() {
    return Container(
      margin: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColor.colorBlack, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(color: AppColor.colorGray),
                          ),
                        ),
                        child: Column(
                          children: [
                            appText(
                              text: "சூரியோதயம்",
                              style: AppStyle.txtFieldHeader.copyWith(
                                color: AppColor.colorPrimary,
                              ),
                            ),
                            SizedBox(height: 5),
                            appText(
                              text: dailyInfo!.sunrise + " AM",
                              style: AppStyle.txtFieldValue,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: Colors.transparent),
                          ),
                        ),
                        child: Column(
                          children: [
                            appText(
                              text: "கரணன்",
                              style: AppStyle.txtFieldHeader.copyWith(
                                color: AppColor.colorPrimary,
                              ),
                            ),
                            SizedBox(height: 5),
                            appText(
                              text: dailyInfo!.karanan.replaceAll("-", " - "),
                              style: AppStyle.txtFieldValue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                //Second Row
                Container(height: 1, color: Colors.grey),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(color: AppColor.colorGray),
                          ),
                        ),
                        child: Column(
                          children: [
                            appText(
                              text: "சூலம்",
                              style: AppStyle.txtFieldHeader.copyWith(
                                color: AppColor.colorPrimary,
                              ),
                            ),
                            SizedBox(height: 5),
                            appText(
                              text: dailyInfo!.sulam,
                              style: AppStyle.txtFieldValue,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: Colors.transparent),
                          ),
                        ),
                        child: Column(
                          children: [
                            appText(
                              text: "பரிகாரம்",
                              style: AppStyle.txtFieldHeader.copyWith(
                                color: AppColor.colorPrimary,
                              ),
                            ),
                            SizedBox(height: 5),
                            appText(
                              text: dailyInfo!.parikaram,
                              style: AppStyle.txtFieldValue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.colorBlack, width: 1),
              // color: const Color(0xFFFFEC9E),
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 12),
                formatDayNathachathiramThithi(
                  'assets/panjangam/star.png',
                  'நட்சத்திரம்',
                  dailyInfo!.starDetails.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/thithi.png',
                  'திதி',
                  offlinePanchangam!.info!.tithi.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/santhirahtamam.png',
                  'நாமயோகம்',
                  dailyInfo!.namyogam.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/santhirahtamam.png',
                  'அமிர்தாதி யோகம்',
                  dailyInfo!.amirthathiyogam.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/santhirahtamam.png',
                  'கரணம்',
                  dailyInfo!.karanamDetails.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/santhirahtamam.png',
                  'நேத்திரம்',
                  dailyInfo!.nethiram.toString(),
                ),
                const Divider(height: 25),
                formatDayNathachathiramThithi(
                  'assets/panjangam/santhirahtamam.png',
                  'ஜீவன்',
                  dailyInfo!.jeevan.toString(),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  loadContainer5() {
    return (offlienChandrastamamRasi != null)
        ? Container(
            margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.colorBlack, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                          color: AppColor.headerBar,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                Text(
                                  "சந்திராஷ்டமம் ராசி",
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  textAlign: TextAlign.center,
                                  offlienChandrastamamRasi!.rashiName
                                      .toString(),
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.prPurple,
                                  ),
                                ),
                              ),
                            ),
                            Container(width: 1, color: AppColor.grey10),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 10),
                                  Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Text(
                                      "${offlienChandrastamamRasi!.startDate},${offlienChandrastamamRasi!.startTime}",
                                      style: AppStyle.txtFieldValue,
                                    ),
                                  ),
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Text(
                                      "${offlienChandrastamamRasi!.endDate},${offlienChandrastamamRasi!.endTime}",
                                      style: AppStyle.txtFieldValue,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Container();
  }

  loadContainer6() {
    return (offlineChandrastamamList.isNotEmpty)
        ? Container(
            margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.colorBlack, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                          color: Color(0xFF515839),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                Text(
                                  "சந்திராஷ்டமம்",
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFE9D1),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                Text(
                                  "நட்சத்திரம்",
                                  style: AppStyle.txtFieldHeader.copyWith(
                                    color: AppColor.colorSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: offlineChandrastamamList.length,
                        separatorBuilder: (context, index) {
                          return Container(height: 1, color: AppColor.grey10);
                        },
                        itemBuilder: (context, index) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Text(
                                    textAlign: TextAlign.center,
                                    offlineChandrastamamList[index].details
                                        .toString()
                                        .replaceAll(RegExp(r','), '')
                                        .trim(),
                                    style: AppStyle.txtFieldValue,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Container();
  }

  loadContainer8() {
    return Container(
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.colorBlack, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
              color: AppColor.colorsecondPrimary,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      "ராசி பலன்",
                      style: AppStyle.txtFieldHeader.copyWith(
                        color: AppColor.colorthirdPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[0]),
                  formatRasiPalan(offlineRasiDailyList[1]),
                ],
              ),
              Divider(height: 5),
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[2]),
                  formatRasiPalan(offlineRasiDailyList[3]),
                ],
              ),
              Divider(height: 5),
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[4]),
                  formatRasiPalan(offlineRasiDailyList[5]),
                ],
              ),
              Divider(height: 5),
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[6]),
                  formatRasiPalan(offlineRasiDailyList[7]),
                ],
              ),
              Divider(height: 5),
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[8]),
                  formatRasiPalan(offlineRasiDailyList[9]),
                ],
              ),
              Divider(height: 5),
              Row(
                children: [
                  formatRasiPalan(offlineRasiDailyList[10]),
                  formatRasiPalan(offlineRasiDailyList[11]),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  loadContainer9() {
    return (dailyInfo!.subDays != "")
        ? Container(
            width: double.maxFinite,
            margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB9D7E5), Color(0xFFA7EFFD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: EdgeInsets.all(10),
            child: appText(
              text: dailyInfo!.subDays,
              textAlign: TextAlign.center,
              style: AppStyle.txtFieldHeader.copyWith(fontSize: 12),
            ),
          )
        : Container();
  }
}

class AppLoaderWidget extends StatelessWidget {
  const AppLoaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        height: 100,
        width: 100,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFE65100)),
        ),
      ),
    );
  }
}

class TamilDateLocalization {
  static const List<String> daysOfWeek = [
    'திங்கள்',
    'செவ்வாய்',
    'புதன்',
    'வியாழன்',
    'வெள்ளி',
    'சனிக்கிழமை',
    'ஞாயிறு',
  ];

  static const List<String> monthsOfYear = [
    'ஜனவரி',
    'பிப்ரவரி',
    'மார்ச்',
    'ஏப்ரல்',
    'மே',
    'ஜூன்',
    'ஜூலை',
    'ஆகஸ்ட்',
    'செப்டெம்பர்',
    'அக்டோபர்',
    'நவம்பர்',
    'டிசம்பர்',
  ];
}
