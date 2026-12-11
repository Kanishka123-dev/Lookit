import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ResultInfoNotification.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:makkalcalendar/views/InfoNotificationScreen.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Notificationlistscreen extends StatefulWidget {
  String type = "";

  Notificationlistscreen({super.key, required this.type});

  @override
  _NotificationlistscreenState createState() => _NotificationlistscreenState();
}

class _NotificationlistscreenState extends State<Notificationlistscreen> {
  bool isAPILoading = true;

  late final WebViewController controller;
  List<ResInfoNotification> listNotification = [];

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if (widget.type == "Information") {
        apiAccessNotificationInformation();
      }
      if (widget.type == "இன்றைய ராசி பலன்") {
        apiAccessDailyRasiInformation();
      }
      if (widget.type == "இன்றைய சிறப்பு") {
        apiAccessTodaySpecialsInformation();
      }
      if (widget.type == "பரிகாரங்கள்") {
        apiAccessParigarangalInformation();
      }
      if (widget.type == "பலன்கள்") {
        apiAccessPalangalInformation();
      }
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
  void dispose() {
    super.dispose();
  }

  String extractTextFromHtml(String htmlString) {
    dom.Document document = parse(htmlString);
    return document.body?.text ?? '';
  }

  apiAccessNotificationInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoNotificationList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessParigarangalInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoParigarangalList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessPalangalInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoPalangalList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessTodaySpecialsInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices()
        .getAccessInfoTodaySpecialsList(
          AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
        )
        .then((response) {
          listNotification = response.notificationcontent!;
          setState(() {
            isAPILoading = false;
          });
        });
  }

  apiAccessDailyRasiInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices()
        .getAccessInfoDailyRasiList(
          AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
        )
        .then((response) {
          listNotification = response.notificationcontent!;
          setState(() {
            isAPILoading = false;
          });
        });
  }

  @override
  Widget build(BuildContext context) {
    final screenheight = MediaQuery.of(context).size.height;
    final screenwidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        leading: IconButton(
          icon: Image.asset(AppImage.lookitnavback, height: 25, width: 25),
          onPressed: () {
            navigatePop(context);
          },
        ),
        title: Text(
          widget.type,
          style: GoogleFonts.anekTamil(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColor.colorBlack,
          ),
        ),
      ),
      body: isAPILoading
          ? fullScreenLoader()
          : listNotification.isEmpty
          ? Center(
              child: Container(
                // color: AppColor.calenderprimay,
                height: screenwidth * 0.60,
                width: screenwidth * 0.80,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        height: 150,
                        width: 150,
                        child: Center(
                          child: Lottie.asset(
                            "assets/lottie/Astrologyold.json",
                            width: MediaQuery.of(context).size.width * 0.50,
                            height: MediaQuery.of(context).size.width * 0.50,
                            repeat: false,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        "🌟 தகவல் இல்லை 🌟",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.anekTamil(
                          fontSize: 12,
                          height: 1.3,
                          color: AppColor.colorBlack,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.0),
                    child: ListView.separated(
                      itemCount: listNotification.length,
                      separatorBuilder: (context, index) {
                        return SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        final notification = listNotification[index];
                        return GestureDetector(
                          onTap: () {
                            showBottomPopup(
                              context,
                              title: notification.notificationTitle.toString(),
                              description: notification.notificationContent
                                  .toString(),
                            );
                          },
                          child: formatcontainer(context, notification),
                        );

                        // Container(
                        //     margin: EdgeInsets.only(
                        //         left: 10, right: 10, top: 3, bottom: 3),
                        //     decoration: AppStyle.cardDecoration,
                        //     child: Row(
                        //       children: [
                        //         Expanded(
                        //           child: Column(
                        //             crossAxisAlignment: CrossAxisAlignment.start,
                        //             children: [
                        //               Padding(
                        //                 padding: const EdgeInsets.all(10.0),
                        //                 child: appText(
                        //                     text: notification.notificationTitle
                        //                         .toString(),
                        //                     maxLines: 10,
                        //                     style: AppStyle.textStyleMedium.copyWith(
                        //                         fontSize: 14,
                        //                         color: AppColor.colorPrimary)),
                        //               ),
                        //               Padding(
                        //                 padding: const EdgeInsets.all(10.0),
                        //                 child: appText(
                        //                     text: notification.notificationContent
                        //                         .toString(),
                        //                     maxLines: 10,
                        //                     style: AppStyle.textStyleMedium.copyWith(
                        //                         fontSize: 12,
                        //                         color: AppColor.colorBlack)),
                        //               ),
                        //
                        //               ),
                        //             ],
                        //           ),
                        //         ),
                        //         SizedBox(
                        //           height: 5,
                        //         )
                        // Padding(
                        //   padding: const EdgeInsets.all(8.0),
                        //   child: Icon(
                        //     Icons.arrow_forward_ios_outlined,
                        //     color: AppColor.colorGray,
                        //   ),
                        // )
                        // ],
                        //       )
                        //       ),
                        // );
                      },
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

void showBottomPopup(
  BuildContext context, {
  required String title,
  required String description,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔘 Top Indicator
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              /// 🏷️ Title
              Text(
                title,
                style: GoogleFonts.anekTamil(
                  fontSize: 18,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              /// 📝 Description
              Text(
                description,
                style: GoogleFonts.anekTamil(
                  fontSize: 15,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      );
    },
  );
}

formatcontainer(BuildContext context, ResInfoNotification notification) {
  return Container(
    height: 70,
    margin: EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: AppColor.colorboxcolor,
      border: Border.all(width: 1, color: AppColor.colorbordercolor),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5.0,
                  vertical: 3.0,
                ),
                child: appText(
                  text: notification.notificationTitle.toString(),
                  maxLines: 2,
                  style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: AppColor.colorBlack,
                  ),
                ),
              ),
            ),
            // Spacer(),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: GestureDetector(
                  onTap: () {
                    showBottomPopup(
                      context,
                      title: notification.notificationTitle.toString(),
                      description: notification.notificationContent.toString(),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                      shape: BoxShape.circle,
                    ),
                    // padding: const EdgeInsets.all(10.0),
                    child: Icon(
                      size: 20,
                      Icons.arrow_drop_down,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Spacer(),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2.0),
              decoration: BoxDecoration(
                color: AppColor.colorPrimary,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/calenderimage/astrosatr.png",
                    height: 10,
                  ),
                  SizedBox(width: 5),
                  Text(
                    "Astrology",
                    style: GoogleFonts.poppins(
                      color: AppColor.colorWhite,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),

            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: appText(
                text: AppDateUtils.formatDateFromString(
                  notification.notifyDate.toString(),
                  AppDateUtils.DatePattern22,
                ),
                maxLines: 10,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
            // Padding(
            //   padding: const EdgeInsets.all(10.0),
            //   child: Icon(Icons.arrow_forward_ios),
            // ),
          ],
        ),
      ],
    ),
  );
}
