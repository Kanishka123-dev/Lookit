import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/AstroModelList.dart';

class AstroDetailScreen extends StatefulWidget {
  final String screenName;
  final String objectName;

  const AstroDetailScreen(
      {super.key, required this.screenName, required this.objectName});

  @override
  State<AstroDetailScreen> createState() => _AstroDetailScreenState();
}

class _AstroDetailScreenState extends State<AstroDetailScreen> {
  List<Starandgod> starandgod = [];
  List<Planetandstar> planetandstar = [];
  List<Rasis> listRasi = [];
  Kattam listData = Kattam(description: '', info: []);

  AstroModelList jsonResponse = AstroModelList(
      panchangamdefinition: '',
      panchangamAttributes: '',
      starandgod: [],
      planetandstar: [],
      kattam: Kattam(description: '', info: []),
      moonday: Kattam(description: '', info: []),
      rasi: []);

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineAstroInfo() async {
    final String jsonString =
        await rootBundle.loadString('assets/json/extraJson/astro.json');

    jsonResponse = AstroModelList.fromJson(json.decode(jsonString));

    setState(() {
      if (objectJson == "starandgod") {
        starandgod = jsonResponse.starandgod;
      }
      if (objectJson == "planetandstar") {
        planetandstar = jsonResponse.planetandstar;
      }
      if (objectJson == "kattam") {
        listData = jsonResponse.kattam;
      }
      if (objectJson == "moonday") {
        listData = jsonResponse.moonday;
      }
      if (objectJson == "rasi") {
        listRasi = jsonResponse.rasi;
      }
    });

    // formatFilterData(dropdownvalue);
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
                  if (objectJson == "starandgod") ...[
                    ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: starandgod.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: AppColor.colorGrayLight),
                                color: AppColor.colorWhite,
                                borderRadius: BorderRadius.circular(5)),
                            margin:
                                EdgeInsets.only(top: 12, left: 10, right: 10),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                          radius: 20,
                                          backgroundColor:
                                              AppColor.colorPrimary,
                                          child: Padding(
                                            padding: const EdgeInsets.all(3.0),
                                            child: Image.asset(
                                              'assets/images/star/' +
                                                  starandgod[index].image,
                                              height: 35,
                                            ),
                                          )),
                                      SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            starandgod[index].star,
                                            style: AppStyle.txtFieldHeader,
                                          ),
                                          Text(
                                            starandgod[index].god,
                                            style: AppStyle.txtFieldHeader
                                                .copyWith(
                                                    color:
                                                        AppColor.colorSecondary,
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 10,
                                  color: AppColor.colorGrayLightHigh,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: appText(
                                      text: starandgod[index].temples,
                                      style: AppStyle.txtFieldValue.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400)),
                                )
                              ],
                            ),
                          );
                        }),
                    SizedBox(height: 20),
                  ],
                  if (objectJson == "planetandstar") ...[
                    ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: planetandstar.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: AppColor.colorGrayLight),
                                color: AppColor.colorWhite,
                                borderRadius: BorderRadius.circular(5)),
                            margin:
                                EdgeInsets.only(top: 12, left: 10, right: 10),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(3.0),
                                        child: Image.asset(
                                          'assets/images/planets/' +
                                              planetandstar[index].image,
                                          height: 35,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            planetandstar[index].planet,
                                            style: AppStyle.txtFieldHeader,
                                          ),
                                          Text(
                                            planetandstar[index].star,
                                            style: AppStyle.txtFieldHeader
                                                .copyWith(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 10,
                                  color: AppColor.colorGrayLightHigh,
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 10, right: 10, bottom: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      appText(
                                          text: "திசை",
                                          style: AppStyle.txtTitle
                                              .copyWith(fontSize: 13)),
                                      Spacer(),
                                      appText(
                                          text: planetandstar[index].directions,
                                          style: AppStyle.txtFieldValue
                                              .copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColor.colorSecondary))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 10, right: 10, bottom: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      appText(
                                          text: "வண்ணம்",
                                          style: AppStyle.txtTitle
                                              .copyWith(fontSize: 13)),
                                      Spacer(),
                                      appText(
                                          text: planetandstar[index].color,
                                          style: AppStyle.txtFieldValue
                                              .copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColor.colorSecondary))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 10, right: 10, bottom: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      appText(
                                          text: "மனைவி",
                                          style: AppStyle.txtTitle
                                              .copyWith(fontSize: 13)),
                                      Spacer(),
                                      appText(
                                          text: planetandstar[index].wifename,
                                          style: AppStyle.txtFieldValue
                                              .copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColor.colorSecondary))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 10, right: 10, bottom: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      appText(
                                          text: "கோவில்",
                                          style: AppStyle.txtTitle
                                              .copyWith(fontSize: 13)),
                                      SizedBox(width: 20),
                                      Expanded(
                                        child: appText(
                                            textAlign: TextAlign.end,
                                            text:
                                                planetandstar[index].templename,
                                            style: AppStyle.txtFieldValue
                                                .copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColor
                                                        .colorSecondary)),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    SizedBox(height: 20),
                  ],
                  if (objectJson == "kattam" || objectJson == "moonday") ...[
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: appText(
                          text: listData.description,
                          style: AppStyle.txtTitle.copyWith(
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    ),
                    SizedBox(height: 10),
                    ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: listData.info.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: AppColor.colorGrayLight),
                                color: AppColor.colorWhite,
                                borderRadius: BorderRadius.circular(5)),
                            margin:
                                EdgeInsets.only(top: 12, left: 10, right: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    listData.info[index].name,
                                    style: AppStyle.txtFieldHeader
                                        .copyWith(fontSize: 16),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    listData.info[index].desc,
                                    style: AppStyle.txtFieldHeader.copyWith(
                                        color: AppColor.colorSecondary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    SizedBox(height: 20),
                  ],
                  if (objectJson == "rasi") ...[
                    ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: listRasi.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: AppColor.colorGrayLight),
                                color: AppColor.colorWhite,
                                borderRadius: BorderRadius.circular(5)),
                            margin:
                                EdgeInsets.only(top: 12, left: 10, right: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(3.0),
                                        child: Image.asset(
                                          'assets/images/rasi/active/' +
                                              listRasi[index].icon,
                                          height: 25,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        listRasi[index].name,
                                        style: AppStyle.txtFieldHeader
                                            .copyWith(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: 10, right: 10, bottom: 10),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        appText(
                                            text: "நட்சத்திரம்",
                                            style: AppStyle.txtTitle
                                                .copyWith(fontSize: 13)),
                                        SizedBox(width: 20),
                                        Expanded(
                                          child: appText(
                                              textAlign: TextAlign.end,
                                              text: listRasi[index]
                                                  .star
                                                  .replaceAll(",", "\n"),
                                              style: AppStyle.txtFieldValue
                                                  .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColor
                                                          .colorSecondary)),
                                        )
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: 10, right: 10, bottom: 5),
                                    child: Row(
                                      children: [
                                        appText(
                                            text: "கிரகம்",
                                            style: AppStyle.txtTitle
                                                .copyWith(fontSize: 13)),
                                        SizedBox(width: 20),
                                        Expanded(
                                          child: appText(
                                              textAlign: TextAlign.end,
                                              text: listRasi[index].planet,
                                              style: AppStyle.txtFieldValue
                                                  .copyWith(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColor
                                                          .colorSecondary)),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    SizedBox(height: 20),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
