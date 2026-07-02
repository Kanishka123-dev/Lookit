import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/controllers/get_benner_list_controller.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/models/function/functionmodal.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:makkalcalendar/views/YoutubeVideoListScreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:makkalcalendar/views/lookit/Signature/Eluthanisection.dart';
import 'package:makkalcalendar/views/lookit/gallery/gallerysection.dart';
import '../MyHomePage.dart';
import '../core/utils/AppDateUtils.dart';
import '../core/utils/Constants.dart';
import '../core/utils/Support.dart';
import '../core/utils/WidgetCustomCalender.dart';
import '../core/widgets/WidgetText.dart';
import '../extra_tab_screens/ChandrastamamScreen.dart';
import '../models/MenuList.dart';
import '../models/ModelCalendar.dart';
import '../models/RasiTableModel.dart';
import 'Assets/AssetsApprovedListScreen.dart';
import 'DayCalendarScreen.dart';
import 'InfoNotificationListScreen.dart';
import 'Kuduthal/video/VideoTypesScreen.dart';
import 'MonthCalendarScreen.dart';
import 'NewsIndividualsScreen.dart';
import 'lookit/Calender/FestivalHoliday.dart';
import 'Screen2025/ViradhamFestivalsScreen.dart';
import 'more/AnmekaThakavalScreen.dart';
import 'more/KopukalListScreen.dart';
import 'more/MoreListScreen.dart';

class HomeMenusScreen extends StatefulWidget {
  const HomeMenusScreen({super.key});

  @override
  _HomeMenusScreenState createState() => _HomeMenusScreenState();
}

