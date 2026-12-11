import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topgodkovillist.dart';
import 'package:shimmer/shimmer.dart';

class Topeightgods extends StatefulWidget {
  const Topeightgods({Key? key}) : super(key: key);

  @override
  _TopeightgodsState createState() => _TopeightgodsState();
}

class _TopeightgodsState extends State<Topeightgods> {
  List<Menu> listMenu1 = [
    Menu(
      title: "விநாயகர்",
      image: "assets/images/calenderimage/vinyagar.webp",
      object: "vinayagar",
    ),
    Menu(
      title: "சிவபெருமான்",
      image: "assets/images/calenderimage/sivaperuman.webp",
      object: "shiva",
    ),
    Menu(
      title: "விஷ்ணு",
      image: "assets/images/calenderimage/vishnu.webp",
      object: "vishnu",
    ),
    Menu(
      title: "மகாலட்சுமி",
      image: "assets/images/calenderimage/mahalashkmi.webp",
      object: "mahalakshmi",
    ),
    Menu(
      title: "ராமர்",
      image: "assets/images/calenderimage/ramar.webp",
      object: "ramar",
    ),
    Menu(
      title: "அனுமன்",
      image: "assets/images/calenderimage/anuman.webp",
      object: "hanuman",
    ),
    Menu(
      title: "கிருஷ்ணர்",
      image: "assets/images/calenderimage/cishnu.webp",
      object: "krishna",
    ),
    Menu(
      title: "சனீஸ்வரர்",
      image: "assets/images/calenderimage/sanibagavan.webp",
      object: "sanibhagavan",
    ),
    Menu(
      title: "கால பைரவர்",
      image: "assets/images/calenderimage/kalabharavaa.webp",
      object: "kalabhairava",
    ),
    Menu(
      title: "ராகு /கேது",
      image: "assets/images/calenderimage/ragukethu.webp",
      object: "raguketu",
    ),
    Menu(
      title: "ஐயப்பன்",
      image: "assets/images/calenderimage/ayyappan.webp",
      object: "ayyappan",
    ),
    Menu(
      title: "முருகன்",
      image: "assets/images/calenderimage/murugan.webp",
      object: "murugan",
    ),
    Menu(
      title: "சாய் பாபா",
      image: "assets/images/calenderimage/saibaba.webp",
      object: "saibaba",
    ),
    Menu(
      title: "சித்ர குப்தர்",
      image: "assets/images/calenderimage/chithra.webp",
      object: "chitragupta",
    ),
    Menu(
      title: "அய்யனாரப்பன்",
      image: "assets/images/calenderimage/ayyanar.webp",
      object: "ayyanar",
    ),
    Menu(
      title: "அம்மன்",
      image: "assets/images/calenderimage/amman.webp",
      object: "amman",
    ),
    Menu(
      title: "குரு பகவான்",
      image: "assets/images/calenderimage/guru.webp",
      object: "gurubhagavantemple",
    ),
  ];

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
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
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
                    "கடவுள் தளங்கள்",
                    style: GoogleFonts.anekTamil(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColor.colorPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(), // remove if you want scroll
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // same as your Wrap column count
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1, // adjust if needed
                ),
                itemCount: listMenu1.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      navigatePush(
                        context,
                        Topgodkovillist(
                          title: listMenu1[index].title,
                          godname: listMenu1[index].object,
                        ),
                      );
                    },
                    child: buildGridViewLayout(listMenu1[index]),
                  );
                },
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
      ),
    );
  }

  buildGridViewLayout(Menu subMenu) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.colorboxcolor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.colorbordercolor),
      ),
      child: Column(
        children: [
          Spacer(),
          Image.asset(subMenu.image, height: 70),
          Container(
            height: 30,
            alignment: Alignment.center,
            width: double.maxFinite,
            decoration: BoxDecoration(
              color: AppColor.calenderprimay,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Text(
              subMenu.title,
              style: GoogleFonts.anekTamil(
                fontSize: 11,
                color: AppColor.colorWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
