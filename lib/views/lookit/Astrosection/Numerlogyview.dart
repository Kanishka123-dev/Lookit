import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/rasipalanmodals/pallipalankal.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Yearlyrasipalan.dart';

class Numerlogyview extends StatefulWidget {
  final String category;
  final String type;
  final String pagetitle;

  const Numerlogyview(
      {Key? key,
      required this.category,
      required this.type,
      required this.pagetitle})
      : super(key: key);

  @override
  _NumerlogyviewState createState() => _NumerlogyviewState();
}

class _NumerlogyviewState extends State<Numerlogyview> {
  bool isLoading = false;
  List<RasiItem> maniyadilengthdata = [];
  RasiItem? numericdata;

  String imageString = '';

  Future<void> loadOfflineCommonInfo() async {
    setState(() {
      isLoading = true;
    });

    final String response =
        await rootBundle.loadString('assets/json/manaiyadivilakkam.json');
    final Map<String, dynamic> data = json.decode(response);
    print(widget.category);
    if (widget.category == "aboutnumerlogy") {
      print(widget.category);
      List<dynamic> horoAttributesJson = data[widget.category];
      setState(() {
        maniyadilengthdata =
            horoAttributesJson.map((e) => RasiItem.fromJson(e)).toList();
        print(maniyadilengthdata!.length!);
        isLoading = false;
      });
    } else {
      final horoAttributesJson = data[widget.category][widget.type];
      setState(() {
        numericdata = RasiItem.fromJson(horoAttributesJson);
        print(numericdata!.title!);
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadOfflineCommonInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.pagetitle,
          style: GoogleFonts.anekTamil(
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w600,
              fontSize: 15),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
            // Your cancel action
          },
        ),
      ),
      body: isLoading
          ? Center(child: fullScreenLoader())
          : SingleChildScrollView(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      if (widget.category != "aboutnumerlogy" &&
                          numericdata != null)
                        Text(
                          numericdata!.title,
                          style: GoogleFonts.anekTamil(
                            fontSize: 18,
                            color: AppColor.colorfourthPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      buildContent()
                    ],
                  )),
            ),
    );
  }

  Widget buildContent() {
    if (widget.category == "aboutnumerlogy") {
      return maniyadilengthdata.isEmpty
          ? const SizedBox()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: maniyadilengthdata
                  .map<Widget>(
                      (item) => formatporuthambox(item.title, item.value))
                  .toList(),
            );
    } else {
      return formatPagedstarlines(numericdata!.value);
    }
  }
}

formatPagedstarlines(String content) {
  List<String> paragraphs = content.split('.');
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.only(),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: paragraphs.asMap().entries.map((para) {
          final index = para.key;
          final item = para.value;
          final isLast = index == paragraphs.length - 1;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.star,
                  color: Color(0xFF9D3400),
                  size: 20,
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Text(
                    '${para.value}.',
                    style: GoogleFonts.anekTamil(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack),
                    textAlign: TextAlign.left,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ),
  );
}

formatporuthambox(String title, String content) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(15),
            bottomRight: Radius.circular(15),
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15)),
        border: Border.all(
          width: 1,
          color: AppColor.colorbordercolor,
        )),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
          decoration: const BoxDecoration(
            color: Color(0xFF13294B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.anekTamil(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15),
            ),
            color: AppColor.colorboxcolor,
            // borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Center(
            child: Text(
              content,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        )
      ],
    ),
  );
}
