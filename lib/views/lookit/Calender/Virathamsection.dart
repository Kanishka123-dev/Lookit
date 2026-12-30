// ignore_for_file: avoid_unnecessary_containers, must_be_immutable

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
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
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomMonthlyCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/offline_viradham_festival_model.dart';
import 'package:makkalcalendar/views/DayCalendarScreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/CalenderHome.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class Virathamsection extends StatefulWidget {
  const Virathamsection({super.key});

  @override
  State<Virathamsection> createState() => _VirathamsectionState();
}

class _VirathamsectionState extends State<Virathamsection>
    with TickerProviderStateMixin {
  bool isLoading = false;

  String currentYear = '2026';
  String dropdownvalue = '2026';
  static const List<int> _dropdownItems = [2025, 2026, 2027];
  int currentIndex = 13;
  bool isShareLoading = false;

  List<Map<String, dynamic>> specialdays = [];
  List<Map<String, dynamic>> Pradosham = [];
  List<Map<String, dynamic>> Sankatahara = [];
  List<Map<String, dynamic>> Pournami = [];
  List<Map<String, dynamic>> Ekadhasi = [];
  List<Map<String, dynamic>> Shasti = [];
  List<Map<String, dynamic>> Ammavasai = [];
  List<Map<String, dynamic>> Sivarathiri = [];
  List<Map<String, dynamic>> valarpiridatas = [];
  List<Map<String, dynamic>> asttaminavamidatas = [];
  List<Map<String, dynamic>> religiondatas = [];
  List<Map<String, dynamic>> governmentleaves = [];
  List<Map<String, dynamic>> specialbirthdaysdatas = [];

  String month = DateFormat('MMM').format(DateTime.now()).toLowerCase();

  late List<String> displaySpecialDays;
  late List<String> displayvalarpiraitheipiraiDays;
  late List<String> displayasttaminavamiDays;
  late List<String> displayraligionDays;
  late List<String> displayspecialbirthdays;
  int selectedIndex = 0;

  List<SpecialDaysData> offlineAllSpecialDayList = [];
  List<ReligionFestivalData> offlineAllReligionFestivalList = [];
  List<HolidaysData> offlineAllHolidaysList = [];
  List<SpecialDaysData> offlineAllBirthdaysList = [];

  List<String> selectedReligionsDays = [];
  String selectedMonth = DateFormat('MMMM').format(DateTime.now());
  int selectedYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );
  late TabController tabController;
  int calenderMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int calenderYear = convertToInteger(
    DateFormat('yyyy').format(DateTime.now()),
  );

  Future<void> loadOfflineviradhamFestivalsInfo() async {
    setState(() {});

    final String response = await rootBundle.loadString(
      'assets/json/viradhamFestivalsJson/viradhamfestivals.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> religionFestivalJson = data['ReligionFestival'];

    offlineAllReligionFestivalList.clear();
    setState(() {
      offlineAllReligionFestivalList = religionFestivalJson
          .map((json) => ReligionFestivalData.fromJson(json))
          .toList();
    });
  }

  List<ReligionFestivalData> offlinePradoshamList = [];
  List<ReligionFestivalData> offlineSivarathiriList = [];
  List<ReligionFestivalData> offlineAmmavasaiList = [];
  List<ReligionFestivalData> offlineShastiList = [];
  List<ReligionFestivalData> offlineEkadhasiList = [];
  List<ReligionFestivalData> offlinePournamiList = [];
  List<ReligionFestivalData> offlineSankataharaList = [];

  List<ReligionFestivalData> offlineSathurthiList = [];
  List<ReligionFestivalData> offlinethiruvonamList = [];
  List<ReligionFestivalData> offlineastamiList = [];
  List<ReligionFestivalData> offlinenavamiiList = [];
  List<ReligionFestivalData> offlinekrithikailist = [];

  final ScreenshotController _screenshotController = ScreenshotController();

  void filterOfflineTab1Data(String year) {
    print("function triggerd");
    print(year);
    offlinePradoshamList.clear();
    offlineSivarathiriList.clear();
    offlineAmmavasaiList.clear();
    offlineShastiList.clear();
    offlineEkadhasiList.clear();
    offlinePournamiList.clear();
    offlineSankataharaList.clear();
    offlineSathurthiList.clear();
    offlineastamiList.clear();
    offlinenavamiiList.clear();
    offlinethiruvonamList.clear();
    offlinekrithikailist.clear();

    String month = selectedMonth.substring(0, 3);

    setState(() {
      if (month == 'All') {
        offlinePradoshamList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Pradosham'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlineSivarathiriList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Maadha Sivarathiri'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlineAmmavasaiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Ammavasai'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlineShastiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Shasti'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlineEkadhasiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Ekadhasi'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlinePournamiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Pournami'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();

        offlineSankataharaList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Sankatahara Chathurthi'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
        offlineSathurthiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Chathurthi'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
        offlinekrithikailist = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'krithikai'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
        offlineastamiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Astami'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
        offlinenavamiiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Navami'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
        offlinethiruvonamList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'thiruvonam'.toLowerCase()) &&
                  day.year.toString() == year.toString(),
            )
            .toList();
      } else {
        offlinePradoshamList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Pradosham'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlineSivarathiriList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Maadha Sivarathiri'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlineAmmavasaiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Ammavasai'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlineShastiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Shasti'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlineEkadhasiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Ekadhasi'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlinePournamiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Pournami'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();

        offlineSankataharaList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Sankatahara Chathurthi'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
        offlineSathurthiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Chathurthi'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
        offlinekrithikailist = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'krithikai'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
        offlineastamiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Astami'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
        offlinenavamiiList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'Navami'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
        offlinethiruvonamList = offlineAllReligionFestivalList
            .where(
              (day) =>
                  (day.religiontype.toString().toLowerCase() ==
                      'thiruvonam'.toLowerCase()) &&
                  day.year.toString() == year.toString() &&
                  day.monthName.toString().toLowerCase() ==
                      month.toString().toLowerCase(),
            )
            .toList();
      }
    });
  }

  Future<void> callInit() async {
    await loadOfflineviradhamFestivalsInfo();
    filterOfflineTab1Data(currentYear);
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
    super.initState();
    callInit();
    _loadBannerAd();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "விரதம் நாட்கள்",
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            labeltitle("விரத நாட்கள்", 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: loadCustomselectmonth(
                context: context,
                calType: 'tm',
                selectedMonth: calenderMonthId,
                selectedYear: calenderYear,
                pagdename: "விரத நாட்கள்",
                dropdownvalue: dropdownvalue,
                dropdownItems: _dropdownItems,
                onSelectMonth: (BuildContext context, int monthId, int year) {
                  setState(() {
                    calenderMonthId = monthId;
                    calenderYear = year;
                    selectedYear = year;
                    if (monthId != -1) {
                      selectedMonth =
                          Constants.MonthPickerData[monthId].enMonth;
                    } else {
                      selectedMonth = "All";
                    }
                    filterOfflineTab1Data(calenderYear.toString());
                  });
                },
                onChangeYear: (BuildContext context, int year) {
                  setState(() {
                    calenderYear = year;
                    filterOfflineTab1Data(calenderYear.toString());
                  });
                },
                isNeedAll: false,
              ),
            ),
            Screenshot(
              controller: _screenshotController,
              child: Container(
                color: AppColor.colorWhite,
                child: Column(
                  children: [
                    SizedBox(height: 5),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColor.calenderprimay,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Center(
                        child: Text(
                          Constants
                              .monthNameMapping[selectedMonth
                                  .substring(0, 3)
                                  .toString()]
                              .toString(),
                          //  +
                          // " - " +
                          // selectedYear.toString(),
                          style: GoogleFonts.anekTamil(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColor.colorwhite,
                          ),
                        ),
                      ),
                    ),
                    if (offlinePradoshamList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlinePradoshamList,
                      //   fileStrin: 'assets/Pradosham.png',
                      //   titelString: "பிரதோஷம்",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlinePradoshamList,
                        fileStrin: AppImage.imgPradosham1,
                        titelString: "பிரதோஷம்",
                      ),
                    if (offlineSivarathiriList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlineSivarathiriList,
                      //   fileStrin: 'assets/MaadhaSivarathiri.png',
                      //   titelString: "மாத சிவராத்திரி",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineSivarathiriList,
                        fileStrin: AppImage.imgMaadhaSivarathiri1,
                        titelString: "மாத சிவராத்திரி",
                      ),
                    if (offlineAmmavasaiList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlineAmmavasaiList,
                      //   fileStrin: 'assets/Ammavasai.png',
                      //   titelString: "அம்மாவாசை",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineAmmavasaiList,
                        fileStrin: AppImage.imgAmmavasai1,
                        titelString: "அம்மாவாசை",
                      ),
                    if (offlineShastiList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlineShastiList,
                      //   fileStrin: 'assets/Shasti.png',
                      //   titelString: "சஸ்டி",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineShastiList,
                        fileStrin: AppImage.imgShasti1,
                        titelString: "சஷ்டி",
                      ),
                    if (offlinethiruvonamList.isNotEmpty)
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlinethiruvonamList,
                        fileStrin: AppImage.imgthiruvonam,
                        titelString: "திருவோணம்",
                      ),
                    if (offlinekrithikailist.isNotEmpty)
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlinekrithikailist,
                        fileStrin: AppImage.imgkarthukai,
                        titelString: "கிருத்திகை",
                      ),
                    if (offlineastamiList.isNotEmpty)
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineastamiList,
                        fileStrin: AppImage.imgastamai,
                        titelString: "அஷ்டமி",
                      ),
                    if (offlinenavamiiList.isNotEmpty)
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlinenavamiiList,
                        fileStrin: AppImage.imgnavami,
                        titelString: "நவமி",
                      ),
                    if (offlineEkadhasiList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlineEkadhasiList,
                      //   fileStrin: 'assets/Ekadhasi.png',
                      //   titelString: "ஏகாதசி",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineEkadhasiList,
                        fileStrin: AppImage.imgEkadhasi1,
                        titelString: "ஏகாதசி",
                      ),
                    if (offlinePournamiList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlinePournamiList,
                      //   fileStrin: 'assets/Pournami.png',
                      //   titelString: "பௌர்ணமி",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlinePournamiList,
                        fileStrin: AppImage.imgPournami1,
                        titelString: "பௌர்ணமி",
                      ),
                    if (offlineSankataharaList.isNotEmpty)
                      // loadVirathaThinamList(
                      //   day: "",
                      //   year: currentYear,
                      //   month: selectedMonth,
                      //   list: offlineSankataharaList,
                      //   fileStrin: 'assets/Schadhurthi.png',
                      //   titelString: "சங்கடஹர சதுர்த்தி",
                      // ),
                      customvirathadhinamCard(
                        day: "",
                        year: currentYear,
                        month: selectedMonth,
                        list: offlineSankataharaList,
                        fileStrin: AppImage.imgSchadhurthi1,
                        titelString: "சங்கடஹர சதுர்த்தி",
                      ),
                    const SizedBox(height: 10),
                  ],
                ),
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
      ),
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

  loadVirathaThinamList({
    required String day,
    required String year,
    required String month,
    required List<ReligionFestivalData> list,
    required String fileStrin,
    required String titelString,
  }) {
    return Container(
      height: 120,
      margin: const EdgeInsets.only(top: 20, left: 10, right: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF4DA9D), Color(0xFFFFB607)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(9),
          topRight: Radius.circular(9),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
              gradient: LinearGradient(
                colors: [
                  AppColor.colorExpandHeaderStart,
                  AppColor.colorExpandHeaderEnd,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFFFFFF),
                    ),
                    child: Image.asset(fileStrin, height: 30, width: 30),
                  ),
                  SizedBox(height: 10),
                  Text(
                    textAlign: TextAlign.center,
                    titelString,
                    style: AppStyle.txtFieldHeader.copyWith(
                      color: AppColor.colorWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              separatorBuilder: (context, index) {
                return const Divider(height: 0, color: AppColor.colorWhite);
              },
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final day = list[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      child: Container(
                        color: Colors.amber,
                        alignment: Alignment.centerLeft,
                        width: 90,
                        child: Text(
                          day.dayNo.toString(),
                          textAlign: TextAlign.left,
                          style: AppStyle.textStyleMedium.copyWith(
                            fontSize: 25,
                          ),
                        ),
                      ),
                      onTap: () {
                        String selMonth = Constants
                            .monthNameMapNumber[month
                                .substring(0, 3)
                                .toString()]
                            .toString();
                        String selDate = day.dayNo.toString().length == 1
                            ? "0" + day.dayNo.toString()
                            : day.dayNo.toString();
                        String chooseDate =
                            year + "-" + selMonth + "-" + selDate;
                        navigatePush(
                          context,
                          DayCalendarScreen(mainDate: chooseDate),
                        );
                      },
                    ),
                    Expanded(
                      child: Container(
                        color: Colors.amber,
                        // padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "${day.tamilText.toString()}, ${day.tamilDay.toString()}",
                          textAlign: TextAlign.left,
                          style: AppStyle.textStyleMedium.copyWith(
                            fontSize: 25,
                          ),
                        ),
                        // appText(
                        //   text:
                        //       ? "${day.tamilDay.toString()}"
                        //       : "${day.tamilText.toString()}, ${day.tamilDay.toString()}",
                        //   style: AppStyle.textStyleBold,
                        // ),
                        height: 120 / list.length,
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: Colors.white,
                              width: 1.0,
                              style: BorderStyle.solid,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget customvirathadhinamCard({
    required String day,
    required String year,
    required String month,
    required List<ReligionFestivalData> list,
    required String fileStrin,
    required String titelString,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(5.0),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColor.colorbordercolor,
                    width: 1.0,
                  ),
                  shape: BoxShape.circle,
                  color: Color(0xFFFFFFFF),
                ),
                child: Center(
                  child: Image.asset(fileStrin, height: 20, width: 20),
                ),
              ),
              Container(
                height: 35,
                // width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColor.colorboxcolor,
                      width: 1.0,
                      style: BorderStyle.solid,
                    ),
                  ),
                  // color: AppColor.colorboxcolor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                padding: EdgeInsets.all(8),
                child: Center(
                  child: Text(
                    titelString,
                    style: GoogleFonts.anekTamil(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFC55255),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          dashBoardDivider(),
          Container(
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(5),
                bottomRight: Radius.circular(5),
              ),
              // color: AppColor.colorboxcolor
            ),
            child: ListView.separated(
              separatorBuilder: (context, index) {
                return dashBoardDivider();
              },
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final day = list[index];
                return formatboxcolor(day);
              },
            ),
          ),
        ],
      ),
    );
  }
}

formatboxcolor(ReligionFestivalData day) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Column(
      children: [
        Text(
          day.tamilEngText!,
          style: GoogleFonts.poppins(
            color: AppColor.colortextcolor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          formatToDDMMYYYY(day),
          style: GoogleFonts.poppins(
            color: AppColor.colortextcolor,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

String formatToDDMMYYYY(ReligionFestivalData data) {
  final int day = data.dayNo!;
  final int year = data.year!;
  final int month = monthFromName(data.monthName!);

  final date = DateTime(year, month, day);

  return DateFormat('dd-MM-yyyy').format(date);
}

int monthFromName(String month) {
  const months = {
    "Jan": 1,
    "Feb": 2,
    "Mar": 3,
    "Apr": 4,
    "May": 5,
    "Jun": 6,
    "Jul": 7,
    "Aug": 8,
    "Sep": 9,
    "Oct": 10,
    "Nov": 11,
    "Dec": 12,
  };
  return months[month] ?? 1;
}
