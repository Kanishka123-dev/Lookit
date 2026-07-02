// ignore_for_file: must_be_immutable, unused_local_variable

import 'dart:async';
import 'dart:convert';

import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/offline_viradham_festival_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/utils/Constants.dart';
import '../../core/utils/Support.dart';
import '../../core/utils/WidgetCustomMonthlyCalender.dart';

class Bestleavedays extends StatefulWidget {
  int? selectTabIndex;

  Bestleavedays({super.key, this.selectTabIndex});

  @override
  State<Bestleavedays> createState() => _BestleavedaysState();
}

class _BestleavedaysState extends State<Bestleavedays>
    with TickerProviderStateMixin {
  bool isSpecialDaySelected = true;
  bool isBirthdaySelected = true;

  List<ReligionFestivalData> offlineAllReligionFestivalList = [];
  List<HolidaysData> offlineAllHolidaysList = [];
  List<SpecialDaysData> offlineAllBirthdaysList = [];
  List<SpecialDaysData> offlineAllSpecialDayList = [];

  List<ReligionFestivalData> filteredReligionFestivalList = [];
  List<HolidaysData> filteredHolidaysList = [];
  List<SpecialDaysData> filteredBirthDayList = [];
  List<SpecialDaysData> filteredSpecialDayList = [];

  String currentYear = '2024';
  int currentIndex = 13;

  final List<String> selectedreligion = ["Hindu", "Muslim", "Christian"];

  bool cbkHindu = true;
  bool cbkMuslim = true;
  bool cbkChristian = true;

  final List<String> tabList = [
    "பண்டிகை நாட்கள்",
    "அரசு விடுமுறைகள்",
    "பிறந்த நாட்கள்",
    "சிறப்பு நாட்கள்"
  ];

  int selectedIndex = 0;
  List<String> selectedReligionsDays = [];
  String selectedMonth = DateFormat('MMMM').format(DateTime.now());
  int selectedYear =
      convertToInteger(DateFormat('yyyy').format(DateTime.now()));
  bool isLoading = false;
  late TabController tabController;
  int calenderMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int calenderYear =
      convertToInteger(DateFormat('yyyy').format(DateTime.now()));

  Future<void> loadOfflineviradhamFestivalsInfo() async {
    isLoading = true;
    setState(() {
      offlineAllSpecialDayList.clear();
      offlineAllReligionFestivalList.clear();
      offlineAllHolidaysList.clear();
      offlineAllBirthdaysList.clear();
    });
    bool isFound = await assetExists(
        'assets/json/viradhamFestivalsJson/viradhamfestivals.json');
    if (isFound) {
      final String response = await rootBundle.loadString(
          'assets/json/viradhamFestivalsJson/viradhamfestivals.json');
      final Map<String, dynamic> data = jsonDecode(response);
      final List<dynamic> specialDayJson = data['specialDays'];
      final List<dynamic> religionFestivalJson = data['ReligionFestival'];
      final List<dynamic> holidayJson = data['holidays'];
      final List<dynamic> birthdayJson = data['birthdays'];

      setState(() {
        offlineAllSpecialDayList = specialDayJson
            .map((json) => SpecialDaysData.fromJson(json))
            .toList();
        offlineAllReligionFestivalList = religionFestivalJson
            .map((json) => ReligionFestivalData.fromJson(json))
            .toList();
        offlineAllHolidaysList =
            holidayJson.map((json) => HolidaysData.fromJson(json)).toList();
        offlineAllBirthdaysList =
            birthdayJson.map((json) => SpecialDaysData.fromJson(json)).toList();
        isLoading = false;
      });
    }
  }

  void fillterOfflineTab1Data(String year) {
    String month = selectedMonth.substring(0, 3);
    filteredReligionFestivalList.clear();

    setState(() {
      for (int i = 0; i < offlineAllReligionFestivalList.length; i++) {
        List<ReligionFestivalData> temp = [];
        bool yearOk = false;
        bool monthOk = false;
        bool religionOk = false;
        if (year == offlineAllReligionFestivalList[i].year.toString()) {
          yearOk = true;
          if (month == 'all') {
            monthOk = true;
          } else if (offlineAllReligionFestivalList[i]
                  .monthName
                  .toString()
                  .toLowerCase() ==
              month.toLowerCase()) {
            monthOk = true;
          }
        }
        if (selectedreligion.contains(
            offlineAllReligionFestivalList[i].religiontype.toString())) {
          religionOk = true;
        }
        if (religionOk && yearOk && monthOk) {
          filteredReligionFestivalList.add(offlineAllReligionFestivalList[i]);
        }
      }
    });
  }

  void fillterOfflineTab2Data(String year) {
    String month = selectedMonth.substring(0, 3);

    filteredHolidaysList.clear();
    setState(() {
      if (month == 'all') {
        filteredHolidaysList = offlineAllHolidaysList.where((day) {
          return day.year.toString() == year.toString();
        }).toList();
      } else {
        filteredHolidaysList = offlineAllHolidaysList.where((day) {
          return (day.year.toString() == year.toString() &&
              DateFormat('MMM')
                      .format(DateTime.parse(day.holidayDate.toString()))
                      .toLowerCase() ==
                  month.toLowerCase());
        }).toList();
      }
    });
  }

  void fillterOfflineTab3Data(String year) {
    filteredBirthDayList.clear();
    String month = selectedMonth.substring(0, 3).toLowerCase();

    setState(() {
      if (month == 'All') {
        toast("message");
        filteredBirthDayList.addAll(offlineAllBirthdaysList);
      } else {
        filteredBirthDayList.addAll(offlineAllBirthdaysList.where((day) {
          return (day.month.toString().trim().substring(0, 3).toLowerCase() ==
              month);
        }).toList());
      }
    });
  }

  void fillterOfflineTab4Data(String year) {
    filteredSpecialDayList.clear();
    String month = selectedMonth.substring(0, 3);

    setState(() {
      if (month == 'All') {
        filteredSpecialDayList.addAll(offlineAllSpecialDayList);
      } else {
        filteredSpecialDayList.addAll(offlineAllSpecialDayList.where((day) {
          return (day.month.toString().substring(0, 3).toLowerCase() ==
              month.toLowerCase());
        }).toList());
      }
    });
  }

  Future<void> initCall() async {
    await loadOfflineviradhamFestivalsInfo();
    fillterOfflineTab1Data(currentYear);
    fillterOfflineTab2Data(currentYear);
    fillterOfflineTab3Data(currentYear);
    fillterOfflineTab4Data(currentYear);
  }

  @override
  void initState() {
    initCall();
    super.initState();

    tabController = TabController(
        initialIndex: selectedIndex, length: tabList.length, vsync: this);

    // Add listener to detect tab changes
    tabController!.addListener(() {
      if (tabController!.indexIsChanging) {
        fillterOfflineTab1Data(currentYear);
        fillterOfflineTab2Data(currentYear);
        fillterOfflineTab3Data(currentYear);
        fillterOfflineTab4Data(currentYear);
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MainHomeScreen()),
            );
          },
        ),
        bottom: TabBar(
          tabAlignment: TabAlignment.start,
          controller: tabController,
          isScrollable: true,
          labelColor: AppColor.colorSecondary,
          unselectedLabelColor: AppColor.colorSecondary,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          indicatorColor: AppColor.colorPrimary,
          tabs: tabList.map((event) {
            return Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 6.0, horizontal: 10),
              child: Tab(text: event),
            );
          }).toList(),
        ),
      ),
      body: Column(
        children: [
          //fcheckBox
          Expanded(
            child: TabBarView(
              controller: tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                //tab1

                Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        loadCustomMonthCalender(
                          context: context,
                          calType: 'tm',
                          selectedMonth: calenderMonthId,
                          selectedYear: calenderYear,
                          onSelectMonth:
                              (BuildContext context, int monthId, int year) {
                            setState(() {
                              calenderMonthId = monthId;
                              calenderYear = year;
                              selectedYear = year;
                              if (monthId != -1) {
                                selectedMonth =
                                    Constants.MonthPickerData[monthId].enMonth;
                              } else {
                                selectedMonth = "All";
                              }
                              fillterOfflineTab1Data(currentYear.toString());
                            });
                          },
                          onChangeYear: (BuildContext context, int year) {
                            setState(() {
                              calenderYear = year;
                              fillterOfflineTab1Data(currentYear.toString());
                            });
                          },
                          isNeedAll: true,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Checkbox(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                      value: cbkHindu,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          cbkHindu = value!;
                                          if (value!) {
                                            selectedreligion.add("Hindu");
                                          } else {
                                            selectedreligion.remove("Hindu");
                                          }
                                          fillterOfflineTab1Data(currentYear.toString());
                                        });
                                      },
                                      activeColor: AppColor.colorPrimary,
                                      checkColor: Colors.white,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Text(
                                      "இந்து",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Checkbox(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                      value: cbkMuslim,
                                      onChanged: (bool? value) {
                                        setState(() {
                                          cbkMuslim = value!;
                                          if (value!) {
                                            selectedreligion.add("Muslim");
                                          } else {
                                            selectedreligion.remove("Muslim");
                                          }
                                          fillterOfflineTab1Data(currentYear.toString());
                                        });
                                      },
                                      activeColor: AppColor.colorPrimary,
                                      checkColor: Colors.white,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Text(
                                      "முஸ்லீம்",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5)),
                                    value: cbkChristian,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        cbkChristian = value!;
                                        if (value!) {
                                          selectedreligion.add("Christian");
                                        } else {
                                          selectedreligion.remove("Christian");
                                        }
                                        fillterOfflineTab1Data(currentYear.toString());
                                      });
                                    },
                                    activeColor: AppColor.colorPrimary,
                                    checkColor: Colors.white,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  Text(
                                    "கிறிஸ்துவர்",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                        filteredReligionFestivalList.isEmpty
                            ? Padding(
                                padding: EdgeInsets.only(
                                    top: MediaQuery.of(context).size.height *
                                        0.2),
                                child: Text(
                                  'No data found',
                                  style: TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange[900],
                                  ),
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.all(10),
                                child: ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount:
                                      filteredReligionFestivalList.length,
                                  itemBuilder: (context, index) {
                                    final dayEng =
                                        filteredReligionFestivalList[index]
                                            .engText
                                            .toString()
                                            .split(' ');
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                            // color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            border: Border.all(
                                                color: AppColor.silver)),
                                        child: Row(children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            width: 80,
                                            height: 100,
                                            color: AppColor.colorPrimary,
                                            child: Center(
                                              child: Text(
                                                dayEng[0].toString(),
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                        fontSize: 30,
                                                        color: AppColor
                                                            .colorWhite),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  filteredReligionFestivalList[
                                                          index]
                                                      .dayName
                                                      .toString(),
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 2,
                                                      vertical: 5),
                                                  child: Text(
                                                    "${filteredReligionFestivalList[index].tamilDay.toString()}, ${filteredReligionFestivalList[index].tamilText.toString()} ",
                                                    style: AppStyle
                                                        .txtFieldValue
                                                        .copyWith(
                                                            color: AppColor
                                                                .colorSecondary),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                right: 10),
                                            child: CircleAvatar(
                                              radius: 27,
                                              backgroundColor: Colors.orange
                                                  .withOpacity(0.2),
                                              child: Image.asset(
                                                width: 40.0,
                                                height: 40.0,
                                                filteredReligionFestivalList[
                                                                index]
                                                            .imgName ==
                                                        'hindu.png'
                                                    ? 'assets/images/png/hindu.png'
                                                    : filteredReligionFestivalList[
                                                                    index]
                                                                .imgName ==
                                                            'muslim.png'
                                                        ? 'assets/images/png/muslim.png'
                                                        : filteredReligionFestivalList[
                                                                        index]
                                                                    .imgName ==
                                                                'christian.png'
                                                            ? 'assets/images/png/christian.png'
                                                            : 'assets/default_image.png',
                                              ),
                                            ),
                                          ),
                                        ]),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ],
                    ),
                  ),
                ),

                //tab2

                Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        loadCustomMonthCalender(
                          context: context,
                          calType: 'tm',
                          isNeedAll: true,
                          selectedMonth: calenderMonthId,
                          selectedYear: calenderYear,
                          onSelectMonth:
                              (BuildContext context, int monthId, int year) {
                            setState(() {
                              calenderMonthId = monthId;
                              calenderYear = year;
                              if (monthId != -1) {
                                selectedMonth =
                                    Constants.MonthPickerData[monthId].enMonth;
                              } else {
                                selectedMonth = "All";
                              }
                              fillterOfflineTab2Data(calenderYear.toString());
                            });
                          },
                          onChangeYear: (BuildContext context, int year) {
                            setState(() {
                              calenderYear = year;
                              fillterOfflineTab2Data(calenderYear.toString());
                            });
                          },
                        ),
                        filteredHolidaysList.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      top: MediaQuery.of(context).size.height *
                                          0.2),
                                  child: Text(
                                    'No data found',
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[900],
                                    ),
                                  ),
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.all(10),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredHolidaysList.length,
                                  itemBuilder: (context, index) {
                                    DateTime dateTime = DateFormat("yyyy-MM-dd")
                                        .parse(filteredHolidaysList[index]
                                            .holidayDate
                                            .toString());
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            border: Border.all(
                                                color: AppColor.silver)),
                                        child: Row(children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            width: 80,
                                            height: 80,
                                            color: AppColor.colorPrimary,
                                            child: Center(
                                              child: Text(
                                                dateTime.day.toString(),
                                                style: AppStyle.txtFieldHeader
                                                    .copyWith(
                                                        fontSize: 30,
                                                        color: AppColor
                                                            .colorWhite),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                appText(
                                                  text: filteredHolidaysList[
                                                          index]
                                                      .holidayName
                                                      .toString(),
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                                SizedBox(height: 2),
                                                Text(
                                                  filteredHolidaysList[index]
                                                      .dateText
                                                      .toString(),
                                                  // "${day['TamilText']} ",
                                                  style: AppStyle.txtFieldValue,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ]),
                                      ),
                                    );
                                  },
                                ),
                              )
                      ],
                    ),
                  ),
                ),

                Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        loadCustomMonthCalender(
                          context: context,
                          calType: 'tm',
                          selectedMonth: calenderMonthId,
                          selectedYear: calenderYear,
                          onSelectMonth:
                              (BuildContext context, int monthId, int year) {
                            setState(() {
                              calenderMonthId = monthId;
                              calenderYear = year;
                              if (monthId != -1) {
                                selectedMonth =
                                    Constants.MonthPickerData[monthId].enMonth;
                              } else {
                                selectedMonth = "All";
                              }
                              fillterOfflineTab3Data(calenderYear.toString());
                            });
                          },
                          onChangeYear: (BuildContext context, int year) {
                            setState(() {
                              calenderYear = year;
                              fillterOfflineTab3Data(calenderYear.toString());
                            });
                          },
                          isNeedAll: true,
                        ),
                        filteredBirthDayList.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      top: MediaQuery.of(context).size.height *
                                          0.2),
                                  child: Text(
                                    'No data found',
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[900],
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredBirthDayList.length,
                                itemBuilder: (context, index) {
                                  final day = filteredBirthDayList[index];
                                  return Container(
                                    margin:
                                        EdgeInsets.only(left: 10, right: 10),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                          // color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(
                                              color: AppColor.silver)),
                                      child: Row(children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          width: 80,
                                          height: 80,
                                          color: AppColor.colorPrimary,
                                          child: Center(
                                            child: Text(
                                              filteredBirthDayList[index]
                                                  .dayNo
                                                  .toString(),
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(
                                                      fontSize: 30,
                                                      color:
                                                          AppColor.colorWhite),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              appText(
                                                text:
                                                    filteredBirthDayList[index]
                                                        .leaderName
                                                        .toString(),
                                                style: AppStyle.txtFieldHeader,
                                              ),
                                              SizedBox(height: 2),
                                              Text(
                                                "${filteredBirthDayList[index].tamilEngText.toString()} , ${filteredBirthDayList[index].month.toString()}",
                                                style: AppStyle.txtFieldValue,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ]),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),

                Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        loadCustomMonthCalender(
                          context: context,
                          calType: 'tm',
                          selectedMonth: calenderMonthId,
                          selectedYear: calenderYear,
                          onSelectMonth:
                              (BuildContext context, int monthId, int year) {
                            setState(() {
                              calenderMonthId = monthId;
                              calenderYear = year;
                              if (monthId != -1) {
                                selectedMonth =
                                    Constants.MonthPickerData[monthId].enMonth;
                              } else {
                                selectedMonth = "All";
                              }
                              fillterOfflineTab4Data(currentYear.toString());
                            });
                          },
                          onChangeYear: (BuildContext context, int year) {
                            setState(() {
                              calenderYear = year;
                              fillterOfflineTab4Data(currentYear.toString());
                            });
                          },
                          isNeedAll: true,
                        ),
                        filteredSpecialDayList.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      top: MediaQuery.of(context).size.height *
                                          0.2),
                                  child: Text(
                                    'No data found',
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[900],
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredSpecialDayList.length,
                                itemBuilder: (context, index) {
                                  final day = filteredSpecialDayList[index];
                                  return Container(
                                    margin:
                                        EdgeInsets.only(left: 10, right: 10),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                          // color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(
                                              color: AppColor.silver)),
                                      child: Row(children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          width: 80,
                                          height: 80,
                                          color: AppColor.colorPrimary,
                                          child: Center(
                                            child: Text(
                                              filteredSpecialDayList[index]
                                                  .dayNo
                                                  .toString(),
                                              style: AppStyle.txtFieldHeader
                                                  .copyWith(
                                                      fontSize: 30,
                                                      color:
                                                          AppColor.colorWhite),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              appText(
                                                text: filteredSpecialDayList[
                                                        index]
                                                    .leaderName
                                                    .toString(),
                                                style: AppStyle.txtFieldHeader,
                                              ),
                                              SizedBox(height: 2),
                                              Text(
                                                "${filteredSpecialDayList[index].tamilEngText.toString()} , ${filteredSpecialDayList[index].month.toString()}",
                                                style: AppStyle.txtFieldValue,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ]),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
