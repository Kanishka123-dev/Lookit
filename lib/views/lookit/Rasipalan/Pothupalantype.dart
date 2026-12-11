import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasitypelist.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/natchathiraview.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/rasicommon.dart';

class Pothupalantype extends StatefulWidget {
  final String object;
  final String title;

  const Pothupalantype({Key? key, required this.object, required this.title})
    : super(key: key);

  @override
  _PothupalantypeState createState() => _PothupalantypeState();
}

class _PothupalantypeState extends State<Pothupalantype> {
  bool status = true;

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
    // TODO: implement initState
    _loadBannerAd();
    super.initState();
    loadOfflineRashiInfo();
  }

  LuckyStoneResponse? luckyData;

  Future<void> loadOfflineRashiInfo() async {
    final jsonString = await rootBundle.loadString(
      'assets/json/extraJson/rasistone.json',
    );

    final jsonData = json.decode(jsonString);
    luckyData = LuckyStoneResponse.fromJson(jsonData);

    setState(() {});
  }

  void showEventDetails(
    BuildContext context,
    String keyname,
    String keytitle,
    String keyiamg,
  ) {
    if (luckyData == null) return;
    print(keyname);

    final LuckyStoneModel? data = luckyData!.luckystone[keyname];
    if (data == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Container(
                child: Row(
                  children: [
                    Row(
                      children: [
                        commonImage(keyiamg, height: 30, width: 30),
                        SizedBox(width: 10),
                        Text(
                          keytitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.anekTamil(
                            fontSize: 13,
                            color: AppColor.colorBlack,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    IconButton(
                      icon: Image.asset(
                        AppImage.lookitnavcancel,
                        height: 24,
                        width: 24,
                      ),
                      onPressed: () {
                        navigatePop(context);
                      },
                    ),
                  ],
                ),
              ),
              dashBoardDivider(),
              SizedBox(height: 10),
              loadgridsectionbox(context, data),
              SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  Widget commonImage(
    String imagePath, {
    double height = 40,
    double width = 40,
    BoxFit fit = BoxFit.contain,
  }) {
    final bool isNetwork = imagePath.startsWith('http');

    return isNetwork
        ? Image.network(
            imagePath,
            height: height,
            width: width,
            fit: fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return SizedBox(
                height: height,
                width: width,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          )
        : Image.asset(
            imagePath,
            height: height,
            width: width,
            fit: fit,
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          );
  }

  loadgridsectionbox(BuildContext context, LuckyStoneModel stonedata) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              formatgridtopbox(
                                "அதிஷ்ட கல்",
                                stonedata.luckystone,
                                Color.fromARGB(255, 39, 40, 59),
                                "weekly",
                                isleft: true,
                              ),
                              // BOTTOM RIGHT EXACT POSITION
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 35,
                                  height: 35,
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      top: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(120),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              formatgridtopbox(
                                "அதிஷ்ட நிறம்",
                                stonedata.luckycolor,
                                Color.fromARGB(255, 39, 40, 59),
                                "weekly",
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                child: Container(
                                  width: 35,
                                  height: 35,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      right: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      top: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(120),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              formatgridbottmbox(
                                "அதிஷ்ட கிழமை",
                                stonedata.luckyday,
                                Color.fromARGB(255, 39, 40, 59),
                                isleft: true,
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 35,
                                  height: 35,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      left: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      bottom: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(120),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              formatgridbottmbox(
                                "அதிஷ்ட எண்",
                                stonedata.luckynumber,
                                Color.fromARGB(255, 39, 40, 59),
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                child: Container(
                                  width: 35,
                                  height: 35,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      right: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                      bottom: BorderSide(
                                        width: 2,
                                        color: AppColor.colorbordercolor,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.only(
                                      bottomRight: Radius.circular(120),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment(0, 0),
                  child: Container(
                    height: 70,
                    width: 70,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEEDBFF),
                      border: Border.all(
                        color: AppColor.colorPrimary.withOpacity(0.3),
                      ),
                    ),
                    child: Lottie.asset(
                      formatStoneType(stonedata.luckystone),
                      repeat: true,
                      // reverse: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget formatgridbottmbox(
    String title,
    String value,
    Color color, {
    bool isleft = false,
    bool isright = false,
  }) {
    return Container(
      height: 100, // adjust as needed
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
        border: Border.all(width: 2, color: AppColor.colorbordercolor),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.1),
        //     blurRadius: 6,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              color: AppColor.calenderprimay,
            ),
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.anekTamil(
                  fontSize: 12,
                  color: AppColor.colorwhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // TEXT OR DATA AREA
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColor.colorboxcolor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  fontSize: 13,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget formatgridtopbox(
    String tilte,
    String value,
    Color color,
    String duration, {
    bool isleft = false,
    bool isright = false,
  }) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(width: 2, color: AppColor.colorbordercolor),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              color: AppColor.calenderprimay,
            ),
            child: Center(
              child: Text(
                tilte,
                style: GoogleFonts.anekTamil(
                  fontSize: 12,
                  color: AppColor.colorwhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // TEXT OR DATA AREA
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColor.colorboxcolor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                  fontSize: 13,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ScreenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: GoogleFonts.anekTamil(
            fontSize: 15,
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w500,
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
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 5),
            margin: const EdgeInsets.symmetric(horizontal: 10),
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
          // Fixed Tab Bar (Invite / Status)
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColor.colorGraydarkscale,
              borderRadius: BorderRadius.circular(5),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = true;
                      });
                    },
                    child: AnimatedContainer(
                      height: 42,
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: status
                            ? AppColor.colorPrimary
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Center(
                        child: Text(
                          "ராசி",
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontSize: 16,
                            color: status
                                ? AppColor.colorwhite
                                : AppColor.colorBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = false;
                      });
                    },
                    child: AnimatedContainer(
                      height: 42,
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: !status
                            ? AppColor.colorPrimary
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Center(
                        child: Text(
                          "நட்சத்திரம்",
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontSize: 16,
                            color: !status
                                ? AppColor.colorwhite
                                : AppColor.colorBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 100),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeOut,
                transitionBuilder: (child, animation) {
                  final beginOffset = status
                      ? const Offset(1.0, 0.0)
                      : const Offset(-1.0, 0.0);
                  final offsetAnimation = Tween<Offset>(
                    begin: beginOffset,
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOut)).animate(animation);

                  return SlideTransition(
                    position: offsetAnimation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                // Use different keys so AnimatedSwitcher can detect real changes
                child: status
                    ? KeyedSubtree(
                        key: const ValueKey('rasi'),
                        child: _buildrasiSection(context),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('star'),
                        child: _buildStarSection(context),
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

  Widget _buildrasiSection(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: Constants.listRasiMenus.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 3 per row (same as star section)
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9, // adjust to taste
            ),
            itemBuilder: (context, index) {
              final item = Constants.listRasiMenus[index];
              return InkWell(
                onTap: () {
                  if (widget.object == "luckystone") {
                    showEventDetails(
                      context,
                      item.object,
                      item.title,
                      item.image,
                    );
                  } else {
                    navigatePush(context, Rasicommon(id: index));
                  }
                },
                child: buildRasiItem(item),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildRasiItem(Menu subMenu) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        color: Colors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // use asset image for rasi icons
          Image.asset(
            subMenu.image,
            height: 50,
            width: 50,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          ),
          const SizedBox(height: 6),
          Text(
            subMenu.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
              fontSize: 13,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarSection(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),

            // *** GRID SETTINGS ***
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 3 per row
              mainAxisSpacing: 6, // vertical spacing
              crossAxisSpacing: 6, // horizontal spacing
              childAspectRatio: 1, // shape of grid tile
            ),

            itemCount: Constants.listNatchathiramMenus.length,

            itemBuilder: (context, index) {
              final item = Constants.listNatchathiramMenus[index];

              return Container(
                margin: EdgeInsets.all(5.0),
                child: InkWell(
                  onTap: () {
                    if (widget.object == "luckystone") {
                      showEventDetails(
                        context,
                        item.object,
                        item.title,
                        item.image,
                      );
                    } else {
                      navigatePush(
                        context,
                        Natchathiraview(
                          strName: item.title,
                          imgpath: item.image,
                          objectName: item.object,
                        ),
                      );
                    }
                  },
                  child: buildGridItem(item),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildGridItem(Menu subMenu) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        color: Colors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(5.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color(0xFFFFFFFF),
                  Color.fromARGB(255, 236, 221, 197),
                  Color(0xFFF0A020),
                ],
              ),
            ),
            child: Image.network(
              subMenu.image,
              height: 40,
              width: 40,
              errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subMenu.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
              fontSize: 13,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

String formatStoneType(String stoneType) {
  switch (stoneType.trim()) {
    case "பச்சை மரகதம்":
      return "assets/json/stonejson/emeraldstone.json";

    case "செங்கழுநீர்":
      return "assets/json/stonejson/redcoralStone.json";

    case "முத்து":
      return "assets/json/stonejson/pearlstone.json";

    case "நீல புஷ்பராகம்":
      return "assets/json/stonejson/bluestone.json";

    case "வைரம்":
      return "assets/json/stonejson/diamondstone.json";

    case "மஞ்சள் புஷ்பராகம்":
      return "assets/json/stonejson/YellowSapphir.json";

    case "மாணிக்கம்":
      return "assets/json/stonejson/Ruby-Stone.json";

    default:
      return "assets/json/stonejson/chakra.json"; // fallback
  }
}
