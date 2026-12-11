import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/AstroModelList.dart';
import 'package:makkalcalendar/models/JothidamInfoModel.dart';
import 'package:makkalcalendar/models/MathraModelList.dart';
import 'package:makkalcalendar/models/offline_common_data_model.dart';
import 'package:makkalcalendar/models/offline_extra_detail_json_model.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Jothidamsubcategory.dart';

class Jothidamcategory extends StatefulWidget {
  const Jothidamcategory({Key? key}) : super(key: key);

  @override
  _JothidamcategoryState createState() => _JothidamcategoryState();
}

class _JothidamcategoryState extends State<Jothidamcategory>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: Constants.listTab9.length,
      vsync: this,
    ); // 3 tabs
  }

  List<Color> gridcolors = [
    Color(0xFFFE8787),
    Color(0xFFFFA07A),
    Color(0xFFFF6F61),
    Color(0xFFFFD700),
    Color(0xFFFF4500),
    Color(0xFFFFAD60),
    Color(0xFFE25822),
    Color(0xFFF6C90E),
    Color(0xFFFF6347),
    Color(0xFFF4C430),
  ];

  List<Color> circlecolors = [
    Color(0xFFFFC3C3),
    Color(0xFFFFCFBC),
    Color(0xFFFFB7B0),
    Color(0xFFFFEB80),
    Color(0xFFFFA280),
    Color(0xFFFDD4AE),
    Color(0xFFF6cDBD),
    Color(0xFFFAE486),
    Color(0xFFF5AA9D),
    Color(0xFFF9E197),
  ];

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  final List<Widget> pages = [
    Jothidamtype(),
    Horaitype(),
    Marriagetype(),
    Astroangel(),
    Astrostar(),
    Rasikattam(),
    Thithi(),
    Rasitype(),
    Manthras(),
    Homangal(),
  ];

  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: Constants.listTab9.length,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            "Astrology Information",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColor.colorBlack,
              fontSize: 15,
            ),
          ),
          leading: IconButton(
            icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
            onPressed: () {
              Navigator.pop(context);
              // Your cancel action
            },
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Container(
              // padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(Constants.listTab9.length, (index) {
                    final tab = Constants.listTab9[index];
                    final isSelected = selectedTabIndex == index;
                    final gridcolor = gridcolors[index % gridcolors.length];
                    final circle = circlecolors[index % circlecolors.length];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedTabIndex = index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 1,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 50,
                              width: 50,
                              padding: isSelected ? EdgeInsets.all(5.0) : null,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: isSelected ? gridcolor : null,
                              ),
                              child: CircleAvatar(
                                // backgroundColor:
                                //     isSelected ? circlecolor : null,
                                backgroundColor: isSelected
                                    ? circle
                                    : Colors.white,
                                child: Image.asset(
                                  tab.image,
                                  height: isSelected ? 35 : 40,
                                  width: isSelected ? 35 : 40,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 60,
                              child: Text(
                                tab.title,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.anekTamil(
                                  fontSize: isSelected ? 8 : 8,
                                  color: isSelected
                                      ? AppColor.colorBlack
                                      : AppColor.colorBlack.withOpacity(0.8),
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColor.colorPrimary,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(5),
                                    topRight: Radius.circular(5),
                                  ),
                                ),
                                margin: const EdgeInsets.only(top: 4),
                                height: 3,
                                width: 30,
                              ),
                            Divider(color: AppColor.colorAppHint),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        body: pages[selectedTabIndex],
      ),
    );
  }
}

class Jothidamtype extends StatefulWidget {
  const Jothidamtype({Key? key}) : super(key: key);

  @override
  _JothidamtypeState createState() => _JothidamtypeState();
}

class _JothidamtypeState extends State<Jothidamtype> {
  RxString attributeName = ''.obs;
  int selectedindex = 0;
  bool isLoading = false;

