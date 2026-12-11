import 'dart:async';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart' as admob;
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/lookit/Alarm/alarm_list_page.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/controllers/get_benner_list_controller.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/RasiTableModel.dart';
import 'package:makkalcalendar/models/function/Categoryjsonmodal.dart';
import 'package:makkalcalendar/models/function/functionmodal.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountscreen.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Add_alaram.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Jothidamcategory.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Maniyadipalan.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Marriageaspect.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Marriagenatchathiram.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Numerlogy.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Pallivilumpalan.dart';
import 'package:makkalcalendar/views/lookit/Calender/Chandrastamamlayout.dart';
import 'package:makkalcalendar/views/lookit/Calender/Daycalenderhome.dart';
import 'package:makkalcalendar/views/lookit/Calender/FestivalHoliday.dart';
import 'package:makkalcalendar/views/lookit/Calender/HoliDaypage.dart';
import 'package:makkalcalendar/views/lookit/Calender/PanjangamPage.dart';
import 'package:makkalcalendar/views/lookit/Calender/Religionfestivals.dart';
import 'package:makkalcalendar/views/lookit/Calender/Monthlycalender.dart';
import 'package:makkalcalendar/views/lookit/Calender/Panjangam.dart';
import 'package:makkalcalendar/views/lookit/Calender/SpecialDaysScreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:makkalcalendar/views/lookit/Calender/Virathamsection.dart';
import 'package:makkalcalendar/views/lookit/Calender/listcategories.dart';
import 'package:makkalcalendar/views/lookit/Firebasealarm/Alarmlistpage.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Pothupalantype.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasipalanmain.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasitypelist.dart';
import 'package:makkalcalendar/views/lookit/Templesection/birthtemple/numberlist.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigarangaltype.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topfestival.dart/topfestivallist.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topeightgods.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';

class CalenderHome extends StatefulWidget {
  const CalenderHome({super.key});

  @override
  _CalenderHomeState createState() => _CalenderHomeState();
}

