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
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/function/top18templemodal.dart';
import 'package:makkalcalendar/models/function/topfestivalmodal.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigarangaltype.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topfestival.dart/topfestivalview.dart';

class Topfestivallist extends StatefulWidget {
  const Topfestivallist({Key? key}) : super(key: key);

  @override
  _TopfestivallistState createState() => _TopfestivallistState();
}

class _TopfestivallistState extends State<Topfestivallist> {
  String distenglish = 'topsixtemple';
  bool isloading = false;
  List<Topfestivalmodel> godbytemple = [];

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
    loadJsonData();
  }

  Future<void> loadJsonData() async {
    setState(() {
      isloading = true;
    });
    print("objectJson: $distenglish");

    APIServices().gettopfestival().then((response) {
      print("triggered function");
      print("Response: $response");
      Map<String, dynamic> decodedData = response.data;
      print("decodedData: $decodedData");

      if (decodedData.containsKey(distenglish.toLowerCase())) {
        List<dynamic> selectedDateData = decodedData[distenglish.toLowerCase()];
        print("selectedDateData: $selectedDateData");
        setState(() {
          godbytemple = selectedDateData
              .map((item) => Topfestivalmodel.fromJson(item))
              .toList();
          isloading = false;
        });
        print("godbytemple: $godbytemple");
      } else {
        setState(() {
          godbytemple = []; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
        body: Column(
          children: [
            formatPageHeadertitle("திருவிழாக்கள்"),
            godbytemple.length == 0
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
                    child: ListView.separated(
                      itemCount: godbytemple.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context, index) {
                        final item = godbytemple[index];
                        return GestureDetector(
                          onTap: () {
                            navigatePush(
                              context,
                              Topfestivalview(godname: godbytemple[index]),
                            );
                          },
                          child: formatcardtype(
                            context,
                            item.temples,
                            item.templeimgurl,
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return Container(height: 2);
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
      ),
    );
  }
}

formatPageHeadertitle(String title) {
  return Container(
    width: double.maxFinite,
    // height: 60,
    margin: EdgeInsets.symmetric(horizontal: 15),
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
        title,
        textAlign: TextAlign.center,
        style: GoogleFonts.anekTamil(
          color: AppColor.colorPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
  );
}

formatcardtype(BuildContext contetx, String kovilname, String kovilimg) {
  return Container(
    // height: 80,
    padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
    margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
    decoration: BoxDecoration(
      color: AppColor.colorboxcolor,
      border: Border.all(width: 1, color: AppColor.colorbordercolor),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                kovilname,
                style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColor.colorBlack,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Container(
            // padding: EdgeInsets.all(5.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(width: 1, color: AppColor.colorbordercolor),
              color: AppColor.colorboxcolor,
            ),
            child: Center(
              child: Icon(Icons.chevron_right, color: AppColor.colortextcolor),
            ),
          ),
        ),
      ],
    ),
  );
}
