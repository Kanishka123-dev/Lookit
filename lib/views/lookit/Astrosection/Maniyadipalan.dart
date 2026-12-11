import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/rasipalanmodals/pallipalankal.dart';

class Maniyadipalan extends StatefulWidget {
  const Maniyadipalan({Key? key}) : super(key: key);

  @override
  _ManiyadipalanState createState() => _ManiyadipalanState();
}

class _ManiyadipalanState extends State<Maniyadipalan> {
  bool isLoading = false;
  List<Maniyadipalankal> maniyadilengthdata = [];
  List<Maniyadiheightpalan> maniyadiheightdata = [];
  String imageString = '';

  Future<void> loadOfflineCommonInfo() async {
    setState(() {
      isLoading = true;
    });

    final String response = await rootBundle.loadString(
      'assets/json/manaiyadivilakkam.json',
    );
    final Map<String, dynamic> data = json.decode(response);
    print(data);
    final List<dynamic> horoAttributesJson = data['houselengthpredictions'];
    final List<dynamic> horoAttributesInfoJson = data['househeightpredictions'];
    // final imgstring = data['maniyadiimages'];

    setState(() {
      maniyadilengthdata = horoAttributesJson
          .map((json) => Maniyadipalankal.fromJson(json))
          .toList();
      maniyadiheightdata = horoAttributesInfoJson
          .map((json) => Maniyadiheightpalan.fromJson(json))
          .toList();
      // imageString = imgstring;
      print(maniyadiheightdata.length);
      isLoading = false;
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
    loadOfflineCommonInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.white,
        title: Text(
          "மனையடி சாஸ்திரம்",
          style: GoogleFonts.anekTamil(
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w600,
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
      body: isLoading
          ? Center(child: fullScreenLoader())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    // height: 200,
                    child: Column(
                      children: [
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
                              "மனையடி சாஸ்திரம்",
                              style: GoogleFonts.anekTamil(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: AppColor.colorPrimary,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 5,
                          ),
                          child: Text(
                            "ஒரு அடி என்பது 12 அங்குலங்கள் உடையது ஆகும்."
                            "சென்டிமீட்டர் கணக்கில் சொன்னால் 1 அடி என்பது 30 செ.மீ ஆகும்."
                            "இந்த அடி கணக்குகள் (100 செ.மீ, 1 மீட்டர், 1000 மீட்டர்,"
                            "1 கிலோ மீட்டர்) 1950-களில்தான் நடைமுறைக்கு வந்தது.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.anekTamil(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColor.colorBlack,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),

                  /// ✅ ListView inside ScrollView
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: maniyadilengthdata.length,
                      separatorBuilder: (context, index) {
                        return SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        final item = maniyadilengthdata[index];
                        return formattable(item);
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFEEDBFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColor.colorPrimary.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    margin: EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 5.0,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.0,
                      vertical: 10.0,
                    ),
                    child: Center(
                      child: Text(
                        "மணியடி உயரம் அடிப்படையில் பலன்",
                        style: GoogleFonts.anekTamil(
                          fontSize: 15,
                          color: AppColor.colorPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// ✅ ListView inside ScrollView
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: maniyadiheightdata.length,
                      separatorBuilder: (context, index) {
                        return SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        final item = maniyadiheightdata[index];
                        return formathetable(item);
                      },
                    ),
                  ),
                  const SizedBox(height: 15),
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

formattable(Maniyadipalankal item) {
  return Container(
    decoration: BoxDecoration(),
    child: Column(
      children: [
        Divider(
          height: 1,
          endIndent: 15,
          indent: 15,
          color: AppColor.colorbordercolor,
        ),
        Row(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5),
              height: 50,
              width: 10,
              decoration: BoxDecoration(
                color: Color(0xFFEEDBFF),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
            ),
            Expanded(
              flex: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item!.feet ?? "",
                    // overflow: TextOverflow.,
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                  Text(
                    item!.meaning ?? "",
                    // overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Divider(
          endIndent: 15,
          indent: 15,
          height: 1,
          color: AppColor.colorbordercolor,
        ),
      ],
    ),
  );
}

formathetable(Maniyadiheightpalan item) {
  return Container(
    decoration: BoxDecoration(),
    child: Column(
      children: [
        Divider(
          height: 1,
          endIndent: 15,
          indent: 15,
          color: AppColor.colorbordercolor,
        ),
        Row(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5),
              height: 50,
              width: 10,
              decoration: BoxDecoration(
                color: Color(0xFFEEDBFF),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
            ),
            Expanded(
              flex: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item!.length ?? "",
                    // overflow: TextOverflow.,
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.colorBlack,
                    ),
                  ),
                  Text(
                    item!.meaning ?? "",
                    // overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.anekTamil(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colortextcolor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Divider(
          endIndent: 15,
          indent: 15,
          height: 1,
          color: AppColor.colorbordercolor,
        ),
      ],
    ),
  );
}

formattitletable(String title1, String title2) {
  return Container(
    decoration: BoxDecoration(
      border: Border(
        right: BorderSide(color: AppColor.colorBlack, width: 0.5),
        bottom: BorderSide(color: AppColor.colorBlack, width: 0.5),
        left: BorderSide(color: AppColor.colorBlack, width: 1),
        top: BorderSide(color: AppColor.colorBlack, width: 0.5),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColor.colorPrimary,
              border: Border(
                right: BorderSide(color: AppColor.colorBlack, width: 0.5),
                bottom: BorderSide(color: AppColor.colorBlack, width: 0.5),
                left: BorderSide(color: AppColor.colorBlack, width: 1),
                top: BorderSide(color: AppColor.colorBlack, width: 0.5),
              ),
            ),
            child: Text(
              title1,
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 14,
                color: AppColor.colorBlack,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 7,
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColor.colorPrimary,
              border: Border(
                bottom: BorderSide(color: AppColor.colorBlack, width: 1),
              ),
            ),
            child: Text(
              title2,
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 14,
                color: AppColor.colorBlack,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
