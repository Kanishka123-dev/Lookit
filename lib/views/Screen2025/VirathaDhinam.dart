import 'dart:convert';

import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/models/ModelVirathaDhinamList.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/utils/AppDateUtils.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../DayCalendarScreen.dart';

class VirathaDhinam extends StatefulWidget {
  final String name;
  final String object;

  const VirathaDhinam({super.key, required this.name, required this.object});

  @override
  State<VirathaDhinam> createState() => _VirathaDhinamState();
}

class _VirathaDhinamState extends State<VirathaDhinam> {
  List<ModelVirathaDhinam> listVirathaDhinam = [];
  List<ModelVirathaDhinamFormatList> listFormatVirathaDhinam = [];
  String objectJson = '';
  String screenName = '';
  String dropdownvalue = '2027';
  static const List<String> _dropdownItems = ['2024', '2025', '2026', '2027'];

  Future<void> loadOfflineRashiInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/json/2025YearJson/VirathaDhinam.json',
    );

    final jsonData = json.decode(jsonString);
    ModelVirathaDhinamList data = ModelVirathaDhinamList.fromJson(jsonData);

    if (objectJson == "Pradosham") {
      listVirathaDhinam = data.pradosham;
    }
    if (objectJson == "Ammavasai") {
      listVirathaDhinam = data.ammavasai;
    }
    if (objectJson == "Sivarathri") {
      listVirathaDhinam = data.sivarathri;
    }
    if (objectJson == "Sashti") {
      listVirathaDhinam = data.sashti;
    }
    if (objectJson == "Astami") {
      listVirathaDhinam = data.astami;
    }
    if (objectJson == "Navami") {
      listVirathaDhinam = data.navami;
    }
    if (objectJson == "Dhasami") {
      listVirathaDhinam = data.dhasami;
    }
    if (objectJson == "Ekadhasi") {
      listVirathaDhinam = data.ekadhasi;
    }
    if (objectJson == "Chathurthi") {
      listVirathaDhinam = data.chathurthi;
    }
    if (objectJson == "Pournami") {
      listVirathaDhinam = data.pournami;
    }
    if (objectJson == "Kiruthigai") {
      listVirathaDhinam = data.kiruthigai;
    }

    formatFilterData(dropdownvalue);
  }

  formatFilterData(String year) {
    setState(() {
      List<ModelVirathaDhinam> listJan = [];
      List<ModelVirathaDhinam> listFeb = [];
      List<ModelVirathaDhinam> listMar = [];
      List<ModelVirathaDhinam> listApr = [];
      List<ModelVirathaDhinam> listMay = [];
      List<ModelVirathaDhinam> listJun = [];
      List<ModelVirathaDhinam> listJul = [];
      List<ModelVirathaDhinam> listAug = [];
      List<ModelVirathaDhinam> listSep = [];
      List<ModelVirathaDhinam> listOct = [];
      List<ModelVirathaDhinam> listNov = [];
      List<ModelVirathaDhinam> listDec = [];

      for (int i = 0; i < listVirathaDhinam.length; i++) {
        if (listVirathaDhinam[i].dBdateformat.startsWith(year)) {
          if (listVirathaDhinam[i].engMonth == "January") {
            listJan.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "February") {
            listFeb.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "March") {
            listMar.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "April") {
            listApr.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "May") {
            listMay.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "June") {
            listJun.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "July") {
            listJul.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "August") {
            listAug.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "September") {
            listSep.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "October") {
            listOct.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "November") {
            listNov.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "December") {
            listDec.add(listVirathaDhinam[i]);
          }
        }
      }

      listFormatVirathaDhinam.clear();

      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "ஜனவரி",
          isExpand: true,
          data: listJan,
          borderColor: getHeaderBorderColor("jan", year),
          labelColor: getHeaderLabelColor("jan", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "பிப்ரவரி",
          isExpand: true,
          data: listFeb,
          borderColor: getHeaderBorderColor("feb", year),
          labelColor: getHeaderLabelColor("feb", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "மார்ச்",
          isExpand: true,
          data: listMar,
          borderColor: getHeaderBorderColor("mar", year),
          labelColor: getHeaderLabelColor("mar", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "ஏப்ரல்",
          isExpand: true,
          data: listApr,
          borderColor: getHeaderBorderColor("apr", year),
          labelColor: getHeaderLabelColor("apr", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "மே",
          isExpand: true,
          data: listMay,
          borderColor: getHeaderBorderColor("may", year),
          labelColor: getHeaderLabelColor("may", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "ஜூன்",
          isExpand: true,
          data: listJun,
          borderColor: getHeaderBorderColor("jun", year),
          labelColor: getHeaderLabelColor("jun", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "ஜூலை",
          isExpand: true,
          data: listJul,
          borderColor: getHeaderBorderColor("jul", year),
          labelColor: getHeaderLabelColor("jul", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "ஆகஸ்ட்",
          isExpand: true,
          data: listAug,
          borderColor: getHeaderBorderColor("aug", year),
          labelColor: getHeaderLabelColor("aug", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "செப்டம்பர்",
          isExpand: true,
          data: listSep,
          borderColor: getHeaderBorderColor("sep", year),
          labelColor: getHeaderLabelColor("sep", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "அக்டோபர்",
          isExpand: true,
          data: listOct,
          borderColor: getHeaderBorderColor("oct", year),
          labelColor: getHeaderLabelColor("oct", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "நவம்பர்",
          isExpand: true,
          data: listNov,
          borderColor: getHeaderBorderColor("nov", year),
          labelColor: getHeaderLabelColor("nov", year),
        ),
      );
      listFormatVirathaDhinam.add(
        ModelVirathaDhinamFormatList(
          monthTitle: "டிசம்பர்",
          isExpand: true,
          data: listDec,
          borderColor: getHeaderBorderColor("dec", year),
          labelColor: getHeaderLabelColor("dec", year),
        ),
      );
    });
  }

  @override
  void initState() {
    objectJson = widget.object;
    screenName = widget.name;
    loadOfflineRashiInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.textStyleBold.copyWith(
              color: AppColor.colorPrimary,
              fontSize: 18,
            ),
          ),
          backgroundColor: Colors.transparent,
          // centerTitle: true,
          leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          ),
        ),
        // backgroundColor: AppColor.colorWhite,
        // appBar: AppBar(
        //     backgroundColor: AppColor.colorWhite,
        //     shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        //     surfaceTintColor: AppColor.colorWhite,
        //     elevation: 3,
        //     leading: IconButton(
        //         icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
        //         onPressed: () {
        //           Get.back();
        //         }),
        //     title: Text(
        //       "மக்கள் நாட்காட்டி",
        //       style: AppStyle.txtTitle
        //           .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        //     )),
        body: Column(
          children: [
            formatPageHeader(screenName),
            Container(
              padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
              child: Row(
                children: [
                  appText(
                    text: "Select Year",
                    style: AppStyle.txtTitle.copyWith(fontSize: 18),
                  ),
                  Spacer(),
                  Container(
                    height: 35,
                    color: AppColor.colorViolet,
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
                        decoration: BoxDecoration(color: AppColor.colorWhite),
                      ),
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
                                style: TextStyle(color: AppColor.colorWhite),
                              ),
                            ),
                          );
                        }).toList();
                      },
                      items: _dropdownItems.map((String items) {
                        return DropdownMenuItem(
                          value: items,
                          child: Text(items, style: AppStyle.colorBlack12),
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
                      itemCount: listFormatVirathaDhinam.length,
                      itemBuilder: (context, index) {
                        return (listFormatVirathaDhinam[index].data.length > 0)
                            ? Container(
                                margin: EdgeInsets.only(
                                  top: 12,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          listFormatVirathaDhinam[index]
                                                  .isExpand =
                                              !listFormatVirathaDhinam[index]
                                                  .isExpand;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                          color: listFormatVirathaDhinam[index]
                                              .borderColor,
                                        ),
                                        child: Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 10,
                                                bottom: 10,
                                                left: 10,
                                              ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    listFormatVirathaDhinam[index]
                                                        .monthTitle,
                                                    style: AppStyle
                                                        .txtFieldHeader
                                                        .copyWith(
                                                          color:
                                                              listFormatVirathaDhinam[index]
                                                                  .labelColor,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Spacer(),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 10.0,
                                              ),
                                              child: Icon(
                                                listFormatVirathaDhinam[index]
                                                        .isExpand
                                                    ? Icons.expand_less
                                                    : Icons.expand_more,
                                                color:
                                                    listFormatVirathaDhinam[index]
                                                        .labelColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: Duration(milliseconds: 200),
                                      child:
                                          listFormatVirathaDhinam[index]
                                              .isExpand
                                          ? Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: AppColor.colorBlack,
                                                ),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  8.0,
                                                ),
                                                child: ListView.separated(
                                                  separatorBuilder:
                                                      (context, innerIndex) {
                                                        return Divider(
                                                          height: 10,
                                                          color: AppColor
                                                              .colorGrayLight,
                                                        );
                                                      },
                                                  itemCount:
                                                      listFormatVirathaDhinam[index]
                                                          .data
                                                          .length,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  shrinkWrap: true,
                                                  itemBuilder: (context, innerIndex) {
                                                    var item =
                                                        listFormatVirathaDhinam[index]
                                                            .data[innerIndex];
                                                    var eventDate = item
                                                        .dBdateformat
                                                        .toString();
                                                    return InkWell(
                                                      onTap: () {
                                                        navigatePush(
                                                          context,
                                                          DayCalendarScreen(
                                                            mainDate: eventDate,
                                                          ),
                                                        );
                                                      },
                                                      child: Container(
                                                        padding: EdgeInsets.all(
                                                          5,
                                                        ),
                                                        decoration:
                                                            getEventOutlineDecoration(
                                                              AppDateUtils.checkDateStatus(
                                                                eventDate,
                                                              ),
                                                            ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Container(
                                                                  padding:
                                                                      EdgeInsets.symmetric(
                                                                        vertical:
                                                                            5,
                                                                      ),
                                                                  width: 100,
                                                                  decoration: getEventDateDecoration(
                                                                    AppDateUtils.checkDateStatus(
                                                                      eventDate,
                                                                    ),
                                                                  ),
                                                                  child: Column(
                                                                    children: [
                                                                      appText(
                                                                        text: item
                                                                            .engMonth
                                                                            .toString()
                                                                            .substring(
                                                                              0,
                                                                              3,
                                                                            ),
                                                                        style: AppStyle.txtFieldValue.copyWith(
                                                                          fontSize:
                                                                              14,
                                                                          color:
                                                                              AppColor.colorBlack,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                      ),
                                                                      appText(
                                                                        text: item
                                                                            .engDay
                                                                            .toString(),
                                                                        style: AppStyle.txtTitle.copyWith(
                                                                          fontSize:
                                                                              25,
                                                                          color:
                                                                              AppColor.colorBlack,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                        ),
                                                                      ),
                                                                      appText(
                                                                        text: formatEngDay(
                                                                          item.engDayName
                                                                              .toString(),
                                                                        ),
                                                                        style: AppStyle.txtSubTitle.copyWith(
                                                                          fontSize:
                                                                              14,
                                                                          color:
                                                                              AppColor.colorBlack,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  width: 16,
                                                                ),
                                                                Expanded(
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        item.description
                                                                            .toString()
                                                                            .trim(),
                                                                        style: AppStyle
                                                                            .txtFieldHeader,
                                                                      ),
                                                                      appText(
                                                                        maxLines:
                                                                            1,
                                                                        text:
                                                                            "${item.tamilDay} ${item.tamilMonth}",
                                                                        style: AppStyle
                                                                            .txtFieldValue
                                                                            .copyWith(
                                                                              color: AppColor.colorSecondary,
                                                                            ),
                                                                      ),
                                                                      appText(
                                                                        maxLines:
                                                                            1,
                                                                        text:
                                                                            "${item.tamDayName}",
                                                                        style: AppStyle
                                                                            .txtFieldValue
                                                                            .copyWith(
                                                                              color: AppColor.colorSecondary,
                                                                            ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            if (item.timing !=
                                                                "") ...[
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Container(
                                                                child: Center(
                                                                  child: Text(
                                                                    "${item.timing}",
                                                                    style: AppStyle.txtFieldValue.copyWith(
                                                                      color: getEventTimeColor(
                                                                        AppDateUtils.checkDateStatus(
                                                                          eventDate,
                                                                        ),
                                                                      ),
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                ),
                                                                width: double
                                                                    .maxFinite,
                                                              ),
                                                            ],
                                                          ],
                                                        ),
                                                      ),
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
                      },
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  formatEngDay(String data) {
    String returnData = "";
    List<String> splitData = data.split("-");
    for (int i = 0; i < splitData.length; i++) {
      splitData[i] = splitData[i].trim().substring(0, 3);
    }
    if (splitData.length > 1) {
      returnData = splitData[0] + " - " + splitData[1];
    } else {
      returnData = splitData[0];
    }
    return returnData;
  }
}
