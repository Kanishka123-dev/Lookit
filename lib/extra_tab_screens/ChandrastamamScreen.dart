import 'dart:convert';

import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/models/RasiModel.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/res/AppImage.dart';
import '../core/res/AppStyle.dart';
import '../core/utils/AppDateUtils.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetText.dart';
import '../models/ModelChandrastamam.dart';

class ChandrastamamScreen extends StatefulWidget {
  ChandrastamamScreen({super.key});

  @override
  State<ChandrastamamScreen> createState() => _ChandrastamamScreenState();
}

class _ChandrastamamScreenState extends State<ChandrastamamScreen> {
  bool _isMonthLoading = false;
  bool isListLoading = false;
  List<RasiModel> rasiInfoList = [];
  List<RasiModel> nakInfoList = [];
  String dropdownvalue = AppDateUtils.getCurrentTime("yyyy");
  static const List<String> _dropdownItems = ['2024', '2025'];
  int cureentIndex = 0;
  String selectedRasi = 'மேஷம்';
  String selectedNak = 'அசுவினி';
  var curretnYear = DateTime.now().year;

  var dataChandrastamam =
      ModelChandrastamam(chandrastamamRasi: [], chandrastamamNak: []);
  List<ChandrastamamRasi> listChandrastamamRasiData = [];
  List<ChandrastamamNak> listChandrastamamNakData = [];

  Future<void> loadChandrastamam(String year) async {
    listChandrastamamRasiData.clear();
    listChandrastamamNakData.clear();
    await rootBundle
        .loadString('assets/json/chandrastamamJson/chandrastamam.json')
        .then((value) {
      final String jsonString = value;
      final jsonData = json.decode(jsonString);
      dataChandrastamam = ModelChandrastamam.fromJson(jsonData);
      filterChandrastamamRasi(year);
      filterChandrastamamNak(year);
    });
  }

  filterChandrastamamRasi(String year) {
    setState(() {
      listChandrastamamRasiData.clear();

      listChandrastamamRasiData = dataChandrastamam.chandrastamamRasi
          .where((item) => (item.rashiName.toString().toLowerCase() ==
                  selectedRasi.toLowerCase() &&
              item.year.toString() == year))
          .toList();
    });
  }

  filterChandrastamamNak(String year) {
    setState(() {
      listChandrastamamNakData.clear();

      listChandrastamamNakData = dataChandrastamam.chandrastamamNak
          .where((item) => (item.starName.toString().toLowerCase() ==
                  selectedNak.toLowerCase() &&
              item.year.toString() == year))
          .toList();
    });
  }

