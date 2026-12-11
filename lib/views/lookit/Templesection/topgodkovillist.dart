import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/function/top18templemodal.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topgodkovilview.dart';

class Topgodkovillist extends StatefulWidget {
  final String godname;
  final String title;
  const Topgodkovillist({
    super.key,
    required this.godname,
    required this.title,
  });

  @override
  _TopgodkovillistState createState() => _TopgodkovillistState();
}

class _TopgodkovillistState extends State<Topgodkovillist> {
  String objectJson = '';
  List<KovilInfo> godbytemple = [];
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

    objectJson = widget.godname;
    // print("objectJson: $objectJson");
    getAccesssrasicommonpalan();
  }

  getAccesssrasicommonpalan() async {
    setState(() {
      isloading = true;
    });
    // print("objectJson: $objectJson");

    APIServices().get18god().then((response) {
      // print("triggered function");
      // print("Response: $response");
      Map<String, dynamic> decodedData = response.data;
      // print("decodedData: $decodedData");

      if (decodedData.containsKey(objectJson.toLowerCase())) {
        List<dynamic> selectedDateData = decodedData[objectJson.toLowerCase()];
        // print("selectedDateData: $selectedDateData");
        setState(() {
          godbytemple = selectedDateData
              .map((item) => KovilInfo.fromJson(item))
              .toList();
          isloading = false;
        });
        // print("godbytemple: $godbytemple");
      } else {
        setState(() {
          godbytemple = []; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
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
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(height: 20),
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
                      widget.title,
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColor.colorPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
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
                            var item = godbytemple[index];
                            return GestureDetector(
                              onTap: () {
                                navigatePush(
                                  context,
                                  Topgodkovilview(
                                    godname: item,
                                    title: widget.title,
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                margin: EdgeInsets.only(
                                  bottom: 10,
                                  left: 10,
                                  right: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: AppColor.colorbordercolor,
                                    width: 1,
                                  ),
                                  color: AppColor.colorboxcolor,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // SizedBox(
                                    //   width: 10,
                                    // ),
                                    // Image.asset(
                                    //   "assets/images/rasipalan/temple.png",
                                    //   height: 40,
                                    // ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.kovilName ?? "",
                                            style: GoogleFonts.anekTamil(
                                              color: AppColor.colorBlack,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          // appText(
                                          //   textAlign: TextAlign.left,
                                          //   text: item.kovilName ?? "",
                                          //   style: AppStyle.txtFieldHeader,
                                          // ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          width: 1,
                                          color: AppColor.colorbordercolor,
                                        ),
                                      ),
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 3.0,
                                      ),
                                      padding: const EdgeInsets.all(3.0),
                                      child: Icon(
                                        size: 20,
                                        color: AppColor.colortextcolor,
                                        Icons.arrow_forward_ios_rounded,
                                      ),
                                    ),
                                  ],
                                ),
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
    );
  }
}
