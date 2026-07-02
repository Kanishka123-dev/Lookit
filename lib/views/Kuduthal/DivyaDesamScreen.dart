import 'dart:convert';

import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/app_loader.dart';
import '../../core/widgets/WidgetText.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../models/offline_common_data_model.dart';

class DivyaDesamScreen extends StatefulWidget {
  DivyaDesamScreen({super.key});

  @override
  State<DivyaDesamScreen> createState() => _DivyaDesamScreenState();
}

class _DivyaDesamScreenState extends State<DivyaDesamScreen> {
  bool isLoading = false;

  List<DivyasthalamData> offlineDivyasathamList = [];

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle
        .loadString('assets/json/commonDataJson/common_data.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> sitharInfoJson = data['divyasthalam'];

    setState(() {
      offlineDivyasathamList = sitharInfoJson
          .map((json) => DivyasthalamData.fromJson(json))
          .toList();
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadOfflineCommonInfo();
  }

  final DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
            onPressed: () {
              navigatePop(context);
            },
          ),
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: isLoading
          ? const AppLoader()
          : Container(
              child: Column(
                children: [
                  formatPageHeader("திவ்ய தேசங்கள்"),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: ListView.builder(
                          scrollDirection: Axis.vertical,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: offlineDivyasathamList.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  top: 10, left: 10, right: 10),
                              child: Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all()),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                          width: 50,
                                          height: 100,
                                          color: AppColor.colorthirdPrimary,
                                          child: Center(
                                              child: Text(
                                                  (index + 1).toString(),
                                                  style: AppStyle.txtHeader
                                                      .copyWith(
                                                          color: AppColor
                                                              .colorsecondPrimary,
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
                                                text: offlineDivyasathamList[
                                                        index]
                                                    .godname,
                                                style: AppStyle.txtFieldValue
                                                    .copyWith(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600),
                                              ),
                                              appText(
                                                textAlign: TextAlign.center,
                                                text: offlineDivyasathamList[
                                                            index]
                                                        .city
                                                        .toString() +
                                                    " " +
                                                    offlineDivyasathamList[
                                                            index]
                                                        .district
                                                        .toString(),
                                                style: AppStyle.txtFieldValue,
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    ]),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
