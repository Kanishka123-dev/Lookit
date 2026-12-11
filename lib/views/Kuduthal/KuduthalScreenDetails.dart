// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/res/AppImage.dart';
import '../../core/res/AppColor.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../models/offline_extra_detail_json_model.dart';

class KuduthalScreenDetails extends StatefulWidget {
  final String screenName;
  final String objectName;

  const KuduthalScreenDetails({
    Key? key,
    required this.screenName,
    required this.objectName,
  }) : super(key: key);

  @override
  State<KuduthalScreenDetails> createState() => _KuduthalScreenDetailsState();
}

class _KuduthalScreenDetailsState extends State<KuduthalScreenDetails> {
  bool isLoading = false;

  DateTime selectedDate = DateTime.now();

  List<OfflineExtraDetailModel> offlineExtraDetailJsonLis = [];
  List<String> offlineExtraDList = [];

  Future<void> loadOfflineCommonInfo() async {
    final String response = await rootBundle.loadString(
      'assets/json/extraJson/extras.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);
    print(widget.objectName);

    setState(() {
      offlineExtraDList = List<String>.from(data[widget.objectName]);
    });

    // setState(() {
    //   offlineExtraDetailJsonLis =
    //       listjson.map((json) => ExtraDetailModel.fromJson(json)).toList();
    //   isLoading = false;
    // });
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
    offlineExtraDList.clear();
    loadOfflineCommonInfo();
    _loadBannerAd();
    super.initState();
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
            "மக்கள் நாட்கட்டி",
            style: GoogleFonts.anekTamil(
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          leading: IconButton(
            icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
            onPressed: () {
              navigatePop(context);
              // Your cancel action
            },
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 50,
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
                  widget.screenName,
                  style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.colorPrimary,
                  ),
                ),
              ),
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(vertical: 10),
            //   child: ListView.builder(
            //     scrollDirection: Axis.vertical,
            //     physics: const NeverScrollableScrollPhysics(),
            //     shrinkWrap: true,
            //     itemCount: offlineExtraDList.length,
            //     itemBuilder: (context, index) {
            //       return Padding(
            //         padding:
            //             const EdgeInsets.only(top: 10, left: 10, right: 10),
            //         child: Container(
            //           decoration: BoxDecoration(
            //               borderRadius: BorderRadius.circular(5),
            //               border: Border.all()),
            //           child: Row(
            //               mainAxisAlignment: MainAxisAlignment.center,
            //               children: [
            //                 Container(
            //                     width: 50,
            //                     height: 80,
            //                     color: AppColor.colorPrimary,
            //                     child: Center(
            //                         child: Text((index + 1).toString(),
            //                             style: AppStyle.txtHeader.copyWith(
            //                                 color: AppColor.colortextyellow,
            //                                 fontWeight: FontWeight.bold,
            //                                 fontSize: 25)))),
            //                 Expanded(
            //                   child: Padding(
            //                     padding: const EdgeInsets.all(5),
            //                     child: appText(
            //                       textAlign: TextAlign.center,
            //                       text: offlineExtraDList[index],
            //                       style: AppStyle.txtFieldHeader,
            //                     ),
            //                   ),
            //                 )
            //               ]),
            //         ),
            //       );
            //     },
            //   ),
            // ),
            // formattitle(widget.typename),
            const SizedBox(height: 5),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ListView.separated(
                  itemCount: offlineExtraDList.length,
                  itemBuilder: (context, index) {
                    final item = offlineExtraDList[index];
                    return Center(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: index == 0
                              ? const BorderRadius.only(
                                  topLeft: Radius.circular(5),
                                  topRight: Radius.circular(5),
                                )
                              : index == offlineExtraDList.length - 1
                              ? const BorderRadius.only(
                                  bottomLeft: Radius.circular(5),
                                  bottomRight: Radius.circular(5),
                                )
                              : BorderRadius.zero,
                          // color: colors[index % colors.length],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColor.colorPrimary.withOpacity(0.2),
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                              ),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              child: Text(
                                item,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColor.colorBlack,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => Divider(
                    indent: 12,
                    endIndent: 12,
                    color: AppColor.colorAppHint.withOpacity(0.7),
                  ),
                  // const SizedBox(height: 1),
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
}
