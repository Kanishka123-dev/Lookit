import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/offline_common_data_model.dart';

class Jothidamsubcategory extends StatefulWidget {
  final String typename;

  const Jothidamsubcategory({Key? key, required this.typename})
    : super(key: key);

  @override
  _JothidamsubcategoryState createState() => _JothidamsubcategoryState();
}

class _JothidamsubcategoryState extends State<Jothidamsubcategory> {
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

    // final List<dynamic> horoAttributesJson = data['horoAttributes'];
    final List<dynamic> horoAttributesInfoJson = data['horoAttributesInfo'];

    setState(() {
      // offlineHoroAttributesList = horoAttributesJson
      //     .map((json) => HoroAttributesData.fromJson(json))
      //     .toList();
      offlineAllHoroAttributesInfoList = horoAttributesInfoJson
          .map((json) => HoroAttributesInfoData.fromJson(json))
          .toList();
      isLoading = false;
    });
  }

  List<HoroAttributesInfoData> getAttributesByName(String name) {
    return offlineAllHoroAttributesInfoList
        .where((attribute) => attribute.type == name)
        .toList();
  }

  void filterAttributes(String name) {
    offlineHoroAttributesInfoList = getAttributesByName(name);
    setState(() {});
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
    loadArributesData();
  }

  loadArributesData() async {
    await loadOfflineCommonInfo();
    filterAttributes(widget.typename);
  }

  String text = 'அறிந்து கொள்ளுங்கள்';

  List colors = [
    const Color(0xFFFACC7F),
    const Color(0xFFA5D6A7),
    const Color(0xFFEE9A9A),
    const Color(0xFFB0BEC5),
    const Color(0xFFCF93D9),
    const Color(0xFFFFD8B1),
    const Color(0xFFFCF59D),
    const Color(0xFFA8EFFD),
    const Color(0xFFFC9DA5),
    const Color(0xFFE0D986),
    const Color(0xFFB4F8C7),
  ];
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Astrology Information",
          style: AppStyle.textStyleSemiBold.copyWith(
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
      ),
      body: Column(
        children: [
          formattitle(widget.typename),
          const SizedBox(height: 5),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: offlineHoroAttributesInfoList.length,
                itemBuilder: (context, index) {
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
                            : index == offlineHoroAttributesInfoList.length - 1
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
                          Text(
                            offlineHoroAttributesInfoList[index].name
                                .toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColor.colorBlack,
                              fontWeight: FontWeight.bold,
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
          Divider(
            indent: 20,
            endIndent: 20,
            color: AppColor.colorAppHint.withOpacity(0.7),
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
      ),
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