  List<HoroAttributesData> offlineHoroAttributesList = [];
  List<HoroAttributesInfoData> offlineHoroAttributesInfoList = [];
  List<HoroAttributesInfoData> offlineAllHoroAttributesInfoList = [];

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle.loadString(
      'assets/json/commonDataJson/common_data.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> horoAttributesJson = data['horoAttributes'];
    // final List<dynamic> horoAttributesInfoJson = data['horoAttributesInfo'];

    setState(() {
      offlineHoroAttributesList = horoAttributesJson
          .map((json) => HoroAttributesData.fromJson(json))
          .toList();
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadArributesData();
  }

  loadArributesData() async {
    await loadOfflineCommonInfo();
    // filterAttributes(offlineHoroAttributesList.first.type.toString());
  }

  String text = 'அறிந்து கொள்ளுங்கள்';

  List<String> colors = [
    "assets/images/lookithome/astrology/rasimonth.png",
    "assets/images/lookithome/astrology/rasinatcha.png",
    "assets/images/lookithome/astrology/rasiyogam.png",
    "assets/images/lookithome/astrology/rasikaranam.png",
    "assets/images/lookithome/astrology/rasithithi.png",
    "assets/images/lookithome/astrology/rasicommon.png",
    "assets/images/lookithome/astrology/rasianayogam.png",
    "assets/images/lookithome/astrology/rasisamvathra.png",
  ];

  DateTime _selectedDate = DateTime.now();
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            // color: AppColor.silverBackground,r
            borderRadius: BorderRadius.circular(10),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics:
                NeverScrollableScrollPhysics(), // If nested inside another scroll
            itemCount: offlineHoroAttributesList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // change to 3 or 4 based on your design
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.8, // Adjust height/width ratio as needed
            ),
            itemBuilder: (context, index) {
              final isSelected = selectedindex == index;
              var item = offlineHoroAttributesList[index];

              return InkWell(
                onTap: () {
                  navigatePush(
                    context,
                    Jothidamsubcategory(typename: item.type!),
                  );
                },
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.colorPrimary
                        : AppColor.silverBackground,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? AppColor.colorPrimary
                          : const Color(0xFF808080),
                    ),
                    image: DecorationImage(
                      image: AssetImage(colors[index % colors.length]),
                    ),
                  ),
                  // padding:
                  //     const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  // child: Center(
                  //   child: Text(
                  //     offlineHoroAttributesList[index].type.toString(),
                  //     textAlign: TextAlign.center,
                  //     style: TextStyle(
                  //       fontWeight: FontWeight.bold,
                  //       fontSize: 13,
                  //       color: isSelected
                  //           ? AppColor.colorWhite
                  //           : const Color(0xFF808080),
                  //     ),
                  //   ),
                  // ),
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
    );
  }
}

class Horaitype extends StatefulWidget {
  const Horaitype({Key? key}) : super(key: key);

  @override
  _HoraitypeState createState() => _HoraitypeState();
}

class _HoraitypeState extends State<Horaitype> {
  List<JothidamInfoModel> listJothidamData = [];
  List<JothidamInfoModel> offlineMatchingDataList = [];
  List<JothidamInfoModel> offlineHoraiDataList = [];

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineJothidamInfo() async {
    final String response = await rootBundle.loadString(
      'assets/json/extraJson/jothidam.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> offlineHoraiDataList = data['horai'];

    setState(() {
      listJothidamData = offlineHoraiDataList
          .map((json) => JothidamInfoModel.fromJson(json))
          .toList();
    });
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineJothidamInfo();
    super.initState();
  }

  List<Color> gridcolors = [
    Color(0xFFFADAFF),
    Color(0xFFC9E2FE),
    Color(0xFFFFE2B4),
    Color(0xFFBAF2F1),
    Color(0xFFF2C2C2),
    Color(0xFFCAE1FF),
    Color(0xFFFDF894),
    Color(0xFFB2FFD2),
  ];

  List<Color> svgcolors = [
    Color(0xFF540C97),
    Color(0xFF2969AF),
    Color(0xFFAB7217),
    Color(0xFF0A9390),
    Color(0xFFFF5050),
    Color(0xFF115AB6),
    Color(0xFF585408),
    Color(0xFF055426),
  ];

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;
    return Column(
      children: [
        formattitle("ஹோரை"),
        Expanded(
          child: ListView.builder(
            itemCount: listJothidamData.length,
            itemBuilder: (context, index) {
              final item = listJothidamData[index];
              final gridcolor = gridcolors[index % gridcolors.length];
              final svgcolor =
                  svgcolors[index % svgcolors.length]; // Rotate colors safely

              return formatcolorcontainer(
                screenwidth,
                svgcolor,
                gridcolor,
                item.value,
                item.description,
              );
            },
          ),
        ),
      ],
    );
  }
}

