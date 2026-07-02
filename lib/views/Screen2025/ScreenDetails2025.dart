import 'dart:convert';

import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/offline_2025json_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppImage.dart';
import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';

class Screen2025Detail extends StatefulWidget {
  final String object;
  final String name;
  Screen2025Detail({super.key, required this.object, required this.name});

  @override
  State<Screen2025Detail> createState() => _Screen2025DetailState();
}

List<Ammavasai> offline2025jsonList = [];
String objectJson = '';
String screenName = '';
String nameOne = '';
String nameTwo = '';

class _Screen2025DetailState extends State<Screen2025Detail> {
  List<Ammavasai> offlineRashiList = [];
  Future<void> loadOfflineRashiInfo() async {
    final String response =
        await rootBundle.loadString('assets/json/2025YearJson/2025-days.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> json2025List = data[objectJson];

    setState(() {
      offline2025jsonList =
          json2025List.map((json) => Ammavasai.fromJson(json)).toList();
    });
  }

  @override
  void initState() {
    nameOne = '';
    nameTwo = '';
    objectJson = widget.object;
    screenName = widget.name;
    loadOfflineRashiInfo();
    super.initState();
  }

  final DateTime _selectedDate = DateTime.now();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("மக்கள் நாட்காட்டி",
              style: AppStyle.textStyleBold.copyWith(
                color: AppColor.colorPrimary,
                fontSize: 18,
              )),
          backgroundColor: Colors.transparent,
          // centerTitle: true,
          leading: IconButton(
              onPressed: () {
                navigatePop(context);
              },
              icon: Image.asset(
                AppImage.lookitnavback,
                height: 24,
                width: 24,
              )),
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
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(screenName,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w500)),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppColor.colorPrimary,
                        ),
                        child: Row(children: [
                          Image.asset(AppImage.iconCalendarFill,
                              color: AppColor.colorWhite, height: 25),
                          const SizedBox(width: 5),
                          const Text('2025',
                              style: TextStyle(
                                  fontSize: 17,
                                  color: AppColor.colorWhite,
                                  fontWeight: FontWeight.w600))
                        ])),
                  ],
                ),
              ),
              ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  itemCount: offline2025jsonList.length,
                  itemBuilder: (context, index) {
                    if (widget.object == 'Pradosam' ||
                        widget.object == 'kiruthigai' ||
                        widget.object == 'sivarathri') {
                      nameOne =
                          offline2025jsonList[index].timingInfo.toString();
                    } else {
                      var name = offline2025jsonList[index]
                          .timingInfo
                          .toString()
                          .split(' - ');
                      nameOne = name[0].isEmpty ? '' : name[0];
                      nameTwo = name[1].isEmpty ? '' : name[1];
                    }

                    return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: AppColor.colorBlack)),
                            child: Column(children: [
                              Row(children: [
                                Container(
                                  width: 80,
                                  alignment: Alignment.center,
                                  child: Text((index + 1).toString(),
                                      style: AppStyle.whithe14w700.copyWith(
                                          fontSize: 22,
                                          color: AppColor.colorPrimary,
                                          fontWeight: FontWeight.w400)),
                                ),
                                Expanded(
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        child: Container(
                                            decoration: const BoxDecoration(
                                                border: Border(
                                                    left: BorderSide(
                                                        color: AppColor
                                                            .colorBlack))),
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
                                                child: Column(children: [
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10),
                                                    child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              offline2025jsonList[
                                                                      index]
                                                                  .monthInfo
                                                                  .toString(),
                                                              style: const TextStyle(
                                                                  color: AppColor
                                                                      .colorPrimary,
                                                                  fontSize: 13,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700),
                                                            ),
                                                          )
                                                        ]),
                                                  ),
                                                  const Divider(),
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10),
                                                    child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                                '${nameOne}\n${nameTwo}',
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700)),
                                                          ),
                                                        ]),
                                                  )
                                                ])))))
                              ])
                            ])));
                  }),
            ]),
          ),
        ),
      ),
    );
  }
}
