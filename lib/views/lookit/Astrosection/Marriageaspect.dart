import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';

class Marriageaspect extends StatefulWidget {
  const Marriageaspect({Key? key}) : super(key: key);

  @override
  _MarriageaspectState createState() => _MarriageaspectState();
}

class _MarriageaspectState extends State<Marriageaspect> {
  String objectJson = '';
  List<DinaPoruthamModel> listSpecialDays = [];

  Future<void> loadOfflineRashiInfo() async {
    final String response = await rootBundle
        .loadString('assets/json/viradhamFestivalsJson/viradhamfestivals.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> religionSpecialDayJson = data['porutham'];

    listSpecialDays.clear();
    setState(() {
      listSpecialDays = religionSpecialDayJson
          .map((json) => DinaPoruthamModel.fromJson(json))
          .toList();
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadOfflineRashiInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "திருமண பொருத்தம்",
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Container(
            child: ListView.separated(
                separatorBuilder: (context, index) {
                  return SizedBox(
                    height: 10,
                  );
                },
                itemCount: listSpecialDays.length,
                itemBuilder: (context, index) {
                  final list = listSpecialDays[index];
                  return formatporuthambox(list.name, list.summary);
                })),
      ),
    );
  }
}

formatporuthambox(String title, String content) {
  return Container(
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

class DinaPoruthamModel {
  final String name;
  final String summary;

  DinaPoruthamModel({
    required this.name,
    required this.summary,
  });

  factory DinaPoruthamModel.fromJson(Map<String, dynamic> json) {
    return DinaPoruthamModel(
      name: json['name'] ?? '',
      summary: json['summary'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'summary': summary,
    };
  }
}