class Marriagetype extends StatefulWidget {
  const Marriagetype({Key? key}) : super(key: key);

  @override
  _MarriagetypeState createState() => _MarriagetypeState();
}

class _MarriagetypeState extends State<Marriagetype> {
  List<JothidamInfoModel> listJothidamData = [];
  // List<JothidamInfoModel> offlineMatchingDataList = [];
  // List<JothidamInfoModel> offlineHoraiDataList = [];

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineJothidamInfo() async {
    final String response = await rootBundle.loadString(
      'assets/json/extraJson/jothidam.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> offlineMatchingDataList = data['marriagematching'];

    setState(() {
      listJothidamData = offlineMatchingDataList
          .map((json) => JothidamInfoModel.fromJson(json))
          .toList();
    });
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineJothidamInfo();
    super.initState();
  }

  List<Color> gridcolors = [
    Color(0xFFFADAFF),
    Color(0xFFC9E2FE),
    Color(0xFFFFE2B4),
    Color(0xFFBAF2F1),
    Color(0xFFF2C2C2),
    Color(0xFFCAE1FF),
    Color(0xFFFDF894),
    Color(0xFFB2FFD2),
  ];

  List<Color> svgcolors = [
    Color(0xFF540C97),
    Color(0xFF2969AF),
    Color(0xFFAB7217),
    Color(0xFF0A9390),
    Color(0xFFFF5050),
    Color(0xFF115AB6),
    Color(0xFF585408),
    Color(0xFF055426),
  ];

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;
    return Column(
      children: [
        formattitle("திருமண பொருத்தங்கள்"),
        Expanded(
          child: ListView.builder(
            itemCount: listJothidamData.length,
            itemBuilder: (context, index) {
              final item = listJothidamData[index];
              final gridcolor = gridcolors[index % gridcolors.length];
              final svgcolor = svgcolors[index % svgcolors.length];

              return formatcolorcontainer(
                screenwidth,
                svgcolor,
                gridcolor,
                item.value,
                item.description,
              );
            },
          ),
        ),
      ],
    );
  }
}

class Astroangel extends StatefulWidget {
  const Astroangel({Key? key}) : super(key: key);

  @override
  _AstroangelState createState() => _AstroangelState();
}

class _AstroangelState extends State<Astroangel> {
  List<Starandgod> starandgod = [];
  // List<Planetandstar> planetandstar = [];
  // List<Rasis> listRasi = [];
  // Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
    panchangamdefinition: '',
    panchangamAttributes: '',
    starandgod: [],
    planetandstar: [],
    kattam: Kattam(description: '', info: []),
    moonday: Kattam(description: '', info: []),
    rasi: [],
  );

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/astro.json',
    );

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      // if (objectJson == "starandgod") {
      starandgod = jsonResponse.starandgod;
      // }
      // if (objectJson == "planetandstar") {
      //   planetandstar = jsonResponse.planetandstar;
      // }
      // if (objectJson == "kattam") {
      // listData = jsonResponse.kattam;
      // }
      // if (objectJson == "moonday") {
      //   listData = jsonResponse.moonday;
      // }
      // if (objectJson == "rasi") {
      //   listRasi = jsonResponse.rasi;
      // }
    });

    // formatFilterData(dropdownvalue);
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        formattitle("கிரக தேவதைகள்"),
        Expanded(
          child: ListView.separated(
            itemCount: starandgod.length, // Replace with actual data count
            itemBuilder: (context, index) {
              var item = starandgod[index];
              return formatpatterncontainer(
                MediaQuery.of(context).size.width,
                item,
              );
            },
            separatorBuilder: (context, index) => SizedBox(
              height: 15, // Adjust the height as needed
            ),
          ),
        ),
      ],
    );
  }
}

