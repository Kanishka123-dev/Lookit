import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/IyyapanSpecialList.dart';

class Sabarimalai18PadiScreen extends StatefulWidget {
  const Sabarimalai18PadiScreen({super.key});

  @override
  State<Sabarimalai18PadiScreen> createState() =>
      _Sabarimalai18PadiScreenState();
}

class _Sabarimalai18PadiScreenState extends State<Sabarimalai18PadiScreen> {
  List<Step18> listSteps = [];
  List<Step18> offlineAllStep18sList = [];

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> Step18s = data['steps'];

    offlineAllStep18sList.clear();
    setState(() {
      listSteps = Step18s.map((json) => Step18.fromJson(json)).toList();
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
          formatPageHeader("18 படி"),
          Expanded(
            child: listSteps.isEmpty
                ? fullScreenLoader()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listSteps.length,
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
                                      Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: Row(
                                          children: [
                                            appText(
                                              text: (index + 1).toString()+" ஆம் படி",
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(fontSize: 16),
                                            ),
                                            Spacer(),
                                            appText(
                                              text: listSteps[index].god,
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(fontSize: 18),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(
                                        height: 5,
                                        thickness: 1,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: appText(
                                          textAlign: TextAlign.center,
                                          text: listSteps[index].description,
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
