import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomMonthlyCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ModelVirathaDhinamList.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:makkalcalendar/views/DayCalendarScreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/natchathiraview.dart';

class Virathamtable extends StatefulWidget {
  final String name;
  final String object;

  const Virathamtable({super.key, required this.name, required this.object});

  @override
  State<Virathamtable> createState() => _VirathamtableState();
}

class _VirathamtableState extends State<Virathamtable> {
  List<ModelVirathaDhinam> listVirathaDhinam = [];
  List<ModelVirathaDhinamFormatList> listFormatVirathaDhinam = [];
  String objectJson = '';
  String screenName = '';
  String dropdownvalue = AppDateUtils.getCurrentTime("yyyy");
  static const List<int> _1dropdownItems = [2025, 2026];
  static const List<String> _dropdownItems = ['2024', '2025', '2026'];
  String currentYear = '2026';

  Future<void> loadOfflineRashiInfo() async {
    final String jsonString = await rootBundle
        .loadString('assets/json/2025YearJson/VirathaDhinam.json');

    final jsonData = json.decode(jsonString);
    ModelVirathaDhinamList data = ModelVirathaDhinamList.fromJson(jsonData);

    if (objectJson == "Pradosham") {
      listVirathaDhinam = data.pradosham;
    }
    if (objectJson == "Ammavasai") {
      listVirathaDhinam = data.ammavasai;
    }
    if (objectJson == "Sivarathri") {
      listVirathaDhinam = data.sivarathri;
    }
    if (objectJson == "Sashti") {
      listVirathaDhinam = data.sashti;
    }
    if (objectJson == "Astami") {
      listVirathaDhinam = data.astami;
    }
    if (objectJson == "Navami") {
      listVirathaDhinam = data.navami;
    }
    if (objectJson == "Dhasami") {
      listVirathaDhinam = data.dhasami;
    }
    if (objectJson == "Ekadhasi") {
      listVirathaDhinam = data.ekadhasi;
    }
    if (objectJson == "Chathurthi") {
      listVirathaDhinam = data.chathurthi;
    }
    if (objectJson == "Pournami") {
      listVirathaDhinam = data.pournami;
    }
    if (objectJson == "Kiruthigai") {
      listVirathaDhinam = data.kiruthigai;
    }

    formatFilterData(dropdownvalue);
  }

  List<ModelVirathaDhinam> listJan = [];
  List<ModelVirathaDhinam> listFeb = [];
  List<ModelVirathaDhinam> listMar = [];
  List<ModelVirathaDhinam> listApr = [];
  List<ModelVirathaDhinam> listMay = [];
  List<ModelVirathaDhinam> listJun = [];
  List<ModelVirathaDhinam> listJul = [];
  List<ModelVirathaDhinam> listAug = [];
  List<ModelVirathaDhinam> listSep = [];
  List<ModelVirathaDhinam> listOct = [];
  List<ModelVirathaDhinam> listNov = [];
  List<ModelVirathaDhinam> listDec = [];

  List<ModelVirathaDhinam> selectedMonthList = [];
  int selectedMonthId = DateTime.now().month - 1;

  List<ModelVirathaDhinam> getMonthList(int monthId) {
    switch (monthId) {
      case 0:
        return listJan;
      case 1:
        return listFeb;
      case 2:
        return listMar;
      case 3:
        return listApr;
      case 4:
        return listMay;
      case 5:
        return listJun;
      case 6:
        return listJul;
      case 7:
        return listAug;
      case 8:
        return listSep;
      case 9:
        return listOct;
      case 10:
        return listNov;
      case 11:
        return listDec;
      default:
        return [];
    }
  }

  formatFilterData(String year) {
    setState(() {
      listJan.clear();
      listFeb.clear();
      listMar.clear();
      listApr.clear();
      listMay.clear();
      listJun.clear();
      listJul.clear();
      listAug.clear();
      listSep.clear();
      listOct.clear();
      listNov.clear();
      listDec.clear();

      for (int i = 0; i < listVirathaDhinam.length; i++) {
        if (listVirathaDhinam[i].dBdateformat.startsWith(year)) {
          if (listVirathaDhinam[i].engMonth == "January") {
            listJan.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "February") {
            listFeb.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "March") {
            listMar.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "April") {
            listApr.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "May") {
            listMay.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "June") {
            listJun.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "July") {
            listJul.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "August") {
            listAug.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "September") {
            listSep.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "October") {
            listOct.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "November") {
            listNov.add(listVirathaDhinam[i]);
          }
          if (listVirathaDhinam[i].engMonth == "December") {
            listDec.add(listVirathaDhinam[i]);
          }
        }
      }
    });
  }

