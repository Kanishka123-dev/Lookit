import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigaratemplelist.dart';
import 'package:makkalcalendar/views/rasipalan/temples/districttemple.dart';

class Parigaramdistrictlist extends StatefulWidget {
  @override
  _ParigaramdistrictlistState createState() => _ParigaramdistrictlistState();
}

class _ParigaramdistrictlistState extends State<Parigaramdistrictlist> {
  String searchQuery = "";
  final List<Menu> menuList = [
    Menu(
      title: "திருமணத்தடை நீங்க",
      image: "assets/images/calenderimage/marriageremedy.webp",
      object: "thirumanathadai",
    ),
    Menu(
      title: "சனிதோஷம் நீங்க",
      image: "assets/images/calenderimage/saniremedy.webp",
      object: "sanidhosham",
    ),
    Menu(
      title: "செவ்வாய் தோஷம் நீங்க",
      image: "assets/images/calenderimage/sevvairemedy.webp",
      object: "sevvai_dhosham",
    ),
    Menu(
      title: "ராகு கேது தோஷம் நீங்க",
      image: "assets/images/calenderimage/sevvairemedy.webp",
      object: "raghukethudhosham",
    ),
    Menu(
      title: "மாங்கல்ய தோஷம்",
      image: "assets/images/calenderimage/mangalyaremedy.webp",
      object: "mangalyadhosham",
    ),
    Menu(
      title: "களத்திர தோஷம் நீங்க",
      image: "assets/images/calenderimage/kalathiraremedy.webp",
      object: "kalathradhosham",
    ),
    Menu(
      title: "தொழில் லாபம் பெற",
      image: "assets/images/calenderimage/businessremedy.webp",
      object: "business_profit",
    ),
    Menu(
      title: "வெற்றிகளை பெற",
      image: "assets/images/calenderimage/succesremedy.webp",
      object: "victory",
    ),
    Menu(
      title: "துணிச்சலும் தைரியமும் பெற",
      image: "assets/images/calenderimage/barveremedy.webp",
      object: "courage_confidence",
    ),
    Menu(
      title: "குழந்தை பாக்கியம் பெற",
      image: "assets/images/calenderimage/childremedy.webp",
      object: "child_blessing",
    ),
    Menu(
      title: "நோய்கள் குணமாக",
      image: "assets/images/calenderimage/healthremedy.webp",
      object: "health_recovery",
    ),
    Menu(
      title: "முயற்சிகள் தடையின்றி நடக்க",
      image: "assets/images/calenderimage/succesremedy.webp",
      object: "effort_success",
    ),
    Menu(
      title: "வாழ்வில் முன்னேற்றம் அடைய",
      image: "assets/images/calenderimage/motiveremedy.webp",
      object: "life_progress",
    ),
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
    _loadBannerAd();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 10),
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
                      "பரிகார தலங்கள்",
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
                menuList == 0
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
                        child: GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 5,
                                crossAxisSpacing: 5,
                                childAspectRatio: 0.8,
                              ),
                          itemCount: menuList.length,
                          itemBuilder: (context, index) {
                            final item = menuList[index];

                            return InkWell(
                              onTap: () {
                                navigatePush(
                                  context,
                                  Parigaratemplelist(
                                    parigaramtam: item.title,
                                    parigarameng: item.object,
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.0,
                                  vertical: 8.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.colorboxcolor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    width: 1,
                                    color: AppColor.colorbordercolor,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Container(
                                      // height: 50,
                                      // width: 50,
                                      decoration: BoxDecoration(
                                        color: AppColor.colorwhite,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          width: 1,
                                          color: AppColor.colorbordercolor,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(8.0),
                                      child: Image.asset(
                                        item.image,
                                        height: 40,
                                        width: 40,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      item.title,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.anekTamil(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                        color: AppColor.colorBlack,
                                      ),
                                    ),
                                  ],
                                ),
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
    );
  }
}

formatPageHeadertitle2(String title, String imgpath) {
  return Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      Container(
        height: 45,
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.amber),
      ),
      Text(title, style: AppStyle.textStyleSemiBold.copyWith(fontSize: 18)),
      Positioned(
        left: 10,
        top: -15,
        child: Image.asset(imgpath, width: 60, height: 60),
      ),
      Positioned(
        right: 10,
        top: -15,
        child: Image.asset(imgpath, width: 60, height: 60),
      ),
    ],
  );
}

// class TempleCardItem {
//   final String title;
//   final String iconPath;

//   TempleCardItem(this.title, this.iconPath);
// }