class Astrostar extends StatefulWidget {
  const Astrostar({Key? key}) : super(key: key);

  @override
  _AstrostarState createState() => _AstrostarState();
}

class _AstrostarState extends State<Astrostar> {
  // List<Starandgod> starandgod = [];
  List<Planetandstar> planetandstar = [];
  // List<Rasis> listRasi = [];
  // Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
    panchangamdefinition: '',
    panchangamAttributes: '',
    starandgod: [],
    planetandstar: [],
    kattam: Kattam(description: '', info: []),
    moonday: Kattam(description: '', info: []),
    rasi: [],
  );

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/astro.json',
    );

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      // if (objectJson == "starandgod") {
      // starandgod = jsonResponse.starandgod;
      // }
      // if (objectJson == "planetandstar") {
      planetandstar = jsonResponse.planetandstar;
      // }
      // if (objectJson == "kattam") {
      // listData = jsonResponse.kattam;
      // }
      // if (objectJson == "moonday") {
      //   listData = jsonResponse.moonday;
      // }
      // if (objectJson == "rasi") {
      //   listRasi = jsonResponse.rasi;
      // }
    });

    // formatFilterData(dropdownvalue);
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        formattitle("கிரகங்கள் நட்சத்திரங்கள்"),
        Expanded(
          child: ListView.separated(
            itemCount: planetandstar.length, // Replace with actual data count
            itemBuilder: (context, index) {
              var item = planetandstar[index];
              return formattablepatterncontainer(
                MediaQuery.of(context).size.width,
                item,
              );
            },
            separatorBuilder: (context, index) => SizedBox(
              height: 15, // Adjust the height as needed
            ),
          ),
        ),
      ],
    );
  }
}

class Rasikattam extends StatefulWidget {
  const Rasikattam({Key? key}) : super(key: key);

  @override
  _RasikattamState createState() => _RasikattamState();
}