class _HomeMenusScreenState extends State<HomeMenusScreen>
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
  List<Menu> listMenus = [];
  List<Datum> listevet = [];

  @override
  void initState() {
    super.initState();
    formatMenuList();
    loadMonth();
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   Future.delayed(Duration.zero, () {
  //     if (mounted) {
  //       loadfuctondetails();
  //     }
  //   });
  // }

  Future<void> loadMonth() async {
    // Load the JSON file from assets
    loadOfflineDateWiseHomeInfo(date: selectedDate);

    loadResiDatum();
  }

  void loadfuctondetails() {
    if (!mounted) return;
    APIServices().getAccessevents().then((response) {
      if (!mounted) return;
      if (response.data != null) {
        setState(() {
          listevet = response.data;
        });
      }
      print(listevet.length);
    });
  }

  Future<void> loadResiDatum() async {
    final String jsonString = await rootBundle
        .loadString('assets/json/2025YearJson/RasiHoroscope48.json');

    final jsonData = json.decode(jsonString);
    RasiTableModel data = RasiTableModel.fromJson(jsonData);
    Constants.rasiDatum = data.resiData;
  }

  Future<void> loadOfflineDateWiseHomeInfo({required String date}) async {
    setState(() {
      _isDateLoading = true;
    });

    final String response = await rootBundle
        .loadString('assets/json/homeScreenJson/$date-Home.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> rasidailyJson = data['rasiDaily'];
    final List<dynamic> chandrastamamJson = data['chandrastamam'];

    offlineRasiDailyList.clear();
    setState(() {
      dailyInfo = DailyInfo.fromJson(data['dailyInfo']);
      offlineSunmoon = SunmoonData.fromJson(data['sunmoon']);
      offlinePanchangamInfo =
          PanchangamInfoData.fromJson(data['panchangamInfo']);
      offlineHomedates = HomedateDate.fromJson(data['homedates']);
      offlineCustomData = CustomDataData.fromJson(data['customData']);
      inaspiciousDay = InaspiciousDay.fromJson(data['inaspiciousDay']);
      offlinePanchangam = PanchangamData.fromJson(data['panchangam']);
      if (data['chandrastamamRasi'].toString() != "[]") {
        offlienChandrastamamRasi =
            ChandrastamamRasiData.fromJson(data['chandrastamamRasi']);
      }
      offlineChandrastamamList = chandrastamamJson
          .map((json) => ChandrastamamData.fromJson(json))
          .toList();
      offlineRasiDailyList =
          rasidailyJson.map((json) => RasiDailyData.fromJson(json)).toList();
      _isDateLoading = false;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  GetBennerListController getBannerListController =
      Get.put(GetBennerListController());
  var _currentIndex = 0;

  int selectedMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int selectedYear =
      convertToInteger(DateFormat('yyyy').format(DateTime.now()));

  formatMenuList() {
    listMenus.add(Menu(
        title: "மாதக்காட்டி",
        image: "assets/images/main_menu/monthcalender.webp",
        object: ""));
    listMenus.add(Menu(
        title: "நாட்காட்டி",
        image: "assets/images/main_menu/mkatti.webp",
        object: ""));
    // listMenus.add(Menu(
    //     title: "இன்றைய சிறப்பு",
    //     image: "assets/images/main_menu/img_main_menu_3.webp",
    //     object: ""));
    listMenus.add(Menu(
        title: "பஞ்சாங்கம்",
        image: "assets/images/main_menu/panjangam.webp",
        object: ""));
    listMenus.add(Menu(
        title: "ராசிபலன்",
        image: "assets/images/main_menu/rasipalan.webp",
        object: ""));

    listMenus.add(Menu(
        title: "சந்திராஷ்டமம்",
        image: "assets/images/main_menu/chandrastamam.webp",
        object: ""));
    listMenus.add(Menu(
        title: "விரதம் நாட்கள்",
        image: "assets/images/main_menu/viratham.webp",
        object: ""));
    listMenus.add(Menu(
        title: "சுப நாட்கள்",
        image: "assets/images/main_menu/marriage.webp",
        object: ""));
    // listMenus.add(Menu(
    //     title: "முகூர்த்தம் நாட்கள்",
    //     image: "assets/images/main_menu/img_main_menu_8.webp",
    //     object: ""));
    listMenus.add(Menu(
        title: "வருட சிறப்பு நாட்கள்",
        image: "assets/images/main_menu/yearfestival.webp",
        object: ""));
    listMenus.add(Menu(
        title: "அறிந்து கொள்வோம்",
        image: "assets/images/main_menu/birthdaybest.webp",
        object: ""));
    // listMenus.add(Menu(
    //     title: "maniyadi பலன்",
    //     image: "assets/images/main_menu/img_main_menu_18.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "பரிகாரங்கள்",
    //     image: "assets/images/main_menu/img_main_menu_10.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "பலன்கள்",
    //     image: "assets/images/main_menu/img_main_menu_11.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "ஜோதிடம்",
    //     image: "assets/images/main_menu/img_main_menu_12.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "திருக்குறள்",
    //     image: "assets/images/main_menu/img_main_menu_13.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "இலக்கியங்கள்",
    //     image: "assets/images/main_menu/img_main_menu_14.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "சிவக்குறிப்புகள்",
    //     image: "assets/images/main_menu/img_main_menu_15.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "வழிபாட்டுத் தலங்கள்",
    //     image: "assets/images/main_menu/img_main_menu_16.webp",
    //     object: ""));
    // listMenus.add(Menu(
    //     title: "ஆன்மீக பெரியோர்கள்",
    //     image: "assets/images/main_menu/img_main_menu_17.webp",
    //     object: ""));
    listMenus.add(Menu(
        title: "தமிழர் திருவிழா",
        image: "assets/images/main_menu/tamilfestival.webp",
        object: ""));
    listMenus.add(Menu(
        title: "சிறப்பு & பிறந்த நாட்கள்",
        image: "assets/images/main_menu/birthdaybest.webp",
        object: ""));
    listMenus.add(Menu(
        title: "பண்டிகைகள்",
        image: "assets/images/main_menu/festival.webp",
        object: ""));
    listMenus.add(Menu(
        title: "விடுமுறை நாட்கள்",
        image: "assets/images/main_menu/leacedays.webp",
        object: ""));
    listMenus.add(Menu(
        title: "புகைப்படத் தொகுப்பு",
        image: "assets/images/main_menu/cameralogo.webp",
        object: "gallery"));
    listMenus.add(Menu(
        title: "விசேஷ தகவல்கள்",
        image: "assets/images/main_menu/spcldays.webp",
        object: "specialinfo"));
    listMenus.add(Menu(
        title: "ஜோதிட ஆலோசனை",
        image: "assets/images/main_menu/astrovideos.webp",
        object: "mkvideos"));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      // appBar: AppBar(
      //   // backgroundColor: Colors.white,
      //   // leading: IconButton(
      //   //   icon: Image.asset(
      //   //     AppImage.lookitnavback,
      //   //     height: 24,
      //   //     width: 24,
      //   //   ),
      //   //   onPressed: () {
      //   //     navigatePop(context);
      //   //   },
      //   // ),
      //   title: Text(
      //     "மக்கள் நாட்காட்டி",
      //     style: AppStyle.txtTitle
      //         .copyWith(fontSize: 20, color: AppColor.colorPrimary),
      //   ),
      // ),
      body: Column(
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage("assets/images/lookithome/bgmain.jpg"),
                    fit: BoxFit.cover),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColor.colorPrimary,
                      const Color.fromARGB(255, 217, 0, 255)
                    ])),
            alignment: Alignment.center,
            child: Text(
              "மக்கள் நாட்காட்டி",
              style: AppStyle.textStyleBold.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 25,
                  color: AppColor.colorwhite,
                  letterSpacing: 2),
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 60,
              ),
              Positioned(
                top: -30,
                child: formatHeaderSlider2(screenWidth, 5),
              )
            ],
          ),
          InkWell(
            onTap: () {
              navigatePush(
                  context,
                  DayCalendarScreen(
                    mainDate:
                        AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
                  ));
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        spreadRadius: 0,
                        blurRadius: 5,
                        offset: Offset(0, 2),
                        color: AppColor.colorAppHint)
                  ],
                  color: const Color.fromARGB(255, 138, 0, 0),
                  borderRadius: const BorderRadius.all(Radius.circular(10))),
              width: double.maxFinite,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  // InkWell(
                  //   onTap: () {
                  //     setState(() {
                  //       selectedDate = AppDateUtils.getSub1Date(selectedDate);
                  //       loadOfflineDateWiseHomeInfo(date: selectedDate);
                  //     });
                  //   },
                  //   child: Container(
                  //     height: 35,
                  //     width: 35,
                  //     child: Center(
                  //       child: Image.asset(
                  //         'assets/leftarrrow.webp',
                  //         color: AppColor.colorWhite,
                  //       ),
                  //     ),
                  //   ),
                  // ),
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
                                        Container(
                                          // color: Colors.amber,
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              2.2,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                                textAlign: TextAlign.center,
                                                style: AppStyle.textAppStyle
                                                    .copyWith(
                                                        color:
                                                            AppColor.colorwhite,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700),
                                              ),
                                              SizedBox(width: 5),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: 2,
                                          // margin:
                                          //     EdgeInsetsDirectional.symmetric(
                                          //         horizontal: 3),
                                          child: Text(
                                            "|",
                                            style: AppStyle.textAppStyle
                                                .copyWith(
                                                    color: AppColor
                                                        .colorsecondPrimary,
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                        ),
                                        Container(
                                          // color: Colors.amber,
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              2.7,
                                          margin: EdgeInsets.only(left: 10),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${offlinePanchangamInfo!.tmonth}, ${offlinePanchangamInfo!.tdate}',
                                                // textAlign: TextAlign.center,
                                                style: AppStyle.textAppStyle
                                                    .copyWith(
                                                        color:
                                                            AppColor.colorwhite,
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w700),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Text(
                                  //   '${offlinePanchangamInfo!.tyear}',
                                  //   textAlign: TextAlign.center,
                                  //   style: AppStyle.textAppStyle.copyWith(
                                  //       color: AppColor.colortextyellow,
                                  //       fontSize: 12,
                                  //       fontWeight: FontWeight.w700),
                                  // ),
                                  // Container(
                                  //   child: Center(
                                  //     child: Text(
                                  //       '${offlinePanchangamInfo!.tyear}',
                                  //       textAlign: TextAlign.center,
                                  //       style: AppStyle.textAppStyle.copyWith(
                                  //           color: AppColor.colortextyellow,
                                  //           fontSize: 12,
                                  //           fontWeight: FontWeight.w700),
                                  //     ),
                                  //   ),
                                  // )
                                  // ],

                                  //   Text(
                                  //     '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                  //     textAlign: TextAlign.center,
                                  //     style: AppStyle.textAppStyle.copyWith(
                                  //         color: AppColor.colortextyellow,
                                  //         fontSize: 14,
                                  //         fontWeight: FontWeight.w700),
                                  //   ),
                                ],
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      AppDateUtils.formatDateFromString(
                                          selectedDate,
                                          AppDateUtils.DatePattern9),
                                      style: AppStyle.textAppStyle.copyWith(
                                        color: AppColor.colortextyellow,
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        showBottomSheetCalendar(
                                                context: context)
                                            .then((onValue) {
                                          loadOfflineDateWiseHomeInfo(
                                              date: selectedDate);
                                        });
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColor.colorPrimary),
                                        child: const Center(
                                          child: Icon(
                                              Icons.calendar_month_outlined,
                                              color: AppColor.colortextyellow),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (!_isDateLoading) ...[
                                  appText(
                                    text: '${dailyInfo!.dayDetails}',
                                    textAlign: TextAlign.center,
                                    style: AppStyle.textAppStyle.copyWith(
                                      color: AppColor.colorwhite,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                ],
                              ],
                            )),
                  // InkWell(
                  //   onTap: () {
                  //     setState(() {
                  //       selectedDate = AppDateUtils.getAdd1Date(selectedDate);
                  //       loadOfflineDateWiseHomeInfo(date: selectedDate);
                  //     });
                  //   },
                  //   child: Container(
                  //     height: 35,
                  //     width: 35,
                  //     child: Center(
                  //       child: Image.asset(
                  //         'assets/rightarrow.webp',
                  //         color: AppColor.colorWhite,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  SizedBox(width: 10),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                    children: List.generate(listMenus.length, (index) {
                  return InkWell(
                      onTap: () {
                        if (listMenus[index].title == "மாதக்காட்டி") {
                          navigatePush(context, MonthCalendarScreen());
                        } else if (listMenus[index].title == "நாட்காட்டி") {
                          navigatePush(
                              context,
                              DayCalendarScreen(
                                mainDate: AppDateUtils.getCurrentTime(
                                    AppDateUtils.DatePattern10),
                              ));
                        } else if (listMenus[index].title == "இன்றைய சிறப்பு") {
                          navigatePush(
                              context,
                              InfoNotificationListScreen(
                                  type: "இன்றைய சிறப்பு"));
                        } else if (listMenus[index].title == "பஞ்சாங்கம்") {
                          navigatePush(
                            context,
                            Panjangamscreen(title: '', selectedTabIndex: 0),
                          );
                        } else if (listMenus[index].title == "ராசிபலன்") {
                          // var id = "rasi" +
                          //     AppDateUtils.getCurrentTime(
                          //         AppDateUtils.DatePattern19);
                          // navigatePush(context, InfoNotificationScreen(id: id));
                          // navigatePush(
                          //     context,
                          //     Rasimainscreen(
                          //       strName: "ராசிபலன்",
                          //     ));
                        } else if (listMenus[index].title == "சந்திராஷ்டமம்") {
                          navigatePush(context, ChandrastamamScreen());
                        } else if (listMenus[index].title == "விரதம் நாட்கள்") {
                          navigatePush(context, ViradhamFestivalsScreen());
                        } else if (listMenus[index].title == "சுப நாட்கள்") {
                          navigatePush(context, Subanatakal());
                        }

                        //  else if (listMenus[index].title ==
                        //     "முகூர்த்தம் நாட்கள்") {
                        //   navigatePush(
                        //       context,
                        //       FestivalHoliday(
                        //           object: "Muhuratham",
                        //           name: "முகூர்த்தம் நாட்கள்"));
                        // }
                        else if (listMenus[index].title ==
                            "வருட சிறப்பு நாட்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'வருட சிறப்பு நாட்கள்',
                                  strType: 'வருட சிறப்பு நாட்கள்'));
                        } else if (listMenus[index].title == "பரிகாரங்கள்") {
                          navigatePush(context,
                              InfoNotificationListScreen(type: "பரிகாரங்கள்"));
                        } else if (listMenus[index].title == "பலன்கள்") {
                          navigatePush(context,
                              InfoNotificationListScreen(type: "பலன்கள்"));
                        } else if (listMenus[index].title == "ஜோதிடம்") {
                          navigatePush(context, NewsIndividualsScreen());
                        } else if (listMenus[index].title == "திருக்குறள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'திருக்குறள்',
                                  strType: 'திருக்குறள்'));
                        } else if (listMenus[index].title == "இலக்கியங்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'இலக்கியங்கள்',
                                  strType: 'இலக்கியங்கள்'));
                        } else if (listMenus[index].title ==
                            "சிவக்குறிப்புகள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'சிவ குறிப்புகள்',
                                  strType: 'சிவ குறிப்புகள்'));
                        } else if (listMenus[index].title ==
                            "வழிபாட்டுத் தலங்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'சிறப்பு வழிபாட்டுத் தலங்கள்',
                                  strType: 'சிறப்பு வழிபாட்டுத் தலங்கள்'));
                        } else if (listMenus[index].title ==
                            "ஆன்மீக பெரியோர்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'ஆன்மீக பெரியோர்கள்',
                                  strType: 'ஆன்மீக பெரியோர்கள்'));
                        } else if (listMenus[index].title == "ஜோதிட தகவல்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'ஜோதிட தகவல்',
                                  strType: 'ஜோதிட தகவல்'));
                        } else if (listMenus[index].title ==
                            "தமிழர் திருவிழா") {
                          Get.to(FestivalHoliday(
                              object: "HinduFestivals",
                              name: "தமிழர் திருவிழா"));
                        } else if (listMenus[index].title == "பண்டிகைகள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'பண்டிகைகள்',
                                  strType: 'பண்டிகைகள்'));
                        } else if (listMenus[index].title ==
                            "விடுமுறை நாட்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'விடுமுறைகள்',
                                  strType: 'விடுமுறைகள்'));
                        } else if (listMenus[index].title ==
                            "அறிந்து கொள்வோம்") {
                          navigatePush(context, AnmekaThakavalScreen());
                        } else if (listMenus[index].title ==
                            "சிறப்பு & பிறந்த நாட்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'பிறந்த நாட்கள் & சிறப்பு நாட்கள்',
                                  strType: 'பிறந்த நாட்கள் & சிறப்பு நாட்கள்'));
                        } else if (listMenus[index].title ==
                            "புகைப்படத் தொகுப்பு") {
                          navigatePush(context, GallerygridScreen());
                        } else if (listMenus[index].title == "விசேஷ தகவல்கள்") {
                          navigatePush(
                              context,
                              AssetsApprovedListScreen(
                                category: 'specialfestive',
                              ));
                        } else if (listMenus[index].title == "ஜோதிட ஆலோசனை") {
                          navigatePush(context, VideoTypesScreen());
                        }
                      },
                      child: buildGridViewLayout(
                          listMenus[index], screenWidth, 4));
                })),
              ),
            ),
          ),
        ],
      ),
    );
  }

  loadContainer1() {
    return Container(
      margin: EdgeInsets.only(left: 10, right: 10),
      child: appText(
        text:
            '${offlinePanchangamInfo!.tdate} ${offlinePanchangamInfo!.tmonth} , ${offlinePanchangamInfo!.tyear}',
        textAlign: TextAlign.center,
        style: AppStyle.textAppStyle.copyWith(
          color: AppColor.colorWhite,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  formatHeaderSlider() {
    return Column(
      children: [
        Container(
          color: Colors.amber,
          // margin: const EdgeInsets.only(
          //   left: 10,
          //   right: 10,
          // ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 80,
                width: 80,
                margin: EdgeInsets.symmetric(horizontal: 5),
                // padding: EdgeInsets.all(2),
                decoration:
                    BoxDecoration(color: AppColor.colorwhite, boxShadow: [
                  BoxShadow(
                    blurRadius: 4,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                    color:
                        const Color.fromARGB(255, 59, 9, 64).withOpacity(0.25),
                  )
                ]),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        // navigatePush(context, Topgodlist());
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        padding: EdgeInsets.all(5),
                        decoration: BoxDecoration(
                            color: Color(0xFFD9CEEF),
                            // gradient: RadialGradient(
                            //   center:
                            //       Alignment.center, // Center of the gradient
                            //   radius:
                            //       0.8, // Controls the spread of the gradient
                            //   colors: [
                            //     AppColor.border2, // Inner color
                            //     Color(0xFFD9CEEF) // Outer color
                            //   ],
                            //   stops: [0.3, 1.0], // Color stops
                            // ),
                            shape: BoxShape.circle),
                        child: Image.asset(
                          'assets/images/main_menu/img_home_menu_icon_temple.webp',
                          height: 10,
                          width: 10,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text("கோவில்கள்",
                        style: AppStyle.textStyleSemiBold
                            .copyWith(fontSize: 9, color: AppColor.colorBlack))
                  ],
                ),
              ),
              SizedBox(width: 5),
              // Expanded(
              //   child: Column(
              //     children: [
              //       InkWell(
              //         onTap: () {
              //           navigatePush(
              //               context,
              //               AssetsApprovedListScreen(
              //                 category: 'specialfestive',
              //               ));
              //         },
              //         child: Container(
              //           height: 40,
              //           width: 40,
              //           padding: EdgeInsets.all(6),
              //           decoration: BoxDecoration(
              //               gradient: RadialGradient(
              //                 center:
              //                     Alignment.center, // Center of the gradient
              //                 radius:
              //                     0.8, // Controls the spread of the gradient
              //                 colors: [
              //                   AppColor.border2, // Inner color
              //                   AppColor.Sliderbrown // Outer color
              //                 ],
              //                 stops: [0.3, 1.0], // Color stops
              //               ),
              //               shape: BoxShape.circle),
              //           child: Image.asset(
              //             "assets/images/main_menu/img_home_menu_icon_news.webp",
              //           ),
              //         ),
              //       ),
              //       SizedBox(
              //         height: 5,
              //       ),
              //       Text("விசேஷம்",
              //           style: AppStyle.textStyleNormal
              //               .copyWith(fontSize: 9, color: AppColor.colorBlack)),
              //     ],
              //   ),
              // ),
              // SizedBox(width: 5),
              // Expanded(
              //   child: Column(
              //     children: [
              //       InkWell(
              //         onTap: () {
              //           navigatePush(
              //               context,
              //               AssetsApprovedListScreen(
              //                 category: 'specialtemples',
              //               ));
              //         },
              //         child: Container(
              //           height: 40,
              //           width: 40,
              //           decoration: BoxDecoration(
              //               gradient: RadialGradient(
              //                 center:
              //                     Alignment.center, // Center of the gradient
              //                 radius:
              //                     0.8, // Controls the spread of the gradient
              //                 colors: [
              //                   AppColor.border2, // Inner color
              //                   AppColor.sliderviolet // Outer color
              //                 ],
              //                 stops: [0.3, 1.0], // Color stops
              //               ),
              //               shape: BoxShape.circle),
              //           child: Image.asset(
              //               "assets/images/main_menu/img_home_menu_icon_temple.webp"),
              //         ),
              //       ),
              //       SizedBox(
              //         height: 5,
              //       ),
              //       Text("கேலரி",
              //           style: AppStyle.textStyleNormal
              //               .copyWith(fontSize: 9, color: AppColor.colorBlack))
              //     ],
              //   ),
              // ),
              Expanded(
                child: Container(
                  height: 80,
                  margin: EdgeInsets.symmetric(horizontal: 3),
                  padding: EdgeInsets.all(5),
                  decoration:
                      BoxDecoration(color: AppColor.colorwhite, boxShadow: [
                    BoxShadow(
                      blurRadius: 4,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                      color: const Color.fromARGB(255, 59, 9, 64)
                          .withOpacity(0.25),
                    )
                  ]),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          navigatePush(context, KopukalListScreen());
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                              color: Color(0xFFCEEFED),
                              // gradient: RadialGradient(
                              //   center:
                              //       Alignment.center, // Center of the gradient
                              //   radius:
                              //       0.8, // Controls the spread of the gradient
                              //   colors: [
                              //     AppColor.border2, // Inner color
                              //     Color(0xFFCEEFED) // Outer color
                              //   ],
                              //   stops: [0.3, 1.0], // Color stops
                              // ),
                              shape: BoxShape.circle),
                          child: Image.asset(
                              "assets/images/main_menu/img_home_menu_icon_gallery.webp"),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text("கோப்புகள்",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              fontSize: 9, color: AppColor.colorBlack))
                    ],
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Container(
                  height: 80,
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  padding: EdgeInsets.all(5),
                  decoration:
                      BoxDecoration(color: AppColor.colorwhite, boxShadow: [
                    BoxShadow(
                      blurRadius: 4,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                      color: const Color.fromARGB(255, 59, 9, 64)
                          .withOpacity(0.25),
                    )
                  ]),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          navigatePush(context, VideoTypesScreen());
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: Color(0xFFFAE2FE),
                              // gradient: RadialGradient(
                              //   center:
                              //       Alignment.center, // Center of the gradient
                              //   radius:
                              //       0.8, // Controls the spread of the gradient
                              //   colors: [
                              //     AppColor.border2, // Inner color
                              //     Color(0xFFFAE2FE) // Outer color
                              //   ],
                              //   stops: [0.3, 1.0], // Color stops
                              // ),
                              shape: BoxShape.circle),
                          child: Image.asset(
                              "assets/images/lookithome/eluthani.png"),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text("எழுத்தாணி",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              fontSize: 9, color: AppColor.colorBlack))
                    ],
                  ),
                ),
              ),
              // SizedBox(width: 5),
              Expanded(
                child: Container(
                  height: 80,
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  padding: EdgeInsets.all(5),
                  decoration:
                      BoxDecoration(color: AppColor.colorwhite, boxShadow: [
                    BoxShadow(
                      blurRadius: 4,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                      color: const Color.fromARGB(255, 59, 9, 64)
                          .withOpacity(0.25),
                    )
                  ]),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          navigatePush(context, YoutubeVideoListScreen());
                          // final url = Uri.parse(Constants.youtubeUrl);
                          // launchInBrowser(url);
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: Color(0xFFEBC5C5),
                              // gradient: RadialGradient(
                              //   center:
                              //       Alignment.center, // Center of the gradient
                              //   radius:
                              //       0.8, // Controls the spread of the gradient
                              //   colors: [
                              //     AppColor.border2, // Inner color
                              //     Color(0xFFEBC5C5) // Outer color
                              //   ],
                              //   stops: [0.3, 1.0], // Color stops
                              // ),
                              shape: BoxShape.circle),
                          child: Image.asset(
                            'assets/images/webp/youtube.webp',
                            height: 10,
                            width: 10,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text("Youtube",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              fontSize: 9, color: AppColor.colorBlack))
                    ],
                  ),
                ),
              ),
              // SizedBox(width: 5),
              Expanded(
                child: Container(
                  height: 80,
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  padding: EdgeInsets.all(5),
                  decoration:
                      BoxDecoration(color: AppColor.colorwhite, boxShadow: [
                    BoxShadow(
                      blurRadius: 4,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                      color: const Color.fromARGB(255, 59, 9, 64)
                          .withOpacity(0.25),
                    )
                  ]),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          final url = Uri.parse(Constants.faceBoolURL);
                          launchInBrowser(url);
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: Color(0xFFC4D6ED),
                              // gradient: RadialGradient(
                              //   center:
                              //       Alignment.center, // Center of the gradient
                              //   radius:
                              //       0.8, // Controls the spread of the gradient
                              //   colors: [
                              //     AppColor.border2, // Inner color
                              //     Color(0xFFC4D6ED) // Outer color
                              //   ],
                              //   stops: [0.3, 1.0], // Color stops
                              // ),
                              shape: BoxShape.circle),
                          child: Image.asset(
                            'assets/images/webp/facebook.webp',
                            height: 25,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text("Facebook",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              fontSize: 9, color: AppColor.colorBlack))
                    ],
                  ),
                ),
              ),

              // SizedBox(width: 5),
            ],
          ),
        ),
        // Divider(
        //   thickness: 1,
        //   color: Colors.grey,
        // ),
      ],
    );
  }

  formatHeaderSlider2(double screenwidth, int len) {
    return Column(
      children: [
        Container(
          color: Colors.transparent,
          child: Row(
            children: [
              Container(
                width: screenwidth / len,
                child: InkWell(
                  // onTap: () => navigatePush(context, Topgodlist()),
                  child: buildMenuItem(
                    context,
                    bgColor: const Color(0xFFD9CEEF),
                    iconPath:
                        'assets/images/main_menu/img_home_menu_icon_temple.webp',
                    label: "கோவில்கள்",
                  ),
                ),
              ),
              Container(
                width: screenwidth / len,
                child: InkWell(
                  onTap: () => navigatePush(context, KopukalListScreen()),
                  child: buildMenuItem(
                    context,
                    bgColor: const Color(0xFFCEEFED),
                    iconPath:
                        "assets/images/main_menu/img_home_menu_icon_gallery.webp",
                    label: "கோப்புகள்",
                  ),
                ),
              ),
              Container(
                width: screenwidth / len,
                child: InkWell(
                  onTap: () => navigatePush(context, Siganaturehome()),
                  child: buildMenuItem(
                    context,
                    bgColor: const Color.fromARGB(255, 221, 221, 221),
                    iconPath: "assets/images/lookithome/eluthani.png",
                    label: "எழுத்தாணி",
                  ),
                ),
              ),
              Container(
                width: screenwidth / len,
                child: InkWell(
                  onTap: () => navigatePush(context, YoutubeVideoListScreen()),
                  child: buildMenuItem(
                    context,
                    bgColor: const Color(0xFFEBC5C5),
                    iconPath: "assets/images/png/youtube.webp",
                    label: "Youtube",
                  ),
                ),
              ),
              Container(
                width: screenwidth / len,
                child: InkWell(
                  onTap: () => launchURL(Uri.parse(Constants.faceBoolURL)),
                  child: buildMenuItem(
                    context,
                    bgColor: const Color(0xFFC4D6ED),
                    iconPath: "assets/images/png/facebook.webp",
                    label: "Facebook",
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildMenuItem(BuildContext context,
      {required Color bgColor,
      required String iconPath,
      required String label}) {
    return Container(
      height: 80,
      // width: screenwidth / len,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColor.colorwhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            spreadRadius: 0,
            offset: const Offset(0, 4),
            color: const Color.fromARGB(255, 59, 9, 64).withOpacity(0.25),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 40,
            width: 40,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Image.asset(iconPath),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 9, color: AppColor.colorBlack),
          ),
        ],
      ),
    );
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
          onSelectDate: (BuildContext context, String returnDate,
              List<SpecialDay> specialDay) {
            setState(() {
              selectedDate = returnDate;
              Navigator.of(context).pop();
            });
          },
          onMonthChange: (BuildContext context, int month, String monthName,
              String year) {},
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }

  formatTopButtons(buttonName, String icon, startColor, endColor) {
    return Container(
        height: 50,
        padding: EdgeInsets.only(right: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
              colors: [startColor, endColor],
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                offset: Offset(
                  1.0,
                  1.0,
                ),
                blurRadius: 0.5,
                spreadRadius: 0.0,
              )
            ]),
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
                    color: const Color(0x80FFFFFF)),
                child: Image.asset(icon, height: 30, width: 30),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 5.0),
                child: appText(
                    text: buttonName,
                    style: AppStyle.txtFieldHeader.copyWith(
                        fontSize: 13, color: AppColor.colorLightBlack)),
              ),
            ),
          ],
        ));
  }

  buildGridViewLayout(Menu subMenu, double screenWidth, int len) {
    return formatcategoryroundstaticbuttontype(
        context, screenWidth, subMenu.image, subMenu.title, len, 10);
  }
}
