import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Templesection/birthtemple/birthtempleview.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigarangaltype.dart';

class Numberlist extends StatefulWidget {
  const Numberlist({Key? key}) : super(key: key);

  @override
  _NumberlistState createState() => _NumberlistState();
}

class _NumberlistState extends State<Numberlist> {
  String searchQuery = "";
  final List<Menu> birthMenus = [
    Menu.fromJson({
      "title": "01",
      "image": "https://media.mpdatahub.com/notifyphotos/img01.png",
      "object": "one",
    }),
    Menu.fromJson({
      "title": "02",
      "image": "https://media.mpdatahub.com/notifyphotos/img02.png",
      "object": "two",
    }),
    Menu.fromJson({
      "title": "03",
      "image": "https://media.mpdatahub.com/notifyphotos/img03.png",
      "object": "three",
    }),
    Menu.fromJson({
      "title": "04",
      "image": "https://media.mpdatahub.com/notifyphotos/img04.png",
      "object": "four",
    }),
    Menu.fromJson({
      "title": "05",
      "image": "https://media.mpdatahub.com/notifyphotos/img05.png",
      "object": "five",
    }),
    Menu.fromJson({
      "title": "06",
      "image": "https://media.mpdatahub.com/notifyphotos/img06.png",
      "object": "six",
    }),
    Menu.fromJson({
      "title": "07",
      "image": "https://media.mpdatahub.com/notifyphotos/img07.png",
      "object": "seven",
    }),
    Menu.fromJson({
      "title": "08",
      "image": "https://media.mpdatahub.com/notifyphotos/img08.png",
      "object": "eight",
    }),
    Menu.fromJson({
      "title": "09",
      "image": "https://media.mpdatahub.com/notifyphotos/img09.png",
      "object": "nine",
    }),
    Menu.fromJson({
      "title": "10",
      "image": "https://media.mpdatahub.com/notifyphotos/img10.png",
      "object": "ten",
    }),
    Menu.fromJson({
      "title": "11",
      "image": "https://media.mpdatahub.com/notifyphotos/img11.png",
      "object": "eleven",
    }),
    Menu.fromJson({
      "title": "12",
      "image": "https://media.mpdatahub.com/notifyphotos/img12.png",
      "object": "twelve",
    }),
    Menu.fromJson({
      "title": "13",
      "image": "https://media.mpdatahub.com/notifyphotos/img13.png",
      "object": "thirteen",
    }),
    Menu.fromJson({
      "title": "14",
      "image": "https://media.mpdatahub.com/notifyphotos/img14.png",
      "object": "fourteen",
    }),
    Menu.fromJson({
      "title": "15",
      "image": "https://media.mpdatahub.com/notifyphotos/img15.png",
      "object": "fifteen",
    }),
    Menu.fromJson({
      "title": "16",
      "image": "https://media.mpdatahub.com/notifyphotos/img16.png",
      "object": "sixteen",
    }),
    Menu.fromJson({
      "title": "17",
      "image": "https://media.mpdatahub.com/notifyphotos/img17.png",
      "object": "seventeen",
    }),
    Menu.fromJson({
      "title": "18",
      "image": "https://media.mpdatahub.com/notifyphotos/img18.png",
      "object": "eighteen",
    }),
    Menu.fromJson({
      "title": "19",
      "image": "https://media.mpdatahub.com/notifyphotos/img19.png",
      "object": "nineteen",
    }),
    Menu.fromJson({
      "title": "20",
      "image": "https://media.mpdatahub.com/notifyphotos/img20.png",
      "object": "twenty",
    }),
    Menu.fromJson({
      "title": "21",
      "image": "https://media.mpdatahub.com/notifyphotos/img21.png",
      "object": "twenty-one",
    }),
    Menu.fromJson({
      "title": "22",
      "image": "https://media.mpdatahub.com/notifyphotos/img22.png",
      "object": "twenty-two",
    }),
    Menu.fromJson({
      "title": "23",
      "image": "https://media.mpdatahub.com/notifyphotos/img23.png",
      "object": "twenty-three",
    }),
    Menu.fromJson({
      "title": "24",
      "image": "https://media.mpdatahub.com/notifyphotos/img24.png",
      "object": "twenty-four",
    }),
    Menu.fromJson({
      "title": "25",
      "image": "https://media.mpdatahub.com/notifyphotos/img25.png",
      "object": "twenty-five",
    }),
    Menu.fromJson({
      "title": "26",
      "image": "https://media.mpdatahub.com/notifyphotos/img26.png",
      "object": "twenty-six",
    }),
    Menu.fromJson({
      "title": "27",
      "image": "https://media.mpdatahub.com/notifyphotos/img27.png",
      "object": "twenty-seven",
    }),
    Menu.fromJson({
      "title": "28",
      "image": "https://media.mpdatahub.com/notifyphotos/img28.png",
      "object": "twenty-eight",
    }),
    Menu.fromJson({
      "title": "29",
      "image": "https://media.mpdatahub.com/notifyphotos/img29.png",
      "object": "twenty-nine",
    }),
    Menu.fromJson({
      "title": "30",
      "image": "https://media.mpdatahub.com/notifyphotos/img30.png",
      "object": "thirty",
    }),
  ];

  bool isloading = false;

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
    _loadBannerAd();
    // loadfunctions();
  }

  // Future<void> loadfunctions() async {
  //   // Load the JSON file from assets
  //   getAccessstemplemenulist();
  // }

  // getAccessstemplemenulist() async {
  //   setState(() {
  //     isloading = true;
  //   });

  //   APIServices().get18goddetails().then((response) {
  //     print("Response: $response");
  //     Map<String, dynamic> decodedData = response.data;

  //     if (decodedData.containsKey("birthmenus")) {
  //       List<dynamic> selectedDateData = decodedData["birthmenus"];
  //       print("selectedDateData: $selectedDateData");
  //       setState(() {
  //         godbytemple =
  //             selectedDateData.map((item) => Menu.fromJson(item)).toList();
  //         isloading = false;
  //       });
  //       print("godbytemple: $godbytemple");
  //     } else {
  //       setState(() {
  //         godbytemple = []; // Handle invalid type
  //       });
  //     }
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          "மக்கள் நாட்காட்டி",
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
      body: isloading
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [fullScreenLoader()],
            )
          : Column(
              children: [
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 15),
                  padding: EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: Color(0xFFEEDBFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColor.colorPrimary.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "பிறந்த தேதிக்கான கோயில்",
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
                birthMenus == 0
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: appText(
                            text: "No Data Found",
                            style: AppStyle.textAppStyle.copyWith(
                              color: AppColor.colorTextMedium,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                          child: GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  mainAxisSpacing: 5,
                                  crossAxisSpacing: 5,
                                  childAspectRatio: 1,
                                ),
                            itemCount: birthMenus.length,
                            itemBuilder: (context, index) {
                              final item = birthMenus[index];

                              return InkWell(
                                onTap: () {
                                  navigatePush(
                                    context,
                                    Birthtempleview(birthnumber: item.object),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(
                                        "assets/images/calenderimage/numberback.webp",
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      item.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.colorwhite,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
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
                SizedBox(height: 30),
              ],
            ),
    );
  }
}

formatPageHeadertitle2(String title, String imgpath) {
  return Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.amber),
      ),
      Text(title, style: AppStyle.textStyleSemiBold.copyWith(fontSize: 18)),
      Positioned(
        left: 10,
        top: -15,
        child: Image.asset(imgpath, width: 60, height: 70),
      ),
      Positioned(
        right: 10,
        top: -15,
        child: Image.asset(imgpath, width: 60, height: 70),
      ),
    ],
  );
}