  @override
  void initState() {
    rasiInfoList = getFormatRasiList();
    nakInfoList = getFormatNakList();
    loadChandrastamam(dropdownvalue);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        initialIndex: 0,
        length: 2,
        child: Scaffold(
            backgroundColor: AppColor.colorWhite,
            appBar: AppBar(
              leading: IconButton(
                icon:
                    const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              title: Text(
                "மக்கள் நாட்காட்டி",
                style: AppStyle.txtTitle
                    .copyWith(fontSize: 20, color: AppColor.colorPrimary),
              ),
              backgroundColor: Colors.white,
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: AppColor.colorfourthPrimary,
                onTap: (value) {
                  setState(() {});
                },
                tabs: [
                  const Tab(
                    child: Text(
                      "சந்திராஷ்டமம் - ராசி",
                      style: TextStyle(
                        fontFamily: 'Bamini,Sans-serif',
                        color: AppColor.colorsecondPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Tab(
                    child: Text(
                      "சந்திராஷ்டமம் - நட்சத்திரம்",
                      style: TextStyle(
                        fontFamily: 'Bamini,Sans-serif',
                        color: AppColor.colorsecondPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            body: Container(
                height: MediaQuery.of(context).size.height,
                color: AppColor.colorwhite,
                child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      formatTab1(),
                      formatTab2(),
                    ]))));
  }

  formatTab1() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: AppColor.colorwhite,
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                    text: "Select Year",
                    style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                Spacer(),
                Container(
                  height: 35,
                  color: AppColor.colorsecondPrimary,
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(color: AppColor.colorwhite)),
                    underline: SizedBox.shrink(),
                    value: dropdownvalue,
                    selectedItemBuilder: (BuildContext context) {
                      return _dropdownItems.map((String value) {
                        return Container(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              value,
                              style: TextStyle(
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _dropdownItems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Text(
                          items,
                          style: AppStyle.colorBlack12,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        filterChandrastamamRasi(dropdownvalue);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 95,
                    child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: rasiInfoList.length,
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              setState(() {
                                cureentIndex = index;
                                selectedRasi =
                                    rasiInfoList[index].name.toString();
                                filterChandrastamamRasi(dropdownvalue);
                              });
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                    color: (selectedRasi !=
                                            rasiInfoList[index].name)
                                        ? AppColor.silverLightB
                                        : AppColor.colorfourthPrimary,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  children: [
                                    Image.asset(
                                        (selectedRasi ==
                                                rasiInfoList[index].name)
                                            ? rasiInfoList[index]
                                                .activeImage
                                                .toString()
                                            : rasiInfoList[index]
                                                .inActiveImage
                                                .toString(),
                                        height: 40),
                                    SizedBox(height: 10),
                                    Text(rasiInfoList[index].name.toString(),
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            fontSize: 13,
                                            color: (selectedRasi ==
                                                    rasiInfoList[index].name)
                                                ? AppColor.colorWhite
                                                : AppColor.colorBlack)),
                                  ],
                                )),
                          );
                        }),
                  ),
                  SizedBox(height: 20),
                  if (listChandrastamamRasiData.length == 0) ...[
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).size.height * 0.2),
                      child: Text(
                        'No data found',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[900],
                        ),
                      ),
                    )
                  ],
                  ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemCount: listChandrastamamRasiData.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(
                              top: 10, left: 10, right: 10),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Color(0xFFE9F9B0).withOpacity(0.5),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all()),
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                      width: 110,
                                      height: 75,
                                      color: AppColor.colorfourthPrimary,
                                      child: Center(
                                          child: Text(
                                              listChandrastamamRasiData[index]
                                                  .month
                                                  .toString(),
                                              style: AppStyle.txtHeader
                                                  .copyWith(
                                                      color:
                                                          AppColor.colorWhite,
                                                      fontWeight:
                                                          FontWeight.bold)))),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(3),
                                      child: Container(
                                          alignment: Alignment.center,
                                          child: Column(children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              child: Row(children: [
                                                Expanded(
                                                  child: appTextWithImage(
                                                    text:
                                                        listChandrastamamRasiData[
                                                                index]
                                                            .startDate
                                                            .toString(),
                                                    style:
                                                        AppStyle.txtFieldValue,
                                                    prefix: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 8.0),
                                                      child: Image.asset(
                                                          AppImage
                                                              .icon_date_fill,
                                                          height: 15,
                                                          color: AppColor
                                                              .colorsecondPrimary),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: appTextWithImage(
                                                    text:
                                                        listChandrastamamRasiData[
                                                                index]
                                                            .startTime
                                                            .toString(),
                                                    style:
                                                        AppStyle.txtFieldValue,
                                                    prefix: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 8.0),
                                                      child: Image.asset(
                                                          AppImage.ic_time,
                                                          height: 15,
                                                          color: AppColor
                                                              .colorsecondPrimary),
                                                    ),
                                                  ),
                                                )
                                              ]),
                                            ),
                                            Divider(),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              child: Row(children: [
                                                Expanded(
                                                  child: appTextWithImage(
                                                    text:
                                                        listChandrastamamRasiData[
                                                                index]
                                                            .endDate
                                                            .toString(),
                                                    style:
                                                        AppStyle.txtFieldValue,
                                                    prefix: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 8.0),
                                                      child: Image.asset(
                                                          AppImage
                                                              .icon_date_fill,
                                                          height: 15,
                                                          color: AppColor
                                                              .colorsecondPrimary),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: appTextWithImage(
                                                    text:
                                                        listChandrastamamRasiData[
                                                                index]
                                                            .endTime
                                                            .toString(),
                                                    style:
                                                        AppStyle.txtFieldValue,
                                                    prefix: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 8.0),
                                                      child: Image.asset(
                                                          AppImage.ic_time,
                                                          height: 15,
                                                          color: AppColor
                                                              .colorsecondPrimary),
                                                    ),
                                                  ),
                                                )
                                              ]),
                                            ),
                                          ])),
                                    ),
                                  )
                                ]),
                          ),
                        );
                      }),
                ]),
          ),
        ],
      ),
    );
  }

  formatTab2() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
            child: Row(
              children: [
                appText(
                    text: "Select Year",
                    style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                Spacer(),
                Container(
                  height: 35,
                  color: AppColor.colorsecondPrimary,
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorWhite,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(color: AppColor.colorWhite)),
                    underline: SizedBox.shrink(),
                    value: dropdownvalue,
                    selectedItemBuilder: (BuildContext context) {
                      return _dropdownItems.map((String value) {
                        return Container(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              value,
                              style: TextStyle(
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        );
                      }).toList();
                    },
                    items: _dropdownItems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Text(
                          items,
                          style: AppStyle.colorBlack12,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                        filterChandrastamamNak(dropdownvalue);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 40,
                    child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: nakInfoList.length,
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              setState(() {
                                cureentIndex = index;
                                selectedNak =
                                    nakInfoList[index].name.toString();
                                filterChandrastamamNak(dropdownvalue);
                              });
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                    color:
                                        (selectedNak != nakInfoList[index].name)
                                            ? AppColor.silverLightB
                                            : AppColor.colorfourthPrimary,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  children: [
                                    Text(nakInfoList[index].name.toString(),
                                        style: AppStyle.txtFieldHeader.copyWith(
                                            fontSize: 13,
                                            color: (selectedNak ==
                                                    nakInfoList[index].name)
                                                ? AppColor.colorWhite
                                                : AppColor.colorBlack)),
                                  ],
                                )),
                          );
                        }),
                  ),
                  SizedBox(height: 20),
                  if (listChandrastamamNakData.length == 0) ...[
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).size.height * 0.2),
                      child: Text(
                        'No data found',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[900],
                        ),
                      ),
                    )
                  ],
                  ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemCount: listChandrastamamNakData.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(
                              top: 10, left: 10, right: 10),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Color(0xFFE9F9B0).withOpacity(0.5),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all()),
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                      width: 110,
                                      height: 50,
                                      color: AppColor.colorfourthPrimary,
                                      child: Center(
                                          child: Text(
                                              listChandrastamamNakData[index]
                                                  .month
                                                  .toString(),
                                              style: AppStyle.txtHeader
                                                  .copyWith(
                                                      color:
                                                          AppColor.colorWhite,
                                                      fontWeight:
                                                          FontWeight.bold)))),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(5),
                                      child: Container(
                                          alignment: Alignment.center,
                                          child: Column(children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              child: appTextWithImage(
                                                text: listChandrastamamNakData[
                                                        index]
                                                    .days
                                                    .toString(),
                                                style: AppStyle.txtFieldHeader,
                                                prefix: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 8.0),
                                                  child: Image.asset(
                                                      AppImage.icon_date_fill,
                                                      height: 20,
                                                      color: AppColor
                                                          .colorsecondPrimary),
                                                ),
                                              ),
                                            ),
                                          ])),
                                    ),
                                  )
                                ]),
                          ),
                        );
                      }),
                ]),
          ),
        ],
      ),
    );
  }
}
