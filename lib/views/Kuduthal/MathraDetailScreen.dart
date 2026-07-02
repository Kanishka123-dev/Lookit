import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/MathraModelList.dart';

class MathraDetailScreen extends StatefulWidget {
  final String screenName;
  final String objectName;

  const MathraDetailScreen(
      {super.key, required this.screenName, required this.objectName});

  @override
  State<MathraDetailScreen> createState() => _MathraDetailScreenState();
}

class _MathraDetailScreenState extends State<MathraDetailScreen> {
  List<Planetsmantra> planetsmantra = [];

  MathraModelList jsonResponse = MathraModelList(planetsmantra: []);

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString =
        await rootBundle.loadString('assets/json/extraJson/mantra.json');

    jsonResponse = MathraModelList.fromJson(json.decode(jsonString));

    setState(() {
      planetsmantra = jsonResponse.planetsmantra;
    });
  }

  @override
  void initState() {
    objectJson = widget.objectName;
    screenName = widget.screenName;
    loadOfflineAstroInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
          backgroundColor: AppColor.colorWhite,
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
              onPressed: () {
                Get.back();
              }),
          title: SizedBox(
              child: Column(children: [
            Text("மக்கள் நாட்காட்டி",
                style: AppStyle.whithe14
                    .copyWith(fontSize: 20, color: AppColor.colorPrimary)),
          ]))),
      body: Column(
        children: [
          formatPageHeader(screenName),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: planetsmantra.length,
                      itemBuilder: (context, index) {
                        return Container(
                          decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColor.colorGrayLight),
                              color: AppColor.colorWhite,
                              borderRadius: BorderRadius.circular(5)),
                          margin: EdgeInsets.only(top: 12, left: 10, right: 10),
                          child: Column(
                            children: [
                              Container(
                                width: double.maxFinite,
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColor.colorfourthPrimary),
                                    color: AppColor.colorfourthPrimary,
                                    borderRadius: BorderRadius.circular(5)),
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  planetsmantra[index].planet,
                                  style: AppStyle.txtFieldHeader
                                      .copyWith(color: AppColor.colorWhite),
                                ),
                              ),
                              Divider(
                                height: 10,
                                color: AppColor.colorGrayLightHigh,
                              ),
                              Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "கடவுள்",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text: planetsmantra[index].god,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                              Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "கிழமை",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text: planetsmantra[index].day,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                              Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "மூல மந்திரம்",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text: planetsmantra[index].moolamantra,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                              Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "சோஸ்திரம்",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text: planetsmantra[index].sosthiram,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                              Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "சோஸ்திரம் தமிழ்",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text:
                                            planetsmantra[index].sosthiramtamil,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                    left: 10, right: 10, bottom: 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: "காயத்ரி மந்திரம்",
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            color:
                                                AppColor.colorsecondPrimary)),
                                    appText(
                                        text:
                                            planetsmantra[index].gayathrimantra,
                                        style: AppStyle.txtFieldValue.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500))
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
