import 'dart:convert';

import 'package:makkalcalendar/core/res/AppStyle.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/utils/AppNavigator.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/app_loader.dart';
import '../core/res/AppImage.dart';
import '../core/res/AppColor.dart';
import '../models/offline_common_data_model.dart';

class AstrologyScreen extends StatefulWidget {
  const AstrologyScreen({super.key});

  @override
  State<AstrologyScreen> createState() => _AstrologyScreenState();
}

class _AstrologyScreenState extends State<AstrologyScreen> {
  RxString attributeName = ''.obs;
  int selectedindex = 0;
  bool isLoading = false;

  List<HoroAttributesData> offlineHoroAttributesList = [];
  List<HoroAttributesInfoData> offlineHoroAttributesInfoList = [];
  List<HoroAttributesInfoData> offlineAllHoroAttributesInfoList = [];

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle
        .loadString('assets/json/commonDataJson/common_data.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> horoAttributesJson = data['horoAttributes'];
    final List<dynamic> horoAttributesInfoJson = data['horoAttributesInfo'];

    setState(() {
      offlineHoroAttributesList = horoAttributesJson
          .map((json) => HoroAttributesData.fromJson(json))
          .toList();
      offlineAllHoroAttributesInfoList = horoAttributesInfoJson
          .map((json) => HoroAttributesInfoData.fromJson(json))
          .toList();
      isLoading = false;
    });
  }

  List<HoroAttributesInfoData> getAttributesByName(String name) {
    return offlineAllHoroAttributesInfoList
        .where((attribute) => attribute.type == name)
        .toList();
  }

  void filterAttributes(String name) {
    offlineHoroAttributesInfoList = getAttributesByName(name);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadArributesData();
  }

  loadArributesData() async {
    await loadOfflineCommonInfo();
    filterAttributes(offlineHoroAttributesList.first.type.toString());
  }

  String text = 'அறிந்து கொள்ளுங்கள்';

  List colors = [
    const Color(0xFFFACC7F),
    const Color(0xFFA5D6A7),
    const Color(0xFFEE9A9A),
    const Color(0xFFB0BEC5),
    const Color(0xFFCF93D9),
    const Color(0xFFFFD8B1),
    const Color(0xFFFCF59D),
    const Color(0xFFA8EFFD),
    const Color(0xFFFC9DA5),
    const Color(0xFFE0D986),
    const Color(0xFFB4F8C7),
  ];
  DateTime _selectedDate = DateTime.now();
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
        title: SizedBox(
          child: Column(
            children: [
              Text(
                "மக்கள் நாட்காட்டி",
                style: AppStyle.whithe14
                    .copyWith(fontSize: 20, color: AppColor.colorPrimary),
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const AppLoader()
          : Container(
              child: Column(children: [
                formatPageHeader("ஜோதிடம்"),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                    color: AppColor.silverBackground,
                                    borderRadius: BorderRadius.circular(10)),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: offlineHoroAttributesList.length,
                                  itemBuilder: (context, index) {
                                    return InkWell(
                                      onTap: () {
                                        setState(() {
                                          selectedindex = index;

                                          filterAttributes(
                                              offlineHoroAttributesList[index]
                                                  .type
                                                  .toString());
                                        });
                                      },
                                      child: Column(
                                        children: [
                                          Column(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: selectedindex == index
                                                      ? AppColor.colorPrimary
                                                      : AppColor
                                                          .silverBackground,
                                                  borderRadius: index ==
                                                          offlineHoroAttributesList
                                                                  .length -
                                                              1
                                                      ? const BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  5),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  5))
                                                      : index == 0
                                                          ? const BorderRadius
                                                              .only(
                                                              topLeft: Radius
                                                                  .circular(5),
                                                              topRight: Radius
                                                                  .circular(5))
                                                          : const BorderRadius.all(
                                                              Radius.circular(0)),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 5),
                                                  child: Center(
                                                    child: Text(
                                                      textAlign:
                                                          TextAlign.center,
                                                      offlineHoroAttributesList[
                                                              index]
                                                          .type
                                                          .toString(),
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: selectedindex ==
                                                                  index
                                                              ? AppColor
                                                                  .colorWhite
                                                              : const Color(
                                                                  0xFF808080)),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          index ==
                                                  offlineHoroAttributesList
                                                          .length -
                                                      1
                                              ? const SizedBox.shrink()
                                              : const Divider(
                                                  height: 0,
                                                  color: Color(0xFF808080),
                                                )
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 1,
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.7,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: offlineHoroAttributesInfoList
                                            .length,
                                        itemBuilder: (context, index) {
                                          return Column(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10,
                                                        horizontal: 5),
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  borderRadius: index ==
                                                          offlineHoroAttributesInfoList
                                                                  .length -
                                                              1
                                                      ? const BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  5),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  5))
                                                      : index == 0
                                                          ? const BorderRadius
                                                              .only(
                                                              topLeft: Radius
                                                                  .circular(5),
                                                              topRight: Radius
                                                                  .circular(5))
                                                          : const BorderRadius.all(
                                                              Radius.circular(0)),
                                                  color: colors[
                                                      index % colors.length],
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    textAlign: TextAlign.center,
                                                    offlineHoroAttributesInfoList[
                                                            index]
                                                        .name
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        color: AppColor
                                                            .colorBlack,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                              index ==
                                                      offlineHoroAttributesInfoList
                                                              .length -
                                                          1
                                                  ? const SizedBox.shrink()
                                                  : const Divider(
                                                      color:
                                                          AppColor.colorBlack,
                                                      height: 0,
                                                    )
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  // isLoading == true
                                  //     ? const Padding(
                                  //         padding:
                                  //             EdgeInsets.only(top: 200),
                                  //         child: AppLoader(),
                                  //       )
                                  //     : const SizedBox.shrink()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
    );
  }
}
