import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/function/parigarangal.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/natchathiraview.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigarangaltype.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/rasicommon.dart';

class Parigramtempleview extends StatefulWidget {
  final Parigarangaltemple item;

  const Parigramtempleview({super.key, required this.item});

  @override
  State<Parigramtempleview> createState() => _ParigramtempleviewState();
}

class _ParigramtempleviewState extends State<Parigramtempleview> {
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
                fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
            child: Column(children: [
          widget.item.parikaram != ""
              ? formatPageHeadertitle("${widget.item.kovilname}")
              : SizedBox(),
          const SizedBox(height: 10),
          widget.item.parikaram != ""
              ? formatdescripitonn(
                  context, "மூலவர்", widget.item.sourcegod ?? "")
              : SizedBox(),
          widget.item.parikaram != ""
              ? formatdescripitonn(context, "இடம்", widget.item.location ?? "")
              : SizedBox(),
          widget.item.parikaram != ""
              ? formatdescripitonn(
                  context, "கோவில் வரலாறு", widget.item.history ?? "")
              : SizedBox(),
          widget.item.parikaram != ""
              ? formatdescripitonn(
                  context, "சிறப்பு பலன்கள்", widget.item.palangal ?? "")
              : SizedBox(),
          widget.item.parikaram != ""
              ? formatdescripitonn(
                  context, "பரிகாரங்கள்", widget.item.parikaram ?? "")
              : SizedBox(),
          widget.item.templespalangal != ""
              ? formatdescripitonn(
                  context, "கோவில் பலன்கள்", widget.item.templespalangal ?? "")
              : SizedBox(),
          widget.item.parikaram != ""
              ? formatdescripitonn(context, "பூஜைகள்", widget.item.poojai ?? "")
              : SizedBox(),
          const SizedBox(height: 50),
        ])));
  }

  formatdescripitonn(BuildContext context, String title, String description) {
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 10),
      // padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          border: Border.all(width: 1, color: AppColor.colorBlack)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.only(left: 10, right: 10, top: 5),
            width: double.maxFinite,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(9), topRight: Radius.circular(9)),
              color: AppColor.calenderprimay,
            ),
            child: Text(
              textAlign: TextAlign.center,
              title,
              style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorwhite,
                  fontSize: 16),
            ),
          ),
          Divider(
            color: AppColor.colorBlack,
            height: 1,
          ),
          Container(
            padding:
                const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
            width: double.maxFinite,
            child: Text(
                textAlign: TextAlign.center,
                description,
                style: GoogleFonts.anekTamil(
                    color: AppColor.colorBlack, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

formatPageHeadertitle(String title) {
  return Container(
    width: double.maxFinite,
    height: 60,
    margin: EdgeInsets.symmetric(horizontal: 15),
    padding: EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
        color: Color(0xFFEEDBFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColor.colorPrimary.withOpacity(0.5), width: 1)),
    child: Center(
        child: Text(
      title,
      textAlign: TextAlign.center,
      style: GoogleFonts.anekTamil(
          color: AppColor.colorPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15),
    )),
  );
}
