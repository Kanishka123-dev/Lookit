import 'dart:collection';
import 'dart:convert';

import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ModelCalendar.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:makkalcalendar/models/offline_month_model.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Bottomsheet.dart';
import '../../../core/widgets/app_loader.dart';

class MonthCalendarPage extends StatefulWidget {
  MonthCalendarPage({super.key});

  @override
  State<MonthCalendarPage> createState() => _MonthCalendarPageState();
}

class _MonthCalendarPageState extends State<MonthCalendarPage> {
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
  List<ViradhamGrouped> grouped = [];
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
        centerTitle: false,
        backgroundColor: Colors.white,
        title: Text(
          "மாத காட்டி",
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
      body: _isMonthLoading
          ? const AppLoader()
          : loadMonthView(context, strSelectedDate),
    );
  }

  loadMonthView(BuildContext context, String slecteddate) {
    return SingleChildScrollView(
      child: Column(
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
                        color: AppColor.calenderprimay,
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
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 22,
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
                        color: AppColor.calenderprimay,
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
                            style: GoogleFonts.anekTamil(
                              // fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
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
                  left: 10,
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
                      child: Center(
                        child: Image.asset(
                          'assets/images/calenderimage/leftsidearrow.png',
                          height: 30,
                          width: 30,
                          // color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 10,
                  child: InkWell(
                    // onTap: () {
                    //   int currentPage = convertToInteger(
                    //     _monthController.page.toString().replaceAll(".0", ""),
                    //   );
                    //   if (currentPage < (Constants.calendarData.length - 1)) {
                    //     _monthController.animateToPage(
                    //       currentPage + 1,
                    //       duration: Duration(milliseconds: 300),
                    //       curve: Curves.easeInOut,
                    //     );
                    //   }
                    // },
                    onTap: () {
                      print("RIGHT ARROW CLICKED");

                      print(
                        "Controller attached: ${_monthController.hasClients}",
                      );
                      print("Current page: ${_monthController.page}");

                      if (!_monthController.hasClients) {
                        print("ERROR: Month controller is not attached");
                        return;
                      }

                      int currentPage = _monthController.page!.round();

                      print("Current page number: $currentPage");
                      print(
                        "Total calendar months: ${Constants.calendarData.length}",
                      );

                      if (currentPage < Constants.calendarData.length - 1) {
                        _monthController.animateToPage(
                          currentPage + 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        print("Already at the last calendar page");
                      }
                    },
                    child: Container(
                      child: Center(
                        child: Image.asset(
                          'assets/images/calenderimage/rightsidearrow.png',
                          height: 30,
                          width: 30,
                          // color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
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
                SizedBox(height: 10),

                if (listViradhamDays.isNotEmpty) ...[
                  Container(
                    // color: AppColor.Sliderbrown,
                    margin: EdgeInsets.only(left: 10, right: 10),
                    child: Column(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                            ),
                            color: AppColor.calenderprimay,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "சிறப்பு நாட்கள்",
                                    style: GoogleFonts.anekTamil(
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
                          decoration: BoxDecoration(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.0,
                            vertical: 5.0,
                          ),
                          child: ListView.separated(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: grouped.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 3),
                            itemBuilder: (context, i) {
                              final g = grouped[i];

                              List<String> eventdate = g.dateno;
                              String eventmonth = g.month_name.toString();
                              String evetyear = g.year.toString();

                              List<String> daydate = buildDateListFromString(
                                dayno: eventdate,
                                monthName: eventmonth,
                                year: evetyear,
                              );
                              // String selecteddate =

                              return GestureDetector(
                                onTap: () {
                                  // optional: show details or timing list
                                  if (g.timings.isNotEmpty) {
                                    showModalBottomSheet(
                                      context: context,
                                      builder: (_) => Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              g.dayName,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            ...g.timings
                                                .map(
                                                  (t) =>
                                                      ListTile(title: Text(t)),
                                                )
                                                .toList(),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  // height: 80,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 2.0,
                                    horizontal: 3.0,
                                  ),
                                  decoration: getEventOutlineDecoration(
                                    AppDateUtils.checkDateStatusFromList(
                                      daydate,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 30,
                                        width: 30,
                                        padding: EdgeInsets.all(3.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            width: 1,
                                            color: AppColor.colorbordercolor,
                                          ),
                                        ),
                                        child: Image.asset(
                                          getEventthithiimage(g.dayName),
                                          height: 25,
                                          width: 25,
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5.0,
                                          ),
                                          child: Text(
                                            g.dayName,
                                            style: GoogleFonts.anekTamil(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColor.colorBlack,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          g.dateno.join(","),
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
                if (listMughurtamDays.isNotEmpty) ...[
                  // const SizedBox(height: 16), //FestivalList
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
                            color: AppColor.calenderprimay,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                children: [
                                  Text(
                                    "முகூர்த்த தினங்கள்",
                                    style: GoogleFonts.anekTamil(
                                      fontSize: 14,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.colorwhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 5),
                        Container(
                          // decoration: BoxDecoration(
                          // border: Border.all(color: AppColor.colorBlack)),
                          child: ListView.separated(
                            separatorBuilder: (context, index) {
                              return Container(height: 2);
                            },
                            itemCount: listMughurtamDays.length,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              final datamur = listMughurtamDays[index];
                              var eventDate =
                                  listMughurtamDays[index].mysqlDateFormat;
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 2.0,
                                  horizontal: 3.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.colorboxcolor,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: AppColor.colorbordercolor,
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 7,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5.0,
                                          vertical: 5.0,
                                        ),
                                        child: Text(
                                          "${datamur.tamilMonth} ${datamur.englishDay} - ${datamur.tamiltranslation} ${datamur.tamilDay}",
                                          style: GoogleFonts.anekTamil(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColor.colorBlack,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              "${datamur.tamilDayName}",
                                              style: GoogleFonts.anekTamil(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                            if (listMughurtamDays[index]
                                                    .vaalarpirai ==
                                                "வளர்பிறை") ...[
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Image.asset(
                                                    "assets/images/png/valarpirai.webp",
                                                    height: 10,
                                                  ),
                                                  // SizedBox(height: 10),
                                                  Text(
                                                    "வளர்பிறை முகூர்த்தம்",
                                                    style:
                                                        GoogleFonts.anekTamil(
                                                          fontSize: 8,
                                                          color: AppColor
                                                              .colorSecondary,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              // Container(
                              //   padding: EdgeInsets.all(5),
                              //   decoration: getEventOutlineDecoration(
                              //       AppDateUtils.checkDateStatus(eventDate)),
                              //   child: Row(children: [
                              //     Container(
                              //       padding:
                              //           EdgeInsets.symmetric(vertical: 5),
                              //       width: 70,
                              //       decoration: getEventDateDecoration(
                              //           AppDateUtils.checkDateStatus(
                              //               eventDate)),
                              //       child: Column(children: [
                              //         appText(
                              //           text: listMughurtamDays[index]
                              //                   .engmonth
                              //                   .toString()
                              //                   .substring(0, 3) +
                              //               " - " +
                              //               listMughurtamDays[index]
                              //                   .engDayName
                              //                   .toString()
                              //                   .substring(0, 3),
                              //           style:
                              //               AppStyle.txtFieldValue.copyWith(
                              //             fontSize: 12,
                              //             color: getEventDatetextcolor(
                              //                 AppDateUtils.checkDateStatus(
                              //                     eventDate)),
                              //             fontWeight: FontWeight.w600,
                              //           ),
                              //         ),
                              //         appText(
                              //           text: DateTime.parse(
                              //                   listMughurtamDays[index]
                              //                       .mysqlDateFormat
                              //                       .toString())
                              //               .day
                              //               .toString(),
                              //           style: AppStyle.txtTitle.copyWith(
                              //             fontSize: 25,
                              //             color: getEventDatetextcolor(
                              //                 AppDateUtils.checkDateStatus(
                              //                     eventDate)),
                              //             fontWeight: FontWeight.w700,
                              //           ),
                              //         ),
                              //       ]),
                              //     ),
                              //     const SizedBox(width: 16),
                              //     Expanded(
                              //       child: Row(
                              //         children: [
                              //           Expanded(
                              //             child: Column(
                              //               crossAxisAlignment:
                              //                   CrossAxisAlignment.start,
                              //               children: [
                              //                 Text(
                              //                   listMughurtamDays[index]
                              //                       .description
                              //                       .toString(),
                              //                   style: AppStyle
                              //                       .textStyleSemiBold
                              //                       .copyWith(
                              //                           fontSize: 14,
                              //                           letterSpacing: 0.5,
                              //                           fontWeight:
                              //                               FontWeight.w800,
                              //                           color: getEventDatetext(
                              //                               AppDateUtils
                              //                                   .checkDateStatus(
                              //                                       eventDate))),
                              //                 ),
                              //                 Text(
                              //                   "${listMughurtamDays[index].tamilDay} ${listMughurtamDays[index].tamiltranslation} - ${listMughurtamDays[index].tamilDayName}",
                              //                   style: AppStyle
                              //                       .textStyleNormal
                              //                       .copyWith(
                              //                           fontSize: 12,
                              //                           fontWeight:
                              //                               FontWeight.w600,
                              //                           color: AppColor
                              //                               .colorBlack),
                              //                 ),
                              //               ],
                              //             ),
                              //           ),
                              //           if (listMughurtamDays[index]
                              //                   .vaalarpirai ==
                              //               "வளர்பிறை") ...[
                              //             Column(
                              //               children: [
                              //                 Image.asset(
                              //                   "assets/images/png/valarpirai.webp",
                              //                   height: 20,
                              //                 ),
                              //                 SizedBox(height: 10),
                              //                 Text(
                              //                   "வளர்பிறை\nமுகூர்த்தம்",
                              //                   style: AppStyle
                              //                       .textStyleNormal
                              //                       .copyWith(
                              //                           fontSize: 10,
                              //                           color: AppColor
                              //                               .colorSecondary,
                              //                           fontWeight:
                              //                               FontWeight.w700),
                              //                 ),
                              //               ],
                              //             ),
                              //           ]
                              //         ],
                              //       ),
                              //     ),
                              //     const SizedBox(width: 10),
                              //   ]),
                              // );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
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
                            color: AppColor.calenderprimay,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                children: [
                                  Text(
                                    "அரசு விடுமுறை",
                                    style: GoogleFonts.anekTamil(
                                      fontSize: 14,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.colorwhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Container(
                          // decoration: BoxDecoration(
                          //     border: Border.all(color: AppColor.colorBlack)),
                          child: ListView.separated(
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 5);
                            },
                            itemCount: listGovtHolidays.length,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              final datamur = listGovtHolidays[index];
                              var eventDate =
                                  listGovtHolidays[index].mysqlDateFormat;
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 2.0,
                                  horizontal: 3.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.colorboxcolor,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: AppColor.colorbordercolor,
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Container(
                                        height: 55,
                                        // width: 55,
                                        padding: EdgeInsets.all(2.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "${datamur.englishDay}",
                                              style: GoogleFonts.anekTamil(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                            Text(
                                              "${datamur.tamilDayName}",
                                              style: GoogleFonts.anekTamil(
                                                fontSize: 8,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 7,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5.0,
                                          vertical: 5.0,
                                        ),
                                        child: Text(
                                          "${datamur.description}",
                                          style: GoogleFonts.anekTamil(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: AppColor.colorBlack,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              // Container(
                              //   padding: EdgeInsets.all(5),
                              //   decoration: getEventOutlineDecoration(
                              //       AppDateUtils.checkDateStatus(eventDate)),
                              //   child: Row(children: [
                              //     Container(
                              //       padding:
                              //           EdgeInsets.symmetric(vertical: 5),
                              //       width: 70,
                              //       decoration: getEventDateDecoration(
                              //           AppDateUtils.checkDateStatus(
                              //               eventDate)),
                              //       child: Column(children: [
                              //         appText(
                              //           text: listGovtHolidays[index]
                              //                   .engmonth
                              //                   .toString()
                              //                   .substring(0, 3) +
                              //               " - " +
                              //               listGovtHolidays[index]
                              //                   .engDayName
                              //                   .toString()
                              //                   .substring(0, 3),
                              //           style:
                              //               AppStyle.txtFieldValue.copyWith(
                              //             fontSize: 12,
                              //             color: getEventDatetextcolor(
                              //                 AppDateUtils.checkDateStatus(
                              //                     eventDate)),
                              //             fontWeight: FontWeight.w600,
                              //           ),
                              //         ),
                              //         appText(
                              //           text: DateTime.parse(
                              //                   listGovtHolidays[index]
                              //                       .mysqlDateFormat
                              //                       .toString())
                              //               .day
                              //               .toString(),
                              //           style: AppStyle.txtTitle.copyWith(
                              //             fontSize: 25,
                              //             color: getEventDatetextcolor(
                              //                 AppDateUtils.checkDateStatus(
                              //                     eventDate)),
                              //             fontWeight: FontWeight.w700,
                              //           ),
                              //         ),
                              //       ]),
                              //     ),
                              //     const SizedBox(width: 16),
                              //     Expanded(
                              //       child: Column(
                              //         crossAxisAlignment:
                              //             CrossAxisAlignment.start,
                              //         children: [
                              //           Text(
                              //             listGovtHolidays[index]
                              //                 .description
                              //                 .toString(),
                              //             style: AppStyle.textStyleSemiBold
                              //                 .copyWith(
                              //                     fontSize: 14,
                              //                     letterSpacing: 0.5,
                              //                     fontWeight: FontWeight.w800,
                              //                     color: getEventDatetext(
                              //                         AppDateUtils
                              //                             .checkDateStatus(
                              //                                 eventDate))),
                              //           ),
                              //           Text(
                              //             "${listGovtHolidays[index].tamilDay} ${listGovtHolidays[index].tamiltranslation} - ${listGovtHolidays[index].tamilDayName}",
                              //             style: AppStyle.textStyleNormal
                              //                 .copyWith(
                              //                     fontSize: 12,
                              //                     fontWeight: FontWeight.w600,
                              //                     color: AppColor.colorBlack),
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //     const SizedBox(width: 10),
                              //   ]),
                              // );
                            },
                          ),
                        ),
                        SizedBox(height: 10),
                        if (_isBannerAdReady && _bannerAd != null)
                          Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColor.colorbordercolor,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: SizedBox(
                                width: _bannerAd!.size.width.toDouble(),
                                height: _bannerAd!.size.height.toDouble(),
                                child: AdWidget(ad: _bannerAd!),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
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
                // if (listFestivalDays.isNotEmpty) ...[
                // const SizedBox(height: 16), //FestivalList
                // Container(
                //   margin: EdgeInsets.only(left: 10, right: 10),
                //   child: Column(
                //     children: [
                //       Container(
                //         decoration: const BoxDecoration(
                //           borderRadius: BorderRadius.only(
                //             topLeft: Radius.circular(10),
                //             topRight: Radius.circular(10),
                //           ),
                //           color: AppColor.calenderprimay,
                //         ),
                //         child: Center(
                //             child: Padding(
                //           padding: const EdgeInsets.symmetric(vertical: 10),
                //           child: Column(
                //             children: [
                //               Text("முக்கிய தினங்கள்",
                //                   style: GoogleFonts.anekTamil(
                //                       fontSize: 14,
                //                       letterSpacing: 1,
                //                       fontWeight: FontWeight.w600,
                //                       color: AppColor.colorwhite)),
                //             ],
                //           ),
                //         )),
                //       ),
                // Container(
                // decoration: BoxDecoration(
                // border: Border.all(color: AppColor.colorBlack)),
                // child: ListView.separated(
                //   separatorBuilder: (context, index) {
                //     return Container(
                //       height: 2,
                //     );
                //   },
                //   itemCount: listFestivalDays.length,
                //   physics: const NeverScrollableScrollPhysics(),
                //   shrinkWrap: true,
                //   itemBuilder: (context, index) {
                //     var eventDate = listFestivalDays[index].year +
                //         "-" +
                //         getMonthNumber(
                //             listFestivalDays[index].month) +
                //         "-" +
                //         formatWithLeadingZero(
                //             listFestivalDays[index].engDate);

                //     final datamur = listFestivalDays[index];
                //     return
                // Container(
                //   padding: EdgeInsets.all(5),
                //   decoration: getEventOutlineDecoration(
                //       AppDateUtils.checkDateStatus(eventDate)),
                //   child: Row(children: [
                //     Container(
                //       padding:
                //           EdgeInsets.symmetric(vertical: 5),
                //       width: 70,
                //       decoration: getEventDateDecoration(
                //           AppDateUtils.checkDateStatus(
                //               eventDate)),
                //       child: Column(children: [
                //         appText(
                //           text: listFestivalDays[index]
                //                   .month
                //                   .toString()
                //                   .substring(0, 3) +
                //               " - " +
                //               listFestivalDays[index]
                //                   .engDay
                //                   .toString()
                //                   .substring(0, 3),
                //           style:
                //               AppStyle.txtFieldValue.copyWith(
                //             fontSize: 12,
                //             color: getEventDatetextcolor(
                //                 AppDateUtils.checkDateStatus(
                //                     eventDate)),
                //             fontWeight: FontWeight.w600,
                //           ),
                //         ),
                //         appText(
                //           text: DateTime.parse(
                //                   listFestivalDays[index]
                //                       .festivalDate
                //                       .toString())
                //               .day
                //               .toString(),
                //           style: AppStyle.txtTitle.copyWith(
                //             fontSize: 25,
                //             color: getEventDatetextcolor(
                //                 AppDateUtils.checkDateStatus(
                //                     eventDate)),
                //             fontWeight: FontWeight.w700,
                //           ),
                //         ),
                //       ]),
                //     ),
                //     const SizedBox(width: 16),
                //     Expanded(
                //       child: Column(
                //         crossAxisAlignment:
                //             CrossAxisAlignment.start,
                //         children: [
                //           Text(
                //             listFestivalDays[index]
                //                 .festivalName
                //                 .toString(),
                //             style: AppStyle.textStyleSemiBold
                //                 .copyWith(
                //                     fontSize: 14,
                //                     letterSpacing: 0.5,
                //                     wordSpacing: 0.5,
                //                     fontWeight: FontWeight.w800,
                //                     color: getEventDatetext(
                //                         AppDateUtils
                //                             .checkDateStatus(
                //                                 eventDate))),
                //           ),
                //           Text(
                //             "${listFestivalDays[index].tamilDate} ${listFestivalDays[index].tamilMonth} ",
                //             style: AppStyle.txtFieldValue
                //                 .copyWith(
                //                     color: AppColor
                //                         .colorSecondary),
                //           ),
                //           // Text(
                //           //   "${listFestivalDays[index].tamilDay}",
                //           //   style: AppStyle.txtFieldValue
                //           //       .copyWith(
                //           //       color: AppColor
                //           //           .colorSecondary),
                //           // ),
                //         ],
                //       ),
                //     ),
                //     const SizedBox(width: 10),
                //   ]),
                // );

                //     Container(
                //   padding: EdgeInsets.symmetric(
                //       vertical: 2.0, horizontal: 3.0),
                //   decoration: getEventDateDecoration(
                //       AppDateUtils.checkDateStatus(eventDate)),
                //   child: Row(
                //     children: [
                //       Container(
                //         height: 50,
                //         width: 50,
                //         margin: EdgeInsets.all(5.0),

                //         // padding: EdgeInsets.all(8.0),
                //         decoration: BoxDecoration(
                //             border: Border.all(
                //                 width: 1,
                //                 color: AppColor.colorbordercolor),
                //             color: AppColor.colorwhite),
                //         child: Column(
                //           children: [
                //             Text(
                //               "${datamur.engDate}",
                //               style: GoogleFonts.anekTamil(
                //                   fontSize: 20,
                //                   fontWeight: FontWeight.w500,
                //                   color: AppColor.colorBlack),
                //             ),
                //             Text(
                //               datamur.engDay.substring(0, 3),
                //               style: GoogleFonts.anekTamil(
                //                   fontSize: 13,
                //                   fontWeight: FontWeight.w500,
                //                   color: AppColor.colorBlack),
                //             ),
                //           ],
                //         ),
                //       ),
                //       Expanded(
                //           // flex: 8,
                //           child: Padding(
                //         padding: const EdgeInsets.symmetric(
                //             horizontal: 5.0, vertical: 5.0),
                //         child: Text(
                //           datamur.festivalName
                //               .split(",")
                //               .join("\n"),
                //           style: GoogleFonts.anekTamil(
                //               fontSize: 14,
                //               fontWeight: FontWeight.w400,
                //               color: AppColor.colorBlack),
                //         ),
                //       )),
                //     ],
                //   ),
                // );
                //     },
                //   ),
                // ),
                // ],
                // ),
                // ),
                // ]
                SizedBox(height: 50),
              ],
            ],
          ),
        ],
      ),
    );
  }

  List<String> buildDateListFromString({
    required String year,
    required String monthName,
    required List<String> dayno,
  }) {
    const monthMap = {
      "jan": "01",
      "feb": "02",
      "mar": "03",
      "apr": "04",
      "may": "05",
      "jun": "06",
      "jul": "07",
      "aug": "08",
      "sep": "09",
      "oct": "10",
      "nov": "11",
      "dec": "12",
    };

    final month = monthMap[monthName.toLowerCase()]!;

    return dayno // ["1 வியாழன்", "16 சனி", "30 சனி"]
        .map((item) {
          print(item[0]);
          final day = item.trim().split(" ").first.padLeft(2, '0');
          // extract day number
          print(day[0]);
          return "$year-$month-$day";
        })
        .toList();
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
                          color: AppColor.calenderprimay,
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
                            color: AppColor.calenderprimay,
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
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColor.calenderprimay,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          width: double.maxFinite,
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              Expanded(
                                child: (offlineHomedates == null)
                                    ? Container()
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (!_isDateLoading) ...[
                                            Container(
                                              // color: Colors.blue,
                                              width: double.maxFinite,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style:
                                                            GoogleFonts.anekTamil(
                                                              color: AppColor
                                                                  .colorwhite,
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                      // SizedBox(width: 5),
                                                    ],
                                                  ),
                                                  Container(
                                                    width: 2,
                                                    height: 10,
                                                    color: Color(0XFF219EBC),
                                                    margin:
                                                        EdgeInsetsDirectional.symmetric(
                                                          horizontal: 5,
                                                        ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        '${offlinePanchangamInfo!.tyear}, ${offlinePanchangamInfo!.tdate}, ${offlinePanchangamInfo!.tmonth}',
                                                        // textAlign: TextAlign.center,
                                                        style:
                                                            GoogleFonts.anekTamil(
                                                              color: AppColor
                                                                  .colorwhite,
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          Container(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                // InkWell(
                                                //   onTap: () {
                                                //     setState(() {
                                                //       selectedDate =
                                                //           AppDateUtils
                                                //               .getSub1Date(
                                                //                   selectedDate);
                                                //       loadOfflineDateWiseHomeInfo(
                                                //           date: selectedDate);
                                                //     });
                                                //   },
                                                //   child: Container(
                                                //     child: Center(
                                                //       child: Image.asset(
                                                //         'assets/images/calenderimage/leftsidearrow.png',
                                                //         height: 30,
                                                //         width: 30,
                                                //         // color: AppColor.colorwhite,
                                                //       ),
                                                //     ),
                                                //   ),
                                                // ),
                                                Text(
                                                  AppDateUtils.formatDateFromString(
                                                    selectedDate,
                                                    AppDateUtils.DatePattern9,
                                                  ),
                                                  style: GoogleFonts.poppins(
                                                    color: AppColor
                                                        .colorsecondarytexttext,
                                                    fontSize: 35,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                // InkWell(
                                                //   onTap: () {
                                                //     setState(() {
                                                //       selectedDate =
                                                //           AppDateUtils
                                                //               .getAdd1Date(
                                                //                   selectedDate);
                                                //       loadOfflineDateWiseHomeInfo(
                                                //           date: selectedDate);
                                                //     });
                                                //   },
                                                //   child: Container(
                                                //     child: Center(
                                                //       child: Image.asset(
                                                //         'assets/images/calenderimage/rightsidearrow.png',
                                                //         height: 30,
                                                //         width: 30,
                                                //         // color: AppColor.colorwhite,
                                                //       ),
                                                //     ),
                                                //   ),
                                                // ),
                                              ],
                                            ),
                                          ),
                                          if (!_isDateLoading) ...[
                                            appText(
                                              text: '${dailyInfo!.dayDetails}',
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.anekTamil(
                                                color: AppColor.colorwhite,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                              ),
                              SizedBox(width: 10),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!_isDateLoading) ...[
                          loadContainer1(),
                          loadContainer2(selectedDate),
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
      // padding: EdgeInsets.all(2),
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
      decoration: BoxDecoration(
        color: Color(0xFFF8F2FE),
        border: Border.all(color: Color(0xFFD7AFFD), width: 0.5),
        // color: AppColor.colorparigreen.withOpacity(0.9),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5),
                topRight: Radius.circular(5),
              ),
            ),
            child: dailyInfo!.mainDays != "-"
                ? Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 3.0,
                      horizontal: 6.0,
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (dailyInfo!.mainDays != "") ...[
                          Expanded(
                            child: Text(
                              dailyInfo!.mainDays.toString(),
                              style: GoogleFonts.anekTamil(
                                color: Color(0xFF595151),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : SizedBox(),
          ),
          Row(
            children: List.generate(
              150 ~/ 2,
              (index) => Expanded(
                child: Container(
                  color: index % 2 == 0
                      ? Colors.transparent
                      : Color(0xFFD1D1D1),
                  height: 1,
                ),
              ),
            ),
          ),
          if (offlinePanchangamInfo!.thithiimages.toString().isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(vertical: 5),
              // color: Colors.amber,
              width: MediaQuery.of(context).size.width,
              child: formatDayType(
                offlinePanchangamInfo!.thithiimages.toString(),
                muhurtham,
              ),
            ),
          ],
          Row(
            children: List.generate(
              150 ~/ 2,
              (index) => Expanded(
                child: Container(
                  color: index % 2 == 0
                      ? Colors.transparent
                      : Color(0xFFD1D1D1),
                  height: 1,
                ),
              ),
            ),
          ),
          appText(
            text: dailyInfo!.subDays,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Color(0xFF540C97),
            ),
          ),
        ],
      ),
    );
  }

  loadContainer2(String selecteddate) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  formatNeramlayoutleft(
                    "நல்ல நேரம்",
                    "காலை: " +
                        formatNeramTime(offlinePanchangamInfo!.nneramMrg),
                    "மாலை: " +
                        formatNeramTime(offlinePanchangamInfo!.nneramEve),
                    Color(0xFF358C03),
                    AppColor.colorboxcolor,
                  ),
                  SizedBox(width: 5),
                  formatNeramlayoutright(
                    "கௌரி நல்ல நேரம்",
                    "காலை: " +
                        formatNeramTime(offlinePanchangamInfo!.gneramMrg),
                    "மாலை: " +
                        formatNeramTime(offlinePanchangamInfo!.gneramEve),
                    Color(0xFF358C03),
                    AppColor.colorboxcolor,
                  ),
                ],
              ),
              // Positioned(
              //   left: 159.5,
              //   bottom: 30,
              //   child: InkWell(
              //     onTap: () {
              //       showEventDetails(context);
              //     },
              //     child: Container(
              //       height: 36,
              //       width: 41,
              //       decoration: BoxDecoration(
              //         borderRadius: BorderRadius.circular(100),
              //         color: Colors.black,
              //         // shape: BoxShape.circle,
              //       ),
              //       child: Center(
              //           child: SvgPicture.asset(
              //         "assets/images/svg/alarm.svg",
              //         height: 30,
              //         width: 30,
              //         color: AppColor.colorsecondarytexttext,
              //       )),
              //     ),
              //   ),
              // )
              /// ✅ Center floating alarm button
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, 0),
                  child: InkWell(
                    onTap: () => showEventDetails(context, selecteddate),
                    child: Container(
                      height: 35,
                      width: 35,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          "assets/images/svg/alarm.svg",
                          height: 22,
                          width: 22,
                          color: AppColor.colorsecondarytexttext,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void showEventDetails(BuildContext context, String selectedDate) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ReminderBottomSheet(
        homedates: offlineHomedates,
        selectedDate: selectedDate,
        daily: dailyInfo,
        offlinePanchangam: offlinePanchangamInfo,
      ),
    );
  }

  loadContainer3() {
    return Column(
      children: [
        SizedBox(height: 10),
        Container(
          margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: formatbadneramlayout(
                  "இராகு",
                  inaspiciousDay!.ragu!,
                  Color(0xFFB73E3F),
                  AppColor.colorboxcolor,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: formatbadneramlayout(
                  "குளிகை",
                  inaspiciousDay!.kuligai.toString(),
                  Color(0xFF976C06),
                  AppColor.colorboxcolor,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: formatbadneramlayout(
                  "எமகண்டம்",
                  inaspiciousDay!.yama.toString(),
                  Color(0xFFD40F11),
                  AppColor.colorboxcolor,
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
                child: formatsunmoonNeram(
                  "சூரியன்",
                  offlineSunmoon!.sunRise.toString(),
                  offlineSunmoon!.sunSet.toString(),
                  "assets/images/calenderimage/sunrise.png",
                  "assets/images/calenderimage/sunset.png",
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: formatsunmoonNeram(
                  "சந்திரன்",
                  offlineSunmoon!.moonRise.toString(),
                  offlineSunmoon!.moonSet.toString(),
                  "assets/images/calenderimage/moonrise.png",
                  "assets/images/calenderimage/moonset.png",
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget formatNeramlayoutright(
    String title,
    String mTime,
    String eTime,
    Color titleColor,
    Color color,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If parent gives infinite width, fallback to screen width
        final parentWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;

        final boxWidth = (parentWidth / 2.15).clamp(100.0, parentWidth);

        final titleHeight = (boxWidth * 0.14).clamp(28.0, 44.0);
        final middleHeight = (boxWidth * 0.18).clamp(40.0, 80.0);
        final bottomHeight = titleHeight;

        final innerBoxWidth = (boxWidth * 0.12).clamp(16.0, boxWidth * 0.4);

        final titleFont = (boxWidth * 0.080).clamp(12.0, 18.0);
        final timeFont = (boxWidth * 0.08).clamp(11.0, 16.0);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: boxWidth,
              height: titleHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5),
                    topRight: Radius.circular(5),
                  ),
                  border: Border(
                    left: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    top: BorderSide(width: 1, color: AppColor.colorbordercolor),
                    right: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anekTamil(
                      fontSize: titleFont,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: boxWidth,
              height: middleHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.colorwhite,
                  border: Border(
                    right: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: innerBoxWidth,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColor.colorwhite,
                        border: Border(
                          top: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          bottom: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          right: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(50),
                        ),
                      ),
                    ),
                    // const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          mTime,
                          style: GoogleFonts.anekTamil(
                            fontSize: timeFont,
                            fontWeight: FontWeight.w500,
                            color: AppColor.colortextcolor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: boxWidth,
              height: bottomHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.colorwhite,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(5),
                    bottomRight: Radius.circular(5),
                  ),
                  border: Border(
                    left: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    bottom: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    right: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    eTime,
                    style: GoogleFonts.anekTamil(
                      fontSize: timeFont,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget formatNeramlayoutleft(
    String title,
    String mTime,
    String eTime,
    Color titleColor,
    Color color,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If parent gives infinite width, fallback to screen width
        final parentWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;

        final boxWidth = (parentWidth / 2.15).clamp(100.0, parentWidth);

        final titleHeight = (boxWidth * 0.14).clamp(28.0, 44.0);
        final middleHeight = (boxWidth * 0.18).clamp(40.0, 80.0);
        final bottomHeight = titleHeight;

        final innerBoxWidth = (boxWidth * 0.12).clamp(16.0, boxWidth * 0.4);

        final titleFont = (boxWidth * 0.080).clamp(12.0, 18.0);
        final timeFont = (boxWidth * 0.08).clamp(11.0, 16.0);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: boxWidth,
              height: titleHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5),
                    topRight: Radius.circular(5),
                  ),
                  border: Border(
                    left: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    top: BorderSide(width: 1, color: AppColor.colorbordercolor),
                    right: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anekTamil(
                      fontSize: titleFont,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: boxWidth,
              height: middleHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.colorwhite,
                  border: Border(
                    left: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          mTime,
                          style: GoogleFonts.anekTamil(
                            fontSize: timeFont,
                            fontWeight: FontWeight.w500,
                            color: AppColor.colortextcolor,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: innerBoxWidth,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColor.colorwhite,
                        border: Border(
                          top: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          bottom: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          left: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(200),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: boxWidth,
              height: bottomHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.colorwhite,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(5),
                    bottomRight: Radius.circular(5),
                  ),
                  border: Border(
                    left: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    bottom: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    right: BorderSide(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    eTime,
                    style: GoogleFonts.anekTamil(
                      fontSize: timeFont,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  formatbadneramlayout(
    String title,
    String mTime,
    Color titleColor,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              color: color,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  title,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                mTime.split("-")[0],
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.colortextcolor,
                ),
              ),
              Text(
                "-",
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: AppColor.colortextcolor,
                ),
              ),
              mTime.split("-")[1] != ""
                  ? Text(
                      mTime.split("-")[1],
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anekTamil(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colortextcolor,
                      ),
                    )
                  : SizedBox(),
            ],
          ),
          // SizedBox(height: 5),
        ],
      ),
    );
  }

  formatsunmoonNeram(
    String title,
    String mTime,
    String eTime,
    String image1,
    String image2,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.colorwhite,
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            // height: 40,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              // color: AppColor.colorwhite,
            ),
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: GoogleFonts.anekTamil(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorwhite,
                ),
              ),
            ),
          ),
          // SizedBox(height: 10),
          Container(
            // height: 40,
            padding: EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  padding: EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColor.colorbordercolor,
                      width: 1,
                    ),
                  ),
                  child: Image.asset(image1, height: 25, width: 25),
                ),
                Text(
                  "${mTime}",
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.colortextcolor,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: List.generate(
              150 ~/ 1.5,
              (index) => Expanded(
                child: Container(
                  color: index % 2 == 0
                      ? Colors.transparent
                      : Color(0xFFD1D1D1),
                  height: 1,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  padding: EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColor.colorbordercolor,
                      width: 1,
                    ),
                  ),
                  child: Image.asset(image2, height: 25, width: 25),
                ),
                Text(
                  "${eTime}",
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.colortextcolor,
                  ),
                ),
              ],
            ),
          ),
          // SizedBox(height: 10),
        ],
      ),
    );
  }

  formatNeramlayout(
    String title,
    String mTime,
    String eTime,
    Color titleColor,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.colorwhite,
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              color: color,
            ),
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: GoogleFonts.anekTamil(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
            ),
          ),
          // SizedBox(height: 10),
          Container(
            // height: 40,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),

            // padding: EdgeInsets.only(left: 20),
            child: Center(
              child: Text(
                "${mTime}",
                style: GoogleFonts.anekTamil(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.colortextcolor,
                ),
              ),
            ),
          ),
          Row(
            children: List.generate(
              150 ~/ 1.5,
              (index) => Expanded(
                child: Container(
                  color: index % 2 == 0
                      ? Colors.transparent
                      : Color(0xFFD1D1D1),
                  height: 1,
                ),
              ),
            ),
          ),
          // const Divider(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Center(
              child: Text(
                "${eTime}",
                style: GoogleFonts.anekTamil(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.colortextcolor,
                ),
              ),
            ),
          ),
          // SizedBox(height: 10),
        ],
      ),
    );
  }

  loadContainer4() {
    return Container(
      margin: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
              color: AppColor.calenderprimay,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  children: [
                    Text(
                      "மேலும் தகவல்கள்",
                      style: AppStyle.txtFieldHeader.copyWith(
                        color: AppColor.colorwhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            // padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.colorbordercolor, width: 1),
              // color: const Color(0xFFFFEC9E),
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // const SizedBox(width: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          // height: 50,
                          padding: EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              appText(
                                text: "சூலம் - ",
                                style: GoogleFonts.anekTamil(
                                  color: Color(0xFFC55255),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              // SizedBox(height: 5),
                              appText(
                                text: dailyInfo!.sulam,
                                style: GoogleFonts.anekTamil(
                                  color: AppColor.colortextcolor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      VerticalDivider(
                        color: AppColor.colorbordercolor,
                        width: 1,
                        thickness: 1,
                      ),
                      Expanded(
                        child: Container(
                          // height: 50,
                          padding: EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              appText(
                                text: "பரிகாரம் - ",
                                style: GoogleFonts.anekTamil(
                                  color: Color(0xFFC55255),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              // SizedBox(height: 5),
                              appText(
                                text: dailyInfo!.parikaram,
                                style: GoogleFonts.anekTamil(
                                  color: AppColor.colortextcolor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                dashBoardDivider(),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 3),
                          // height: 50,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/star.png',
                            'சூரியோதயம்',
                            dailyInfo!.sunrise.toString(),
                          ),
                        ),
                      ),
                      // const Divider(height: 25),
                      VerticalDivider(
                        color: AppColor.colorbordercolor,
                        width: 1,
                        thickness: 1,
                      ),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 3),

                          // height: 50,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/thithi.png',
                            'கரணன்',
                            dailyInfo!.karanan!.toString(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                dashBoardDivider(),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          // height: 80,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/thithi.png',
                            'திதி',
                            offlinePanchangam!.info!.tithi.toString(),
                          ),
                        ),
                      ),
                      VerticalDivider(
                        color: AppColor.colorbordercolor,
                        width: 1,
                        thickness: 1,
                      ),
                      Expanded(
                        child: Container(
                          // height: 115,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/star.png',
                            'நட்சத்திரம்',
                            dailyInfo!.starDetails.toString(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                dashBoardDivider(),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          // height: 115,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/santhirahtamam.png',
                            'நாமயோகம்',
                            dailyInfo!.namyogam.toString(),
                          ),
                        ),
                      ),
                      VerticalDivider(
                        color: AppColor.colorbordercolor,
                        width: 1,
                        thickness: 1,
                      ),
                      Expanded(
                        child: Container(
                          // height: 115,
                          child: formatDayNathachathirambox(
                            'assets/panjangam/santhirahtamam.png',
                            'கரணம்',
                            dailyInfo!.karanamDetails.toString(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                dashBoardDivider(),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          // height: 115,
                          decoration: const BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: AppColor.colorbordercolor,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: formatDayNathachathirambox(
                            'assets/panjangam/santhirahtamam.png',
                            'அமிர்தாதி யோகம்',
                            dailyInfo!.amirthathiyogam.toString(),
                          ),
                        ),
                      ),
                      VerticalDivider(
                        color: AppColor.colorbordercolor,
                        width: 1,
                        thickness: 1,
                      ),
                      Expanded(
                        child: Container(
                          child: formatDayNathachathirambox(
                            'assets/panjangam/santhirahtamam.png',
                            'நேத்திரம்',
                            dailyInfo!.nethiram.toString(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                dashBoardDivider(),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 5.0),
                  child: Center(
                    child: formatDayNathachathirambox(
                      'assets/panjangam/santhirahtamam.png',
                      'ஜீவன்',
                      dailyInfo!.jeevan.toString(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  formatDayNathachathirambox(String image, String title, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // SizedBox(height: 5),
          appText(
            text: title,
            style: GoogleFonts.anekTamil(
              color: Color(0xFFC55255),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3),
          Text(
            message.toString(),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            maxLines: 5,
            style: GoogleFonts.anekTamil(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColor.colortextcolor,
            ),
          ),
          // SizedBox(height: 5),
        ],
      ),
    );
  }

  dashBoardDivider() {
    return Row(
      children: List.generate(
        150 ~/ 2,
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
              border: Border.all(width: 1, color: AppColor.colorbordercolor),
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
                          color: AppColor.calenderprimay,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5.0),
                            child: Column(
                              children: [
                                Text(
                                  "சந்திராஷ்டமம்",
                                  style: GoogleFonts.anekTamil(
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.colorWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Container(
                          child: Text(
                            textAlign: TextAlign.center,
                            offlineChandrastamamList[0].details
                                .toString()
                                .replaceAll(RegExp(r','), '')
                                .trim(),
                            style: GoogleFonts.anekTamil(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: AppColor.colortextcolor,
                            ),
                          ),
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

  loadContainer8() {
    return Container(
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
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
              color: AppColor.calenderprimay,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  children: [
                    Text(
                      "இன்றைய ராசிபலன்",
                      style: AppStyle.txtFieldHeader.copyWith(
                        color: AppColor.colorwhite,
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
                  Expanded(child: formatRasiPalanview(offlineRasiDailyList[0])),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[1]),
                    ),
                  ),
                ],
              ),
              dashBoardDivider(),
              // Divider(height: 5),
              Row(
                children: [
                  Expanded(child: formatRasiPalanview(offlineRasiDailyList[2])),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[3]),
                    ),
                  ),
                ],
              ),
              dashBoardDivider(),
              Row(
                children: [
                  Expanded(child: formatRasiPalanview(offlineRasiDailyList[4])),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[5]),
                    ),
                  ),
                ],
              ),
              dashBoardDivider(),
              Row(
                children: [
                  Expanded(child: formatRasiPalanview(offlineRasiDailyList[6])),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[7]),
                    ),
                  ),
                ],
              ),
              dashBoardDivider(),
              Row(
                children: [
                  Expanded(child: formatRasiPalanview(offlineRasiDailyList[8])),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[9]),
                    ),
                  ),
                ],
              ),
              dashBoardDivider(),
              Row(
                children: [
                  Expanded(
                    child: formatRasiPalanview(offlineRasiDailyList[10]),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColor.colorbordercolor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: formatRasiPalanview(offlineRasiDailyList[11]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // loadContainer1() {
  //   return Container(
  //     padding: EdgeInsets.all(2),
  //     margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //     decoration: BoxDecoration(
  //       color: AppColor.colorgreyblue,
  //       borderRadius: BorderRadius.circular(16),
  //     ),
  //     child: Row(
  //       children: [
  //         Padding(
  //           padding: const EdgeInsets.only(left: 25.0, right: 10),
  //           child: appText(
  //             text: '${offlinePanchangamInfo!.tyear}',
  //             style: AppStyle.textAppStyle.copyWith(
  //               color: AppColor.colorWhite,
  //               fontSize: 18,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //         ),
  //         Expanded(
  //           child: Center(
  //             child: Container(
  //               width: 80,
  //               decoration: BoxDecoration(
  //                 color: AppColor.colorWhite,
  //                 borderRadius: BorderRadius.circular(10),
  //               ),
  //               child: appText(
  //                 text: '${offlinePanchangamInfo!.tdate}',
  //                 textAlign: TextAlign.center,
  //                 style: AppStyle.textAppStyle.copyWith(
  //                   color: AppColor.colorPrimary,
  //                   fontSize: 36,
  //                   fontWeight: FontWeight.w700,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //         Padding(
  //           padding: const EdgeInsets.only(right: 25.0, left: 10),
  //           child: appText(
  //             text: '${offlinePanchangamInfo!.tmonth}',
  //             style: AppStyle.textAppStyle.copyWith(
  //               color: AppColor.colorWhite,
  //               fontSize: 18,
  //               fontWeight: FontWeight.w700,
  //             ),
  //           ),
  //         )
  //       ],
  //     ),
  //   );
  // }

  // loadContainer1() {
  //   return Container(
  //       // padding: EdgeInsets.all(2),
  //       margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
  //       decoration: BoxDecoration(
  //         color: Color(0xFFF8F2FE),
  //         border: Border.all(color: Color(0xFFD7AFFD), width: 0.5),
  //         // color: AppColor.colorparigreen.withOpacity(0.9),
  //         borderRadius: BorderRadius.circular(5),
  //       ),
  //       child: Column(
  //         children: [
  //           Container(
  //             decoration: BoxDecoration(
  //               borderRadius: BorderRadius.only(
  //                   topLeft: Radius.circular(5), topRight: Radius.circular(5)),
  //             ),
  //             child: dailyInfo!.mainDays != "-"
  //                 ? Container(
  //                     padding:
  //                         EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
  //                     alignment: Alignment.center,
  //                     child: Row(
  //                       spacing: 10,
  //                       crossAxisAlignment: CrossAxisAlignment.center,
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       mainAxisSize: MainAxisSize.min,
  //                       children: [
  //                         if (dailyInfo!.mainDays != "") ...[
  //                           Expanded(
  //                             child: Text(
  //                               dailyInfo!.mainDays.toString(),
  //                               style: GoogleFonts.anekTamil(
  //                                   color: Color(0xFF595151),
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w500),
  //                               textAlign: TextAlign.center,
  //                             ),
  //                           ),
  //                         ],
  //                       ],
  //                     ),
  //                   )
  //                 : SizedBox(),
  //           ),
  //           Row(
  //             children: List.generate(
  //                 150 ~/ 2,
  //                 (index) => Expanded(
  //                       child: Container(
  //                         color: index % 2 == 0
  //                             ? Colors.transparent
  //                             : Color(0xFFD1D1D1),
  //                         height: 1,
  //                       ),
  //                     )),
  //           ),
  //           if (offlinePanchangamInfo!.thithiimages.toString().isNotEmpty) ...[
  //             Container(
  //               // color: Colors.amber,
  //               width: MediaQuery.of(context).size.width,
  //               child: formatDayType(
  //                   offlinePanchangamInfo!.thithiimages.toString(), muhurtham),
  //             )
  //           ],
  //           Row(
  //             children: List.generate(
  //                 150 ~/ 2,
  //                 (index) => Expanded(
  //                       child: Container(
  //                         color: index % 2 == 0
  //                             ? Colors.transparent
  //                             : Color(0xFFD1D1D1),
  //                         height: 1,
  //                       ),
  //                     )),
  //           ),
  //           appText(
  //               text: dailyInfo!.subDays,
  //               textAlign: TextAlign.center,
  //               style: GoogleFonts.anekTamil(
  //                   fontWeight: FontWeight.w600,
  //                   fontSize: 12,
  //                   color: Color(0xFF540C97))),
  //         ],
  //       ));
  // }

  // loadContainer3() {
  //   return Column(
  //     children: [
  //       Container(
  //         width: double.infinity,
  //         child: Stack(
  //           children: [
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 formatNeramlayoutleft(
  //                     "நல்ல நேரம்",
  //                     "காலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.nneramMrg),
  //                     "மாலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.nneramEve),
  //                     Color(0xFF358C03),
  //                     AppColor.colorboxcolor),
  //                 SizedBox(width: 10),
  //                 formatNeramlayoutright(
  //                     "கௌரி நல்ல நேரம்",
  //                     "காலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.gneramMrg),
  //                     "மாலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.gneramEve),
  //                     Color(0xFF358C03),
  //                     AppColor.colorboxcolor)
  //               ],
  //             ),
  //             Positioned(
  //               left: 159.5,
  //               bottom: 30,
  //               child: InkWell(
  //                 onTap: () {
  //                   // showEventDetails(context);
  //                 },
  //                 child: Container(
  //                   height: 36,
  //                   width: 41,
  //                   decoration: BoxDecoration(
  //                     borderRadius: BorderRadius.circular(100),
  //                     color: Colors.black,
  //                     // shape: BoxShape.circle,
  //                   ),
  //                   child: Center(
  //                       child: SvgPicture.asset(
  //                     "assets/images/svg/alarm.svg",
  //                     height: 30,
  //                     width: 30,
  //                     color: AppColor.colorsecondarytexttext,
  //                   )),
  //                 ),
  //               ),
  //             )
  //           ],
  //         ),
  //       ),
  //       SizedBox(
  //         height: 10,
  //       ),
  //       Container(
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //         child: Row(
  //           children: [
  //             Expanded(
  //                 child: formatbadneramlayout("இராகு", inaspiciousDay!.ragu!,
  //                     Color(0xFFB73E3F), AppColor.colorboxcolor)),
  //             SizedBox(width: 5),
  //             Expanded(
  //                 child: formatbadneramlayout(
  //                     "குளிகை",
  //                     inaspiciousDay!.kuligai.toString(),
  //                     Color(0xFF976C06),
  //                     AppColor.colorboxcolor)),
  //             SizedBox(width: 5),
  //             Expanded(
  //                 child: formatbadneramlayout(
  //                     "எமகண்டம்",
  //                     inaspiciousDay!.yama.toString(),
  //                     Color(0xFFD40F11),
  //                     AppColor.colorboxcolor))
  //           ],
  //         ),
  //       ),
  //       Container(
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //         child: Row(
  //           children: [
  //             Expanded(
  //                 child: formatsunmoonNeram(
  //               "சூரியன்",
  //               offlineSunmoon!.sunRise.toString(),
  //               offlineSunmoon!.sunSet.toString(),
  //               "assets/images/calenderimage/sunrise.png",
  //               "assets/images/calenderimage/sunset.png",
  //             )),
  //             SizedBox(width: 5),
  //             Expanded(
  //                 child: formatsunmoonNeram(
  //               "சந்திரன்",
  //               offlineSunmoon!.moonRise.toString(),
  //               offlineSunmoon!.moonSet.toString(),
  //               "assets/images/calenderimage/moonrise.png",
  //               "assets/images/calenderimage/moonset.png",
  //             )),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget formatNeramlayoutright(
  //   String title,
  //   String mTime,
  //   String eTime,
  //   Color titleColor,
  //   Color color,
  // ) {
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       // If parent gives infinite width, fallback to screen width
  //       final parentWidth = constraints.maxWidth.isFinite
  //           ? constraints.maxWidth
  //           : MediaQuery.of(context).size.width;

  //       final boxWidth = (parentWidth / 2.2).clamp(100.0, parentWidth);

  //       final titleHeight = (boxWidth * 0.14).clamp(28.0, 44.0);
  //       final middleHeight = (boxWidth * 0.18).clamp(40.0, 80.0);
  //       final bottomHeight = titleHeight;

  //       final innerBoxWidth = (boxWidth * 0.12).clamp(16.0, boxWidth * 0.4);

  //       final titleFont = (boxWidth * 0.056).clamp(12.0, 18.0);
  //       final timeFont = (boxWidth * 0.05).clamp(11.0, 16.0);

  //       return Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           SizedBox(
  //             width: boxWidth,
  //             height: titleHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFFF6F6F6),
  //                 borderRadius: BorderRadius.only(
  //                     topLeft: Radius.circular(5),
  //                     topRight: Radius.circular(5)),
  //                 border: Border(
  //                   left:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   top: BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   right:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: Text(
  //                   title,
  //                   textAlign: TextAlign.center,
  //                   style: GoogleFonts.anekTamil(
  //                     fontSize: titleFont,
  //                     fontWeight: FontWeight.w600,
  //                     color: titleColor,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //           SizedBox(
  //             width: boxWidth,
  //             height: middleHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: AppColor.colorwhite,
  //                 border: Border(
  //                   right:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Row(
  //                 children: [
  //                   Container(
  //                     width: innerBoxWidth,
  //                     height: double.infinity,
  //                     decoration: BoxDecoration(
  //                       color: AppColor.colorwhite,
  //                       border: Border(
  //                         top: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                         bottom: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                         right: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                       ),
  //                       borderRadius: const BorderRadius.horizontal(
  //                         right: Radius.circular(50),
  //                       ),
  //                     ),
  //                   ),
  //                   // const SizedBox(width: 8),
  //                   Expanded(
  //                     child: Align(
  //                       alignment: Alignment.center,
  //                       child: Text(
  //                         mTime,
  //                         style: GoogleFonts.anekTamil(
  //                           fontSize: timeFont,
  //                           fontWeight: FontWeight.w500,
  //                           color: AppColor.colortextcolor,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           SizedBox(
  //             width: boxWidth,
  //             height: bottomHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: AppColor.colorwhite,
  //                 borderRadius: BorderRadius.only(
  //                     bottomLeft: Radius.circular(5),
  //                     bottomRight: Radius.circular(5)),
  //                 border: Border(
  //                   left:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   bottom:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   right:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: Text(
  //                   eTime,
  //                   style: GoogleFonts.anekTamil(
  //                     fontSize: timeFont,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.colortextcolor,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // Widget formatNeramlayoutleft(
  //   String title,
  //   String mTime,
  //   String eTime,
  //   Color titleColor,
  //   Color color,
  // ) {
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       // If parent gives infinite width, fallback to screen width
  //       final parentWidth = constraints.maxWidth.isFinite
  //           ? constraints.maxWidth
  //           : MediaQuery.of(context).size.width;

  //       final boxWidth = (parentWidth / 2.2).clamp(100.0, parentWidth);

  //       final titleHeight = (boxWidth * 0.14).clamp(28.0, 44.0);
  //       final middleHeight = (boxWidth * 0.18).clamp(40.0, 80.0);
  //       final bottomHeight = titleHeight;

  //       final innerBoxWidth = (boxWidth * 0.12).clamp(16.0, boxWidth * 0.4);

  //       final titleFont = (boxWidth * 0.080).clamp(12.0, 18.0);
  //       final timeFont = (boxWidth * 0.08).clamp(11.0, 16.0);

  //       return Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           SizedBox(
  //             width: boxWidth,
  //             height: titleHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFFF6F6F6),
  //                 borderRadius: BorderRadius.only(
  //                     topLeft: Radius.circular(5),
  //                     topRight: Radius.circular(5)),
  //                 border: Border(
  //                   left:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   top: BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   right:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: Text(
  //                   title,
  //                   textAlign: TextAlign.center,
  //                   style: GoogleFonts.anekTamil(
  //                     fontSize: titleFont,
  //                     fontWeight: FontWeight.w600,
  //                     color: titleColor,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //           SizedBox(
  //             width: boxWidth,
  //             height: middleHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: AppColor.colorwhite,
  //                 border: Border(
  //                   left:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Row(
  //                 children: [
  //                   Expanded(
  //                     child: Align(
  //                       alignment: Alignment.center,
  //                       child: Text(
  //                         mTime,
  //                         style: GoogleFonts.anekTamil(
  //                           fontSize: timeFont,
  //                           fontWeight: FontWeight.w500,
  //                           color: AppColor.colortextcolor,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   Container(
  //                     width: innerBoxWidth,
  //                     height: double.infinity,
  //                     decoration: BoxDecoration(
  //                       color: AppColor.colorwhite,
  //                       border: Border(
  //                         top: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                         bottom: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                         left: BorderSide(
  //                             width: 1, color: AppColor.colorbordercolor),
  //                       ),
  //                       borderRadius: const BorderRadius.horizontal(
  //                         left: Radius.circular(200),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           SizedBox(
  //             width: boxWidth,
  //             height: bottomHeight,
  //             child: Container(
  //               decoration: BoxDecoration(
  //                 color: AppColor.colorwhite,
  //                 borderRadius: BorderRadius.only(
  //                     bottomLeft: Radius.circular(5),
  //                     bottomRight: Radius.circular(5)),
  //                 border: Border(
  //                   left:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   bottom:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                   right:
  //                       BorderSide(width: 1, color: AppColor.colorbordercolor),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: Text(
  //                   eTime,
  //                   style: GoogleFonts.anekTamil(
  //                     fontSize: timeFont,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.colortextcolor,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // formatbadneramlayout(
  //     String title, String mTime, Color titleColor, Color color) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(5),
  //       ),
  //     ),
  //     child: Column(
  //       // crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Container(
  //           decoration: BoxDecoration(
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(4),
  //               topRight: Radius.circular(4),
  //             ),
  //             color: color,
  //           ),
  //           child: Center(
  //               child: Padding(
  //             padding: const EdgeInsets.symmetric(vertical: 5),
  //             child: Text(title,
  //                 style: GoogleFonts.anekTamil(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: titleColor,
  //                 )),
  //           )),
  //         ),
  //         SizedBox(height: 5),
  //         Column(
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Text(mTime.split("-")[0],
  //                 textAlign: TextAlign.center,
  //                 style: GoogleFonts.anekTamil(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: AppColor.colortextcolor,
  //                 )),
  //             Text("-",
  //                 textAlign: TextAlign.center,
  //                 style: GoogleFonts.anekTamil(
  //                   fontSize: 10,
  //                   fontWeight: FontWeight.w300,
  //                   color: AppColor.colortextcolor,
  //                 )),
  //             mTime.split("-")[1] != ""
  //                 ? Text(mTime.split("-")[1],
  //                     textAlign: TextAlign.center,
  //                     style: GoogleFonts.anekTamil(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w500,
  //                       color: AppColor.colortextcolor,
  //                     ))
  //                 : SizedBox(),
  //           ],
  //         ),
  //         // SizedBox(height: 5),
  //       ],
  //     ),
  //   );
  // }

  // formatsunmoonNeram(
  //   String title,
  //   String mTime,
  //   String eTime,
  //   String image1,
  //   String image2,
  // ) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: AppColor.colorwhite,
  //       border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(5),
  //       ),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Container(
  //           // height: 40,
  //           padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
  //           decoration: BoxDecoration(
  //             color: AppColor.calenderprimay,
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(4),
  //               topRight: Radius.circular(4),
  //             ),
  //             // color: AppColor.colorwhite,
  //           ),
  //           child: Center(
  //             child: Text(
  //               textAlign: TextAlign.center,
  //               title,
  //               style: GoogleFonts.anekTamil(
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w600,
  //                 color: AppColor.colorwhite,
  //               ),
  //             ),
  //           ),
  //         ),
  //         // SizedBox(height: 10),
  //         Container(
  //           // height: 40,
  //           padding: EdgeInsets.symmetric(vertical: 2),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //             children: [
  //               Container(
  //                   padding: EdgeInsets.all(1),
  //                   decoration: BoxDecoration(
  //                     shape: BoxShape.circle,
  //                     border: Border.all(
  //                         color: AppColor.colorbordercolor, width: 1),
  //                   ),
  //                   child: Image.asset(image1, height: 25, width: 25)),
  //               Text(
  //                 "${mTime}",
  //                 style: GoogleFonts.anekTamil(
  //                     fontSize: 14,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.colortextcolor),
  //               ),
  //             ],
  //           ),
  //         ),
  //         Row(
  //           children: List.generate(
  //               150 ~/ 1.5,
  //               (index) => Expanded(
  //                     child: Container(
  //                       color: index % 2 == 0
  //                           ? Colors.transparent
  //                           : Color(0xFFD1D1D1),
  //                       height: 1,
  //                     ),
  //                   )),
  //         ),
  //         Container(
  //           padding: EdgeInsets.symmetric(vertical: 2),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //             children: [
  //               Container(
  //                   padding: EdgeInsets.all(1),
  //                   decoration: BoxDecoration(
  //                     shape: BoxShape.circle,
  //                     border: Border.all(
  //                         color: AppColor.colorbordercolor, width: 1),
  //                   ),
  //                   child: Image.asset(image2, height: 25, width: 25)),
  //               Text(
  //                 "${eTime}",
  //                 style: GoogleFonts.anekTamil(
  //                     fontSize: 14,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.colortextcolor),
  //               ),
  //             ],
  //           ),
  //         ),
  //         // SizedBox(height: 10),
  //       ],
  //     ),
  //   );
  // }

  // formatNeramlayout(
  //     String title, String mTime, String eTime, Color titleColor, Color color) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: AppColor.colorwhite,
  //       border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(5),
  //       ),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Container(
  //           height: 40,
  //           decoration: BoxDecoration(
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(4),
  //               topRight: Radius.circular(4),
  //             ),
  //             color: color,
  //           ),
  //           child: Center(
  //               child: Text(
  //             textAlign: TextAlign.center,
  //             title,
  //             style: GoogleFonts.anekTamil(
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600,
  //               color: titleColor,
  //             ),
  //           )),
  //         ),
  //         // SizedBox(height: 10),
  //         Container(
  //           // height: 40,
  //           padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),

  //           // padding: EdgeInsets.only(left: 20),
  //           child: Center(
  //             child: Text(
  //               "${mTime}",
  //               style: GoogleFonts.anekTamil(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: AppColor.colortextcolor),
  //             ),
  //           ),
  //         ),
  //         Row(
  //           children: List.generate(
  //               150 ~/ 1.5,
  //               (index) => Expanded(
  //                     child: Container(
  //                       color: index % 2 == 0
  //                           ? Colors.transparent
  //                           : Color(0xFFD1D1D1),
  //                       height: 1,
  //                     ),
  //                   )),
  //         ),
  //         // const Divider(height: 10),
  //         Container(
  //           padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
  //           child: Center(
  //             child: Text(
  //               "${eTime}",
  //               style: GoogleFonts.anekTamil(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: AppColor.colortextcolor),
  //             ),
  //           ),
  //         ),
  //         // SizedBox(height: 10),
  //       ],
  //     ),
  //   );
  // }

  // loadContainer4() {
  //   return Container(
  //     margin: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
  //     child: Column(
  //       children: [
  //         Container(
  //           decoration: BoxDecoration(
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(9),
  //               topRight: Radius.circular(9),
  //             ),
  //             color: AppColor.calenderprimay,
  //           ),
  //           child: Center(
  //               child: Padding(
  //             padding: const EdgeInsets.symmetric(vertical: 5),
  //             child: Column(
  //               children: [
  //                 Text(
  //                   "மேலும் தகவல்கள்",
  //                   style: AppStyle.txtFieldHeader
  //                       .copyWith(color: AppColor.colorwhite),
  //                 ),
  //               ],
  //             ),
  //           )),
  //         ),
  //         Container(
  //           // padding: const EdgeInsets.all(8),
  //           decoration: BoxDecoration(
  //             border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //             // color: const Color(0xFFFFEC9E),
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(5),
  //           ),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 12),
  //               Row(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Expanded(
  //                     child: Container(
  //                         height: 50,
  //                         padding: EdgeInsets.symmetric(vertical: 3),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.center,
  //                           children: [
  //                             appText(
  //                               text: "சூலம் - ",
  //                               style: GoogleFonts.anekTamil(
  //                                   color: Color(0xFFC55255),
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w600),
  //                             ),
  //                             // SizedBox(height: 5),
  //                             appText(
  //                               text: dailyInfo!.sulam,
  //                               style: GoogleFonts.anekTamil(
  //                                   color: AppColor.colortextcolor,
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w400),
  //                             )
  //                           ],
  //                         )),
  //                   ),
  //                   Expanded(
  //                     child: Container(
  //                         height: 50,
  //                         padding: EdgeInsets.symmetric(vertical: 3),
  //                         decoration: const BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.center,
  //                           children: [
  //                             appText(
  //                               text: "பரிகாரம் - ",
  //                               style: GoogleFonts.anekTamil(
  //                                   color: Color(0xFFC55255),
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w600),
  //                             ),
  //                             // SizedBox(height: 5),
  //                             appText(
  //                               text: dailyInfo!.parikaram,
  //                               style: GoogleFonts.anekTamil(
  //                                   color: AppColor.colortextcolor,
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w400),
  //                             )
  //                           ],
  //                         )),
  //                   ),
  //                 ],
  //               ),
  //               dashBoardDivider(),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                       child: Container(
  //                     padding: EdgeInsets.symmetric(vertical: 3),
  //                     height: 50,
  //                     child: formatDayNathachathirambox(
  //                         'assets/panjangam/star.png',
  //                         'சூரியோதயம்',
  //                         dailyInfo!.sunrise.toString()),
  //                   )),
  //                   // const Divider(height: 25),
  //                   Expanded(
  //                       child: Container(
  //                           padding: EdgeInsets.symmetric(vertical: 3),
  //                           height: 50,
  //                           decoration: const BoxDecoration(
  //                             border: Border(
  //                               left: BorderSide(
  //                                   color: AppColor.colorbordercolor, width: 1),
  //                             ),
  //                           ),
  //                           child: formatDayNathachathirambox(
  //                               'assets/panjangam/thithi.png',
  //                               'கரணன்',
  //                               dailyInfo!.karanan!.toString()))),
  //                 ],
  //               ),
  //               dashBoardDivider(),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                       child: Container(
  //                           height: 115,
  //                           child: formatDayNathachathirambox(
  //                               'assets/panjangam/thithi.png',
  //                               'திதி',
  //                               offlinePanchangam!.info!.tithi.toString()))),
  //                   Expanded(
  //                       child: Container(
  //                     height: 115,
  //                     decoration: const BoxDecoration(
  //                       border: Border(
  //                         left: BorderSide(
  //                             color: AppColor.colorbordercolor, width: 1),
  //                       ),
  //                     ),
  //                     child: formatDayNathachathirambox(
  //                         'assets/panjangam/star.png',
  //                         'நட்சத்திரம்',
  //                         dailyInfo!.starDetails.toString()),
  //                   )),
  //                 ],
  //               ),
  //               dashBoardDivider(),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                       child: Container(
  //                           height: 115,
  //                           child: formatDayNathachathirambox(
  //                               'assets/panjangam/santhirahtamam.png',
  //                               'நாமயோகம்',
  //                               dailyInfo!.namyogam.toString()))),
  //                   Expanded(
  //                     child: Container(
  //                         height: 115,
  //                         decoration: const BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatDayNathachathirambox(
  //                             'assets/panjangam/santhirahtamam.png',
  //                             'கரணம்',
  //                             dailyInfo!.karanamDetails.toString())),
  //                   ),
  //                 ],
  //               ),
  //               dashBoardDivider(),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                       child: Container(
  //                           height: 115,
  //                           child: formatDayNathachathirambox(
  //                               'assets/panjangam/santhirahtamam.png',
  //                               'அமிர்தாதி யோகம்',
  //                               dailyInfo!.amirthathiyogam.toString()))),
  //                   Expanded(
  //                       child: Container(
  //                     height: 115,
  //                     decoration: const BoxDecoration(
  //                       border: Border(
  //                         left: BorderSide(
  //                             color: AppColor.colorbordercolor, width: 1),
  //                       ),
  //                     ),
  //                     child: formatDayNathachathirambox(
  //                         'assets/panjangam/santhirahtamam.png',
  //                         'நேத்திரம்',
  //                         dailyInfo!.nethiram.toString()),
  //                   ))
  //                 ],
  //               ),
  //               dashBoardDivider(),
  //               Container(
  //                   padding: EdgeInsets.symmetric(vertical: 5.0),
  //                   child: Center(
  //                       child: formatDayNathachathirambox(
  //                           'assets/panjangam/santhirahtamam.png',
  //                           'ஜீவன்',
  //                           dailyInfo!.jeevan.toString()))),
  //               const SizedBox(width: 12),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // formatDayNathachathirambox(String image, String title, String message) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.start,
  //       crossAxisAlignment: CrossAxisAlignment.center,
  //       children: [
  //         appText(
  //           text: title,
  //           style: GoogleFonts.anekTamil(
  //               color: Color(0xFFC55255),
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600),
  //         ),
  //         SizedBox(height: 3),
  //         Text(
  //           message.toString(),
  //           overflow: TextOverflow.ellipsis,
  //           textAlign: TextAlign.center,
  //           maxLines: 5,
  //           style: GoogleFonts.anekTamil(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w400,
  //             color: AppColor.colortextcolor,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // dashBoardDivider() {
  //   return Row(
  //     children: List.generate(
  //         150 ~/ 2,
  //         (index) => Expanded(
  //               child: Container(
  //                 color: index % 2 == 0
  //                     ? Colors.transparent
  //                     : AppColor.colorbordercolor,
  //                 height: 1,
  //               ),
  //             )),
  //   );
  // }

  // loadContainer5() {
  //   return (offlienChandrastamamRasi != null)
  //       ? Container(
  //           margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(10),
  //             border: Border.all(color: AppColor.colorBlack, width: 1),
  //           ),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   children: [
  //                     Container(
  //                       decoration: const BoxDecoration(
  //                         borderRadius: BorderRadius.only(
  //                           topLeft: Radius.circular(10),
  //                           topRight: Radius.circular(10),
  //                         ),
  //                         color: AppColor.headerBar,
  //                       ),
  //                       child: Center(
  //                           child: Padding(
  //                         padding: const EdgeInsets.symmetric(vertical: 10),
  //                         child: Column(
  //                           children: [
  //                             Text(
  //                               "சந்திராஷ்டமம் ராசி",
  //                               style: AppStyle.txtFieldHeader
  //                                   .copyWith(color: AppColor.colorBlack),
  //                             ),
  //                           ],
  //                         ),
  //                       )),
  //                     ),
  //                     IntrinsicHeight(
  //                       child: Row(
  //                         crossAxisAlignment: CrossAxisAlignment.center,
  //                         mainAxisAlignment: MainAxisAlignment.center,
  //                         children: [
  //                           Expanded(
  //                             flex: 3,
  //                             child: Padding(
  //                               padding:
  //                                   const EdgeInsets.symmetric(vertical: 10),
  //                               child: Text(
  //                                 textAlign: TextAlign.center,
  //                                 offlienChandrastamamRasi!.rashiName
  //                                     .toString(),
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: AppColor.prPurple),
  //                               ),
  //                             ),
  //                           ),
  //                           Container(width: 1, color: AppColor.grey10),
  //                           Expanded(
  //                             flex: 4,
  //                             child: Column(
  //                               crossAxisAlignment: CrossAxisAlignment.center,
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 const SizedBox(
  //                                   height: 10,
  //                                 ),
  //                                 Padding(
  //                                   padding: const EdgeInsets.all(5),
  //                                   child: Text(
  //                                       "${offlienChandrastamamRasi!.startDate},${offlienChandrastamamRasi!.startTime}",
  //                                       style: AppStyle.txtFieldValue),
  //                                 ),
  //                                 const Divider(),
  //                                 Padding(
  //                                   padding: const EdgeInsets.all(5),
  //                                   child: Text(
  //                                       "${offlienChandrastamamRasi!.endDate},${offlienChandrastamamRasi!.endTime}",
  //                                       style: AppStyle.txtFieldValue),
  //                                 ),
  //                                 const SizedBox(
  //                                   height: 10,
  //                                 ),
  //                               ],
  //                             ),
  //                           )
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         )
  //       : Container();
  // }

  // loadContainer6() {
  //   return (offlineChandrastamamList.isNotEmpty)
  //       ? Container(
  //           margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //           decoration: BoxDecoration(
  //               borderRadius: BorderRadius.circular(10),
  //               border: Border.all(width: 1, color: AppColor.colorbordercolor)),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   children: [
  //                     Container(
  //                       decoration: const BoxDecoration(
  //                         borderRadius: BorderRadius.only(
  //                           topLeft: Radius.circular(10),
  //                           topRight: Radius.circular(10),
  //                         ),
  //                         color: AppColor.calenderprimay,
  //                       ),
  //                       child: Center(
  //                           child: Padding(
  //                         padding: const EdgeInsets.symmetric(vertical: 5.0),
  //                         child: Column(
  //                           children: [
  //                             Text(
  //                               "சந்திராஷ்டமம்",
  //                               style: GoogleFonts.anekTamil(
  //                                   fontWeight: FontWeight.w600,
  //                                   color: AppColor.colorWhite),
  //                             ),
  //                           ],
  //                         ),
  //                       )),
  //                     ),
  //                     Padding(
  //                       padding: const EdgeInsets.all(5.0),
  //                       child: Container(
  //                         child: Text(
  //                           textAlign: TextAlign.center,
  //                           offlineChandrastamamList[0]
  //                               .details
  //                               .toString()
  //                               .replaceAll(RegExp(r','), '')
  //                               .trim(),
  //                           style: GoogleFonts.anekTamil(
  //                               fontWeight: FontWeight.w400,
  //                               fontSize: 14,
  //                               color: AppColor.colortextcolor),
  //                         ),
  //                       ),
  //                     )
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         )
  //       : Container();
  // }

  // loadContainer8() {
  //   return Container(
  //     margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //     decoration: BoxDecoration(
  //       border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(10),
  //       ),
  //     ),
  //     child: Column(
  //       children: [
  //         Container(
  //           decoration: BoxDecoration(
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(9),
  //               topRight: Radius.circular(9),
  //             ),
  //             color: AppColor.calenderprimay,
  //           ),
  //           child: Center(
  //               child: Padding(
  //             padding: const EdgeInsets.symmetric(vertical: 5),
  //             child: Column(
  //               children: [
  //                 Text(
  //                   "இன்றைய ராசிபலன்",
  //                   style: AppStyle.txtFieldHeader
  //                       .copyWith(color: AppColor.colorwhite),
  //                 ),
  //               ],
  //             ),
  //           )),
  //         ),
  //         Column(
  //           children: [
  //             Row(
  //               children: [
  //                 Expanded(child: formatRasiPalanview(offlineRasiDailyList[0])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatRasiPalanview(offlineRasiDailyList[1]))),
  //               ],
  //             ),
  //             dashBoardDivider(),
  //             // Divider(height: 5),
  //             Row(
  //               children: [
  //                 Expanded(child: formatRasiPalanview(offlineRasiDailyList[2])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatRasiPalanview(offlineRasiDailyList[3]))),
  //               ],
  //             ),
  //             dashBoardDivider(),
  //             Row(
  //               children: [
  //                 Expanded(child: formatRasiPalanview(offlineRasiDailyList[4])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatRasiPalanview(offlineRasiDailyList[5]))),
  //               ],
  //             ),
  //             dashBoardDivider(),
  //             Row(
  //               children: [
  //                 Expanded(child: formatRasiPalanview(offlineRasiDailyList[6])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatRasiPalanview(offlineRasiDailyList[7]))),
  //               ],
  //             ),
  //             dashBoardDivider(),
  //             Row(
  //               children: [
  //                 Expanded(child: formatRasiPalanview(offlineRasiDailyList[8])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child: formatRasiPalanview(offlineRasiDailyList[9]))),
  //               ],
  //             ),
  //             dashBoardDivider(),
  //             Row(
  //               children: [
  //                 Expanded(
  //                     child: formatRasiPalanview(offlineRasiDailyList[10])),
  //                 Expanded(
  //                     child: Container(
  //                         decoration: BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(
  //                                 color: AppColor.colorbordercolor, width: 1),
  //                           ),
  //                         ),
  //                         child:
  //                             formatRasiPalanview(offlineRasiDailyList[11]))),
  //               ],
  //             ),
  //           ],
  //         )
  //       ],
  //     ),
  //   );
  // }

  formatRasiPalanview(RasiDailyData item) {
    return Container(
      padding: EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image.asset(rasiImages[index], width: 25, height: 25),
          SizedBox(width: 5),
          Expanded(
            flex: 5,
            child: Text(
              item.name.toString(),
              style: GoogleFonts.anekTamil(
                fontSize: 12,
                color: AppColor.colortextcolor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(flex: 1, child: Text("-")),
          Expanded(
            flex: 5,
            child: Text(
              item.info.toString(),
              style: GoogleFonts.anekTamil(
                color: AppColor.colortextcolor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  loadContainer9() {
    return (dailyInfo!.subDays != "")
        ? Container(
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
                appText(
                  text: dailyInfo!.subDays,
                  textAlign: TextAlign.center,
                  style: AppStyle.txtFieldHeader.copyWith(fontSize: 12),
                ),
              ],
            ),
          )
        : Container();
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

  // loadContainer2() {
  //   return Column(
  //     children: [
  //       Container(
  //         padding: EdgeInsets.all(10),
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(8),
  //           color: AppColor.colorwhitegreen,
  //           // gradient: LinearGradient(
  //           //   colors: [
  //           //     Color(0xFFFFA585),
  //           //     Color(0xFFFFEDA0),
  //           //   ],
  //           //   begin: Alignment.topLeft,
  //           //   end: Alignment.bottomRight,
  //           // ),
  //         ),
  //         alignment: Alignment.center,
  //         child: Row(
  //           spacing: 10,
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             if (dailyInfo!.mainDays != "-") ...[
  //               Expanded(
  //                 child: Text(
  //                   dailyInfo!.mainDays.toString(),
  //                   style: AppStyle.textAppStyle.copyWith(
  //                       color: AppColor.colorsecondPrimary,
  //                       fontSize: 13,
  //                       fontWeight: FontWeight.bold),
  //                   textAlign: TextAlign.center,
  //                 ),
  //               ),
  //             ],
  //             if (offlinePanchangamInfo!.thithiimages
  //                 .toString()
  //                 .isNotEmpty) ...[
  //               formatDayType(
  //                   offlinePanchangamInfo!.thithiimages.toString(), muhurtham),
  //             ],
  //           ],
  //         ),
  //       ),
  //       Container(
  //         padding: EdgeInsets.all(10),
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(8),
  //           color: AppColor.colorwhitegreen,
  //           // gradient: LinearGradient(
  //           //   colors: [
  //           //     Color(0xFFFFA585),
  //           //     Color(0xFFFFEDA0),
  //           //   ],
  //           //   begin: Alignment.topLeft,
  //           //   end: Alignment.bottomRight,
  //           // ),
  //         ),
  //         alignment: Alignment.center,
  //         child: Column(
  //           children: [
  //             if (dailyInfo!.dayDetails.toString() != "") ...[
  //               appText(
  //                   text: dailyInfo!.dayDetails,
  //                   style: AppStyle.txtFieldHeader.copyWith(
  //                       fontSize: 13, color: AppColor.colorsecondPrimary),
  //                   textAlign: TextAlign.center)
  //             ],
  //             if (dailyInfo!.subDays != "") ...[
  //               Divider(
  //                 height: 16,
  //                 color: AppColor.colorWhite,
  //                 thickness: 1,
  //               ),
  //               appText(
  //                   text: dailyInfo!.subDays,
  //                   textAlign: TextAlign.center,
  //                   style: AppStyle.txtFieldHeader.copyWith(
  //                       fontSize: 12, color: AppColor.colorsecondPrimary)),
  //             ]
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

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

  // loadContainer3() {
  //   return Column(
  //     children: [
  //       Container(
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //         child: Row(
  //           children: [
  //             Expanded(
  //                 child: formatNerams(
  //                     "நல்ல நேரம்",
  //                     "காலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.nneramMrg),
  //                     "மாலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.nneramEve),
  //                     AppColor.colorWhite,
  //                     Color(0xFF05783B))),
  //             SizedBox(width: 10),
  //             Expanded(
  //                 child: formatNerams(
  //                     "கௌரி நல்ல நேரம்",
  //                     "காலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.gneramMrg),
  //                     "மாலை: " +
  //                         formatNeramTime(offlinePanchangamInfo!.gneramEve),
  //                     AppColor.colorWhite,
  //                     Color(0xFF05783B)))
  //           ],
  //         ),
  //       ),
  //       Container(
  //         margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //         child: Row(
  //           children: [
  //             Expanded(
  //                 child: formatNerams1("இராகு", inaspiciousDay!.ragu.toString(),
  //                     AppColor.colorWhite, Color(0xFF515839))),
  //             SizedBox(width: 5),
  //             Expanded(
  //                 child: formatNerams1(
  //                     "குளிகை",
  //                     inaspiciousDay!.kuligai.toString(),
  //                     AppColor.colorWhite,
  //                     Color(0xFFFFB607))),
  //             SizedBox(width: 5),
  //             Expanded(
  //                 child: formatNerams1(
  //                     "எமகண்டம்",
  //                     inaspiciousDay!.yama.toString(),
  //                     AppColor.colorWhite,
  //                     Color(0xFFFF4300)))
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // loadContainer4() {
  //   return Container(
  //     margin: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
  //     child: Column(
  //       children: [
  //         Container(
  //           margin: const EdgeInsets.only(bottom: 10),
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(5),
  //             border: Border.all(color: AppColor.colorBlack, width: 1),
  //           ),
  //           child: Column(
  //             children: [
  //               Row(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Expanded(
  //                     child: Container(
  //                         padding: EdgeInsets.all(12),
  //                         decoration: const BoxDecoration(
  //                             border: Border(
  //                                 right:
  //                                     BorderSide(color: AppColor.colorGray))),
  //                         child: Column(
  //                           children: [
  //                             appText(
  //                                 text: "சூரியோதயம்",
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: Color(0xFFFF3B53))),
  //                             SizedBox(height: 5),
  //                             appText(
  //                               text: dailyInfo!.sunrise + " AM",
  //                               style: AppStyle.txtFieldValue,
  //                             )
  //                           ],
  //                         )),
  //                   ),
  //                   Expanded(
  //                     child: Container(
  //                       padding: EdgeInsets.all(12),
  //                       decoration: const BoxDecoration(
  //                           border: Border(
  //                               left: BorderSide(color: Colors.transparent))),
  //                       child: Column(
  //                         children: [
  //                           appText(
  //                               text: "கரணன்",
  //                               style: AppStyle.txtFieldHeader
  //                                   .copyWith(color: Color(0xFFFF3B53))),
  //                           SizedBox(height: 5),
  //                           appText(
  //                             text: dailyInfo!.karanan.replaceAll("-", " - "),
  //                             style: AppStyle.txtFieldValue,
  //                           )
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               //Second Row
  //               Container(height: 1, color: Colors.grey),
  //               Row(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Expanded(
  //                     child: Container(
  //                         padding: EdgeInsets.all(12),
  //                         decoration: const BoxDecoration(
  //                             border: Border(
  //                                 right:
  //                                     BorderSide(color: AppColor.colorGray))),
  //                         child: Column(
  //                           children: [
  //                             appText(
  //                                 text: "சூலம்",
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: Color(0xFFFF3B53))),
  //                             SizedBox(height: 5),
  //                             appText(
  //                               text: dailyInfo!.sulam,
  //                               style: AppStyle.txtFieldValue,
  //                             )
  //                           ],
  //                         )),
  //                   ),
  //                   Expanded(
  //                     child: Container(
  //                         padding: EdgeInsets.all(12),
  //                         decoration: const BoxDecoration(
  //                           border: Border(
  //                             left: BorderSide(color: Colors.transparent),
  //                           ),
  //                         ),
  //                         child: Column(
  //                           children: [
  //                             appText(
  //                                 text: "பரிகாரம்",
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: Color(0xFFFF3B53))),
  //                             SizedBox(height: 5),
  //                             appText(
  //                               text: dailyInfo!.parikaram,
  //                               style: AppStyle.txtFieldValue,
  //                             )
  //                           ],
  //                         )),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //         Container(
  //           padding: const EdgeInsets.all(8),
  //           decoration: BoxDecoration(
  //             border: Border.all(color: AppColor.colorBlack, width: 1),
  //             // color: const Color(0xFFFFEC9E),
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(5),
  //           ),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 12),
  //               formatDayNathachathiramThithi('assets/panjangam/star.png',
  //                   'நட்சத்திரம்', dailyInfo!.starDetails.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi('assets/panjangam/thithi.png',
  //                   'திதி', offlinePanchangam!.info!.tithi.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi(
  //                   'assets/panjangam/santhirahtamam.png',
  //                   'நாமயோகம்',
  //                   dailyInfo!.namyogam.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi(
  //                   'assets/panjangam/santhirahtamam.png',
  //                   'அமிர்தாதி யோகம்',
  //                   dailyInfo!.amirthathiyogam.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi(
  //                   'assets/panjangam/santhirahtamam.png',
  //                   'கரணம்',
  //                   dailyInfo!.karanamDetails.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi(
  //                   'assets/panjangam/santhirahtamam.png',
  //                   'நேத்திரம்',
  //                   dailyInfo!.nethiram.toString()),
  //               const Divider(height: 25),
  //               formatDayNathachathiramThithi(
  //                   'assets/panjangam/santhirahtamam.png',
  //                   'ஜீவன்',
  //                   dailyInfo!.jeevan.toString()),
  //               const SizedBox(width: 12),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // loadContainer5() {
  //   return (offlienChandrastamamRasi != null)
  //       ? Container(
  //           margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(10),
  //             border: Border.all(color: AppColor.colorBlack, width: 1),
  //           ),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   children: [
  //                     Container(
  //                       decoration: const BoxDecoration(
  //                         borderRadius: BorderRadius.only(
  //                           topLeft: Radius.circular(10),
  //                           topRight: Radius.circular(10),
  //                         ),
  //                         color: AppColor.headerBar,
  //                       ),
  //                       child: Center(
  //                           child: Padding(
  //                         padding: const EdgeInsets.symmetric(vertical: 10),
  //                         child: Column(
  //                           children: [
  //                             Text(
  //                               "சந்திராஷ்டமம் ராசி",
  //                               style: AppStyle.txtFieldHeader
  //                                   .copyWith(color: AppColor.colorBlack),
  //                             ),
  //                           ],
  //                         ),
  //                       )),
  //                     ),
  //                     IntrinsicHeight(
  //                       child: Row(
  //                         crossAxisAlignment: CrossAxisAlignment.center,
  //                         mainAxisAlignment: MainAxisAlignment.center,
  //                         children: [
  //                           Expanded(
  //                             flex: 3,
  //                             child: Padding(
  //                               padding:
  //                                   const EdgeInsets.symmetric(vertical: 10),
  //                               child: Text(
  //                                 textAlign: TextAlign.center,
  //                                 offlienChandrastamamRasi!.rashiName
  //                                     .toString(),
  //                                 style: AppStyle.txtFieldHeader
  //                                     .copyWith(color: AppColor.prPurple),
  //                               ),
  //                             ),
  //                           ),
  //                           Container(width: 1, color: AppColor.grey10),
  //                           Expanded(
  //                             flex: 4,
  //                             child: Column(
  //                               crossAxisAlignment: CrossAxisAlignment.center,
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 const SizedBox(
  //                                   height: 10,
  //                                 ),
  //                                 Padding(
  //                                   padding: const EdgeInsets.all(5),
  //                                   child: Text(
  //                                       "${offlienChandrastamamRasi!.startDate},${offlienChandrastamamRasi!.startTime}",
  //                                       style: AppStyle.txtFieldValue),
  //                                 ),
  //                                 const Divider(),
  //                                 Padding(
  //                                   padding: const EdgeInsets.all(5),
  //                                   child: Text(
  //                                       "${offlienChandrastamamRasi!.endDate},${offlienChandrastamamRasi!.endTime}",
  //                                       style: AppStyle.txtFieldValue),
  //                                 ),
  //                                 const SizedBox(
  //                                   height: 10,
  //                                 ),
  //                               ],
  //                             ),
  //                           )
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         )
  //       : Container();
  // }

  // loadContainer6() {
  //   return (offlineChandrastamamList.isNotEmpty)
  //       ? Container(
  //           margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //           decoration: BoxDecoration(
  //               borderRadius: BorderRadius.circular(10),
  //               border: Border.all(color: AppColor.colorBlack, width: 1)),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   children: [
  //                     Container(
  //                       decoration: const BoxDecoration(
  //                         borderRadius: BorderRadius.only(
  //                           topLeft: Radius.circular(10),
  //                           topRight: Radius.circular(10),
  //                         ),
  //                         color: Color(0xFF515839),
  //                       ),
  //                       child: Center(
  //                           child: Padding(
  //                         padding: const EdgeInsets.symmetric(vertical: 10),
  //                         child: Column(
  //                           children: [
  //                             Text(
  //                               "சந்திராஷ்டமம்",
  //                               style: AppStyle.txtFieldHeader
  //                                   .copyWith(color: AppColor.colorWhite),
  //                             ),
  //                           ],
  //                         ),
  //                       )),
  //                     ),
  //                     Container(
  //                       decoration: const BoxDecoration(
  //                         color: Color(0xFFFFE9D1),
  //                       ),
  //                       child: Center(
  //                           child: Padding(
  //                         padding: const EdgeInsets.symmetric(vertical: 10),
  //                         child: Column(
  //                           children: [
  //                             Text(
  //                               "நட்சத்திரம்",
  //                               style: AppStyle.txtFieldHeader
  //                                   .copyWith(color: AppColor.colorSecondary),
  //                             ),
  //                           ],
  //                         ),
  //                       )),
  //                     ),
  //                     ListView.separated(
  //                       physics: const NeverScrollableScrollPhysics(),
  //                       shrinkWrap: true,
  //                       itemCount: offlineChandrastamamList.length,
  //                       separatorBuilder: (context, index) {
  //                         return Container(height: 1, color: AppColor.grey10);
  //                       },
  //                       itemBuilder: (context, index) {
  //                         return Row(
  //                           crossAxisAlignment: CrossAxisAlignment.center,
  //                           mainAxisAlignment: MainAxisAlignment.center,
  //                           children: [
  //                             Expanded(
  //                               child: Padding(
  //                                 padding: const EdgeInsets.all(15),
  //                                 child: Text(
  //                                   textAlign: TextAlign.center,
  //                                   offlineChandrastamamList[index]
  //                                       .details
  //                                       .toString()
  //                                       .replaceAll(RegExp(r','), '')
  //                                       .trim(),
  //                                   style: AppStyle.txtFieldValue,
  //                                 ),
  //                               ),
  //                             )
  //                           ],
  //                         );
  //                       },
  //                     )
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         )
  //       : Container();
  // }

  // loadContainer8() {
  //   return Container(
  //     margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //     decoration: BoxDecoration(
  //       border: Border.all(color: AppColor.colorBlack, width: 1),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(10),
  //       ),
  //     ),
  //     child: Column(
  //       children: [
  //         Container(
  //           decoration: BoxDecoration(
  //             borderRadius: const BorderRadius.only(
  //               topLeft: Radius.circular(9),
  //               topRight: Radius.circular(9),
  //             ),
  //             color: AppColor.headerBar,
  //           ),
  //           child: Center(
  //               child: Padding(
  //             padding: const EdgeInsets.symmetric(vertical: 10),
  //             child: Column(
  //               children: [
  //                 Text(
  //                   "ராசி பலன்",
  //                   style: AppStyle.txtFieldHeader
  //                       .copyWith(color: AppColor.colorBlack),
  //                 ),
  //               ],
  //             ),
  //           )),
  //         ),
  //         Column(
  //           children: [
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[0]),
  //                 formatRasiPalan(offlineRasiDailyList[1]),
  //               ],
  //             ),
  //             Divider(height: 5),
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[2]),
  //                 formatRasiPalan(offlineRasiDailyList[3]),
  //               ],
  //             ),
  //             Divider(height: 5),
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[4]),
  //                 formatRasiPalan(offlineRasiDailyList[5]),
  //               ],
  //             ),
  //             Divider(height: 5),
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[6]),
  //                 formatRasiPalan(offlineRasiDailyList[7]),
  //               ],
  //             ),
  //             Divider(height: 5),
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[8]),
  //                 formatRasiPalan(offlineRasiDailyList[9]),
  //               ],
  //             ),
  //             Divider(height: 5),
  //             Row(
  //               children: [
  //                 formatRasiPalan(offlineRasiDailyList[10]),
  //                 formatRasiPalan(offlineRasiDailyList[11]),
  //               ],
  //             )
  //           ],
  //         )
  //       ],
  //     ),
  //   );
  // }

  // loadContainer9() {
  //   return (dailyInfo!.subDays != "")
  //       ? Container(
  //           width: double.maxFinite,
  //           margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
  //           decoration: const BoxDecoration(
  //             gradient: LinearGradient(
  //               colors: [
  //                 Color(0xFFB9D7E5),
  //                 Color(0xFFA7EFFD),
  //               ],
  //               begin: Alignment.topLeft,
  //               end: Alignment.bottomRight,
  //             ),
  //           ),
  //           padding: EdgeInsets.all(10),
  //           child: appText(
  //               text: dailyInfo!.subDays,
  //               textAlign: TextAlign.center,
  //               style: AppStyle.txtFieldHeader.copyWith(fontSize: 12)),
  //         )
  //       : Container();
  // }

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

  Future<void> loadOfflineFestivals(String month, String year) async {
    setState(() {
      _isMonthDataLoading = true;
    });
    print("$month, $year");
    print(
      'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
    );
    final String jsonString = await rootBundle.loadString(
      'assets/json/monthDataJson/month-data-${month.toLowerCase()}-${year}.json',
    );

    OfflineMonthModel jsonResponse = OfflineMonthModel.fromJson(
      json.decode(jsonString),
    );
    print("========== MONTHLY JSON TEST ==========");
    print("Month: $month");
    print("Year: $year");
    print("Festival count: ${jsonResponse.festivalInfo.length}");
    print("Viratham count: ${jsonResponse.viradhamDays.length}");
    print("Muhurtham count: ${jsonResponse.mughurtamInfo.length}");
    print("Government holidays: ${jsonResponse.govtHolidays.length}");
    print("Tamil festivals: ${jsonResponse.tamilFestivals.length}");
    print("Hindu festivals: ${jsonResponse.hinduFestivals.length}");
    print("=======================================");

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
      grouped = groupByDayName(listViradhamDays);
      print(grouped.length);
      _isMonthDataLoading = false;
    });

    // formatFilterData(dropdownvalue);
  }
}

/// ---------- Grouping logic ----------

class ViradhamGrouped {
  final String dayName;
  final List<String> dateno;
  final String tamilDay;
  final String year;
  final String month_name;
  String? imgName;
  final List<String> dates;
  final List<String> tamilDates;
  final List<String> timings;

  ViradhamGrouped({
    required this.dayName,
    required this.dateno,
    required this.tamilDay,
    required this.year,
    required this.month_name,
    this.imgName,
    required this.dates,
    required this.tamilDates,
    required this.timings,
  });
}

class _GroupTemp {
  final String dayName;
  final LinkedHashSet<String> dateno;
  final String tamilDay;
  final String year;
  final String month_name;
  String? imgName;
  final LinkedHashSet<String> dates;
  final LinkedHashSet<String> tamilDates;
  final List<String> timings;

  _GroupTemp({
    required this.dayName,
    required this.dateno,
    required this.tamilDay,
    required this.year,
    required this.month_name,
    this.imgName,
    required this.dates,
    required this.tamilDates,
    required this.timings,
  });
}

/// Group by day_name while preserving insertion order and removing duplicate dates
List<ViradhamGrouped> groupByDayName(List<ViradhamDay> items) {
  final Map<String, _GroupTemp> temp = <String, _GroupTemp>{};

  for (var item in items) {
    final key = (item.dayName ?? '').trim();
    if (key.isEmpty) continue;

    if (!temp.containsKey(key)) {
      temp[key] = _GroupTemp(
        dayName: key,
        dateno: LinkedHashSet<String>(),
        tamilDay: item.tamilDay ?? '',
        year: item.year,
        month_name: item.monthName,
        imgName: item.imgName,
        dates: LinkedHashSet<String>(),
        tamilDates: LinkedHashSet<String>(),
        timings: <String>[],
      );
    }

    final t = temp[key]!;

    // prefer first non-empty imgName
    if ((t.imgName == null || t.imgName!.isEmpty) &&
        (item.imgName != null && item.imgName!.isNotEmpty)) {
      t.imgName = item.imgName;
    }

    // dateno: "day_no tamil_day" e.g. "1 வியாழன்"
    if (item.dayNo != null) {
      t.dateno.add("${item.dayNo} ${item.tamilDay ?? ''}".trim());
    }

    final eng = (item.engText ?? '').trim();
    if (eng.isNotEmpty) t.dates.add(eng);

    final tamil = (item.tamilText ?? '').trim();
    if (tamil.isNotEmpty) t.tamilDates.add(tamil);
  }

  return temp.values
      .map(
        (e) => ViradhamGrouped(
          dayName: e.dayName,
          dateno: List<String>.from(e.dateno),
          tamilDay: e.tamilDay,
          year: e.year,
          month_name: e.month_name,
          imgName: e.imgName,
          dates: List<String>.from(e.dates),
          tamilDates: List<String>.from(e.tamilDates),
          timings: List<String>.from(e.timings),
        ),
      )
      .toList();
}
