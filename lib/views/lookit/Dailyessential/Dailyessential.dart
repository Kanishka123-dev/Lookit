import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Agecalculator.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Bmicalculator.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Fuelprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Goldprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Rtodetails.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/StoryViewer.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Unityconveter.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Vegetableprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/test.dart';

class Dailyessential extends StatefulWidget {
  final String pagename;
  const Dailyessential({Key? key, required this.pagename}) : super(key: key);

  @override
  _DailyessentialState createState() => _DailyessentialState();
}

class _DailyessentialState extends State<Dailyessential> {
  List<Menu> listMenus = [];
  late CarouselController outerCarouselController;
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    outerCarouselController = CarouselController();
    formatMenuList();
    // final box = Hive.box('appBox');

    // APIConfig.authToken = PreferenceManager.getPrefAccessToken();

    // if (APIConfig.authToken == "") {
    //   box.put('isloggedin', false);
    //   print("not logged in");
    // } else {
    //   box.put('isloggedin', true);
    //   print("logged in");
    // }

    _bannerAd = AdMobHelper.createBannerAdDailyessential(
      onLoaded: () {
        setState(() {
          _isBannerAdReady = true;
        });
      },
      onFailed: (error) {
        debugPrint("Banner Failed: $error");
      },
    )..load();
    AdMobHelper.loadInterstitialarticle();
  }

  formatMenuList() async {
    listMenus.add(Menu(
        title: "Fuel Price",
        image: "assets/images/categoryicon/petrolprice.webp",
        object: "fuelprice"));
    listMenus.add(Menu(
        title: "Gold price",
        image: "assets/images/categoryicon/goldprice.webp",
        object: "goldprice"));
    listMenus.add(Menu(
        title: "Vegetable Price",
        image: "assets/images/categoryicon/vegetable.png",
        object: "vegetableprice"));
    listMenus.add(Menu(
        title: "RTO Details",
        image: "assets/images/categoryicon/rtodetail.webp",
        object: "rtodetails"));
    listMenus.add(Menu(
        title: "BMI Calculator",
        image: "assets/images/categoryicon/bmincon.webp",
        object: "bmicalculator"));
    listMenus.add(Menu(
        title: "Age Calculator",
        image: "assets/images/categoryicon/agecalc.webp",
        object: "agecalculator"));
    listMenus.add(Menu(
        title: "Unit converter",
        image: "assets/images/categoryicon/uniticon.webp",
        object: "unitconverter"));
  }

  List<StoryModel> stories = [
    StoryModel(
      url: 'https://picsum.photos/500',
      type: StoryType.image,
    ),
    StoryModel(
      url:
          'http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      type: StoryType.video,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            widget.pagename,
            style: GoogleFonts.anekTamil(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: AppColor.colorBlack),
          ),
          leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          )),
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                // SizedBox(
                //   height: 150,
                //   child: ListView.builder(
                //     scrollDirection: Axis.horizontal,
                //     itemCount: stories.length,
                //     itemBuilder: (context, index) {
                //       final story = stories[index];

                //       return GestureDetector(
                //         onTap: () {
                //           Navigator.push(
                //             context,
                //             MaterialPageRoute(
                //               builder: (_) =>
                //                   StoryViewer(startIndex: 0, stories: stories),
                //             ),
                //           );
                //         },
                //         child: Padding(
                //           padding: const EdgeInsets.all(8),
                //           child: Container(
                //             width: 90,
                //             decoration: BoxDecoration(
                //               shape: BoxShape.circle,
                //               border: Border.all(
                //                 width: 3,
                //                 color: story.isSeen
                //                     ? Colors.grey
                //                     : Colors.pinkAccent,
                //               ),
                //             ),
                //             child: ClipOval(
                //               child: Image.network(
                //                 story.url,
                //                 fit: BoxFit.cover,
                //               ),
                //             ),
                //           ),
                //         ),
                //       );
                //     },
                //   ),
                // ),

                // Constants.outerimages.isEmpty
                //     ? const SizedBox()
                //     : OuterBannerSlider(
                //         outerCarouselController: outerCarouselController,
                //         outerStyleImages: Constants.outerimages,
                //         radio: 3,
                //         okCallBack: (Context) => null,
                //         // okCallBack: (context) {
                //         //   launchURL(

                //         //   );
                //         // },
                //       ),
                SizedBox(height: 10),
                Container(
                  // padding: EdgeInsets.only(top: 10),
                  child: Wrap(
                      children: List.generate(listMenus.length, (index) {
                    return InkWell(
                        onTap: () {
                          if (listMenus[index].object == "fuelprice") {
                            navigatePush(context, FuelPriceScreen());
                          } else if (listMenus[index].object == "goldprice") {
                            navigatePush(context, GolpriceScreen());
                          } else if (listMenus[index].object ==
                              "vegetableprice") {
                            navigatePush(context, VegetablepriceScreen());
                          } else if (listMenus[index].object == "rtodetails") {
                            navigatePush(context, RTOListPage());
                          } else if (listMenus[index].object ==
                              "bmicalculator") {
                            navigatePush(context, BMICalculatorScreen());
                          } else if (listMenus[index].object ==
                              "agecalculator") {
                            navigatePush(context, AgeCalculatorScreen());
                          } else if (listMenus[index].object ==
                              "unitconverter") {
                            navigatePush(context, UnitConverterScreen());
                          }
                        },
                        child: buildGridViewLayout2(
                            context, listMenus[index], screenWidth));
                  })),
                ),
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
              : SizedBox()
        ],
      ),
    );
  }
}

buildGridViewLayout2(BuildContext context, Menu subMenu, double screenWidth) {
  return formatcategoryGREDIENTbuttontype(
      context, screenWidth, subMenu.image, subMenu.title, 4, 10);
}
