import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/IyyapanSpecialList.dart';

class SabarimalaiArupadaiVeeduScreen extends StatefulWidget {
  const SabarimalaiArupadaiVeeduScreen({super.key});

  @override
  State<SabarimalaiArupadaiVeeduScreen> createState() =>
      _SabarimalaiArupadaiVeeduScreenState();
}

class _SabarimalaiArupadaiVeeduScreenState
    extends State<SabarimalaiArupadaiVeeduScreen> {
  List<Sixhome> listSixHome = [];
  List<Sixhome> offlineAllSixhomesList = [];

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> Sixhomes = data['sixhomes'];

    offlineAllSixhomesList.clear();
    setState(() {
      listSixHome = Sixhomes.map((json) => Sixhome.fromJson(json)).toList();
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
          formatPageHeader("அறுபடை வீடு"),
          Expanded(
            child: listSixHome.isEmpty
                ? fullScreenLoader()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listSixHome.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                    top: 10, left: 10, right: 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all()),
                                  child: Column(children: [
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: appText(
                                        text: (index + 1).toString() +
                                            ". " +
                                            listSixHome[index].item,
                                        style: AppStyle.txtFieldHeader
                                            .copyWith(fontSize: 16),
                                      ),
                                    ),
                                    Divider(
                                      height: 5,
                                      thickness: 1,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: appText(
                                        textAlign: TextAlign.center,
                                        text: listSixHome[index].description,
                                        style: AppStyle.txtFieldValue,
                                      ),
                                    )
                                  ]),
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
