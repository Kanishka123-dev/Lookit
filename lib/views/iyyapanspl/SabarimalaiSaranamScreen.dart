import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/IyyapanSpecialList.dart';

class SabarimalaiSaranamScreen extends StatefulWidget {
  const SabarimalaiSaranamScreen({super.key});

  @override
  State<SabarimalaiSaranamScreen> createState() =>
      _SabarimalaiSaranamScreenState();
}

class _SabarimalaiSaranamScreenState extends State<SabarimalaiSaranamScreen> {
  List<Saranamlist> listSaranamlist = [];
  List<Saranamlist> offlineAllSaranamlistsList = [];
  String saranamDesc = "";

  Future<void> loadOfflineEvents() async {
    final String response = await rootBundle
        .loadString('assets/json/2025YearJson/IyyapanSpecial.json');
    final Map<String, dynamic> data = jsonDecode(response);
    saranamDesc = data['saranamDesc'];
    final List<dynamic> Saranamlists = data['saranamlist'];

    offlineAllSaranamlistsList.clear();
    setState(() {
      listSaranamlist = Saranamlists.map((json) => Saranamlist.fromJson(json)).toList();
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
          formatPageHeader("சரணம்"),
          Expanded(
            child: listSaranamlist.isEmpty
                ? fullScreenLoader()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listSaranamlist.length,
                            itemBuilder: (context, index) {
                              var data = listSaranamlist[index]
                                  .description.split(".");
                              var content = data[1].trim();
                              content = content.replaceAll("சரணம் ஐயப்பா", "\nசரணம் ஐயப்பா");
                              return Padding(
                                padding: const EdgeInsets.only(
                                    top: 10, left: 10, right: 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all()),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                            width: 50,
                                            height: 80,
                                            color: AppColor.colorLeftCounts,
                                            child: Center(
                                                child: Text(
                                                    (index + 1).toString(),
                                                    style: AppStyle.txtHeader
                                                        .copyWith(
                                                            color: AppColor
                                                                .colorBlack,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 25)))),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.all(5),
                                            child: Column(
                                              children: [
                                                appText(
                                                  textAlign: TextAlign.center,
                                                  text: content,
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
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
