import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/app_loader.dart';
import '../../models/offline_common_data_model.dart';

class ThirukkuralScreen extends StatefulWidget {
  const ThirukkuralScreen({super.key});

  @override
  State<ThirukkuralScreen> createState() => _ThirukkuralScreenState();
}

class _ThirukkuralScreenState extends State<ThirukkuralScreen> {
  int selectedindex = 0;
  int secondSelectedindex = 0;
  Color appColor = const Color(0xFFFACC7F);
  bool isLoading = false;

  List<ThirukuralInfoData> offlineThirukuralInfoList = [];
  List<String> offlineSectionList = [];
  List<String?> offlineChapterGroupDetailNameList = [];
  List<String?> offlineChapterDetailNameList = [];

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle.loadString(
      'assets/json/commonDataJson/common_data.json',
    );
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> thirukuralDetailsJson = data['thirukuralInfo'];

    setState(() {
      offlineThirukuralInfoList = thirukuralDetailsJson
          .map((json) => ThirukuralInfoData.fromJson(json))
          .toList();
      offlineSectionList = offlineThirukuralInfoList
          .map((item) => item.sectionName.toString())
          .toSet()
          .toList();

      isLoading = false;
    });
  }

  Future<void> initCall() async {
    await loadOfflineCommonInfo();
    await loadOfflineChapterGroupDetailName(offlineSectionList.first);
    await loadOfflineChaptersDetailName(
      offlineChapterGroupDetailNameList.first,
    );
  }

  Future<void> loadOfflineChaptersDetailName(String? selectedGroupName) async {
    setState(() {
      offlineChapterDetailNameList = offlineThirukuralInfoList
          .where(
            (item) =>
                item.chapterGroupDetailName.toString() == selectedGroupName,
          )
          .map((item) => item.chaptersDetailName)
          .toSet()
          .toList();
    });
  }

  Future<void> loadOfflineChapterGroupDetailName(
    String selectedSectionName,
  ) async {
    setState(() {
      offlineChapterGroupDetailNameList = offlineThirukuralInfoList
          .where((item) => item.sectionName.toString() == selectedSectionName)
          .map((item) => item.chapterGroupDetailName)
          .toSet()
          .toList();
    });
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
    super.initState();
    _loadBannerAd();
    ;
    initCall();
  }

  String text = 'அறிந்து கொள்ளுங்கள்';

  DateTime selectedDate = DateTime.now();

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
      body: isLoading
          ? const Padding(
              padding: EdgeInsets.only(top: 20.0),
              child: Center(child: AppLoader()),
            )
          : Column(
              children: [
                // formatPageHeader("திருக்குறள்"),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Container(
                            height: 50,
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      setState(() {
                                        selectedindex = 0;
                                        secondSelectedindex = 0;
                                        appColor = const Color(0xFFFACC7F);
                                      });

                                      await loadOfflineChapterGroupDetailName(
                                        offlineSectionList[0],
                                      );
                                      loadOfflineChaptersDetailName(
                                        offlineChapterGroupDetailNameList.first,
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.silverBackground,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: selectedindex == 0
                                              ? AppColor.colorsecondPrimary
                                              : AppColor.colorGrayLight,
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),
                                        // padding: const EdgeInsets.symmetric(
                                        //     horizontal: 10),
                                        child: Center(
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            offlineSectionList[0].toString(),
                                            style: AppStyle.textStyleSemiBold
                                                .copyWith(
                                                  fontSize: 13,
                                                  color: selectedindex == 0
                                                      ? AppColor.colorWhite
                                                      : AppColor.colorBlack,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      setState(() {
                                        selectedindex = 1;
                                        secondSelectedindex = 0;
                                        appColor = const Color(0xFFFACC7F);
                                      });

                                      await loadOfflineChapterGroupDetailName(
                                        offlineSectionList[1],
                                      );
                                      loadOfflineChaptersDetailName(
                                        offlineChapterGroupDetailNameList.first,
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.silverBackground,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: selectedindex == 1
                                              ? AppColor.colorsecondPrimary
                                              : AppColor.silverBackground,
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),

                                        // padding: const EdgeInsets.symmetric(
                                        //     horizontal: 10)
                                        child: Center(
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            offlineSectionList[1].toString(),
                                            style: AppStyle.textStyleSemiBold
                                                .copyWith(
                                                  fontSize: 13,
                                                  color: selectedindex == 1
                                                      ? AppColor.colorWhite
                                                      : AppColor.colorBlack,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      setState(() {
                                        selectedindex = 2;
                                        secondSelectedindex = 0;
                                        appColor = const Color(0xFFFACC7F);
                                      });

                                      await loadOfflineChapterGroupDetailName(
                                        offlineSectionList[2],
                                      );
                                      loadOfflineChaptersDetailName(
                                        offlineChapterGroupDetailNameList.first,
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.silverBackground,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: selectedindex == 2
                                              ? AppColor.colorsecondPrimary
                                              : AppColor.silverBackground,
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),
                                        // padding: const EdgeInsets.symmetric(
                                        //     horizontal: 10),
                                        child: Center(
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            offlineSectionList[2].toString(),
                                            style: AppStyle.textStyleSemiBold
                                                .copyWith(
                                                  fontSize: 13,
                                                  color: selectedindex == 2
                                                      ? AppColor.colorWhite
                                                      : AppColor.colorBlack,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 30),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount:
                                          offlineChapterGroupDetailNameList
                                              .length,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {
                                            setState(() {
                                              secondSelectedindex = index;
                                              appColor =
                                                  Constants.listColors[index];
                                            });
                                            loadOfflineChaptersDetailName(
                                              offlineChapterGroupDetailNameList[index],
                                            );
                                          },
                                          child: Column(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 5,
                                                    ),
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      index ==
                                                          offlineChapterGroupDetailNameList
                                                                  .length -
                                                              1
                                                      ? const BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                          bottomRight:
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                        )
                                                      : index == 0
                                                      ? const BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                          topRight:
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                        )
                                                      : const BorderRadius.all(
                                                          Radius.circular(0),
                                                        ),
                                                  color: Constants
                                                      .listColors[index],
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            left: 10,
                                                            top: 5,
                                                            bottom: 5,
                                                          ),
                                                      child: Text(
                                                        textAlign:
                                                            TextAlign.center,
                                                        offlineChapterGroupDetailNameList[index]
                                                            .toString(),
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          color: AppColor
                                                              .colorBlack,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                    secondSelectedindex == index
                                                        ? const Icon(
                                                            Icons
                                                                .arrow_right_outlined,
                                                          )
                                                        : const SizedBox.shrink(),
                                                  ],
                                                ),
                                              ),
                                              index ==
                                                      offlineChapterGroupDetailNameList
                                                              .length -
                                                          1
                                                  ? const SizedBox.shrink()
                                                  : const Divider(
                                                      color:
                                                          AppColor.colorBlack,
                                                      height: 0,
                                                    ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 30),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount:
                                          offlineChapterDetailNameList.length,
                                      itemBuilder: (context, index) {
                                        return Column(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                    horizontal: 5,
                                                  ),
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    index ==
                                                        offlineChapterDetailNameList
                                                                .length -
                                                            1
                                                    ? const BorderRadius.only(
                                                        bottomLeft:
                                                            Radius.circular(5),
                                                        bottomRight:
                                                            Radius.circular(5),
                                                      )
                                                    : index == 0
                                                    ? const BorderRadius.only(
                                                        topLeft:
                                                            Radius.circular(5),
                                                        topRight:
                                                            Radius.circular(5),
                                                      )
                                                    : const BorderRadius.all(
                                                        Radius.circular(0),
                                                      ),
                                                color: appColor,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  textAlign: TextAlign.center,
                                                  offlineChapterDetailNameList[index]
                                                      .toString(),
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: AppColor.colorBlack,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            index ==
                                                    offlineChapterDetailNameList
                                                            .length -
                                                        1
                                                ? const SizedBox.shrink()
                                                : const Divider(
                                                    color: AppColor.colorBlack,
                                                    height: 0,
                                                  ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
    );
  }
}
