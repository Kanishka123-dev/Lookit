import 'dart:convert';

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

class SabarimalaiEventsScreen extends StatefulWidget {
  const SabarimalaiEventsScreen({super.key});

  @override
  State<SabarimalaiEventsScreen> createState() =>
      _SabarimalaiEventsScreenState();
}

class _SabarimalaiEventsScreenState extends State<SabarimalaiEventsScreen> {
  List<Schedule> listEvents = [];
  List<Schedule> offlineAllSpecialDaysList = [];
  List<ModelScheduleFormatList> listFormatData = [];
  String dropdownvalue = AppDateUtils.getCurrentTime("yyyy");
  static const List<String> _dropdownItems = ['2024'];

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> pojaiEvents = data['schedule'];

    offlineAllSpecialDaysList.clear();
    setState(() {
      listEvents = pojaiEvents.map((json) => Schedule.fromJson(json)).toList();
    });
    formatFilterData();
  }

  formatFilterData() {
    setState(() {
      List<Schedule> listJan = [];
      List<Schedule> listFeb = [];
      List<Schedule> listMar = [];
      List<Schedule> listApr = [];
      List<Schedule> listMay = [];
      List<Schedule> listJun = [];
      List<Schedule> listJul = [];
      List<Schedule> listAug = [];
      List<Schedule> listSep = [];
      List<Schedule> listOct = [];
      List<Schedule> listNov = [];
      List<Schedule> listDec = [];

      for (int i = 0; i < listEvents.length; i++) {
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

      listFormatData.clear();
      String year = AppDateUtils.getCurrentTime("yyyy");

      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "ஜனவரி",
          isExpand: true,
          data: listJan,
          borderColor: getHeaderBorderColor("jan", year),
          labelColor: getHeaderLabelColor("jan", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "பிப்ரவரி",
          isExpand: true,
          data: listFeb,
          borderColor: getHeaderBorderColor("feb", year),
          labelColor: getHeaderLabelColor("feb", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "மார்ச்",
          isExpand: true,
          data: listMar,
          borderColor: getHeaderBorderColor("mar", year),
          labelColor: getHeaderLabelColor("mar", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "ஏப்ரல்",
          isExpand: true,
          data: listApr,
          borderColor: getHeaderBorderColor("apr", year),
          labelColor: getHeaderLabelColor("apr", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "மே",
          isExpand: true,
          data: listMay,
          borderColor: getHeaderBorderColor("may", year),
          labelColor: getHeaderLabelColor("may", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "ஜூன்",
          isExpand: true,
          data: listJun,
          borderColor: getHeaderBorderColor("jun", year),
          labelColor: getHeaderLabelColor("jun", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "ஜூலை",
          isExpand: true,
          data: listJul,
          borderColor: getHeaderBorderColor("jul", year),
          labelColor: getHeaderLabelColor("jul", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "ஆகஸ்ட்",
          isExpand: true,
          data: listAug,
          borderColor: getHeaderBorderColor("aug", year),
          labelColor: getHeaderLabelColor("aug", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "செப்டம்பர்",
          isExpand: true,
          data: listSep,
          borderColor: getHeaderBorderColor("sep", year),
          labelColor: getHeaderBorderColor("sep", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "அக்டோபர்",
          isExpand: true,
          data: listOct,
          borderColor: getHeaderBorderColor("oct", year),
          labelColor: getHeaderLabelColor("oct", year)));
      listFormatData.add(ModelScheduleFormatList(
          monthTitle: "நவம்பர்",
          isExpand: true,
          data: listNov,
          borderColor: getHeaderBorderColor("nov", year),
          labelColor: getHeaderLabelColor("nov", year)));
      listFormatData.add(ModelScheduleFormatList(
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
          formatPageHeader("சபரிமலை நிகழ்வுகள்"),
          Container(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                    text: "Year",
                    style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                Spacer(),
                Container(
                    padding:
                        EdgeInsets.only(left: 16, right: 16, top: 5, bottom: 5),
                    color: AppColor.colorViolet,
                    child: appText(
                        text: "2024",
                        style: AppStyle.txtFieldHeader
                            .copyWith(color: AppColor.colorWhite))),
              ],
            ),
          ),
          Expanded(
            child: listFormatData.isEmpty
                ? fullScreenLoader()
                : SingleChildScrollView(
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
                                                    !listFormatData[index]
                                                        .isExpand;
                                              });
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(10),
                                                    topRight:
                                                        Radius.circular(10),
                                                  ),
                                                  color: listFormatData[index]
                                                      .borderColor),
                                              child: Row(
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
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
                                                                  color: listFormatData[
                                                                          index]
                                                                      .labelColor),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Spacer(),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            right: 10.0),
                                                    child: Icon(
                                                      listFormatData[index]
                                                              .isExpand
                                                          ? Icons.expand_less
                                                          : Icons.expand_more,
                                                      color:
                                                          listFormatData[index]
                                                              .labelColor,
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                          AnimatedContainer(
                                            duration:
                                                Duration(milliseconds: 200),
                                            child:
                                                listFormatData[index].isExpand
                                                    ? Container(
                                                        decoration: BoxDecoration(
                                                            border: Border.all(
                                                                color: AppColor
                                                                    .colorBlack)),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(8.0),
                                                          child: ListView
                                                              .separated(
                                                            shrinkWrap: true,
                                                            physics:
                                                                const NeverScrollableScrollPhysics(),
                                                            itemCount:
                                                                listFormatData[
                                                                        index]
                                                                    .data
                                                                    .length,
                                                            itemBuilder:
                                                                (context,
                                                                    index1) {
                                                              var event =
                                                                  listFormatData[
                                                                          index]
                                                                      .data[index1];
                                                              return Container(
                                                                margin: EdgeInsets
                                                                    .only(
                                                                        top: 12,
                                                                        left:
                                                                            10,
                                                                        right:
                                                                            10),
                                                                child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .start,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Container(
                                                                        padding:
                                                                            EdgeInsets.symmetric(vertical: 5),
                                                                        width:
                                                                            60,
                                                                        decoration:
                                                                            getEventDateDecoration(AppDateUtils.checkDateStatus(event.date)),
                                                                        child: Column(
                                                                            children: [
                                                                              appText(
                                                                                text: AppDateUtils.formatDateFromString(event.date, "MMM"),
                                                                                style: AppStyle.txtSubTitle.copyWith(
                                                                                  fontSize: 14,
                                                                                  color: AppColor.colorBlack,
                                                                                  fontWeight: FontWeight.w600,
                                                                                ),
                                                                              ),
                                                                              appText(
                                                                                text: AppDateUtils.formatDateFromString(event.date, "dd"),
                                                                                style: AppStyle.txtTitle.copyWith(
                                                                                  fontSize: 25,
                                                                                  color: AppColor.colorBlack,
                                                                                  fontWeight: FontWeight.w700,
                                                                                ),
                                                                              ),
                                                                              appText(
                                                                                text: AppDateUtils.formatDateFromString(event.date, "EEE"),
                                                                                style: AppStyle.txtSubTitle.copyWith(
                                                                                  fontSize: 14,
                                                                                  color: AppColor.colorBlack,
                                                                                  fontWeight: FontWeight.w600,
                                                                                ),
                                                                              ),
                                                                            ]),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              16),
                                                                      Expanded(
                                                                        child: ListView
                                                                            .separated(
                                                                          shrinkWrap:
                                                                              true,
                                                                          physics:
                                                                              const NeverScrollableScrollPhysics(),
                                                                          itemCount: event
                                                                              .data
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, innerIndex) {
                                                                            var listData =
                                                                                event.data[innerIndex];
                                                                            return Container(
                                                                              padding: EdgeInsets.only(top: 5, bottom: 5),
                                                                              child: Row(children: [
                                                                                Expanded(
                                                                                  child: appText(
                                                                                    text: listData.pujas.toString().trim(),
                                                                                    style: AppStyle.txtFieldValue,
                                                                                  ),
                                                                                ),
                                                                                Expanded(
                                                                                  child: appText(maxLines: 1, text: ": " + listData.timing, style: AppStyle.txtFieldValue),
                                                                                ),
                                                                              ]),
                                                                            );
                                                                          },
                                                                          separatorBuilder:
                                                                              (BuildContext context, int index) {
                                                                            return Divider(
                                                                              height: 5,
                                                                              color: AppColor.grey10,
                                                                              thickness: 0.2,
                                                                            );
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ]),
                                                              );
                                                            },
                                                            separatorBuilder:
                                                                (BuildContext
                                                                        context,
                                                                    int index) {
                                                              return Divider(
                                                                height: 10,
                                                                color: AppColor
                                                                    .grey10,
                                                                thickness: 1,
                                                              );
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
