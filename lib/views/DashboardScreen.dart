import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/controllers/get_benner_list_controller.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/views/MonthCalendarScreen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../core/res/AppImage.dart';
import '../core/utils/AppDateUtils.dart';
import '../core/utils/Constants.dart';
import '../core/utils/Support.dart';
import '../core/utils/WidgetCustomCalender.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/WidgetText.dart';
import '../models/ModelCalendar.dart';
import '../models/RasiTableModel.dart';
import 'Assets/AssetsApprovedListScreen.dart';
import 'InfoNotificationListScreen.dart';
import 'InfoNotificationScreen.dart';
import 'Kuduthal/gallery/GalleryTypesScreen.dart';
import 'Kuduthal/video/VideoTypesScreen.dart';
import 'lookit/Calender/FestivalHoliday.dart';
import 'Screen2025/ViradhamFestivalsScreen.dart';
import 'more/AnmekaThakavalScreen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  bool isShareLoading = false;
  bool _isDateLoading = true;
  String muhurtham = '';
  String selectedDate = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10);

  int selectedMonth = 0;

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
    loadMonth();
    _loadBannerAd();
  }

  Future<void> loadMonth() async {
    // Load the JSON file from assets
    loadOfflineDateWiseHomeInfo(date: selectedDate);
    loadResiDatum();
  }

  Future<void> loadResiDatum() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/2025YearJson/RasiHoroscope48.json',
    );

    final jsonData = json.decode(jsonString);
    RasiTableModel data = RasiTableModel.fromJson(jsonData);
    Constants.rasiDatum = data.resiData;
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
      dailyInfo = DailyInfo.fromJson(data['dailyInfo']);
      offlineSunmoon = SunmoonData.fromJson(data['sunmoon']);
      offlinePanchangamInfo = PanchangamInfoData.fromJson(
        data['panchangamInfo'],
      );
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

  @override
  void dispose() {
    super.dispose();
  }

  GetBennerListController getBannerListController = Get.put(
    GetBennerListController(),
  );
  var _currentIndex = 0;

  int selectedMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int selectedYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Image container
          SliverToBoxAdapter(
            child: Container(
              height: 260, // Set the height for the image container
              child: formatHeaderSlider(),
            ),
          ),

          // Date container (sticky)
          SliverPersistentHeader(
            pinned: true, // This keeps it at the top while scrolling
            delegate: _StickyHeaderDelegate(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColor.colorPrimary,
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
                            color: AppColor.colorWhite,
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
                                if (!_isDateLoading) ...[
                                  Text(
                                    '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                    textAlign: TextAlign.center,
                                    style: AppStyle.textAppStyle.copyWith(
                                      color: AppColor.colorWhite,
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
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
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
                            color: AppColor.colorWhite,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                  ],
                ),
              ),
              uniqueDate: selectedDate,
              uniqueMonth: (offlineHomedates == null)
                  ? ""
                  : offlineHomedates!.engMonth.toString(),
              uniqueDay: (offlineHomedates == null)
                  ? ""
                  : offlineHomedates!.tamilWeekDay.toString(),
            ),
          ),

          // Content container
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Container(child: loadDayView(context));
              },
              childCount: 1, // Set the number of items in the content
            ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     navigatePush(context, SabarimalaiEventsScreen());
      //   },
      //   tooltip: 'சபரிமலை நிகழ்வுகள்',
      //   child: ClipOval(
      //     child: Image.asset(
      //       "assets/images/png/iyyapan.png",
      //       height: 60,
      //       width: 60,
      //     ),
      //   ),
      //   backgroundColor: AppColor.colorPrimary,
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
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
                  Color(0xFF515839),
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

  loadDayView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 10),
        if (!_isDateLoading) ...[
          loadContainer1(),
          loadContainer2(),
          loadContainer3(),
          loadContainer4(),
          // loadContainer5(),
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
          // loadContainer9(),
          SizedBox(height: 25),
        ],
      ],
    );
  }

  captureShare({ScreenshotController? screenshotController}) {
    setState(() {
      isShareLoading = true;
    });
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

  Future<String?> showBottomSheetCalendar({required context}) async {
    String thisMonth = AppDateUtils.getCurrentTime(AppDateUtils.DatePattern18);
    for (int i = 0; i < Constants.calendarData.length; i++) {
      if (thisMonth == Constants.calendarData[i].monthName) {
        Constants.currentMonthIndex = i;
      }
    }
    final res = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.colorWhite,
      builder: (BuildContext context) {
        return loadCustomCalender(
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
                  Navigator.of(context).pop();
                });
              },
          onMonthChange:
              (
                BuildContext context,
                int month,
                String monthName,
                String year,
              ) {},
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }

  buildGridViewLayout(menus subMenu) {
    List listStartColors = [
      const Color(0xFFE0FF87),
      const Color(0xFF89F7FE),
      const Color(0xFFA18CD1),
      const Color(0xFFFF5959),
      const Color(0xFF85FFBD),
      const Color(0xFFECAF1B),
    ];
    List listEndColors = [
      const Color(0xFF8FB85B),
      const Color(0xFF66A6FF),
      const Color(0xFFFBC2EB),
      const Color(0xFFFFD175),
      const Color(0xFFFFFB7D),
      const Color(0xFFF7D88D),
    ];

    List listInnerColors = [
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
    ];
    return InkWell(
      onTap: () {
        navigatePush(context, InfoNotificationListScreen(type: subMenu.id));
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 50) / subMenu.len,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          gradient: LinearGradient(
            colors: [
              listStartColors[subMenu.color],
              listEndColors[subMenu.color],
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              offset: Offset(1.0, 1.0),
              blurRadius: 0.5,
              spreadRadius: 0.0,
            ),
          ],
        ),
        child: Row(
          spacing: 10,
          children: [
            Container(
              margin: EdgeInsets.all(5),
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: listInnerColors[subMenu.color],
              ),
              child: Container(
                padding: EdgeInsets.all(2),
                child: Image.asset(subMenu.icon),
              ),
            ),
            Text(
              subMenu.name,
              textAlign: TextAlign.center,
              style: AppStyle.txtFieldHeader.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  formatHeaderSlider() {
    return Column(
      children: [
        // Container(
        //   height: 130,
        //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        //   child: Stack(
        //     children: [
        //       Positioned(
        //         left: 0,
        //         bottom: 0,
        //         right: 0,
        //         top: 0,
        //         child: ClipRRect(
        //           borderRadius: BorderRadius.circular(10),
        //           child: CarouselSlider.builder(
        //             itemCount: Constants.offlineBannerList.length,
        //             itemBuilder:
        //                 (BuildContext context, int index, int realIndex) {
        //               return Container(
        //                 color: AppColor.colorGray.withOpacity(0.2),
        //                 width: MediaQuery.of(context).size.width,
        //                 child: Image.asset(
        //                   fit: BoxFit.fill,
        //                   width: double.infinity,
        //                   Constants.offlineBannerList[index],
        //                 ),
        //               );
        //             },
        //             options: CarouselOptions(
        //               aspectRatio: 3,
        //               viewportFraction: 1,
        //               autoPlay: true,
        //               scrollDirection: Axis.horizontal,
        //               scrollPhysics: const AlwaysScrollableScrollPhysics(),
        //               onPageChanged: (index, reason) {
        //                 _currentIndex = index;
        //                 setState(() {});
        //               },
        //             ),
        //           ),
        //         ),
        //       ),
        //       if (Constants.offlineBannerList.isNotEmpty)
        //         Positioned(
        //           left: 0,
        //           bottom: 0,
        //           right: 0,
        //           child: Center(
        //             child: DotsIndicator(
        //               decorator: const DotsDecorator(
        //                   activeColor: AppColor.colorWhite,
        //                   color: AppColor.colorPrimary),
        //               dotsCount: Constants.offlineBannerList.length,
        //               position: _currentIndex,
        //             ),
        //           ),
        //         ),
        //     ],
        //   ),
        // ),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    navigatePush(
                      context,
                      AssetsApprovedListScreen(category: 'specialfestive'),
                    );
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: const Center(
                      child: Icon(
                        size: 25,
                        Icons.newspaper_sharp,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    navigatePush(
                      context,
                      AssetsApprovedListScreen(category: 'specialtemples'),
                    );
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: const Center(
                      child: Icon(
                        size: 25,
                        Icons.temple_hindu,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    navigatePush(context, GalleryTypesScreen());
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: const Center(
                      child: Icon(
                        size: 28,
                        Icons.photo,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    navigatePush(context, VideoTypesScreen());
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: const Center(
                      child: Icon(
                        size: 38,
                        Icons.play_arrow_rounded,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              // InkWell(
              //   onTap: () {
              //     showBottomSheetMenu(mainContext: context);
              //   },
              //   child: Container(
              //     height: 45,
              //     width: 45,
              //     decoration: BoxDecoration(
              //         gradient: LinearGradient(
              //           colors: [
              //             const Color(0xFF85FFBD),
              //             const Color(0xFFFFFB7D),
              //           ],
              //         ),
              //         borderRadius: BorderRadius.circular(100)),
              //     child: Center(
              //       child: Image.asset("assets/images/img_home_astro.png",
              //           height: 24,
              //           width: 24,
              //           color: AppColor.colorPrimary),
              //     ),
              //   ),
              // ),
              // SizedBox(width: 5),
              // GestureDetector(
              //   onTap: () {
              //     navigatePush(
              //         context,
              //         InfoNotificationListScreen(
              //           type: 'Information',
              //         ));
              //   },
              //   child: Lottie.asset('assets/lottie/notification.json',
              //       width: 40, height: 40, repeat: true),
              // ),
              // GestureDetector(
              //   onTap: () {
              //     navigatePush(context, IyyapanMainScreen());
              //   },
              //   child: ClipOval(
              //     child: Image.asset(
              //       "assets/images/png/iyyapan.png",
              //       height: 45,
              //       width: 45,
              //     ),
              //   ),
              // ),
              SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    showBottomSheetCalendar(context: context).then((onValue) {
                      loadOfflineDateWiseHomeInfo(date: selectedDate);
                    });
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: const Center(
                      child: Icon(
                        Icons.calendar_month_outlined,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    _captureAndShareFullWidget();
                    // captureShare(
                    //     screenshotController: _screenShareController);
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    // decoration: BoxDecoration(
                    //     color: AppColor.colorPrimaryLight,
                    //     borderRadius: BorderRadius.circular(100)),
                    child: Center(
                      child: const Icon(
                        Icons.share,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(thickness: 1, color: Colors.grey),
        Container(
          margin: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 10),
          child: Column(
            spacing: 10,
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        navigatePush(context, MonthCalendarScreen());
                      },
                      child: formatTopButtons(
                        "மாதக்காட்டி",
                        "assets/images/more/img_menu1.png",
                        const Color(0xFF8FB85B),
                        const Color(0xFFE0FF87),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        var id =
                            "rasi" +
                            AppDateUtils.getCurrentTime(
                              AppDateUtils.DatePattern19,
                            );
                        // toast(id);
                        navigatePush(context, InfoNotificationScreen(id: id));
                      },
                      child: formatTopButtons(
                        "ராசி பலன்",
                        "assets/images/bottom_nat/img_rasi_palan.png",
                        const Color(0xFF85FFBD),
                        const Color(0xFFFFFB7D),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        navigatePush(
                          context,
                          FestivalHoliday(
                            object: Constants.listTab4[0].object.toString(),
                            name: Constants.listTab4[0].title,
                          ),
                        );
                      },
                      child: formatTopButtons(
                        "முகூர்த்தம்",
                        "assets/images/more/img_menu3.png",
                        const Color(0xFFFFF575),
                        const Color(0xFFFFF8B4),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        navigatePush(context, ViradhamFestivalsScreen());
                      },
                      child: formatTopButtons(
                        "விரதம்",
                        AppImage.img_button_list2,
                        const Color(0xFFFF5959),
                        const Color(0xFFFFD175),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        navigatePush(
                          context,
                          InfoNotificationListScreen(type: "இன்றைய சிறப்பு"),
                        );
                      },
                      child: formatTopButtons(
                        "இன்று",
                        "assets/images/bottom_nat/img_today_spl.png",
                        const Color(0xFF66A6FF),
                        const Color(0xFF89F7FE),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        navigatePush(context, AnmekaThakavalScreen());
                      },
                      child: formatTopButtons(
                        "அறிந்து கொள்வோம்",
                        "assets/images/more/img_menu14.png",
                        const Color(0xFFECAF1B),
                        const Color(0xFFF7D88D),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  formatTopButtons(buttonName, String icon, startColor, endColor) {
    return Container(
      height: 50,
      padding: EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: LinearGradient(colors: [startColor, endColor]),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            offset: Offset(1.0, 1.0),
            blurRadius: 0.5,
            spreadRadius: 0.0,
          ),
        ],
      ),
      child: Row(
        children: [
          if (icon != "")
            Container(
              margin: EdgeInsets.all(5),
              padding: EdgeInsets.all(5),
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0x80FFFFFF),
              ),
              child: Image.asset(icon, height: 30, width: 30),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 5.0),
              child: appText(
                text: buttonName,
                style: AppStyle.txtFieldHeader.copyWith(
                  fontSize: 13,
                  color: AppColor.colorLightBlack,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  final ScreenshotController screenshotController = ScreenshotController();

  Future<void> _captureAndShareFullWidget() async {
    final image = await screenshotController.captureFromWidget(
      screenShotContent(),
    );

    if (image != null) {
      final directory = await getTemporaryDirectory();
      final imagePath = await File(
        '${directory.path}/captured_widget.png',
      ).create();
      await imagePath.writeAsBytes(image);

      String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
      String baseURL =
          'http://play.google.com/store/apps/details?id=com.makkal.calendar';
      Share.shareXFiles(
        [XFile(imagePath.path, mimeType: 'image/png')],
        text: '$appName\n$baseURL',
        subject: 'மக்கள் நாட்காட்டி',
      );
    }

    // if (image != null) {
    //   String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
    //   String baseURL =
    //       'http://play.google.com/store/apps/details?id=com.makkal.calendar';
    //   await Share.shareXFiles([XFile(imagePath.path, mimeType: 'image/png')],
    //       text: '$appName\n$baseURL', subject: 'மக்கள் நாட்காட்டி');
    //
    //   await Share.shareXFiles(
    //     [
    //       XFile.fromData(image,
    //           mimeType: 'image/png', name: 'full_widget_screenshot.png',
    //           text: '$appName\n$baseURL', subject: 'மக்கள் நாட்காட்டி')
    //     ],
    //   );
    // }
  }

  Widget screenShotContent() {
    return Container(
      padding: EdgeInsets.all(10),
      color: AppColor.colorWhite,
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(AppImage.login, height: 40),
              Text(
                "மக்கள் நாட்காட்டி",
                style: AppStyle.txtTitle.copyWith(
                  fontSize: 20,
                  color: AppColor.colorPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColor.colorPrimary,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            width: double.maxFinite,
            child: Row(
              children: [
                const SizedBox(width: 10),
                Expanded(
                  child: (offlineHomedates == null)
                      ? Container()
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!_isDateLoading) ...[
                              Text(
                                '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                textAlign: TextAlign.center,
                                style: AppStyle.textAppStyle.copyWith(
                                  color: AppColor.colorWhite,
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
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
                SizedBox(width: 10),
              ],
            ),
          ),
          const SizedBox(height: 5),
          loadContainer1(),
          loadContainer2(),
          loadContainer3(),
        ],
      ),
    );
  }

  Future<String?> showBottomSheetMenu({required mainContext}) async {
    double screenWidth = MediaQuery.of(mainContext).size.width;

    final res = await showModalBottomSheet(
      context: mainContext,
      isScrollControlled: true,
      backgroundColor: AppColor.colorWhite,
      builder: (BuildContext cont) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 16.0, right: 16),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 0, right: 0),
                      child: InkWell(
                        onTap: () {
                          navigatePop(mainContext);
                        },
                        child: const Icon(
                          Icons.cancel,
                          size: 30,
                          color: AppColor.colorRed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            appText(
              text: "நாட்காட்டி",
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 18,
                decoration: TextDecoration.underline,
              ),
            ),
            SizedBox(height: 16),
            Container(
              margin: EdgeInsets.all(10),
              child: Column(
                spacing: 10,
                children: [
                  buildGridViewLayout(
                    menus(
                      id: 'இன்றைய ராசி பலன்',
                      icon: 'assets/images/bottom_nat/img_rasi_palan.png',
                      name: 'இன்றைய ராசி பலன்',
                      color: 4,
                      len: 1,
                    ),
                  ),
                  buildGridViewLayout(
                    menus(
                      id: 'இன்றைய சிறப்பு',
                      icon: 'assets/images/bottom_nat/img_today_spl.png',
                      name: 'இன்றைய சிறப்பு',
                      color: 4,
                      len: 1,
                    ),
                  ),
                  buildGridViewLayout(
                    menus(
                      id: 'பரிகாரங்கள்',
                      icon: 'assets/images/bottom_nat/img_parikaram.png',
                      name: 'பரிகாரங்கள்',
                      color: 4,
                      len: 1,
                    ),
                  ),
                  buildGridViewLayout(
                    menus(
                      id: 'பலன்கள்',
                      icon: 'assets/images/bottom_nat/img_palankal.png',
                      name: 'பலன்கள்',
                      color: 4,
                      len: 1,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
          ],
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }
}

// Delegate for the sticky header (date container)
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final String uniqueDate; // Unique date value
  final String uniqueMonth; // Unique title value
  final String uniqueDay; // Unique title value

  _StickyHeaderDelegate({
    required this.child,
    required this.uniqueDate,
    required this.uniqueMonth,
    required this.uniqueDay,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  double get maxExtent => 80; // Adjusted height to fit multiple values
  @override
  double get minExtent => 80;

  // Force rebuild when either uniqueDate or uniqueTitle changes
  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.uniqueDate != uniqueDate ||
        oldDelegate.uniqueMonth != uniqueMonth ||
        oldDelegate.uniqueDay != uniqueDay;
  }
}

class menus {
  String id;
  String icon;
  String name;
  int color;
  int len;

  menus({
    required this.id,
    required this.icon,
    required this.name,
    required this.color,
    required this.len,
  });

  factory menus.fromJson(Map<String, dynamic> json) => menus(
    id: json["id"],
    icon: json["icon"],
    name: json["name"],
    color: json["color"],
    len: json["len"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "icon": icon,
    "name": name,
    "color": color,
    "len": len,
  };
}
