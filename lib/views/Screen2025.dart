import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/views/lookit/Calender/SpecialDaysScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../MyHomePage.dart';
import '../core/res/AppColor.dart';
import '../core/res/AppStyle.dart';
import '../core/utils/AppNavigator.dart';
import '../core/widgets/WidgetSupport.dart';
import '../extra_tab_screens/ChandrastamamScreen.dart';
import '../models/MenuList.dart';
import 'Screen2025/Bestleavedays.dart';
import 'lookit/Calender/FestivalHoliday.dart';
import 'Screen2025/ViradhamFestivalsScreen.dart';
import 'Screen2025/VirathaDhinam.dart';

class Screen2025 extends StatefulWidget {
  const Screen2025({super.key});

  @override
  State<Screen2025> createState() => _Screen2025State();
}

class _Screen2025State extends State<Screen2025> {
  String hometamilMonth = '';
  String hometamilDay = '';
  String hometamilWeek = '';
  String humanFormat = '';
  String? username = "";

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.colorGrayLightHigh1,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(bottom: 30),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 16),
            Container(
                margin: const EdgeInsets.only(left: 10, right: 10),
                color: AppColor.colorWhite,
                child: Column(children: [
                  formatListHeader("நாட்காட்டி"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab7.length, (index) {
                      return InkWell(
                          onTap: () {
                            if (index == 0) {
                              navigatePush(
                                  context,
                                  Panjangamscreen(
                                      showBottom: false,
                                      title: '',
                                      selectedTabIndex: 1));
                            } else if (index == 1) {
                              navigatePush(
                                context,
                                Panjangamscreen(title: '', selectedTabIndex: 0),
                              );
                            } else if (index == 2) {
                              navigatePush(
                                  context,
                                  Panjangamscreen(
                                      title: '', selectedTabIndex: 4));
                            } else if (index == 3) {
                              navigatePush(context, ViradhamFestivalsScreen());
                            } else if (index == 4) {
                              navigatePush(
                                  context,
                                  Panjangamscreen(
                                      title: '', selectedTabIndex: 2));
                            } else if (index == 5) {
                              navigatePush(context, ChandrastamamScreen());
                            } else if (index == 6) {
                              navigatePush(
                                  context, Bestleavedays(selectTabIndex: 0));
                            }
                          },
                          child: buildGridViewLayout(
                              Constants.listTab7[index], 2, screenWidth));
                    })),
                  ),
                ])),
            SizedBox(height: 16),
            Container(
                margin: const EdgeInsets.only(left: 10, right: 10),
                color: AppColor.colorWhite,
                child: Column(children: [
                  formatListHeader("வருட சிறப்பு நாட்கள்"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab1.length, (index) {
                      return InkWell(
                          onTap: () {
                            Get.to(VirathaDhinam(
                                object:
                                    Constants.listTab1[index].object.toString(),
                                name: Constants.listTab1[index].title
                                    .toString()));
                          },
                          child: buildGridViewLayout(
                              Constants.listTab1[index], 1, screenWidth));
                    })),
                  ),
                ])),
            SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.only(left: 10, right: 10),
              color: AppColor.colorWhite,
              child: Column(
                children: [
                  formatListHeader("முகூர்த்தம் & திருவிழாக்கள்"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab4.length, (index) {
                      return InkWell(
                          onTap: () {
                            Get.to(FestivalHoliday(
                                object:
                                    Constants.listTab4[index].object.toString(),
                                name: Constants.listTab4[index].title
                                    .toString()));
                          },
                          child: buildGridViewLayout(
                              Constants.listTab4[index], 3, screenWidth));
                    })),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.only(left: 10, right: 10),
              color: AppColor.colorWhite,
              child: Column(
                children: [
                  formatListHeader("பண்டிகைகள்"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab2.length, (index) {
                      return InkWell(
                          onTap: () {
                            Get.to(FestivalHoliday(
                                object:
                                    Constants.listTab2[index].object.toString(),
                                name: Constants.listTab2[index].title
                                    .toString()));
                          },
                          child: buildGridViewLayout(
                              Constants.listTab2[index], 4, screenWidth));
                    })),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.only(left: 10, right: 10),
              color: AppColor.colorWhite,
              child: Column(
                children: [
                  formatListHeader("விடுமுறை"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab3.length, (index) {
                      return InkWell(
                          onTap: () {
                            Get.to(FestivalHoliday(
                                object:
                                    Constants.listTab3[index].object.toString(),
                                name: Constants.listTab3[index].title
                                    .toString()));
                          },
                          child: buildGridViewLayout(
                              Constants.listTab3[index], 5, screenWidth));
                    })),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.only(left: 10, right: 10),
              color: AppColor.colorWhite,
              child: Column(
                children: [
                  formatListHeader("பிறந்த நாட்கள் & சிறப்பு நாட்கள்"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab8.length, (index) {
                      return InkWell(
                          onTap: () {
                            Get.to(SpecialDaysScreen(
                                object:
                                    Constants.listTab8[index].object.toString(),
                                name: Constants.listTab8[index].title
                                    .toString()));
                          },
                          child: buildGridViewLayout(
                              Constants.listTab8[index], 6, screenWidth));
                    })),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }

  buildGridViewLayout(Menu subMenu, int index, double screenWidth) {
    return Container(
        width: (screenWidth - 50) / 2,
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: Constants.listColors[index].withOpacity(0.5),
        ),
        child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10, left: 5),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                      radius: 20,
                      backgroundColor: Constants.listColors[index],
                      child: Image.asset(subMenu.image.toString(), height: 40)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(subMenu.title,
                            textAlign: TextAlign.start,
                            style: AppStyle.txtFieldHeader
                                .copyWith(fontSize: 11))),
                  )
                ])));
  }
}
