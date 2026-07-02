import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/JothidamInfoModel.dart';

class JothidamDetailScreen extends StatefulWidget {
  final String screenName;
  final String objectName;

  const JothidamDetailScreen(
      {super.key, required this.screenName, required this.objectName});

  @override
  State<JothidamDetailScreen> createState() => _JothidamDetailScreenState();
}

class _JothidamDetailScreenState extends State<JothidamDetailScreen> {
  List<JothidamInfoModel> listJothidamData = [];
  List<JothidamInfoModel> offlineMatchingDataList = [];
  List<JothidamInfoModel> offlineHoraiDataList = [];

  String objectJson = '';
  String screenName = '';

  Future<void> loadOfflineJothidamInfo() async {
    final String response =
        await rootBundle.loadString('assets/json/extraJson/jothidam.json');
    final Map<String, dynamic> data = jsonDecode(response);
    final List<dynamic> offlineMatchingDataList = data['marriagematching'];
    final List<dynamic> offlineHoraiDataList = data['horai'];

    setState(() {
      if (objectJson == "திருமண பொருத்தங்கள்") {
        listJothidamData = offlineMatchingDataList
            .map((json) => JothidamInfoModel.fromJson(json))
            .toList();
      }
      if (objectJson == "ஹோரை") {
        listJothidamData = offlineHoraiDataList
            .map((json) => JothidamInfoModel.fromJson(json))
            .toList();
      }
    });
  }

  @override
  void initState() {
    objectJson = widget.objectName;
    screenName = widget.screenName;
    loadOfflineJothidamInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
          backgroundColor: AppColor.colorWhite,
          // shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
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
          formatPageHeader(screenName),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listJothidamData.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(top: 12, left: 10, right: 10),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    listJothidamData[index].isExpand =
                                        !listJothidamData[index].isExpand!;
                                  });
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(10),
                                      topRight: Radius.circular(10),
                                    ),
                                    color: AppColor.colorfourthPrimary,
                                  ),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 10, bottom: 10, left: 10),
                                        child: Column(
                                          children: [
                                            Text(
                                              listJothidamData[index].value,
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(
                                                      color:
                                                          AppColor.colorWhite),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Spacer(),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 10.0),
                                        child: Icon(
                                          listJothidamData[index].isExpand!
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: AppColor.colorWhite,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              AnimatedContainer(
                                duration: Duration(milliseconds: 200),
                                child: listJothidamData[index].isExpand!
                                    ? Container(
                                        decoration: BoxDecoration(
                                            color: AppColor.colorGrayLight
                                                .withOpacity(0.4),
                                            border: Border.all(
                                                color: AppColor.colorBlack)),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: appText(
                                              text: listJothidamData[index]
                                                  .description),
                                        ),
                                      )
                                    : Container(),
                              ),
                            ],
                          ),
                        );
                      }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