class _CalenderHomeState extends State<CalenderHome>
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
    loadMonth();
    _loadBannerAd();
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

  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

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
  void dispose() {
    super.dispose();
    _bannerAd?.dispose();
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

  List<CategoryjsonModel> alltabs = [
    CategoryjsonModel(
      id: "224",
      title: "நாட்காட்டி",
      subtitle: "தின தகவல்",
      image: "assets/images/calenderimage/mklogo.webp",
    ),
    CategoryjsonModel(
      id: "224",
      title: "மாத காட்டி",
      subtitle: "மாத விவரம்",
      image: "assets/images/calenderimage/updates2.webp",
    ),
    CategoryjsonModel(
      id: "225",
      title: "பஞ்சாங்கம்",
      subtitle: "வேத கணிப்பு",
      image: "assets/images/calenderimage/panjangam.png",
    ),
    CategoryjsonModel(
      id: "226",
      title: "ராசிபலன்",
      subtitle: "",
      image: "assets/images/calenderimage/Entertainment.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "சந்திராஷ்டமம்",
      subtitle: "நாள் பலன்",
      image: "assets/images/calenderimage/chandrastamam.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "சுப நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/subanatkal.png",
    ),
    CategoryjsonModel(
      id: "227",
      title: "விரதம் நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/remedydays.png",
    ),
    CategoryjsonModel(
      id: "227",
      title: "வருட சிறப்பு நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/yearlyspcl.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "தமிழர் திருவிழா",
      subtitle: "",
      image: "assets/images/calenderimage/tamilfestivals.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "பிறந்த நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/birthdays.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "வரலாற்று சிறப்பு நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/yearlyleave.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "பண்டிகைகள்",
      subtitle: "",
      image: "assets/images/calenderimage/festivals.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "விடுமுறை நாட்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/holidays.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "அறிந்து கொள்வோம்",
      subtitle: "",
      image: "assets/images/calenderimage/mustknown.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "விசேஷ தகவல்",
      subtitle: "",
      image: "assets/images/calenderimage/specialdaydetail.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "ஜோதிட ஆலோசனை",
      subtitle: "",
      image: "assets/images/calenderimage/astrosugges.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "புகைப்பட தொகுப்பு",
      subtitle: "",
      image: "assets/images/calenderimage/gallery.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "பரிகார\nதகவல்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/parigramtemp.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "தமிழர் முக்கிய திருவிழா",
      subtitle: "",
      image: "assets/images/calenderimage/tamilfestive.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "கடவுள்\nதளங்கள்",
      subtitle: "",
      image: "assets/images/calenderimage/allgods.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "12 ராசிகளுக்கான கோவில்",
      subtitle: "",
      image: "assets/images/calenderimage/rasitemple.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "பிறந்த தேதிக்கான கோவில்",
      subtitle: "",
      image: "assets/images/calenderimage/birthday.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "இலக்கியம்",
      subtitle: "",
      image: "assets/images/calenderimage/ilakkiyam.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "திருக்குறள்",
      subtitle: "",
      image: "assets/images/calenderimage/thirukkural.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "சிவக்குறிப்பு",
      subtitle: "",
      image: "assets/images/calenderimage/sivakurippugal.webp",
    ),
    CategoryjsonModel(
      id: "227",
      title: "ஆன்மீக\nபெரியோர்",
      subtitle: "",
      image: "assets/images/calenderimage/astrogeneious.webp",
    ),
  ];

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

  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              AppImage.lookitmklogo,
              fit: BoxFit.contain,
              // width: ,
              height: 30,
            ),
            SizedBox(width: 5),
            Text(
              "மக்கள் நாட்காட்டி",
              style: GoogleFonts.anekTamil(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColor.colorBlack,
              ),
            ),
          ],
        ),
        actions: [
          // InkWell(
          //   onTap: () {
          //     showComingSoonPopup(context);
          //     // navigatePush(context, const AlarmListPage());
          //     // navigatePush(context, AlarmListdetails());
          //   },
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(horizontal: 5),
          //     child: Image.asset(AppImage.lookitclock,
          //         fit: BoxFit.contain, width: 30, height: 30),
          //   ),
          // ),
          // InkWell(
          //     onTap: () {
          //       // Handle notification tap
          //       navigatePush(context, const NotificationListPage());
          //     },
          //     child: NotificationIcon()),
          // GestureDetector(
          //   onTap: () {
          //     if (!Constants.isLoggedIn) {
          //       showLoginBottomSheet();
          //     } else {
          //       navigatePush(context, Accountscreen());
          //     }
          //   },
          //   child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 5),
          //       child: ClipOval(
          //         child: CachedNetworkImage(
          //           imageUrl: Constants.strprofileicon,
          //           width: 30,
          //           height: 30,
          //           fit: BoxFit.cover,
          //           fadeInDuration: const Duration(milliseconds: 500),
          //           placeholder: (context, url) => Container(
          //             width: 30,
          //             height: 30,
          //             decoration: const BoxDecoration(
          //               shape: BoxShape.circle,
          //               color: Colors.grey,
          //             ),
          //             child: const Center(
          //               child: CircularProgressIndicator(strokeWidth: 2),
          //             ),
          //           ),

          //           // ❌ Error fallback
          //           errorWidget: (context, url, error) => Image.asset(
          //             width: 30,
          //             height: 30,
          //             AppImage.lookitprofile,
          //             fit: BoxFit.cover,
          //           ),
          //         ),
          //       )),
          // )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            InkWell(
              onTap: () {
                navigatePush(
                  context,
                  DayCalendarHome(
                    mainDate: AppDateUtils.getCurrentTime(
                      AppDateUtils.DatePattern10,
                    ),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  // boxShadow: [
                  //   BoxShadow(
                  //       spreadRadius: 0,
                  //       blurRadius: 5,
                  //       offset: Offset(0, 2),
                  //       color: AppColor.colorAppHint)
                  // ],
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
            ),
            // SizedBox(height: 5),
            labeltitle("நட்சத்திர நாட்கள்", 14),
            // loadpartialboxlayout(context, alltabs),
            loadpartialboxlaynewout(context, alltabs, selectedDate),
            admob.NativeAdExample(),
            labeltitle("சிறப்பு நாட்கள்", 14),
            loadsixcategorybox(
              context,
              alltabs[5],
              alltabs[6],
              alltabs[7],
              null,
            ),

            SizedBox(height: 5),
            labeltitle("திருநாள் தொகுப்பு", 14),
            loadfivecategorybox(
              context,
              alltabs[8],
              alltabs[9],
              alltabs[10],
              alltabs[11],
              alltabs[12],
            ),
            admob.NativeAdExample(),
            SizedBox(height: 5),
            loadsivacontainer(context),
            // labeltitle("ஜோதிட தகவல் உலகம்", 14),
            // loadsixcategorybox(
            //     context, alltabs[13], alltabs[14], alltabs[15], alltabs[16]),
            SizedBox(height: 5),
            admob.NativeAdExample(),
            labeltitle("பரிகாரம் கோவில் ● வழிகாட்டி", 14),
            loadfivecategorybox(
              context,
              alltabs[17],
              alltabs[18],
              alltabs[19],
              alltabs[20],
              alltabs[21],
            ),

            SizedBox(height: 5),
            labeltitle("அறிந்து கொள்ளுங்கள்", 14),
            loadsixcategorybox(
              context,
              alltabs[22],
              alltabs[23],
              alltabs[24],
              alltabs[25],
            ),
            const SizedBox(height: 10),

            if (_isBannerAdReady && _bannerAd != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Center(
                  child: SizedBox(
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  ),
                ),
              ),
            // // Google AdMob Native Ad
            // YourExistingBannerAdWidget(),

            // Expanded(
            //   child: SingleChildScrollView(
            //     child: Container(
            //       padding: EdgeInsets.only(top: 10, bottom: 10),
            //       child: Wrap(
            //           children: List.generate(listMenus.length, (index) {
            //         return InkWell(
            //             onTap: () {},
            //             child: buildGridViewLayout(
            //                 listMenus[index], screenWidth, 4));
            //       })),
            //     ),
            //   ),
            // ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  loadpartialboxlayout(
    BuildContext context,
    List<CategoryjsonModel> offlinejsoncateegoryList,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      child: Column(
        children: [
          // FIRST ROW
          Row(
            children: [
              Expanded(
                child: box(
                  context,
                  offlinejsoncateegoryList[0],
                  offlinejsoncateegoryList[0].title,
                  14,
                  offlinejsoncateegoryList[0].subtitle,
                  offlinejsoncateegoryList[0].image,
                  70,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: box(
                  context,
                  offlinejsoncateegoryList[1],
                  offlinejsoncateegoryList[1].title,
                  14,
                  offlinejsoncateegoryList[1].subtitle,
                  monthimage(selectedDate),
                  70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // SECOND ROW — wrap the left column in a fixed-height Container
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    box(
                      context,
                      offlinejsoncateegoryList[2],
                      offlinejsoncateegoryList[2].title,
                      14,
                      offlinejsoncateegoryList[2].subtitle,
                      offlinejsoncateegoryList[2].image,
                      70,
                    ),
                    const SizedBox(height: 10),
                    box(
                      context,
                      offlinejsoncateegoryList[4],
                      offlinejsoncateegoryList[4].title,
                      13,
                      offlinejsoncateegoryList[4].subtitle,
                      offlinejsoncateegoryList[4].image,
                      70,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: box2(
                  context,
                  offlinejsoncateegoryList[3],
                  offlinejsoncateegoryList[3].title,
                  offlinejsoncateegoryList[3].subtitle,
                  offlinejsoncateegoryList[3].image,
                  150,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String monthimage(String month) {
  final mm = month.split("-")[1];

  switch (mm) {
    case "01":
      return AppImage.lookitjan;
    case "02":
      return AppImage.lookitfeb;
    case "03":
      return AppImage.lookitmar;
    case "04":
      return AppImage.lookitapr;
    case "05":
      return AppImage.lookitmay;
    case "06":
      return AppImage.lookitjun;
    case "07":
      return AppImage.lookitjul;
    case "08":
      return AppImage.lookitaug;
    case "09":
      return AppImage.lookitsep;
    case "10":
      return AppImage.lookitoct;
    case "11":
      return AppImage.lookitnov;
    case "12":
      return AppImage.lookitdec;
    default:
      return AppImage.lookitjan;
  }
}

Widget loadpartialboxlayout1(
  BuildContext context,
  List<CategoryjsonModel> offlinejsoncateegoryList,
  String selectedDate,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    child: Column(
      children: [
        // FIRST ROW
        Row(
          children: [
            Expanded(
              child: categoryBox(
                context: context,
                item: offlinejsoncateegoryList[0],
                imgpath: offlinejsoncateegoryList[0].image,
                fontsize: 13,
                height: 70,
                useGradient: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: categoryBox(
                context: context,
                item: offlinejsoncateegoryList[1],
                fontsize: 13,
                imgpath: monthimage(selectedDate),
                height: 70,
                useGradient: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // SECOND ROW
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  categoryBox(
                    context: context,
                    item: offlinejsoncateegoryList[2],
                    fontsize: 13,
                    imgpath: offlinejsoncateegoryList[2].image,
                    height: 70,
                    useGradient: true,
                  ),
                  const SizedBox(height: 10),
                  categoryBox(
                    context: context,
                    item: offlinejsoncateegoryList[4],
                    fontsize: 12,
                    imgpath: offlinejsoncateegoryList[4].image,
                    height: 70,
                    useGradient: true,
                    // slightly smaller title in your original code — keep appearance via item/title font size in categoryBox
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: categoryBox(
                context: context,
                item: offlinejsoncateegoryList[3],
                fontsize: 14,
                imgpath: offlinejsoncateegoryList[3].image,
                height: 150,
                useBackgroundImage:
                    true, // this emulates your old box2 behavior
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget loadpartialboxlaynewout(
  BuildContext context,
  List<CategoryjsonModel> offlinejsoncateegoryList,
  String selectedDate,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    child: LayoutBuilder(
      builder: (context, constraints) {
        double gap = 10;
        double itemWidth = (constraints.maxWidth - gap) / 2;

        return Column(
          children: [
            // FIRST ROW
            Row(
              children: [
                SizedBox(
                  width: itemWidth,
                  child: categoryBox(
                    context: context,
                    item: offlinejsoncateegoryList[0],
                    imgpath: offlinejsoncateegoryList[0].image,
                    fontsize: 13,
                    height: 70,
                    useGradient: true,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: itemWidth,
                  child: categoryBox(
                    context: context,
                    item: offlinejsoncateegoryList[1],
                    fontsize: 13,
                    imgpath: monthimage(selectedDate),
                    height: 70,
                    useGradient: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // SECOND ROW
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: Column(
                    children: [
                      categoryBox(
                        context: context,
                        item: offlinejsoncateegoryList[2],
                        fontsize: 13,
                        imgpath: offlinejsoncateegoryList[2].image,
                        height: 70,
                        useGradient: true,
                      ),
                      const SizedBox(height: 10),
                      categoryBox(
                        context: context,
                        item: offlinejsoncateegoryList[4],
                        fontsize: 12,
                        imgpath: offlinejsoncateegoryList[4].image,
                        height: 70,
                        useGradient: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: itemWidth,
                  child: categoryBox(
                    context: context,
                    item: offlinejsoncateegoryList[3],
                    fontsize: 14,
                    imgpath: offlinejsoncateegoryList[3].image,
                    height: 150,
                    useBackgroundImage: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

Widget categoryBox({
  required BuildContext context,
  required CategoryjsonModel item,
  required double height,
  required String imgpath,
  required int fontsize,
  bool useBackgroundImage = false,
  bool useGradient = false,
}) {
  return InkWell(
    onTap: () {
      if (item.title == "நாட்காட்டி") {
        navigatePush(
          context,
          DayCalendarHome(
            mainDate: AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
          ),
        );
      } else if (item.title == "மாத காட்டி") {
        navigatePush(context, MonthCalendarPage());
      } else if (item.title == "ராசிபலன்") {
        navigatePush(context, Rasipalanmain());
      } else if (item.title == "பஞ்சாங்கம்") {
        navigatePush(
          context,
          PanjangamPage(
            mainDate: AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
          ),
        );
      } else if (item.title == "சந்திராஷ்டமம்") {
        navigatePush(context, Chandrastamamlayout());
      }
    },
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        gradient: useGradient
            ? const LinearGradient(
                colors: [Color(0xFFFFF5EC), Color(0xFFDAEAFB)],
              )
            : null,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
        image: useBackgroundImage
            ? DecorationImage(
                image: AssetImage(AppImage.lookitrasipalan),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              )
            : null,
      ),
      child: item!.title! == "ராசிபலன்"
          ? null
          : Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 5.0,
                      bottom: 5.0,
                      left: 5.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.anekTamil(
                            fontSize: fontsize.toDouble(),
                            fontWeight: FontWeight.w700,
                            color: AppColor.colorBlack,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: GoogleFonts.anekTamil(
                            fontSize: 11,
                            color: AppColor.colorBlack.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.asset(imgpath),
                    ),
                  ),
                ),
              ],
            ),
    ),
  );
}

loadfivecategorybox(
  BuildContext context,
  CategoryjsonModel item1,
  CategoryjsonModel item2,
  CategoryjsonModel item3,
  CategoryjsonModel item4,
  CategoryjsonModel item5,
) {
  return Container(
    child: Column(
      children: [
        // FIRST ROW
        Row(
          children: [
            Expanded(child: formatcategorysquare(context, item1)),
            Expanded(child: formatcategorysquare(context, item2)),
            Expanded(child: formatcategorysquare(context, item3)),
          ],
        ),

        // SECOND ROW — wrap the left column in a fixed-height Container
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: formatcategorylargebox(context, item4)),
              Expanded(child: formatcategorylargebox(context, item5)),
            ],
          ),
        ),
      ],
    ),
  );
}

loadsivacontainer(BuildContext context) {
  return Container(
    color: Color(0xFF061129),
    child: Column(
      children: [
        // Expanded(
        //     child:
        Container(
          height: 180,
          width: double.maxFinite,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppImage.lookitsivacontainer),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // Row 1: Item 1 & 2
              Row(
                children: [
                  Expanded(
                    child: buildBox(
                      text: "ஜோதிட தகவல்கள்",
                      imgpath: "assets/images/calenderimage/astroimafo.webp",
                      callback: () {
                        navigatePush(context, Jothidamcategory());
                      },
                      color: Color(0xFFA370D2),
                    ),
                  ),
                  Expanded(
                    child: buildBox(
                      text: "பரிகாரங்கள்",
                      imgpath: "assets/images/calenderimage/parigarams.png",
                      callback: () {
                        navigatePush(
                          context,
                          Notificationlistscreen(type: "பரிகாரங்கள்"),
                        );
                      },
                      color: Color(0xFFF19350),
                    ),
                  ),
                ],
              ),
              // Row 2: Item 3 & 4

              // Row 3 & 4 combined: Item 5+6 (left), Item 7 (right, tall)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        buildBox(
                          text: "பலன்கள்",
                          imgpath: "assets/images/calenderimage/palankal.png",
                          callback: () {
                            navigatePush(
                              context,
                              Notificationlistscreen(type: "பலன்கள்"),
                            );
                          },
                          color: Color(0xFFEB6776),
                        ),
                        buildBox(
                          text: "இன்றைய சிறப்பு",
                          imgpath:
                              "assets/images/calenderimage/astrlogyicon.png",
                          callback: () {
                            navigatePush(
                              context,
                              Notificationlistscreen(type: "இன்றைய சிறப்பு"),
                            );
                          },
                          color: Color(0xFF8D7FDB),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: buildBox(
                      text: "marriage",
                      imgpath: "assets/images/calenderimage/marriagematch.png",
                      callback: () {
                        navigatePush(context, Marriagenatchathiram());
                      },
                      height: 175,
                    ), // double height
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: buildBox(
                      text: "மனையடி சாஸ்திரம்",
                      imgpath: "assets/images/calenderimage/maniyadiicon.png",
                      callback: () {
                        navigatePush(context, Maniyadipalan());
                      },
                      color: Color(0xFFBA68C8),
                    ),
                  ),
                  Expanded(
                    child: buildBox(
                      text: "பல்லி விழும் பலன்கள்",
                      imgpath: "assets/images/calenderimage/pallivilum.webp",
                      callback: () {
                        navigatePush(context, Pallivilumpalan());
                      },
                      color: Color(0xFF3C1642),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: buildBox(
                      text: "எண் கணிதம்",
                      imgpath: "assets/images/calenderimage/numberastro.png",
                      callback: () {
                        navigatePush(context, Numerlogy());
                      },
                      color: Color(0xFF181642),
                    ),
                  ),
                  Expanded(
                    child: buildBox(
                      text: "அதிர்ஷ்ட எண் & கல்",
                      imgpath: "assets/images/calenderimage/luckystone.png",
                      callback: () {
                        navigatePush(
                          context,
                          Pothupalantype(
                            object: "luckystone",
                            title: "அதிர்ஷ்ட எண் & கல்",
                          ),
                        );
                      },
                      color: Color(0xFF965211),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget buildBox({
  String text = "",
  String imgpath = "",
  double height = 85,
  required VoidCallback callback,
  Color? color,
}) {
  return GestureDetector(
    onTap: callback,
    child: Container(
      height: height,
      alignment: Alignment.center,
      margin: EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [Color(0xFFFFF5EC), Color(0xFFDAEAFB)],
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 10),
          text == "marriage"
              ? Image.asset(
                  "assets/images/calenderimage/thirumanm.png",
                  height: 30,
                  fit: BoxFit.contain,
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    SvgPicture.asset(
                      AppImage.lookitcontainlabel,
                      color: color,
                      height: 20,
                      width: 30,
                    ),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anekTamil(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.colorwhite,
                      ),
                    ),
                  ],
                ),
          // SizedBox(height: 5),
          Container(
            padding: text == "marriage"
                ? null
                : EdgeInsets.symmetric(vertical: 4),
            child: Image.asset(
              imgpath,
              height: text == "marriage" ? 135 : 45,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    ),
  );
}

loadsixcategorybox(
  BuildContext context,
  CategoryjsonModel item1,
  CategoryjsonModel item2,
  CategoryjsonModel item3,
  CategoryjsonModel? item4,
) {
  return Container(
    child: Column(
      children: [
        // FIRST ROW
        Row(
          children: [
            item1.isBlank!
                ? SizedBox()
                : Expanded(child: formatcategoryrounded(context, item1)),
            item2.isBlank!
                ? SizedBox()
                : Expanded(child: formatcategoryrounded(context, item2)),
            item3.isBlank!
                ? SizedBox()
                : Expanded(child: formatcategoryrounded(context, item3)),
            item4 == null || item4.isBlank!
                ? SizedBox()
                : Expanded(child: formatcategoryrounded(context, item4)),
          ],
        ),
      ],
    ),
  );
}

Widget box2(
  BuildContext context,
  CategoryjsonModel item,
  String title,
  String subtitle,
  String imgpath,
  double height,
) {
  return Container(
    height: height,
    decoration: BoxDecoration(
      color: Color(0xFFF6F6F6),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.black12),
      image: DecorationImage(
        image: AssetImage(AppImage.lookitrasipalan),
        fit: BoxFit.contain,
        alignment: Alignment.centerRight,
      ),
    ),
  );
}

Widget box(
  BuildContext context,
  CategoryjsonModel item,
  String title,
  int size,
  String subtitle,
  String imgpath,
  double height,
) {
  return Container(
    height: height,
    decoration: BoxDecoration(
      color: Color(0xFFF6F6F6),
      gradient: LinearGradient(colors: [Color(0xFFFFF5EC), Color(0xFFDAEAFB)]),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.black12),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.only(top: 5.0, bottom: 5.0, left: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.anekTamil(
                    fontSize: size.toDouble(),
                    fontWeight: FontWeight.w700,
                    color: AppColor.colorBlack,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  item.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: AppColor.colorBlack.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: 5.0, bottom: 5.0, right: 5.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              // alignment: Alignment.bottomRight,
              child: Image.asset(
                imgpath,
                // width: 50,
                // height: 50,
                // fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget labeltitle(String title, double fontsize) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Image.asset(
        //   AppImage.lookitleftlabel,
        //   width: 80,
        //   // height: 25,
        // ),
        // const SizedBox(width: 5),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              // Smooth horizontal gradient from very light (left) to dark blue (right)
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.white, // very light (left)
                  Color(0xFFB6C6D6), // mid
                  Color(0xFF5B7189), // mid-dark
                  Color(0xFF223B55),
                  // dark (right)
                ],
                stops: [0.0, 0.35, 0.7, 1.0],
              ),
            ),
            alignment: Alignment.centerRight,
            child: Container(
              height: 13,
              width: 5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  bottomLeft: Radius.circular(50),
                  topRight: Radius.circular(5),
                  bottomRight: Radius.circular(5),
                ),
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFF3D5A80),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Color(0xFFE5E2E2), width: 1),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
          child: Text(
            title,
            style: GoogleFonts.anekTamil(
              fontSize: fontsize,
              fontWeight: FontWeight.w600,
              color: AppColor.colorwhite,
            ),
          ),
        ),
        // const SizedBox(width: 5),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              // Smooth horizontal gradient from very light (left) to dark blue (right)
              gradient: const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  Colors.white, // very light (left)
                  Color(0xFFB6C6D6), // mid
                  Color(0xFF5B7189), // mid-dark
                  Color(0xFF223B55), // dark (right)
                ],
                stops: [0.0, 0.35, 0.7, 1.0],
              ),
            ),
            alignment: Alignment.centerLeft,
            child: Container(
              height: 13,
              width: 5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                  topLeft: Radius.circular(5),
                  bottomLeft: Radius.circular(5),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

formatcategoryrounded(BuildContext context, CategoryjsonModel categoryModel) {
  return InkWell(
    onTap: () {
      if (categoryModel.title == "சுப நாட்கள்") {
        navigatePush(context, Subanatakal());
      } else if (categoryModel.title == "விரதம் நாட்கள்") {
        navigatePush(context, Virathamsection());
      } else if (categoryModel.title == "வருட சிறப்பு நாட்கள்") {
        navigatePush(
          context,
          ListCategories(
            strName: 'வருட சிறப்பு நாட்கள்',
            strType: 'வருட சிறப்பு நாட்கள்',
          ),
        );
      } else if (categoryModel.title == "திருக்குறள்") {
        navigatePush(
          context,
          ListCategories(strName: 'திருக்குறள்', strType: 'திருக்குறள்'),
        );
      } else if (categoryModel.title == "இலக்கியம்") {
        navigatePush(
          context,
          ListCategories(strName: 'இலக்கியங்கள்', strType: 'இலக்கியங்கள்'),
        );
      } else if (categoryModel.title == "சிவக்குறிப்பு") {
        navigatePush(
          context,
          ListCategories(
            strName: 'சிவ குறிப்புகள்',
            strType: 'சிவ குறிப்புகள்',
          ),
        );
      } else if (categoryModel.title == "ஆன்மீக\nபெரியோர்") {
        navigatePush(
          context,
          ListCategories(
            strName: 'ஆன்மீக பெரியோர்கள்',
            strType: 'ஆன்மீக பெரியோர்கள்',
          ),
        );
      }
    },
    child: Container(
      height: 110,
      padding: EdgeInsets.all(5.0),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        // mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Color(0xFFF6F6F6),
              border: Border.all(
                width: 1,
                color: AppColor.colorBlack.withOpacity(0.1),
              ),
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(8),
            child: Center(
              child: Image.asset(
                categoryModel.image,
                // height: 30,
                // width: 30,
              ),
            ),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                categoryModel.title,
                style: GoogleFonts.anekTamil(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack.withOpacity(0.8),
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

formatcategorysquare(BuildContext context, CategoryjsonModel categoryModel) {
  return GestureDetector(
    onTap: () {
      if (categoryModel.title == "சுப நாட்கள்") {
        navigatePush(context, Subanatakal());
      } else if (categoryModel.title == "விரதம் நாட்கள்") {
        navigatePush(context, Virathamsection());
      } else if (categoryModel.title == "தமிழர் முக்கிய திருவிழா") {
        navigatePush(context, Topfestivallist());
      } else if (categoryModel.title == "பரிகார\nதகவல்கள்") {
        navigatePush(context, Parigaramdistrictlist());
      } else if (categoryModel.title == "கடவுள்\nதளங்கள்") {
        navigatePush(context, Topeightgods());
      } else if (categoryModel.title == "தமிழர் திருவிழா") {
        navigatePush(
          context,
          FestivalHoliday(object: "HinduFestivals", name: "தமிழர் திருவிழா"),
        );
      } else if (categoryModel.title == "பிறந்த நாட்கள்") {
        navigatePush(
          context,
          SpecialDaysScreen(object: "birthdays", name: "பிறந்த நாட்கள்"),
        );
      } else if (categoryModel.title == "வரலாற்று சிறப்பு நாட்கள்") {
        navigatePush(
          context,
          SpecialDaysScreen(
            object: "specialDays",
            name: "வரலாற்று சிறப்பு நாட்கள்",
          ),
        );
      }
    },
    child: Container(
      height: 110,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        // mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              // color: Color(0xFFF6F6F6),
              image: DecorationImage(image: AssetImage(categoryModel.image)),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                width: 1,
                color: AppColor.colorBlack.withOpacity(0.1),
              ),
            ),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                categoryModel.title,
                style: GoogleFonts.anekTamil(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack.withOpacity(0.8),
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

formatcategorystatic(
  String imgpath,
  String title,
  double fontsize,
  double screenWidth,
  double len,
) {
  return Container(
    // color: AppColor.appbartitlecolor,
    width: screenWidth / len,
    // height: 60,
    // margin: EdgeInsets.symmetric(horizontal: 5.0),
    child: Container(
      padding: EdgeInsets.all(5.0),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Color(0xFFF6F6F6),
              border: Border.all(
                width: 1,
                color: AppColor.colorBlack.withOpacity(0.1),
              ),
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(8),
            child: Center(
              child: Image.asset(
                imgpath,
                // height: 30,
                // width: 30,
              ),
            ),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack.withOpacity(0.6),
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

//  if (godbytemple[index].object ==
//                                           "calenderconnectedtemple") {
//                                         navigatePush(
//                                             context, Mkconnectedlist());
//                                       } else if (godbytemple[index].object ==
//                                           "tamilnadutemples") {
//                                         navigatePush(
//                                             context, Templedistrictlist());
//                                       } else if (godbytemple[index].object ==
//                                           "parikarathalangal") {
//
//                                       } else if (godbytemple[index].object ==
//                                           "toptnfestivals") {

//                                       } else if (godbytemple[index].object ==
//                                           "godthalangal") {
//                                         navigatePush(context, Topeightgods());
//                                       } else if (godbytemple[index].object ==
//                                           "birthtemple") {
//                                         navigatePush(context, Numberlist());
//                                       }

formatcategorylargebox(BuildContext context, CategoryjsonModel categoryModel) {
  return GestureDetector(
    onTap: () {
      if (categoryModel.title == "12 ராசிகளுக்கான கோவில்") {
        navigatePush(
          context,
          Rasitypelist(
            pagetitle: categoryModel.title,
            Rasitypelist3: "rasitemple",
          ),
        );
      } else if (categoryModel.title == "பிறந்த தேதிக்கான கோவில்") {
        navigatePush(context, Numberlist());
      } else if (categoryModel.title == "பண்டிகைகள்") {
        navigatePush(
          context,
          Religionfestivals(name: categoryModel.title, object: ""),
        );
      } else if (categoryModel.title == "விடுமுறை நாட்கள்") {
        navigatePush(
          context,
          Holidayspage(name: categoryModel.title, object: ""),
        );
      }
    },
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        // mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            // width: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Color(0xFFF6F6F6),
              image: DecorationImage(
                image: AssetImage(categoryModel.image),
                fit: BoxFit.cover,
              ),
            ),
            padding: EdgeInsets.all(8),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                categoryModel.title,
                style: GoogleFonts.anekTamil(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack.withOpacity(0.8),
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}