class _RasikattamState extends State<Rasikattam> {
  // List<Starandgod> starandgod = [];
  // List<Planetandstar> planetandstar = [];
  // List<Rasis> listRasi = [];
  Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
    panchangamdefinition: '',
    panchangamAttributes: '',
    starandgod: [],
    planetandstar: [],
    kattam: Kattam(description: '', info: []),
    moonday: Kattam(description: '', info: []),
    rasi: [],
  );

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/astro.json',
    );

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      // if (objectJson == "starandgod") {
      // starandgod = jsonResponse.starandgod;
      // }
      // if (objectJson == "planetandstar") {
      // planetandstar = jsonResponse.planetandstar;
      // }
      // if (objectJson == "kattam") {
      listData = jsonResponse.kattam;
      // }
      // if (objectJson == "moonday") {
      //   listData = jsonResponse.moonday;
      // }
      // if (objectJson == "rasi") {
      // listRasi = jsonResponse.rasi;
      // }
    });

    // formatFilterData(dropdownvalue);
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          children: [
            formattitle("12 ராசி கட்டங்கள்"),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                // color: AppColor.colorwhite,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                textAlign: TextAlign.left,
                listData.description,
                style: AppStyle.textStyleNormal.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: listData.info.length, // Replace with actual data count
              itemBuilder: (context, index) {
                var item = listData.info[index];
                return formatpatterncontainerinfo(
                  MediaQuery.of(context).size.width,
                  item,
                );
              },
              separatorBuilder: (context, index) => SizedBox(
                height: 15, // Adjust the height as needed
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Thithi extends StatefulWidget {
  const Thithi({Key? key}) : super(key: key);

  @override
  _ThithiState createState() => _ThithiState();
}

class _ThithiState extends State<Thithi> {
  // List<Starandgod> starandgod = [];
  // List<Planetandstar> planetandstar = [];
  // List<Rasis> listRasi = [];
  Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
    panchangamdefinition: '',
    panchangamAttributes: '',
    starandgod: [],
    planetandstar: [],
    kattam: Kattam(description: '', info: []),
    moonday: Kattam(description: '', info: []),
    rasi: [],
  );

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/astro.json',
    );

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      // if (objectJson == "starandgod") {
      //   starandgod = jsonResponse.starandgod;
      // }
      // if (objectJson == "planetandstar") {
      //   planetandstar = jsonResponse.planetandstar;
      // }
      // if (objectJson == "kattam") {
      listData = jsonResponse.moonday;
      // }
      // if (objectJson == "moonday") {
      //   listData = jsonResponse.moonday;
      // }
      // if (objectJson == "rasi") {
      //   listRasi = jsonResponse.rasi;
      // }
    });

    // formatFilterData(dropdownvalue);
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  List<Color> gridcolors = [
    Color(0xFFFADAFF),
    Color(0xFFC9E2FE),
    Color(0xFFFFE2B4),
    Color(0xFFBAF2F1),
    Color(0xFFF2C2C2),
    Color(0xFFCAE1FF),
    Color(0xFFFDF894),
    Color(0xFFB2FFD2),
  ];

  List<Color> svgcolors = [
    Color(0xFF540C97),
    Color(0xFF2969AF),
    Color(0xFFAB7217),
    Color(0xFF0A9390),
    Color(0xFFFF5050),
    Color(0xFF115AB6),
    Color(0xFF585408),
    Color(0xFF055426),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          children: [
            formattitle("திதி"),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                // color: AppColor.colorwhite,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                textAlign: TextAlign.left,
                listData.description,
                style: AppStyle.textStyleNormal.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: listData.info.length, // Replace with actual data count
              itemBuilder: (context, index) {
                var item = listData.info[index];
                final gridcolor = gridcolors[index % gridcolors.length];
                final svgcolor = svgcolors[index % svgcolors.length];
                return formatcolorcontainerthithi(
                  MediaQuery.of(context).size.width,
                  svgcolor,
                  gridcolor,
                  item.name,
                  item.desc,
                );
              },
              separatorBuilder: (context, index) => SizedBox(
                height: 15, // Adjust the height as needed
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Rasitype extends StatefulWidget {
  const Rasitype({Key? key}) : super(key: key);

  @override
  _RasitypeState createState() => _RasitypeState();
}

class _RasitypeState extends State<Rasitype> {
  // List<Starandgod> starandgod = [];
  // List<Planetandstar> planetandstar = [];
  List<Rasis> listRasi = [];
  // Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
    panchangamdefinition: '',
    panchangamAttributes: '',
    starandgod: [],
    planetandstar: [],
    kattam: Kattam(description: '', info: []),
    moonday: Kattam(description: '', info: []),
    rasi: [],
  );

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/astro.json',
    );

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      // if (objectJson == "starandgod") {
      // starandgod = jsonResponse.starandgod;
      // }
      // if (objectJson == "planetandstar") {
      //   planetandstar = jsonResponse.planetandstar;
      // }
      // if (objectJson == "kattam") {
      //   listData = jsonResponse.kattam;
      // }
      // if (objectJson == "moonday") {
      //   listData = jsonResponse.moonday;
      // }
      // if (objectJson == "rasi") {
      listRasi = jsonResponse.rasi;
      // }
    });

    // formatFilterData(dropdownvalue);
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        formattitle("ராசி"),
        Expanded(
          child: ListView.separated(
            itemCount: listRasi.length,
            itemBuilder: (context, index) {
              var item = listRasi[index];

              return formattablepatternrasi(
                MediaQuery.of(context).size.width,
                item,
              );
            },
            separatorBuilder: (context, index) => SizedBox(
              height: 15, // Adjust the height as needed
            ),
          ),
        ),
      ],
    );
  }
}

class Manthras extends StatefulWidget {
  const Manthras({Key? key}) : super(key: key);

  @override
  _ManthrasState createState() => _ManthrasState();
}

class _ManthrasState extends State<Manthras> {
  List<Planetsmantra> planetsmantra = [];

