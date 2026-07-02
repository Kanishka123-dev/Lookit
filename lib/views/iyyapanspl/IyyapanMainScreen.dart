import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/views/iyyapanspl/Sabarimalai18PadiScreen.dart';
import 'package:makkalcalendar/views/iyyapanspl/SabarimalaiArupadaiVeeduScreen.dart';
import 'package:makkalcalendar/views/iyyapanspl/SabarimalaiHarivarasanamScreen.dart';
import 'package:makkalcalendar/views/iyyapanspl/SabarimalaiSaranamScreen.dart';
import 'package:flutter/material.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../models/MenuList.dart';
import 'SabarimalaiEventsScreen.dart';
import 'SabarimalaiSpecialDaysScreen.dart';

class IyyapanMainScreen extends StatefulWidget {
  const IyyapanMainScreen({super.key});

  @override
  State<IyyapanMainScreen> createState() => _IyyapanMainScreenState();
}

class _IyyapanMainScreenState extends State<IyyapanMainScreen> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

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
                navigatePop(context);
              }),
          title: SizedBox(
              child: Column(children: [
                Text("மக்கள் நாட்காட்டி",
                    style: AppStyle.whithe14
                        .copyWith(fontSize: 20, color: AppColor.colorPrimary)),
              ]))),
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
                  formatListHeader("ஐயப்பன்"),
                  Container(
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    child: Wrap(
                        children:
                            List.generate(Constants.listTab7.length, (index) {
                      return InkWell(
                          onTap: () {
                            if (index == 0) {
                              navigatePush(context, Sabarimalai18PadiScreen());
                            } else if (index == 1) {
                              navigatePush(context, SabarimalaiSaranamScreen());
                            } else if (index == 2) {
                              navigatePush(context, SabarimalaiHarivarasanamScreen());
                            } else if (index == 3) {
                              navigatePush(context, SabarimalaiArupadaiVeeduScreen());
                            } else if (index == 4) {
                              navigatePush(context, SabarimalaiSpecialDaysScreen());
                            } else if (index == 5) {
                              navigatePush(context, SabarimalaiEventsScreen());
                            }
                          },
                          child: buildGridViewLayout(
                              Constants.listTab14[index], 2, screenWidth));
                    })),
                  ),
                ])),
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
          color: Color(0xFF80B5FF).withOpacity(0.5),
        ),
        child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10, left: 5),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(0xFF80B5FF),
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
