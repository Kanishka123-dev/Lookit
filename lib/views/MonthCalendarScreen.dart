import 'dart:convert';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/app_loader.dart';
import '../core/utils/AppDateUtils.dart';
import '../core/utils/Constants.dart';
import '../core/utils/Support.dart';
import '../core/utils/WidgetCustomCalender.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/WidgetText.dart';
import '../models/ModelCalendar.dart';
import '../models/offline_datewise_home_info_model.dart';
import '../models/offline_month_model.dart';

class MonthCalendarScreen extends StatefulWidget {
  MonthCalendarScreen({super.key});

  @override
  State<MonthCalendarScreen> createState() => _MonthCalendarScreenState();
}

class _MonthCalendarScreenState extends State<MonthCalendarScreen> {
  bool isLoading = false;
  bool _isMonthDataLoading = true;
  String muhurtham = '';
  bool _isDateLoading = true;
  bool _isMonthLoading = true;
  String strSelectedDate = AppDateUtils.getCurrentTime(
    AppDateUtils.DatePattern10,
  );
  String strToday = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10);

  List<ViradhamDay> listViradhamDays = [];
  List<FestivalInfo> listFestivalDays = [];
  String mughurthamDays = "";
  List<GovtHoliday> listMughurtamDays = [];
  List<GovtHoliday> listGovtHolidays = [];
  List<GovtHoliday> listTamilFestivals = [];
  List<GovtHoliday> listHinduFestivals = [];

  DailyInfo? dailyInfo;
  DailyInfo? todayInfo;
  HomedateDate? offlineHomedates;
  HomedateDate? offlineTodayHomedates;
  PanchangamInfoData? offlinePanchangamInfo;
  PanchangamInfoData? offlineTodayPanchangamInfo;
  SunmoonData? offlineSunmoon;
  CustomDataData? offlineCustomData;
  InaspiciousDay? inaspiciousDay;
  PanchangamData? offlinePanchangam;
  ChandrastamamRasiData? offlienChandrastamamRasi;
  List<ChandrastamamData> offlineChandrastamamList = [];
  List<RasiDailyData> offlineRasiDailyList = [];
  List<SpecialDay> selectedEvents = [];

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

  Future<void> loadMonth(context) async {
    // Load the JSON file from assets
    setState(() {
      _isMonthLoading = true;
    });

    String thisMonth = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern18);
    print(thisMonth);
    for (int i = 0; i < Constants.calendarData.length; i++) {
      if (thisMonth == Constants.calendarData[i].monthName) {
        Constants.currentMonthIndex = i;
      }
    }

    setState(() {
      _isMonthLoading = false;
    });
    loadOfflineDateWiseHomeInfo(date: strSelectedDate);
    loadOfflineFestivals(
      AppDateUtils.getCurrentTime("MMM"),
      AppDateUtils.getCurrentTime("yyyy"),
    );
  }

  late PageController _monthController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      loadMonth(context);
      _loadBannerAd();
      _monthController = PageController(
        initialPage: Constants.currentMonthIndex,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        // shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        leading: IconButton(
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          onPressed: () {
            navigatePop(context);
          },
        ),
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.textStyleBold.copyWith(
            fontSize: 20,
            color: AppColor.colorPrimary,
          ),
        ),
      ),
      body: _isMonthLoading ? const AppLoader() : loadMonthView(context),
    );
  }

  loadMonthView(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            // borderRadius: BorderRadius.circular(10)
          ),
          margin: EdgeInsets.only(left: 10, right: 10),
          child: Stack(
            children: [
              Column(
                children: [
                  Container(
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                      color: AppColor.colorfourthPrimary,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(5),
                        topRight: Radius.circular(5),
                      ),
                    ),
                    padding: EdgeInsets.all(5),
                    child: Column(
                      children: [
                        appText(
                          text: Constants
                              .calendarData[Constants.currentMonthIndex]
                              .monthName,
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                            color: AppColor.colorwhite,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.maxFinite,
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColor.colorfourthPrimary,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(5),
                        bottomRight: Radius.circular(5),
                      ),
                    ),
                    margin: EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        appText(
                          text: Constants
                              .calendarData[Constants.currentMonthIndex]
                              .monthNameTamil,
                          style: AppStyle.textStyleSemiBold.copyWith(
                            // fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColor.colorwhite,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                bottom: 0,
                left: 5,
                child: InkWell(
                  onTap: () {
                    int currentPage = convertToInteger(
                      _monthController.page.toString().replaceAll(".0", ""),
                    );
                    if (currentPage > 0) {
                      _monthController.animateToPage(
                        currentPage - 1,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Container(
                    height: 35,
                    width: 25,
                    child: Center(
                      child: Image.asset(
                        'assets/leftarrrow.png',
                        color: AppColor.colorwhite,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                right: 5,
                child: InkWell(
                  onTap: () {
                    int currentPage = convertToInteger(
                      _monthController.page.toString().replaceAll(".0", ""),
                    );
                    if (currentPage < (Constants.calendarData.length - 1)) {
                      _monthController.animateToPage(
                        currentPage + 1,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Container(
                    height: 25,
                    width: 25,
                    child: Center(
                      child: Image.asset(
                        'assets/rightarrow.png',
                        color: AppColor.colorwhite,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                loadCustomCalender(
                  context: context,
                  monthController: _monthController,
                  selectedDate: strSelectedDate,
                  onSelectDate:
                      (
                        BuildContext context,
                        String returnDate,
                        List<SpecialDay> specialDay,
                      ) {
                        setState(() {
                          showDateViewBottomSheet(
                            context: context,
                            selectedDate: returnDate,
                            specialDay: specialDay,
                          );
                        });
                      },
                  onMonthChange:
                      (
                        BuildContext context,
                        int month,
                        String monthName,
                        String year,
                      ) {
                        loadOfflineFestivals(
                          Constants.enMonthName[month - 1],
                          year,
                        );
                      },
                  isShowHeader: false,
                ),
                if (!_isMonthDataLoading) ...[
                  // Container(
                  //   margin: const EdgeInsets.symmetric(horizontal: 10),
                  //   padding: const EdgeInsets.all(5),
                  //   decoration: BoxDecoration(
                  //       color: AppColor.colorthirdPrimary,
                  //       borderRadius:
                  //           const BorderRadius.all(Radius.circular(10))),
                  //   width: double.maxFinite,
                  //   child: Column(
                  //     mainAxisAlignment: MainAxisAlignment.center,
                  //     children: [
                  //       Text(
                  //         '${offlineTodayHomedates?.engMonth}'
                  //         ' - '
                  //         ' ${offlineTodayHomedates?.tamilWeekDay}',
                  //         textAlign: TextAlign.center,
                  //         style: AppStyle.textAppStyle.copyWith(
                  //             color: AppColor.colorsecondPrimary,
                  //             fontSize: 14,
                  //             fontWeight: FontWeight.w700),
                  //       ),
                  //       Text(
                  //         AppDateUtils.formatDateFromString(
                  //             strToday, AppDateUtils.DatePattern9),
                  //         style: AppStyle.textAppStyle.copyWith(
                  //           color: AppColor.colorsecondPrimary,
                  //           fontSize: 34,
                  //           fontWeight: FontWeight.bold,
                  //         ),
                  //       ),
                  //       if (!_isDateLoading) ...[
                  //         appText(
                  //           text:
                  //               '${offlinePanchangamInfo!.tdate} ${offlinePanchangamInfo!.tmonth} , ${offlinePanchangamInfo!.tyear}',
                  //           textAlign: TextAlign.center,
                  //           style: AppStyle.textAppStyle.copyWith(
                  //             color: AppColor.colorsecondPrimary,
                  //             fontSize: 14,
                  //             fontWeight: FontWeight.w700,
                  //           ),
                  //         )
                  //       ],
                  //     ],
                  //   ),
                  // ),
                  SizedBox(height: 10),
                  // loadTodayContainer1(),
                  // loadContainerToday(),
                  if (listViradhamDays.isNotEmpty) ...[
                    Container(
                      margin: EdgeInsets.only(left: 10, right: 10),
                      child: Column(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                              color: AppColor.colorfourthPrimary,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "சிறப்பு நாட்கள்",
                                      style: AppStyle.textStyleSemiBold
                                          .copyWith(
                                            fontSize: 14,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w800,
                                            color: AppColor.colorwhite,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColor.colorBlack),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ListView.separated(
                                separatorBuilder: (context, index) {
                                  return Container(height: 2);
                                },
                                itemCount: listViradhamDays.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var eventDate =
                                      listViradhamDays[index].year +
                                      "-" +
                                      getMonthNumber(
                                        listViradhamDays[index].monthName,
                                      ) +
                                      "-" +
                                      formatWithLeadingZero(
                                        listViradhamDays[index].dayNo,
                                      );
                                  return Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: getEventOutlineDecoration(
                                      AppDateUtils.checkDateStatus(eventDate),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          width: 70,
                                          decoration: getEventDateDecoration(
                                            AppDateUtils.checkDateStatus(
                                              eventDate,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              appText(
                                                text:
                                                    listViradhamDays[index]
                                                        .monthName
                                                        .toString()
                                                        .substring(0, 3) +
                                                    " - " +
                                                    getEnglishDayFromTamil(
                                                      listViradhamDays[index]
                                                          .tamilDay
                                                          .toString(),
                                                    ),
                                                style: AppStyle.txtFieldValue.copyWith(
                                                  fontSize: 12,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              appText(
                                                text: listViradhamDays[index]
                                                    .dayNo
                                                    .toString(),
                                                style: AppStyle.txtTitle.copyWith(
                                                  fontSize: 25,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                listViradhamDays[index].dayName
                                                    .toString(),
                                                style: AppStyle
                                                    .textStyleSemiBold
                                                    .copyWith(
                                                      fontSize: 14,
                                                      letterSpacing: 0.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: getEventDatetext(
                                                        AppDateUtils.checkDateStatus(
                                                          eventDate,
                                                        ),
                                                      ),
                                                    ),
                                              ),
                                              Text(
                                                "${listViradhamDays[index].tamilText} -  ${listViradhamDays[index].tamilDay}",
                                                style: AppStyle.textStyleNormal
                                                    .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColor.colorBlack,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.all(
                                            0.5,
                                          ), // Border width
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.black, // Border color
                                          ),
                                          child: CircleAvatar(
                                            radius: 22,
                                            backgroundColor:
                                                AppColor.colorwhite,
                                            child: Image.asset(
                                              getImageForSpecialDay(
                                                listViradhamDays[index]
                                                    .religiontype
                                                    .toString(),
                                              ),
                                              width: 30.0,
                                              height: 30.0,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ],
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
                  if (listMughurtamDays.isNotEmpty) ...[
                    const SizedBox(height: 16), //FestivalList
                    Container(
                      margin: EdgeInsets.only(left: 10, right: 10),
                      child: Column(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                              color: AppColor.colorfourthPrimary,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "முகூர்த்த தினங்கள்",
                                      style: AppStyle.textStyleSemiBold
                                          .copyWith(
                                            fontSize: 14,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w800,
                                            color: AppColor.colorwhite,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColor.colorBlack),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ListView.separated(
                                separatorBuilder: (context, index) {
                                  return Container(height: 2);
                                },
                                itemCount: listMughurtamDays.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var eventDate =
                                      listMughurtamDays[index].mysqlDateFormat;
                                  return Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: getEventOutlineDecoration(
                                      AppDateUtils.checkDateStatus(eventDate),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          width: 70,
                                          decoration: getEventDateDecoration(
                                            AppDateUtils.checkDateStatus(
                                              eventDate,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              appText(
                                                text:
                                                    listMughurtamDays[index]
                                                        .engmonth
                                                        .toString()
                                                        .substring(0, 3) +
                                                    " - " +
                                                    listMughurtamDays[index]
                                                        .engDayName
                                                        .toString()
                                                        .substring(0, 3),
                                                style: AppStyle.txtFieldValue.copyWith(
                                                  fontSize: 12,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              appText(
                                                text: DateTime.parse(
                                                  listMughurtamDays[index]
                                                      .mysqlDateFormat
                                                      .toString(),
                                                ).day.toString(),
                                                style: AppStyle.txtTitle.copyWith(
                                                  fontSize: 25,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      listMughurtamDays[index]
                                                          .description
                                                          .toString(),
                                                      style: AppStyle
                                                          .textStyleSemiBold
                                                          .copyWith(
                                                            fontSize: 14,
                                                            letterSpacing: 0.5,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: getEventDatetext(
                                                              AppDateUtils.checkDateStatus(
                                                                eventDate,
                                                              ),
                                                            ),
                                                          ),
                                                    ),
                                                    Text(
                                                      "${listMughurtamDays[index].tamilDay} ${listMughurtamDays[index].tamiltranslation} - ${listMughurtamDays[index].tamilDayName}",
                                                      style: AppStyle
                                                          .textStyleNormal
                                                          .copyWith(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: AppColor
                                                                .colorBlack,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (listMughurtamDays[index]
                                                      .vaalarpirai ==
                                                  "வளர்பிறை") ...[
                                                Column(
                                                  children: [
                                                    Image.asset(
                                                      "assets/images/png/valarpirai.webp",
                                                      height: 20,
                                                    ),
                                                    SizedBox(height: 10),
                                                    Text(
                                                      "வளர்பிறை\nமுகூர்த்தம்",
                                                      style: AppStyle
                                                          .textStyleNormal
                                                          .copyWith(
                                                            fontSize: 10,
                                                            color: AppColor
                                                                .colorSecondary,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                      ],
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
                  if (listGovtHolidays.isNotEmpty) ...[
                    const SizedBox(height: 16), //FestivalList
                    Container(
                      margin: EdgeInsets.only(left: 10, right: 10),
                      child: Column(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                              color: AppColor.colorfourthPrimary,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "அரசு விடுமுறை",
                                      style: AppStyle.textStyleSemiBold
                                          .copyWith(
                                            fontSize: 14,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w800,
                                            color: AppColor.colorwhite,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColor.colorBlack),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ListView.separated(
                                separatorBuilder: (context, index) {
                                  return Container(height: 2);
                                },
                                itemCount: listGovtHolidays.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var eventDate =
                                      listGovtHolidays[index].mysqlDateFormat;
                                  return Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: getEventOutlineDecoration(
                                      AppDateUtils.checkDateStatus(eventDate),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          width: 70,
                                          decoration: getEventDateDecoration(
                                            AppDateUtils.checkDateStatus(
                                              eventDate,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              appText(
                                                text:
                                                    listGovtHolidays[index]
                                                        .engmonth
                                                        .toString()
                                                        .substring(0, 3) +
                                                    " - " +
                                                    listGovtHolidays[index]
                                                        .engDayName
                                                        .toString()
                                                        .substring(0, 3),
                                                style: AppStyle.txtFieldValue.copyWith(
                                                  fontSize: 12,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              appText(
                                                text: DateTime.parse(
                                                  listGovtHolidays[index]
                                                      .mysqlDateFormat
                                                      .toString(),
                                                ).day.toString(),
                                                style: AppStyle.txtTitle.copyWith(
                                                  fontSize: 25,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                listGovtHolidays[index]
                                                    .description
                                                    .toString(),
                                                style: AppStyle
                                                    .textStyleSemiBold
                                                    .copyWith(
                                                      fontSize: 14,
                                                      letterSpacing: 0.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: getEventDatetext(
                                                        AppDateUtils.checkDateStatus(
                                                          eventDate,
                                                        ),
                                                      ),
                                                    ),
                                              ),
                                              Text(
                                                "${listGovtHolidays[index].tamilDay} ${listGovtHolidays[index].tamiltranslation} - ${listGovtHolidays[index].tamilDayName}",
                                                style: AppStyle.textStyleNormal
                                                    .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColor.colorBlack,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                      ],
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
                  // if (listTamilFestivals.isNotEmpty) ...[
                  //   const SizedBox(height: 16), //FestivalList
                  //   Container(
                  //     margin: EdgeInsets.only(left: 10, right: 10),
                  //     child: Column(
                  //       children: [
                  //         Container(
                  //           decoration: const BoxDecoration(
                  //             borderRadius: BorderRadius.only(
                  //               topLeft: Radius.circular(10),
                  //               topRight: Radius.circular(10),
                  //             ),
                  //             color: AppColor.colorExpandHeader,
                  //           ),
                  //           child: Center(
                  //               child: Padding(
                  //             padding: const EdgeInsets.symmetric(vertical: 10),
                  //             child: Column(
                  //               children: [
                  //                 Text(
                  //                   "தமிழர் திருவிழா",
                  //                   style: AppStyle.txtFieldHeader
                  //                       .copyWith(color: AppColor.colorWhite),
                  //                 ),
                  //               ],
                  //             ),
                  //           )),
                  //         ),
                  //         Container(
                  //           decoration: BoxDecoration(
                  //               border: Border.all(color: AppColor.colorBlack)),
                  //           child: Padding(
                  //             padding: const EdgeInsets.all(8.0),
                  //             child: ListView.separated(
                  //               separatorBuilder: (context, index) {
                  //                 return Container(
                  //                   height: 2,
                  //                 );
                  //               },
                  //               itemCount: listTamilFestivals.length,
                  //               physics: const NeverScrollableScrollPhysics(),
                  //               shrinkWrap: true,
                  //               itemBuilder: (context, index) {
                  //                 var eventDate =
                  //                     listTamilFestivals[index].mysqlDateFormat;
                  //                 return Container(
                  //                   padding: EdgeInsets.all(5),
                  //                   decoration: getEventOutlineDecoration(
                  //                       AppDateUtils.checkDateStatus(
                  //                           eventDate)),
                  //                   child: Row(children: [
                  //                     Container(
                  //                       padding:
                  //                           EdgeInsets.symmetric(vertical: 5),
                  //                       width: 70,
                  //                       decoration: getEventDateDecoration(
                  //                           AppDateUtils.checkDateStatus(
                  //                               eventDate)),
                  //                       child: Column(children: [
                  //                         appText(
                  //                           text: listTamilFestivals[index]
                  //                                   .engmonth
                  //                                   .toString()
                  //                                   .substring(0, 3) +
                  //                               " - " +
                  //                               listTamilFestivals[index]
                  //                                   .engDayName
                  //                                   .toString()
                  //                                   .substring(0, 3),
                  //                           style:
                  //                               AppStyle.txtFieldValue.copyWith(
                  //                             fontSize: 12,
                  //                             color: AppColor.colorBlack,
                  //                             fontWeight: FontWeight.w600,
                  //                           ),
                  //                         ),
                  //                         appText(
                  //                           text: DateTime.parse(
                  //                                   listTamilFestivals[index]
                  //                                       .mysqlDateFormat
                  //                                       .toString())
                  //                               .day
                  //                               .toString(),
                  //                           style: AppStyle.txtTitle.copyWith(
                  //                             fontSize: 25,
                  //                             color: AppColor.colorBlack,
                  //                             fontWeight: FontWeight.w700,
                  //                           ),
                  //                         )
                  //                       ]),
                  //                     ),
                  //                     const SizedBox(width: 16),
                  //                     Expanded(
                  //                       child: Column(
                  //                         crossAxisAlignment:
                  //                             CrossAxisAlignment.start,
                  //                         children: [
                  //                           Text(
                  //                             listTamilFestivals[index]
                  //                                 .description
                  //                                 .toString(),
                  //                             style: AppStyle.txtFieldHeader,
                  //                           ),
                  //                           Text(
                  //                             "${listTamilFestivals[index].tamilDay} ${listTamilFestivals[index].tamiltranslation} - ${listTamilFestivals[index].tamilDayName}",
                  //                             style: AppStyle.txtFieldValue
                  //                                 .copyWith(
                  //                                     color: AppColor
                  //                                         .colorSecondary),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                     const SizedBox(width: 10),
                  //                   ]),
                  //                 );
                  //               },
                  //             ),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ],
                  // if (listHinduFestivals.isNotEmpty) ...[
                  //   const SizedBox(height: 16), //FestivalList
                  //   Container(
                  //     margin: EdgeInsets.only(left: 10, right: 10),
                  //     child: Column(
                  //       children: [
                  //         Container(
                  //           decoration: const BoxDecoration(
                  //             borderRadius: BorderRadius.only(
                  //               topLeft: Radius.circular(10),
                  //               topRight: Radius.circular(10),
                  //             ),
                  //             color: AppColor.colorExpandHeader,
                  //           ),
                  //           child: Center(
                  //               child: Padding(
                  //             padding: const EdgeInsets.symmetric(vertical: 10),
                  //             child: Column(
                  //               children: [
                  //                 Text(
                  //                   "இந்து பண்டிகைகள்",
                  //                   style: AppStyle.txtFieldHeader
                  //                       .copyWith(color: AppColor.colorWhite),
                  //                 ),
                  //               ],
                  //             ),
                  //           )),
                  //         ),
                  //         Container(
                  //           decoration: BoxDecoration(
                  //               border: Border.all(color: AppColor.colorBlack)),
                  //           child: Padding(
                  //             padding: const EdgeInsets.all(8.0),
                  //             child: ListView.separated(
                  //               separatorBuilder: (context, index) {
                  //                 return Container(
                  //                   height: 2,
                  //                 );
                  //               },
                  //               itemCount: listHinduFestivals.length,
                  //               physics: const NeverScrollableScrollPhysics(),
                  //               shrinkWrap: true,
                  //               itemBuilder: (context, index) {
                  //                 var eventDate =
                  //                     listHinduFestivals[index].mysqlDateFormat;
                  //                 return Container(
                  //                   padding: EdgeInsets.all(5),
                  //                   decoration: getEventOutlineDecoration(
                  //                       AppDateUtils.checkDateStatus(
                  //                           eventDate)),
                  //                   child: Row(children: [
                  //                     Container(
                  //                       padding:
                  //                           EdgeInsets.symmetric(vertical: 5),
                  //                       width: 70,
                  //                       decoration: getEventDateDecoration(
                  //                           AppDateUtils.checkDateStatus(
                  //                               eventDate)),
                  //                       child: Column(children: [
                  //                         appText(
                  //                           text: listHinduFestivals[index]
                  //                                   .engmonth
                  //                                   .toString()
                  //                                   .substring(0, 3) +
                  //                               " - " +
                  //                               listHinduFestivals[index]
                  //                                   .engDayName
                  //                                   .toString()
                  //                                   .substring(0, 3),
                  //                           style:
                  //                               AppStyle.txtFieldValue.copyWith(
                  //                             fontSize: 12,
                  //                             color: AppColor.colorBlack,
                  //                             fontWeight: FontWeight.w600,
                  //                           ),
                  //                         ),
                  //                         appText(
                  //                           text: DateTime.parse(
                  //                                   listHinduFestivals[index]
                  //                                       .mysqlDateFormat
                  //                                       .toString())
                  //                               .day
                  //                               .toString(),
                  //                           style: AppStyle.txtTitle.copyWith(
                  //                             fontSize: 25,
                  //                             color: AppColor.colorBlack,
                  //                             fontWeight: FontWeight.w700,
                  //                           ),
                  //                         ),
                  //                       ]),
                  //                     ),
                  //                     const SizedBox(width: 16),
                  //                     Expanded(
                  //                       child: Column(
                  //                         crossAxisAlignment:
                  //                             CrossAxisAlignment.start,
                  //                         children: [
                  //                           Text(
                  //                             listHinduFestivals[index]
                  //                                 .description
                  //                                 .toString(),
                  //                             style: AppStyle.txtFieldHeader,
                  //                           ),
                  //                           Text(
                  //                             "${listHinduFestivals[index].tamilDay} ${listHinduFestivals[index].tamiltranslation} - ${listHinduFestivals[index].tamilDayName}",
                  //                             style: AppStyle.txtFieldValue
                  //                                 .copyWith(
                  //                                     color: AppColor
                  //                                         .colorSecondary),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                     const SizedBox(width: 10),
                  //                   ]),
                  //                 );
                  //               },
                  //             ),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ],
                  if (listFestivalDays.isNotEmpty) ...[
                    const SizedBox(height: 16), //FestivalList
                    Container(
                      margin: EdgeInsets.only(left: 10, right: 10),
                      child: Column(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                              color: AppColor.colorfourthPrimary,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "முக்கிய தினங்கள்",
                                      style: AppStyle.textStyleSemiBold
                                          .copyWith(
                                            fontSize: 14,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w800,
                                            color: AppColor.colorwhite,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColor.colorBlack),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ListView.separated(
                                separatorBuilder: (context, index) {
                                  return Container(height: 2);
                                },
                                itemCount: listFestivalDays.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var eventDate =
                                      listFestivalDays[index].year +
                                      "-" +
                                      getMonthNumber(
                                        listFestivalDays[index].month,
                                      ) +
                                      "-" +
                                      formatWithLeadingZero(
                                        listFestivalDays[index].engDate,
                                      );
                                  return Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: getEventOutlineDecoration(
                                      AppDateUtils.checkDateStatus(eventDate),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          width: 70,
                                          decoration: getEventDateDecoration(
                                            AppDateUtils.checkDateStatus(
                                              eventDate,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              appText(
                                                text:
                                                    listFestivalDays[index]
                                                        .month
                                                        .toString()
                                                        .substring(0, 3) +
                                                    " - " +
                                                    listFestivalDays[index]
                                                        .engDay
                                                        .toString()
                                                        .substring(0, 3),
                                                style: AppStyle.txtFieldValue.copyWith(
                                                  fontSize: 12,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              appText(
                                                text: DateTime.parse(
                                                  listFestivalDays[index]
                                                      .festivalDate
                                                      .toString(),
                                                ).day.toString(),
                                                style: AppStyle.txtTitle.copyWith(
                                                  fontSize: 25,
                                                  color: getEventDatetextcolor(
                                                    AppDateUtils.checkDateStatus(
                                                      eventDate,
                                                    ),
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                listFestivalDays[index]
                                                    .festivalName
                                                    .toString(),
                                                style: AppStyle
                                                    .textStyleSemiBold
                                                    .copyWith(
                                                      fontSize: 14,
                                                      letterSpacing: 0.5,
                                                      wordSpacing: 0.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: getEventDatetext(
                                                        AppDateUtils.checkDateStatus(
                                                          eventDate,
                                                        ),
                                                      ),
                                                    ),
                                              ),
                                              Text(
                                                "${listFestivalDays[index].tamilDate} ${listFestivalDays[index].tamilMonth} ",
                                                style: AppStyle.txtFieldValue
                                                    .copyWith(
                                                      color: AppColor
                                                          .colorSecondary,
                                                    ),
                                              ),
                                              // Text(
                                              //   "${listFestivalDays[index].tamilDay}",
                                              //   style: AppStyle.txtFieldValue
                                              //       .copyWith(
                                              //       color: AppColor
                                              //           .colorSecondary),
                                              // ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                      ],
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
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<String?> showDateViewBottomSheet({
    required context,
    required String selectedDate,
    required List<SpecialDay> specialDay,
  }) async {
    loadOfflineDateWiseHomeInfo(date: selectedDate);
    final res = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.colorWhite,
      builder: (BuildContext context) {
        return Container(
          height: 600,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(10.0),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        "நாட்கள்",
                        style: AppStyle.textAppStyle.copyWith(
                          color: AppColor.colorsecondPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0, right: 0),
                        child: InkWell(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: const Icon(
                            Icons.cancel,
                            size: 30,
                            color: AppColor.colorsecondPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColor.colorthirdPrimary,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          width: double.maxFinite,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (!_isDateLoading) ...[
                                      Text(
                                        '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                        textAlign: TextAlign.center,
                                        style: AppStyle.textAppStyle.copyWith(
                                          color: AppColor.colorsecondPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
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
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!_isDateLoading) ...[
                          loadContainer1(),
                          loadContainer2(),
                          // loadContainer9(),
                          loadContainer3(),
                          loadContainer4(),
                          //loadContainer5(),
                          loadContainer6(),
                          loadContainer8(),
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
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }

  loadContainer1() {
    return Container(
      padding: EdgeInsets.all(2),
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        color: AppColor.colorgreyblue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25.0, right: 10),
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
            padding: const EdgeInsets.only(right: 25.0, left: 10),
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

  loadTodayContainer1() {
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
              text: '${offlineTodayPanchangamInfo!.tyear}',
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
                  text: '${offlineTodayPanchangamInfo!.tdate}',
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
              text: '${offlineTodayPanchangamInfo!.tmonth}',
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
            color: AppColor.colorwhitegreen,
            // gradient: LinearGradient(
            //   colors: [
            //     Color(0xFFFFA585),
            //     Color(0xFFFFEDA0),
            //   ],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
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
                      color: AppColor.colorsecondPrimary,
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
            color: AppColor.colorwhitegreen,
            // gradient: LinearGradient(
            //   colors: [
            //     Color(0xFFFFA585),
            //     Color(0xFFFFEDA0),
            //   ],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
          ),
          alignment: Alignment.center,
          child: Column(
            children: [
              if (dailyInfo!.dayDetails.toString() != "") ...[
                appText(
                  text: dailyInfo!.dayDetails,
                  style: AppStyle.txtFieldHeader.copyWith(
                    fontSize: 13,
                    color: AppColor.colorsecondPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (dailyInfo!.subDays != "") ...[
                Divider(height: 16, color: AppColor.colorWhite, thickness: 1),
                appText(
                  text: dailyInfo!.subDays,
                  textAlign: TextAlign.center,
                  style: AppStyle.txtFieldHeader.copyWith(
                    fontSize: 12,
                    color: AppColor.colorsecondPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  loadContainerToday() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColor.colorPrimary,
            // gradient: LinearGradient(
            //   colors: [
            //     Color(0xFFFFA585),
            //     Color(0xFFFFEDA0),
            //   ],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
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
            color: AppColor.colorPrimary,
            // gradient: LinearGradient(
            //   colors: [
            //     Color(0xFFFFA585),
            //     Color(0xFFFFEDA0),
            //   ],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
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
                  Color(0xFFFF4300),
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
                                color: Color(0xFFFF3B53),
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
                                color: Color(0xFFFF3B53),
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
                                color: Color(0xFFFF3B53),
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
                                color: Color(0xFFFF3B53),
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
              color: AppColor.headerBar,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      "ராசி பலன்",
                      style: AppStyle.txtFieldHeader.copyWith(
                        color: AppColor.colorBlack,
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

  Future<void> loadOfflineDateWiseHomeInfo({required String date}) async {
    setState(() {
      _isDateLoading = true;
    });

    final String response = await rootBundle.loadString(
      'assets/json/homeScreenJson/$date-Home.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> rasidailyJson = data['rasiDaily'];
    final List<dynamic> chandrastamamJson = data['chandrastamam'];

    offlineRasiDailyList.clear();
    setState(() {
      if (strToday == date) {
        todayInfo = DailyInfo.fromJson(data['dailyInfo']);
        offlineTodayPanchangamInfo = PanchangamInfoData.fromJson(
          data['panchangamInfo'],
        );
        offlineTodayHomedates = HomedateDate.fromJson(data['homedates']);
      }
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
      offlineChandrastamamList = chandrastamamJson
          .map((json) => ChandrastamamData.fromJson(json))
          .toList();
      offlineRasiDailyList = rasidailyJson
          .map((json) => RasiDailyData.fromJson(json))
          .toList();
      _isDateLoading = false;
    });
  }

  // Future<void> loadOfflineFestivals(String month, String year) async {
  //   setState(() {
  //     _isMonthDataLoading = true;
  //   });
  //   print("$month, $year");
  //   print(
  //     'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
  //   );
  //   final String jsonString = await rootBundle.loadString(
  //     'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
  //   );

  //   OfflineMonthModel jsonResponse = OfflineMonthModel.fromJson(
  //     json.decode(jsonString),
  //   );

  //   setState(() {
  //     listViradhamDays = jsonResponse.viradhamDays;
  //     listFestivalDays = jsonResponse.festivalInfo;
  //     listMughurtamDays = jsonResponse.mughurtamInfo;
  //     listGovtHolidays = jsonResponse.govtHolidays;
  //     listTamilFestivals = jsonResponse.tamilFestivals;
  //     listHinduFestivals = jsonResponse.hinduFestivals;

  //     listFestivalDays.sort(
  //       (a, b) => DateTime.parse(
  //         a.festivalDate,
  //       ).compareTo(DateTime.parse(b.festivalDate)),
  //     );

  //     _isMonthDataLoading = false;
  //   });

  //   // formatFilterData(dropdownvalue);
  // }
  Future<void> loadOfflineFestivals(String month, String year) async {
    if (!mounted) return;

    setState(() {
      _isMonthDataLoading = true;
    });

    final assetPath =
        'assets/json/monthDataJson/'
        'month-data-${month.trim().toLowerCase()}-${year.trim()}.json';

    debugPrint('Loading calendar JSON: $assetPath');

    try {
      final jsonString = await rootBundle.loadString(assetPath);

      final decodedJson = jsonDecode(jsonString);

      final OfflineMonthModel jsonResponse = OfflineMonthModel.fromJson(
        decodedJson,
      );

      if (!mounted) return;

      setState(() {
        listViradhamDays = jsonResponse.viradhamDays;
        listFestivalDays = jsonResponse.festivalInfo;
        listMughurtamDays = jsonResponse.mughurtamInfo;
        listGovtHolidays = jsonResponse.govtHolidays;
        listTamilFestivals = jsonResponse.tamilFestivals;
        listHinduFestivals = jsonResponse.hinduFestivals;

        listFestivalDays.sort(
          (a, b) => DateTime.parse(
            a.festivalDate,
          ).compareTo(DateTime.parse(b.festivalDate)),
        );

        _isMonthDataLoading = false;
      });

      debugPrint('Calendar JSON loaded successfully!');
      debugPrint('Viratham: ${listViradhamDays.length}');
      debugPrint('Festivals: ${listFestivalDays.length}');
      debugPrint('Muhurtham: ${listMughurtamDays.length}');
      debugPrint('Government holidays: ${listGovtHolidays.length}');
    } catch (e, stackTrace) {
      debugPrint('CALENDAR JSON ERROR: $assetPath');
      debugPrint('$e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        listViradhamDays = [];
        listFestivalDays = [];
        listMughurtamDays = [];
        listGovtHolidays = [];
        listTamilFestivals = [];
        listHinduFestivals = [];
        _isMonthDataLoading = false;
      });
    }
  }
}