  MathraModelList jsonResponse = MathraModelList(planetsmantra: []);

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/extraJson/mantra.json',
    );

    jsonResponse = MathraModelList.fromJson(json.decode(jsonString));

    setState(() {
      planetsmantra = jsonResponse.planetsmantra;
    });
  }

  @override
  void initState() {
    // objectJson = widget.objectName;
    // screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        formattitle("மந்திரங்கள்"),
        Expanded(
          child: ListView.separated(
            itemCount: planetsmantra.length,
            itemBuilder: (context, index) {
              var item = planetsmantra[index];

              return formattablepatternmantra(
                MediaQuery.of(context).size.width,
                item,
              );
            },
            separatorBuilder: (context, index) => SizedBox(
              height: 15, // Adjust the height as needed
            ),
          ),
        ),
      ],
    );
  }
}

class Homangal extends StatefulWidget {
  const Homangal({Key? key}) : super(key: key);

  @override
  _HomangalState createState() => _HomangalState();
}

class _HomangalState extends State<Homangal> {
  bool isLoading = false;

  DateTime selectedDate = DateTime.now();

  List<OfflineExtraDetailModel> offlineExtraDetailJsonLis = [];
  List<String> offlineExtraDList = [];

  Future<void> loadOfflineCommonInfo() async {
    final String response = await rootBundle.loadString(
      'assets/json/extraJson/extras.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    // print(widget.objectName);

    setState(() {
      offlineExtraDList = List<String>.from(data["Homangal"]);
    });

    print("Offline Extra Detail List: ${offlineExtraDList.length}");

    // setState(() {
    //   offlineExtraDetailJsonLis =
    //       listjson.map((json) => ExtraDetailModel.fromJson(json)).toList();
    //   isLoading = false;
    // });
  }

  @override
  void initState() {
    offlineExtraDList.clear();
    loadOfflineCommonInfo();
    super.initState();
  }

  List<Color> gridcolors = [
    Color(0xFFFADAFF),
    Color(0xFFC9E2FE),
    Color(0xFFFFE2B4),
    Color(0xFFBAF2F1),
    Color(0xFFF2C2C2),
    Color(0xFFCAE1FF),
    Color(0xFFFDF894),
    Color(0xFFB2FFD2),
  ];

  List<Color> svgcolors = [
    Color(0xFF540C97),
    Color(0xFF2969AF),
    Color(0xFFAB7217),
    Color(0xFF0A9390),
    Color(0xFFFF5050),
    Color(0xFF115AB6),
    Color(0xFF585408),
    Color(0xFF055426),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        formattitle("ஹோமங்கள்"),
        Expanded(
          child: ListView.builder(
            itemCount: offlineExtraDList.length,
            itemBuilder: (context, index) {
              var item = offlineExtraDList[index];
              final gridcolor = gridcolors[index % gridcolors.length];
              final svgcolor = svgcolors[index % svgcolors.length];

              return formatcolorcontainerhomangal(
                MediaQuery.of(context).size.width,
                svgcolor,
                gridcolor,
                offlineExtraDList[index],
              );
            },
          ),
        ),
      ],
    );
  }
}

formattitle(String title) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 5),
    child: Center(
      child: Text(
        title,
        style: AppStyle.textStyleBold.copyWith(
          fontSize: 18,
          color: AppColor.colorPrimary,
        ),
      ),
    ),
  );
}

