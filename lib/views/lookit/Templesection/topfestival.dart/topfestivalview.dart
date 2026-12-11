import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/function/topfestivalmodal.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topfestival.dart/topfestivallist.dart';
import 'package:makkalcalendar/views/lookit/Templesection/topgodkovilview.dart';

class Topfestivalview extends StatefulWidget {
  final Topfestivalmodel godname;

  const Topfestivalview({super.key, required this.godname});

  @override
  _TopfestivalviewState createState() => _TopfestivalviewState();
}

class _TopfestivalviewState extends State<Topfestivalview> {
  double _fontSize = 13.0;

  final double _maxFontSize = 24.0;

  final double _minFontSize = 12.0;

  bool isExpanded = false;
  static const int maxLinesCollapsed = 3;

  void _increaseFontSize() {
    setState(() {
      if (_fontSize < _maxFontSize) {
        _fontSize += 1.0;
        if (_fontSize > _maxFontSize) {
          _fontSize = _maxFontSize;
        }
      }
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize > _minFontSize) {
        _fontSize -= 2.0;
        if (_fontSize < _minFontSize) {
          _fontSize = _minFontSize;
        }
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
  void initState() {
    _loadBannerAd();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;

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
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            formatPageHeadertitle("திருவிழாக்கள்"),
            SizedBox(height: 10),
            formatdescription(
              context,
              widget.godname.temples,
              widget.godname.description,
              screenwidth,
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
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  formatdescription(
    BuildContext context,
    String title,
    List content,
    double? width,
  ) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 15),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(widget.godname.templeimgurl),
          ),
        ),
        SizedBox(height: 20),
        // Container(
        //   height: 200,
        //   width: width,
        //   margin: const EdgeInsets.symmetric(horizontal: 10),
        //   decoration: BoxDecoration(
        //     image: DecorationImage(
        //       image: NetworkImage(widget.godname.templeimgurl),
        //       fit: BoxFit.contain,
        //     ),
        //     borderRadius: BorderRadius.circular(10),
        //   ),
        // ),
        Container(
          width: double.maxFinite,
          margin: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(5),
            ),
            color: AppColor.calenderprimay,
            border: Border.all(color: AppColor.colorbordercolor, width: 1.0),
          ),
          padding: const EdgeInsets.only(
            left: 16.0,
            right: 10,
            bottom: 5,
            top: 10,
          ),
          child: appText(
            textAlign: TextAlign.center,
            text: title,
            style: GoogleFonts.anekTamil(
              color: AppColor.colorwhite,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
        Container(
          // height: MediaQuery.of(context).size.height * 0.95,
          // height: 200,
          width: double.maxFinite,
          margin: const EdgeInsets.symmetric(horizontal: 15),
          // padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorbordercolor, width: 1.0),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(5),
              bottomRight: Radius.circular(5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content.map<Widget>((timing) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.star, color: AppColor.Sliderbrown, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        timing,
                        style: GoogleFonts.anekTamil(
                          color: AppColor.colorBlack,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  formatbulletpoint(String points) {
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.only(left: 10, right: 10),
      decoration: BoxDecoration(
        // color: AppColor.brownyellow
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(
              textAlign: TextAlign.start,
              points,
              style: AppStyle.textStyleSemiBold.copyWith(
                color: AppColor.colorBlack,
                fontSize: _fontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