  int selectedYear =
      convertToInteger(DateFormat('yyyy').format(DateTime.now()));
  late TabController tabController;
  int calenderMonthId =
      convertToInteger(DateFormat('MM').format(DateTime.now())) - 1;
  int calenderYear =
      convertToInteger(DateFormat('yyyy').format(DateTime.now()));

  @override
  void initState() {
    objectJson = widget.object;
    screenName = widget.name;
    loadOfflineRashiInfo();
    selectedMonthId = DateTime.now().month - 1;
    selectedMonthList = getMonthList(selectedMonthId);
    super.initState();
  }

  void onMonthSelected(int monthId) {
    setState(() {
      selectedMonthId = monthId;
      selectedMonthList = getMonthList(monthId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: GoogleFonts.anekTamil(
            fontSize: 18,
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w600,
          ),
        ),

        // centerTitle: true,
        leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            )),
      ),
      body: Column(
        children: [
          Text(
            widget.name,
            style:
                GoogleFonts.anekTamil(fontSize: 15, color: Color(0xFFC55255)),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
            child: Row(
              children: [
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                      color: AppColor.calenderprimay,
                      borderRadius: BorderRadius.circular(5)),
                  child: DropdownButton2(
                    iconStyleData: IconStyleData(
                      icon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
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
                            padding: EdgeInsets.symmetric(horizontal: 2),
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
                        formatFilterData(dropdownvalue);
                      });
                    },
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: Constants.MonthPickerData.map((month) {
                        final bool isSelected = selectedMonthId == month.id;

                        return GestureDetector(
                          onTap: () => onMonthSelected(month.id),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.calenderprimay
                                  : AppColor.colorWhite,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.calenderprimay
                                    : AppColor.colorbordercolor,
                              ),
                            ),
                            child: Text(
                              month.tmMonth, // ✅ Tamil month
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          selectedMonthList.isEmpty
              ? const Center(child: Text("தகவல் இல்லை"))
              : Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: selectedMonthList.length,
                    itemBuilder: (context, index) {
                      final listlength = selectedMonthList.length;
                      return virathamCard(
                          selectedMonthList[index], index, listlength);
                    },
                  ),
                ),
        ],
      ),
    );
  }

  List<String> splitTamilDaysSafe(String days) {
    if (!days.contains('-')) {
      return [days.trim()];
    }
    return days.split('-').map((e) => e.trim()).toList();
  }

  Map<String, String> splitTimingSafe(String timing) {
    if (timing.trim().isEmpty) {
      return {
        "startTime": "",
        "endTime": "",
      };
    }

    // Split only on " - "
    final parts = timing.split(' - ');

    if (parts.length < 2) {
      return {
        "startTime": "",
        "endTime": "",
      };
    }

    return {
      // "25-03-26, 01:50 pm" → "01:50 pm"
      "startTime": parts[0].split(',').last.trim(),

      // "26-03-26, 11:49 am" → "11:49 am"
      "endTime": parts[1].split(',').last.trim(),
    };
  }

  bool hasTiming(String timing) {
    return timing.trim().isNotEmpty;
  }

  bool isMultiDay(String engDay) {
    return engDay.contains('-');
  }

  Widget virathamCard(ModelVirathaDhinam data, int index, int length) {
    final bool multiDay = isMultiDay(data.engDay);
    final bool showTime = hasTiming(data.timing);

    final times = splitTimingSafe(data.timing);
    final tamilDays = splitTamilDaysSafe(data.tamDayName);
    final tamilDayno = splitTamilDaysSafe(data.tamilDay);

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.colorbordercolor),
        color: Colors.white,
      ),
      child: Column(
        children: [
          /// HEADER

          length > 1
              ? Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
                  decoration: const BoxDecoration(
                    color: Color(0xFF13294B),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Text(
                      "${data.monthTranslation} - ${indexName(index)} - ${spcldayname(data.type)}",
                      style: GoogleFonts.anekTamil(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    color: Color(0xFF13294B),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Text(
                      data.monthTranslation,
                      style: GoogleFonts.anekTamil(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

          /// DATE SECTION
          Row(
            children: multiDay
                ? [
                    dateBox(
                      title: "தொடங்கும் நாள்",
                      tamilDay: "${data.monthTranslation} - ${tamilDays[0]}",
                      date: formatDate(data.dBdateformat),
                      tamildayno: "${tamilDayno[0]} ${data.tamilMonth}",
                      highlight: true,
                    ),
                    dateBox(
                        title: "முடியும் நாள்",
                        tamilDay: tamilDays.length > 1
                            ? "${data.monthTranslation} - ${tamilDays[1]} "
                            : "",
                        tamildayno: "${tamilDayno[0]} ${data.tamilMonth}",
                        date: getNextDate(data.dBdateformat),
                        highlight: true),
                  ]
                : [
                    dateBoxsingle(
                      title: "தொடங்கும் நாள்",
                      tamilDay: "${data.monthTranslation} - ${tamilDays[0]}",
                      date: formatDate(data.dBdateformat),
                      tamildayno: "${tamilDayno[0]} - ${data.tamilMonth}",
                      highlight: true,
                    ),
                  ],
          ),

          dashBoardDivider(),

          /// DESCRIPTION
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          /// TIME SECTION (ONLY IF EXISTS)
          if (showTime) ...[
            dashBoardDivider(),
            Row(
              children: [
                timeBox(
                  title: "தொடங்கும் நேரம்",
                  time: times['startTime']!,
                ),
                timeBox(
                    title: "முடியும் நேரம்",
                    time: times['endTime']!,
                    right: true),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget dateBox({
    required String title, // தொடங்கும் நாள் / முடியும் நாள்
    required String tamilDay, // சனி / ஞாயிறு
    required String date, // 29-01-2025
    required String tamildayno,
    bool highlight = false, // start date = true
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            right: BorderSide(color: Color(0xFFE0E0E0)),
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.anekTamil(
                color: highlight ? Color(0xFFC55255) : Colors.black,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tamilDay,
              style: GoogleFonts.anekTamil(
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tamildayno,
              style: GoogleFonts.anekTamil(
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              date,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF555555),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dateBoxsingle({
    required String title, // தொடங்கும் நாள் / முடியும் நாள்
    required String tamilDay, // சனி / ஞாயிறு
    required String date, // 29-01-2025
    required String tamildayno,
    bool highlight = false, // start date = true
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            right: BorderSide(color: Color(0xFFE0E0E0)),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tamilDay,
                  style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  height: 15,
                  width: 1.5,
                  color: AppColor.colorbordercolor,
                ),
                Text(
                  tamildayno,
                  style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Text(
              date,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF555555),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget timeBox(
      {required String title, // தொடங்கும் நேரம் / முடியும் நேரம்
      required String time,
      bool right = false // 08:41 PM
      }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: right
              ? null
              : Border(
                  right: BorderSide(color: Color(0xFFE0E0E0)),
                ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.anekTamil(
                color: Color(0xFFC55255),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(5.0),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.colorboxcolor,
                      border: Border.all(
                          width: 1, color: AppColor.colorbordercolor)),
                  child: Image.asset(
                    "assets/images/calenderimage/timingclock.png",
                    height: 20,
                    width: 20,
                  ),
                ),
                SizedBox(
                  width: 5,
                ),
                Text(
                  time,
                  style: GoogleFonts.anekTamil(
                    fontSize: 16,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Map<String, String> splitTiming(String timing) {
    // "16-10-24, 8:41 pm - 17-10-24, 4:56 pm"
    final parts = timing.split('-');

    return {
      "startTime": parts[0].split(',').last.trim(),
      "endTime": parts[1].split(',').last.trim(),
    };
  }

  List<String> splitTamilDays(String days) {
    // "சனி - ஞாயிறு"
    return days.split('-').map((e) => e.trim()).toList();
  }

  String formatDate(String date) {
    final d = DateTime.parse(date);
    return DateFormat('dd-MM-yyyy').format(d);
  }

  String getNextDate(String date) {
    final d = DateTime.parse(date).add(const Duration(days: 1));
    return DateFormat('dd-MM-yyyy').format(d);
  }

  formatEngDay(String data) {
    String returnData = "";
    List<String> splitData = data.split("-");
    for (int i = 0; i < splitData.length; i++) {
      splitData[i] = splitData[i].trim().substring(0, 3);
    }
    if (splitData.length > 1) {
      returnData = splitData[0] + " - " + splitData[1];
    } else {
      returnData = splitData[0];
    }
    return returnData;
  }
}

String indexName(int index) {
  switch (index) {
    case 0:
      return "முதல்";
    case 1:
      return "இரண்டாம்";
    case 2:
      return "மூன்றாம்";
    default:
      return "";
  }
}

String spcldayname(String name) {
  switch (name) {
    case "Astami":
      return "அஷ்டமி";
    case "Pradosham":
      return "பிரதோசம்";
    case "Ammavasai":
      return "அமாவாசை";
    case "Sivarathri":
      return "சிவராத்திரி";
    case "Sashti":
      return "ஷஷ்டி";
    case "Navami":
      return "நவமி";
    case "Dhasami":
      return "தசமி";
    case "Ekadhasi":
      return "ஏகாதசி";
    case "Chathurthi":
      return "சதுர்த்தி";
    case "Pournami":
      return "பௌர்ணமி";
    case "kiruthigai":
      return "கிருத்திகை";

    default:
      return "";
  }
}