formatcolorcontainer(
  double screenwidth,
  Color svgcolor,
  Color gridcolor,
  String title,
  String desc,
) {
  return Container(
    width: screenwidth,
    decoration: BoxDecoration(
      color: gridcolor,
      borderRadius: BorderRadius.circular(10),
    ),
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(10),
    child: Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SizedBox(),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/topcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                // Image.asset(
                //   'assets/images/lookithome/bottomsvg/whatsapp.png',
                //   height: 25,
                //   width: 25,
                //   fit: BoxFit.contain,
                //   //  // optional color
                // )
              ],
            ),
            Container(
              child: Text(
                title,
                style: AppStyle.textStyleBold.copyWith(fontSize: 16),
              ),
            ),
            Container(
              child: Text(
                desc,
                textAlign: TextAlign.center,
                style: AppStyle.textStyleNormal.copyWith(fontSize: 12),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/leftcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/bottomcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/rightcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

formatpatterncontainer(double screenwidth, Starandgod item) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: AppColor.colorwhite,
            border: Border.all(color: AppColor.colorPrimary, width: 0.5),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          child: Row(
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Container(
                  child: Center(
                    child: Text(
                      item.star,
                      style: AppStyle.textStyleSemiBold.copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  child: Image.asset(
                    'assets/images/star/' + item.image,
                    height: 20,
                    width: 20,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  child: Text(
                    item.god,
                    style: AppStyle.textStyleSemiBold.copyWith(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2),
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.colorwhite,
            border: Border.all(color: AppColor.colorPrimary, width: 0.5),
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
          ),
          child: Text(
            item.temples,
            textAlign: TextAlign.center,
            style: AppStyle.textStyleMedium.copyWith(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

formattablepatterncontainer(double screenwidth, Planetandstar item) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: AppColor.colorwhite,
      border: Border.all(color: AppColor.colorGray, width: 0.3),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                child: Center(
                  child: Text(
                    item.planet,
                    style: AppStyle.textStyleBold.copyWith(
                      fontSize: 15,
                      color: AppColor.colorPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: AppColor.slidergrey,
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    fit: BoxFit.contain,
                    image: AssetImage('assets/images/planets/' + item.image),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                child: Text(
                  item.star,
                  style: AppStyle.textStyleNormal.copyWith(
                    fontSize: 12,
                    color: AppColor.colorPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Divider(color: AppColor.colorGray, height: 0.5),
        SizedBox(height: 10),
        Row(
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appText(
                    text: "கோவில்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  // Spacer(),
                  appText(
                    text: item.directions,
                    style: AppStyle.txtFieldValue.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 30,
              width: 2,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.darkGrey,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appText(
                    text: "மனைவி",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  // Spacer(),
                  appText(
                    text: item.directions,
                    style: AppStyle.textStyleNormal.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Divider(color: AppColor.colorGray, height: 0.5),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  appText(
                    text: "திசை",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  appText(
                    text: item.directions,
                    style: AppStyle.txtFieldValue.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 30,
              width: 2,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.darkGrey,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appText(
                    text: "வண்ணம்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  // Spacer(),
                  appText(
                    text: item.directions,
                    style: AppStyle.txtFieldValue.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

formatpatterncontainerinfo(double screenwidth, Info item) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          // height: 50,
          width: screenwidth,
          alignment: Alignment.center,
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.colorwhite,
            border: Border.all(color: AppColor.colorGray, width: 0.5),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          child: Text(
            item.name,
            style: AppStyle.textStyleSemiBold.copyWith(
              fontSize: 15,
              color: AppColor.colorPrimary,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.colorwhite,
            border: Border.all(color: AppColor.colorGray, width: 0.5),
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
          ),
          child: Text(
            item.desc,
            textAlign: TextAlign.center,
            style: AppStyle.textStyleMedium.copyWith(
              fontSize: 12,
              color: AppColor.colorLightBlack,
            ),
          ),
        ),
      ],
    ),
  );
}

formatcolorcontainerthithi(
  double screenwidth,
  Color svgcolor,
  Color gridcolor,
  String title,
  String desc,
) {
  return Container(
    width: screenwidth,
    decoration: BoxDecoration(
      color: gridcolor,
      borderRadius: BorderRadius.circular(10),
    ),
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(10),
    child: Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SizedBox(),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/topcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(svgcolor, BlendMode.srcIn),
                ),
              ],
            ),
            Container(
              child: Text(
                title,
                style: AppStyle.textStyleBold.copyWith(fontSize: 16),
              ),
            ),
            Container(
              child: Text(
                desc,
                textAlign: TextAlign.center,
                style: AppStyle.textStyleNormal.copyWith(fontSize: 12),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/leftcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/bottomcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/rightcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

formattablepatternrasi(double screenwidth, Rasis item) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(15),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: AppColor.colorwhite,
      border: Border.all(color: AppColor.colorGray, width: 0.3),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: AppColor.slidergrey,
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    fit: BoxFit.contain,
                    image: AssetImage('assets/images/rasi/rasi/' + item.icon),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                child: Center(
                  child: Text(
                    item.name,
                    style: GoogleFonts.anekTamil(
                      fontSize: 15,
                      color: AppColor.colorBlack,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            // Expanded(
            //     child: Container(
            //   child: Text(item.star,
            //       style: AppStyle.textStyleNormal.copyWith(
            //           fontSize: 12,
            //           color: AppColor.colorPrimary,
            //           fontWeight: FontWeight.w600)),
            // ))
          ],
        ),
        SizedBox(height: 10),
        Divider(color: AppColor.colorGray, height: 0.5),
        SizedBox(height: 10),
        Row(
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appText(
                    text: "நட்சத்திரம்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  // Spacer(),
                  appText(
                    text: item.star,
                    style: AppStyle.textStyleNormal.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 30,
              width: 2,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.darkGrey,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appText(
                    text: "கிரகம்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  // Spacer(),
                  appText(
                    text: item.planet,
                    style: AppStyle.textStyleNormal.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget formattablepatternmantra(double screenwidth, Planetsmantra item) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(15),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: AppColor.colorwhite,
      border: Border.all(color: AppColor.colorGray, width: 0.3),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title (Planet Name)
        Center(
          child: Text(
            item.planet,
            style: AppStyle.textStyleBold.copyWith(
              fontSize: 15,
              color: AppColor.colorBlack,
            ),
          ),
        ),

        // Divider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColor.colorGrayLight, height: 0.5),
        ),

        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  appText(
                    text: "நட்சத்திரம்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  appText(
                    text: item.god,
                    style: AppStyle.textStyleNormal.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 30,
              width: 2,
              margin: EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColor.colorGrayLight,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  appText(
                    text: "கிரகம்",
                    style: AppStyle.txtTitle.copyWith(
                      fontSize: 13,
                      color: AppColor.appbartitlecolor,
                    ),
                  ),
                  SizedBox(height: 5),
                  appText(
                    text: item.planet,
                    style: AppStyle.textStyleNormal.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColor.colorGrayLight, height: 0.5),
        ),

        // மூல மந்திரம்
        buildFieldBlock("மூல மந்திரம்", item.moolamantra),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColor.colorGrayLight, height: 0.5),
        ),

        // சோஸ்திரம்
        buildFieldBlock("சோஸ்திரம்", item.sosthiram),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColor.colorGrayLight, height: 0.5),
        ),

        // சோஸ்திரம் தமிழ்
        buildFieldBlock("சோஸ்திரம் தமிழ்", item.sosthiramtamil),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColor.colorGrayLight, height: 0.5),
        ),

        // காயத்ரி மந்திரம்
        buildFieldBlock("காயத்ரி மந்திரம்", item.gayathrimantra),
      ],
    ),
  );
}

// Helper block to reduce repeated code
Widget buildFieldBlock(String title, String value) {
  return Padding(
    padding: EdgeInsets.only(left: 5, right: 5, bottom: 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        appText(
          text: title,
          style: AppStyle.txtFieldHeader.copyWith(
            color: AppColor.colorsecondPrimary,
          ),
        ),
        appText(
          text: value,
          style: AppStyle.txtFieldValue.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

formatcolorcontainerhomangal(
  double screenwidth,
  Color svgcolor,
  Color gridcolor,
  String title,
) {
  return Container(
    width: screenwidth,
    decoration: BoxDecoration(
      color: gridcolor,
      borderRadius: BorderRadius.circular(10),
    ),
    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: EdgeInsets.all(10),
    child: Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SizedBox(),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/topcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
              ],
            ),
            Container(
              child: Text(
                title,
                style: AppStyle.textStyleSemiBold.copyWith(fontSize: 13),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/leftcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/bottomcenter.svg',
                  height: 20,
                  width: 25,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
                SvgPicture.asset(
                  'assets/images/lookithome/bottomsvg/rightcorner.svg',
                  height: 40,
                  width: 40,
                  // fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    svgcolor,
                    BlendMode.srcIn,
                  ), // optional color
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
