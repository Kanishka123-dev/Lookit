import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/IyyapanSpecialList.dart';

class SabarimalaiHarivarasanamScreen extends StatefulWidget {
  const SabarimalaiHarivarasanamScreen({super.key});

  @override
  State<SabarimalaiHarivarasanamScreen> createState() =>
      _SabarimalaiHarivarasanamScreenState();
}

class _SabarimalaiHarivarasanamScreenState
    extends State<SabarimalaiHarivarasanamScreen> {
  List<Harivarsanam> listHarivarsanam = [];
  List<Harivarsanam> offlineAllHarivarsanamsList = [];

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> Harivarsanams = data['harivarsanam'];

    offlineAllHarivarsanamsList.clear();
    setState(() {
      listHarivarsanam =
          Harivarsanams.map((json) => Harivarsanam.fromJson(json)).toList();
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
          formatPageHeader("ஹரிவராசனம்"),
          Expanded(
            child: listHarivarsanam.isEmpty
                ? fullScreenLoader()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listHarivarsanam.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                    top: 10, left: 10, right: 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all()),
                                  child: Column(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            color:
                                                AppColor.colorGrayLightHigh1),
                                        padding: const EdgeInsets.all(10.0),
                                        child: appText(
                                          textAlign: TextAlign.center,
                                          text: listHarivarsanam[index].item,
                                          style: AppStyle.txtFieldHeader,
                                        ),
                                      ),
                                      SizedBox(height: 16),
                                      appText(
                                        text: "விளக்கம்",
                                        textAlign: TextAlign.center,
                                        style: AppStyle.txtFieldValue.copyWith(
                                          fontSize: 10,
                                          decoration: TextDecoration.underline,
                                          decorationColor:
                                              AppColor.colorPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: appText(
                                          textAlign: TextAlign.center,
                                          text: listHarivarsanam[index]
                                              .description,
                                          style: AppStyle.txtFieldValue,
                                        ),
                                      ),
                                    ],
                                  ),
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
