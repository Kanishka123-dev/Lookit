import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/controllers/get_benner_list_controller.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ModelCalendar.dart';
import 'package:makkalcalendar/models/RasiTableModel.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:makkalcalendar/views/InfoNotificationListScreen.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Add_alaram.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Bottomsheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:toggle_switch/toggle_switch.dart';

class PanjangamPage extends StatefulWidget {
  String mainDate;
  PanjangamPage({super.key, required this.mainDate});

  @override
  _PanjangamPageState createState() => _PanjangamPageState();
}

class _PanjangamPageState extends State<PanjangamPage>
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
  List<HoraInfoData> offlineHoraNightInfo = [];
  List<HoraInfoData> offlineHoraDayInfo = [];
  List<HoraInfoData> offlineGpanchangamDay = [];
  List<HoraInfoData> offlineGpanchangamNight = [];
  final ScreenshotController _screenshotController = ScreenshotController();
  TextEditingController desccontroler = TextEditingController();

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
    selectedDate = widget.mainDate;
    _loadBannerAd();
    loadMonth();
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
    final List<dynamic> horaDayJson = data['horaDay'];
    final List<dynamic> horaNightJson = data['horaNight'];
    final List<dynamic> offlineGpanchangamDays = data['gpanchangamDay'];
    final List<dynamic> offlineGpanchangamNights = data['gpanchangamNight'];

    offlineRasiDailyList.clear();
    offlineHoraNightInfo.clear();
    offlineHoraDayInfo.clear();
    offlineGpanchangamDay.clear();
    offlineGpanchangamNight.clear();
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
      offlineHoraNightInfo = horaNightJson
          .map((json) => HoraInfoData.fromJson(json))
          .toList();
      // log(offlineHoraNightInfo[0].horaName.toString());
      offlineHoraDayInfo = horaDayJson
          .map((json) => HoraInfoData.fromJson(json))
          .toList();
      offlineGpanchangamDay = offlineGpanchangamDays
          .map((json) => HoraInfoData.fromJson(json))
          .toList();
      offlineGpanchangamNight = offlineGpanchangamNights
          .map((json) => HoraInfoData.fromJson(json))
          .toList();

      if (data['chandrastamamRasi'].toString() != "[]") {
        offlienChandrastamamRasi = ChandrastamamRasiData.fromJson(
          data['chandrastamamRasi'],
        );
      }

      if (offlinePanchangamInfo != []) {
        muhurtham = offlinePanchangamInfo!.muhurtham ?? '';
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
  bool isGoodTime = true;

  int selectedMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int selectedYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );

  int selectedIndex = 0;

  final List<String> titles = ['நல்ல நாள்', 'திருமண நாள்', 'பிறந்த நாள்'];

  String title = 'நல்ல நாள்';
  bool isExpanded = false; // dropdown open / close
  int selectedMinutes = 5;

  final List<int> reminderTimes = [5, 10, 15, 20];

  TimeOfDay selectedTime = TimeOfDay.now();
  // ⏰ Time Picker
  Future<void> pickTime() async {
    final time = await showTimePicker(
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primaryContainer: AppColor.colorwhite,
              primary: AppColor.calenderprimay, // header & clock color
              onPrimary: AppColor.calenderprimay, // text on primary
              onSurface: Colors.black, // body text
            ),
            timePickerTheme: const TimePickerThemeData(
              hourMinuteTextColor: Colors.black,
              dialHandColor: Colors.indigo,
              dialBackgroundColor: Color(0xFFE8EAF6),
              entryModeIconColor: Colors.indigo,
            ),
          ),
          child: child!,
        );
      },
      context: context,
      initialTime: selectedTime,
    );
    if (time != null) {
      setState(() {
        selectedTime = time; // ✅ this triggers rebuild
      });
    }
  }

  DateTime parseDate(String date) {
    final parts = date.trim().split("-");

    return DateTime(
      int.parse(parts[2]), // year → 2025
      int.parse(parts[1]), // month → 09
      int.parse(parts[0]), // day → 14
    );
  }

  late DateTime selectedAlarmDate;
  DateTime get combinedDateTime {
    return DateTime(
      selectedAlarmDate.year,
      selectedAlarmDate.month,
      selectedAlarmDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  DateTime get finalTriggerDateTime {
    return combinedDateTime.subtract(Duration(minutes: selectedMinutes));
  }

  // 💾 Save Alarm
  Future<void> saveAlarm() async {
    showProgress(context);
    if (finalTriggerDateTime.isBefore(DateTime.now())) {
      hideProgress(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selected reminder time already passed")),
      );
      return;
    }

    print("Alarm setted");

    final alarmSettings = AlarmSettings(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      dateTime: finalTriggerDateTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      allowAlarmOverlap: false,
      androidStopAlarmOnTermination: false,
      volumeSettings: VolumeSettings.fade(
        volume: 0.8,
        fadeDuration: Duration(seconds: 5),
        volumeEnforced: true,
      ),
      notificationSettings: NotificationSettings(
        title: title.isEmpty ? "Alarm" : title,
        body: desccontroler.text.isEmpty ? "Alarm ringing" : desccontroler.text,
        stopButton: "STOP",
        icon: 'notification_icon',
        iconColor: Color(0xff862778),
      ),
    );

    await Alarm.set(alarmSettings: alarmSettings);
    hideProgress(context);

    Navigator.pop(context);
  }

  void showEventDetails(BuildContext context) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.white,
        title: Text(
          "பஞ்சாங்கம்",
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
        actions: [
          InkWell(
            onTap: () {
              showBottomSheetCalendar(context: context).then((onValue) {
                loadOfflineDateWiseHomeInfo(date: selectedDate);
              });
            },
            child: Container(
              height: 45,
              width: 45,
              child: const Center(
                child: Icon(
                  Icons.calendar_month_outlined,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              _captureAndShareFullWidget(context);
              //  captureShare(
              //      screenshotController: _screenshotController);
            },
            child: Container(
              height: 45,
              width: 45,
              child: Center(
                child: const Icon(Icons.share, color: AppColor.colorBlack),
              ),
            ),
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: AppColor.calenderprimay,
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
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.anekTamil(
                                                color: AppColor.colorwhite,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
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
                                              style: GoogleFonts.anekTamil(
                                                color: AppColor.colorwhite,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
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
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedDate =
                                                AppDateUtils.getSub1Date(
                                                  selectedDate,
                                                );
                                            loadOfflineDateWiseHomeInfo(
                                              date: selectedDate,
                                            );
                                          });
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
                                      Text(
                                        AppDateUtils.formatDateFromString(
                                          selectedDate,
                                          AppDateUtils.DatePattern9,
                                        ),
                                        style: GoogleFonts.poppins(
                                          color:
                                              AppColor.colorsecondarytexttext,
                                          fontSize: 35,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedDate =
                                                AppDateUtils.getAdd1Date(
                                                  selectedDate,
                                                );
                                            loadOfflineDateWiseHomeInfo(
                                              date: selectedDate,
                                            );
                                          });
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
              loadDayView(context),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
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

  showComingSoonPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Coming Soon 🚀",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Future update will be available soon!",
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  loadContainer2() {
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
                    onTap: () {
                      showComingSoonPopup(context);
                    },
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

  Widget formatbadneramlayout(
    String title,
    String mTime,
    Color titleColor,
    Color color,
  ) {
    final parts = mTime.split("-");
    final firstTime = parts.isNotEmpty ? parts[0].trim() : "";
    final secondTime = parts.length > 1 ? parts[1].trim() : "";

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              color: AppColor.colorboxcolor,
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
          const SizedBox(height: 5),
          Text(
            firstTime,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.colortextcolor,
            ),
          ),
          if (secondTime.isNotEmpty) ...[
            const Text("-"),
            Text(
              secondTime,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColor.colortextcolor,
              ),
            ),
          ],
        ],
      ),
    );
  }
  // formatbadneramlayout(
  //   String title,
  //   String mTime,
  //   Color titleColor,
  //   Color color,
  // ) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       border: Border.all(color: AppColor.colorbordercolor, width: 1),
  //       borderRadius: BorderRadius.all(Radius.circular(5)),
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
  //             child: Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 5),
  //               child: Text(
  //                 title,
  //                 style: GoogleFonts.anekTamil(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: titleColor,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //         SizedBox(height: 5),
  //         Column(
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Text(
  //               mTime.split("-")[0],
  //               textAlign: TextAlign.center,
  //               style: GoogleFonts.anekTamil(
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w500,
  //                 color: AppColor.colortextcolor,
  //               ),
  //             ),
  //             Text(
  //               "-",
  //               textAlign: TextAlign.center,
  //               style: GoogleFonts.anekTamil(
  //                 fontSize: 10,
  //                 fontWeight: FontWeight.w300,
  //                 color: AppColor.colortextcolor,
  //               ),
  //             ),
  //             mTime.split("-")[1] != ""
  //                 ? Text(
  //                     mTime.split("-")[1],
  //                     textAlign: TextAlign.center,
  //                     style: GoogleFonts.anekTamil(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w500,
  //                       color: AppColor.colortextcolor,
  //                     ),
  //                   )
  //                 : SizedBox(),
  //           ],
  //         ),
  //         // SizedBox(height: 5),
  //       ],
  //     ),
  //   );
  // }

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

  loadDayView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 5),
        if (!_isDateLoading) ...[
          // loadContainer1(),
          loadContainer2(),
          loadContainer3(),
          loadContainer4(),
          loadcontainerhora(),
          SizedBox(height: 10),
          loadcontainergpanjangam(),
          // loadContainer8(),

          // FourPanelCircleLayout(),
          // formatRasiTable(
          //     context,
          //     selectedDate,
          //     offlinePanchangamInfo!.tyear.toString(),
          //     offlinePanchangamInfo!.tmonth.toString(),
          //     offlinePanchangamInfo!.tdate.toString()),
          // loadContainer9(),
          SizedBox(height: 25),
        ],
      ],
    );
  }

  Widget loadcontainergpanjangam() {
    if (offlineGpanchangamDay.isEmpty && offlineGpanchangamNight.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          /// TITLE
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            alignment: Alignment.center,
            child: appText(
              text: 'கௌரி பஞ்சாங்கம்',
              style: AppStyle.txtFieldHeader.copyWith(
                color: AppColor.colorWhite,
              ),
            ),
          ),

          /// DAY / NIGHT HEADER
          Row(children: [formattitle('காலை'), formattitle('இரவு')]),

          /// CONTENT
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: offlineGpanchangamDay.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final data = offlineGpanchangamDay[index];
                    return Container(
                      height: 70,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          left: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          bottom: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          formattextgoodbadtext(data.horaName!),
                          Text(
                            data.horaTime!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColor.colortextcolor,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: offlineGpanchangamNight.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final data = offlineGpanchangamNight[index];
                    return Container(
                      height: 70,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          left: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                          bottom: BorderSide(
                            width: 1,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          formattextgoodbadtext(data.horaName!),
                          Text(
                            data.horaTime!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColor.colortextcolor,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_isBannerAdReady && _bannerAd != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColor.colorbordercolor, width: 1),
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
        ],
      ),
    );
  }

  loadcontainerhora() {
    return Column(
      children: [
        if (offlineHoraDayInfo.isNotEmpty ||
            offlineHoraNightInfo.isNotEmpty) ...[
          Container(
            margin: EdgeInsets.only(top: 10, left: 10, right: 10),
            child: Column(
              children: [
                /// TITLE
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColor.calenderprimay,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: appText(
                    text: 'ஹோரை',
                    style: AppStyle.txtFieldHeader.copyWith(
                      color: AppColor.colorWhite,
                    ),
                  ),
                ),

                /// DAY / NIGHT HEADER
                Row(children: [formattitle('காலை'), formattitle('இரவு')]),

                /// CONTENT
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: offlineHoraDayInfo.length,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final data = offlineHoraDayInfo[index];
                          return Container(
                            height: 70,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                                left: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                                bottom: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                formattextgood(data.horaName!),
                                Text(
                                  data.horaTime!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.colortextcolor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: offlineHoraNightInfo.length,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final data = offlineHoraNightInfo[index];
                          return Container(
                            height: 70,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                                left: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                                bottom: BorderSide(
                                  width: 1,
                                  color: AppColor.colorbordercolor,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                formattextgood(data.horaName!),
                                Text(
                                  data.horaTime!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.colortextcolor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  formattitle(String title) {
    return Expanded(
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColor.colorboxcolor,
          border: Border.all(color: AppColor.colorbordercolor),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: GoogleFonts.anekTamil(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColor.colorBlack,
          ),
        ),
      ),
    );
  }

  Widget formattextgood(String value) {
    switch (value) {
      case '':
        return const SizedBox.shrink();

      case 'சனி':
        return Text(
          '${value} (அசுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'வியாழன்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );
      case 'சுக்ரன்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'புதன்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'சூரியன்':
        return Text(
          '${value} (அசுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'சந்திரன்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'செவ்வாய்':
        return Text(
          '${value} (அசுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );
      default:
        return Text(value);
    }
  }

  Widget formattextgoodbadtext(String value) {
    switch (value) {
      case '':
        return const SizedBox.shrink();

      case 'ரோகம்':
        return Text(
          '${value} (அசுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'உதி' || 'உத்தி':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );
      case 'சுகம்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'விஷம்':
        return Text(
          '${value} (அசுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'அம்ரிதா' || 'அமிர்த':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'லாபம்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'தனம்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF529C0D),
            fontWeight: FontWeight.bold,
          ),
        );

      case 'சோரம்':
        return Text(
          '${value} (சுப)',
          style: GoogleFonts.anekTamil(
            color: Color(0xFF9C0F0D),
            fontWeight: FontWeight.bold,
          ),
        );
      default:
        return Text(value);
    }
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

  // final ScreenshotController screenshotController = ScreenshotController();
  // Future<void> _captureAndShareFullWidget() async {
  //   try {
  //     // Small delay to ensure full render
  //     await Future.delayed(const Duration(milliseconds: 300));

  //     final image = await _screenshotController.captureFromWidget(
  //       Material(
  //         color: Colors.white,
  //         child: screenShotContent(),
  //       ),
  //       pixelRatio: 3.0, // 🔥 High quality
  //     );

  //     if (image == null) return;

  //     final directory = await getTemporaryDirectory();
  //     final filePath = '${directory.path}/makkal_calendar.png';
  //     final file = File(filePath);
  //     await file.writeAsBytes(image);

  //     const String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
  //     const String playStoreUrl =
  //         'https://play.google.com/store/apps/details?id=com.makkal.calendar';

  //     await Share.shareXFiles(
  //       [XFile(file.path, mimeType: 'image/png')],
  //       text: '$appName\n$playStoreUrl',
  //       subject: 'மக்கள் நாட்காட்டி',
  //     );
  //   } catch (e) {
  //     debugPrint('Screenshot Share Error: $e');
  //   }
  // }

  Future<void> _captureAndShareFullWidget(BuildContext context) async {
    try {
      final mediaQuery = MediaQuery.of(context);

      await Future.delayed(const Duration(milliseconds: 300));

      final image = await _screenshotController.captureFromWidget(
        MediaQuery(
          data: mediaQuery,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: SizedBox(
                  width: mediaQuery.size.width,
                  child: screenShotContent(),
                ),
              ),
            ),
          ),
        ),
        pixelRatio: 3.0,
      );

      if (image == null) return;

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/makkal_calendar.png');
      await file.writeAsBytes(image);

      const text =
          'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது\n'
          'https://play.google.com/store/apps/details?id=com.makkal.calendar';

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: text,
        subject: 'மக்கள் நாட்காட்டி',
      );
    } catch (e) {
      debugPrint('Screenshot error: $e');
    }
  }

  // Future<void> _captureAndShareFullWidget() async {
  //   final image = await _screenshotController.captureFromWidget(
  //     screenShotContent(),
  //   );

  //   if (image != null) {
  //     final directory = await getTemporaryDirectory();
  //     final imagePath =
  //         await File('${directory.path}/captured_widget.png').create();
  //     await imagePath.writeAsBytes(image);

  //     String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
  //     String baseURL =
  //         'http://play.google.com/store/apps/details?id=com.makkal.calendar';
  //     Share.shareXFiles([XFile(imagePath.path, mimeType: 'image/png')],
  //         text: '$appName\n$baseURL', subject: 'மக்கள் நாட்காட்டி');
  //   }
  // }

  Widget screenShotContent() {
    return Container(
      // padding: EdgeInsets.all(10),
      color: AppColor.colorWhite,
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(AppImage.lookitmklogo, height: 40),
              Text(
                "மக்கள் நாட்காட்டி",
                style: GoogleFonts.anekTamil(
                  fontSize: 20,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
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
                              Container(
                                // color: Colors.blue,
                                width: double.maxFinite,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.anekTamil(
                                            color: AppColor.colorwhite,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        // SizedBox(width: 5),
                                      ],
                                    ),
                                    Container(
                                      width: 2,
                                      height: 10,
                                      color: Color(0XFF219EBC),
                                      margin: EdgeInsetsDirectional.symmetric(
                                        horizontal: 5,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          '${offlinePanchangamInfo!.tyear}, ${offlinePanchangamInfo!.tdate}, ${offlinePanchangamInfo!.tmonth}',
                                          // textAlign: TextAlign.center,
                                          style: GoogleFonts.anekTamil(
                                            color: AppColor.colorwhite,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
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
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedDate = AppDateUtils.getSub1Date(
                                          selectedDate,
                                        );
                                        loadOfflineDateWiseHomeInfo(
                                          date: selectedDate,
                                        );
                                      });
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
                                  Text(
                                    AppDateUtils.formatDateFromString(
                                      selectedDate,
                                      AppDateUtils.DatePattern9,
                                    ),
                                    style: GoogleFonts.poppins(
                                      color: AppColor.colorsecondarytexttext,
                                      fontSize: 35,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedDate = AppDateUtils.getAdd1Date(
                                          selectedDate,
                                        );
                                        loadOfflineDateWiseHomeInfo(
                                          date: selectedDate,
                                        );
                                      });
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
          const SizedBox(height: 5),
          loadContainer1(),
          loadContainer2(),
          loadContainer3(),
          loadContainer4(),
          loadContainer8(),
          loadContainer6(),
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

class FourPanelCircleLayout extends StatelessWidget {
  const FourPanelCircleLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            /// TOP LEFT PANEL
            Positioned(
              top: 0,
              left: 0,
              child: buildPanel(
                title: "Title 1",
                value1: "Value 1",
                value2: "Value 2",
                width: 115,
                height: 160,
                circleCut: true,
                isLeft: true,
              ),
            ),

            /// TOP RIGHT PANEL
            Positioned(
              top: 0,
              right: 0,
              child: buildPanel(
                title: "Title 1",
                value1: "Value 1",
                value2: "Value 2",
                width: 115,
                height: 160,
                circleCut: true,
                isLeft: false,
              ),
            ),

            /// BOTTOM LEFT PANEL
            Positioned(
              bottom: 0,
              left: 0,
              child: buildPanel(
                title: "Title 2",
                value1: "Value 1",
                value2: "Value 2",
                width: 115,
                height: 160,
                circleCut: true,
                isLeft: true,
              ),
            ),

            /// BOTTOM RIGHT PANEL
            Positioned(
              bottom: 0,
              right: 0,
              child: buildPanel(
                title: "Title 2",
                value1: "Value 1",
                value2: "Value 2",
                width: 115,
                height: 160,
                circleCut: true,
                isLeft: false,
              ),
            ),

            /// CENTER CIRCLE
            Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue, width: 3),
              ),
              child: CustomPaint(painter: HatchPainter()),
            ),
          ],
        ),
      ),
    );
  }

  /// PANEL WIDGET
  Widget buildPanel({
    required String title,
    required String value1,
    required String value2,
    required double width,
    required double height,
    required bool circleCut,
    required bool isLeft,
  }) {
    return Container(
      width: width,
      height: height,
      margin: EdgeInsets.only(
        top: circleCut ? 40 : 0,
        bottom: circleCut ? 40 : 0,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue, width: 2),
      ),
      child: Column(
        children: [buildCell(title), buildCell(value1), buildCell(value2)],
      ),
    );
  }

  Widget buildCell(String text) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.blue, width: 1)),
        ),
        child: Text(text, style: TextStyle(fontSize: 16, color: Colors.blue)),
      ),
    );
  }
}

/// CROSS-HATCH PAINTER FOR CIRCLE
class HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 7) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
