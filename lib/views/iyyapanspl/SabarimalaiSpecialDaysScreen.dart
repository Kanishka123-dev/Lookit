import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/utils/AppDateUtils.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/IyyapanSpecialList.dart';

class SabarimalaiSpecialDaysScreen extends StatefulWidget {
  const SabarimalaiSpecialDaysScreen({super.key});

  @override
  State<SabarimalaiSpecialDaysScreen> createState() =>
      _SabarimalaiSpecialDaysScreenState();
}

class _SabarimalaiSpecialDaysScreenState
    extends State<SabarimalaiSpecialDaysScreen> {
  List<SpecialDay> listEvents = [];
  List<SpecialDay> offlineAllSpecialDaysList = [];
  List<ModelSpecialDayFormatList> listFormatData = [];
  String dropdownvalue = AppDateUtils.getCurrentTime("yyyy");
  static const List<String> _dropdownItems = ['2024', '2025'];

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> specialDays = data['specialDays'];

    offlineAllSpecialDaysList.clear();
    setState(() {
      listEvents =
          specialDays.map((json) => SpecialDay.fromJson(json)).toList();
    });
    formatFilterData(dropdownvalue);
  }

  formatFilterData(String year) {
    List<SpecialDay> listJan = [];
    List<SpecialDay> listFeb = [];
    List<SpecialDay> listMar = [];
    List<SpecialDay> listApr = [];
    List<SpecialDay> listMay = [];
    List<SpecialDay> listJun = [];
    List<SpecialDay> listJul = [];
    List<SpecialDay> listAug = [];
    List<SpecialDay> listSep = [];
    List<SpecialDay> listOct = [];
    List<SpecialDay> listNov = [];
    List<SpecialDay> listDec = [];

    for (int i = 0; i < listEvents.length; i++) {
      if (listEvents[i].date.toString().startsWith(year)) {
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "January") {
          listJan.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "February") {
          listFeb.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "March") {
          listMar.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "April") {
          listApr.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "May") {
          listMay.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "June") {
          listJun.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "July") {
          listJul.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "August") {
          listAug.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "September") {
          listSep.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "October") {
          listOct.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "November") {
          listNov.add(listEvents[i]);
        }
        if (AppDateUtils.formatDateFromString(listEvents[i].date, "MMMM") ==
            "December") {
          listDec.add(listEvents[i]);
        }
      }
    }
    setState(() {
      listFormatData.clear();

      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "ஜனவரி",
          isExpand: true,
          data: listJan,
          borderColor: getHeaderBorderColor("jan", year),
          labelColor: getHeaderLabelColor("jan", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "பிப்ரவரி",
          isExpand: true,
          data: listFeb,
          borderColor: getHeaderBorderColor("feb", year),
          labelColor: getHeaderLabelColor("feb", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "மார்ச்",
          isExpand: true,
          data: listMar,
          borderColor: getHeaderBorderColor("mar", year),
          labelColor: getHeaderLabelColor("mar", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "ஏப்ரல்",
          isExpand: true,
          data: listApr,
          borderColor: getHeaderBorderColor("apr", year),
          labelColor: getHeaderLabelColor("apr", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "மே",
          isExpand: true,
          data: listMay,
          borderColor: getHeaderBorderColor("may", year),
          labelColor: getHeaderLabelColor("may", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "ஜூன்",
          isExpand: true,
          data: listJun,
          borderColor: getHeaderBorderColor("jun", year),
          labelColor: getHeaderLabelColor("jun", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "ஜூலை",
          isExpand: true,
          data: listJul,
          borderColor: getHeaderBorderColor("jul", year),
          labelColor: getHeaderLabelColor("jul", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "ஆகஸ்ட்",
          isExpand: true,
          data: listAug,
          borderColor: getHeaderBorderColor("aug", year),
          labelColor: getHeaderLabelColor("aug", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "செப்டம்பர்",
          isExpand: true,
          data: listSep,
          borderColor: getHeaderBorderColor("sep", year),
          labelColor: getHeaderBorderColor("sep", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "அக்டோபர்",
          isExpand: true,
          data: listOct,
          borderColor: getHeaderBorderColor("oct", year),
          labelColor: getHeaderLabelColor("oct", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "நவம்பர்",
          isExpand: true,
          data: listNov,
          borderColor: getHeaderBorderColor("nov", year),
          labelColor: getHeaderLabelColor("nov", year)));
      listFormatData.add(ModelSpecialDayFormatList(
          monthTitle: "டிசம்பர்",
          isExpand: true,
          data: listDec,
          borderColor: getHeaderBorderColor("dec", year),
          labelColor: getHeaderLabelColor("dec", year)));
    });
  }

  @override
  void initState() {
    loadOfflineEvents();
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
          formatPageHeader("சிறப்பு நாட்கள்"),
          Container(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                    text: "Year",
                    style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                Spacer(),
                Spacer(),
                Container(
                  height: 35,
                  color: AppColor.colorPrimary,
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorWhite,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(color: AppColor.colorWhite)),
                    underline: SizedBox.shrink(),
                    value: dropdownvalue,
                    selectedItemBuilder: (BuildContext context) {
                      return _dropdownItems.map((String value) {
                        return Container(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              value,
                              style: TextStyle(
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _dropdownItems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Text(
                          items,
                          style: AppStyle.colorBlack12,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        formatFilterData(dropdownvalue);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listFormatData.length,
                      itemBuilder: (context, index) {
                        return (listFormatData[index].data.length > 0)
                            ? Container(
                                margin: EdgeInsets.only(
                                    top: 12, left: 10, right: 10),
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          listFormatData[index].isExpand =
                                              !listFormatData[index].isExpand;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(10),
                                              topRight: Radius.circular(10),
                                            ),
                                            color: listFormatData[index]
                                                .borderColor),
                                        child: Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 10,
                                                  bottom: 10,
                                                  left: 10),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    listFormatData[index]
                                                        .monthTitle,
                                                    style: AppStyle
                                                        .txtFieldHeader
                                                        .copyWith(
                                                            color:
                                                                listFormatData[
                                                                        index]
                                                                    .labelColor),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Spacer(),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 10.0),
                                              child: Icon(
                                                listFormatData[index].isExpand
                                                    ? Icons.expand_less
                                                    : Icons.expand_more,
                                                color: listFormatData[index]
                                                    .labelColor,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: Duration(milliseconds: 200),
                                      child: listFormatData[index].isExpand
                                          ? Container(
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color:
                                                          AppColor.colorBlack)),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: ListView.separated(
                                                  shrinkWrap: true,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  itemCount:
                                                      listFormatData[index]
                                                          .data
                                                          .length,
                                                  itemBuilder:
                                                      (context, index1) {
                                                    var event =
                                                        listFormatData[index]
                                                            .data[index1];
                                                    return Container(
                                                      margin: EdgeInsets.only(
                                                          top: 12,
                                                          left: 10,
                                                          right: 10),
                                                      child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Container(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      vertical:
                                                                          5),
                                                              width: 80,
                                                              decoration: getEventDateDecoration(
                                                                  AppDateUtils
                                                                      .checkDateStatus(
                                                                          event
                                                                              .date)),
                                                              child: Column(
                                                                  children: [
                                                                    appText(
                                                                      text: AppDateUtils.formatDateFromString(
                                                                              event
                                                                                  .date,
                                                                              "MMM") +
                                                                          " - " +
                                                                          AppDateUtils.formatDateFromString(
                                                                              event.date,
                                                                              "EEE"),
                                                                      style: AppStyle
                                                                          .txtSubTitle
                                                                          .copyWith(
                                                                        fontSize:
                                                                            14,
                                                                        color: AppColor
                                                                            .colorBlack,
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                      ),
                                                                    ),
                                                                    appText(
                                                                      text: AppDateUtils.formatDateFromString(
                                                                          event
                                                                              .date,
                                                                          "dd"),
                                                                      style: AppStyle
                                                                          .txtTitle
                                                                          .copyWith(
                                                                        fontSize:
                                                                            25,
                                                                        color: AppColor
                                                                            .colorBlack,
                                                                        fontWeight:
                                                                            FontWeight.w700,
                                                                      ),
                                                                    ),
                                                                  ]),
                                                            ),
                                                            const SizedBox(
                                                                width: 16),
                                                            Expanded(
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    event
                                                                        .description
                                                                        .toString(),
                                                                    style: AppStyle
                                                                        .txtFieldHeader,
                                                                  ),
                                                                  if (event
                                                                          .dateclose
                                                                          .toString() !=
                                                                      "-") ...[
                                                                    Container(
                                                                      child:
                                                                          Text(
                                                                        AppDateUtils.formatDateFromString(event.date, "dd-MM-yyyy").toString() +
                                                                            " - " +
                                                                            AppDateUtils.formatDateFromString(event.dateclose, "dd-MM-yyyy").toString(),
                                                                        style: AppStyle
                                                                            .txtFieldValue
                                                                            .copyWith(color: AppColor.colorSecondary),
                                                                      ),
                                                                    )
                                                                  ]
                                                                ],
                                                              ),
                                                            ),
                                                          ]),
                                                    );
                                                  },
                                                  separatorBuilder:
                                                      (BuildContext context,
                                                          int index) {
                                                    return Container();
                                                  },
                                                ),
                                              ),
                                            )
                                          : Container(),
                                    ),
                                  ],
                                ),
                              )
                            : Container();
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
