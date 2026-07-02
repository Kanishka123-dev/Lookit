import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../res/AppColor.dart';
import '../res/AppStyle.dart';
import '../widgets/WidgetText.dart';
import 'Constants.dart';

class WidgetCustomMonthlyCalender extends StatelessWidget {
  const WidgetCustomMonthlyCalender({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

int year = 2024;

Widget loadCustomMonthCalender(
    {required BuildContext context,
    required String calType,
    required int selectedMonth,
    required int selectedYear,
    required bool isNeedAll,
    required VoidCallback? Function(
            BuildContext context, int selectedMonth, int selectedYear)
        onSelectMonth,
    required VoidCallback? Function(BuildContext context, int selectedYear)
        onChangeYear}) {
  var screen = MediaQuery.of(context).size;
  int year = selectedYear;
  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setState) => Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColor.darkGrey)),
      margin: EdgeInsets.all(10),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                color: AppColor.colorthirdPrimary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(5),
                  topRight: Radius.circular(5),
                ),
                border: Border.all(color: AppColor.colorthirdPrimary)),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.keyboard_arrow_left_outlined,
                    color: AppColor.colorsecondPrimary,
                  ),
                  iconSize: 40.0,
                  onPressed: () {
                    setState(() {
                      year = year - 1;
                      selectedYear = year;
                      onChangeYear(context, year);
                    });
                  },
                ),
                Expanded(
                  child: appText(
                      text: year.toString(),
                      style: AppStyle.txtHeader.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: AppColor.colorsecondPrimary),
                      textAlign: TextAlign.center),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.keyboard_arrow_right_outlined,
                    color: AppColor.colorsecondPrimary,
                  ),
                  iconSize: 40.0,
                  onPressed: () {
                    setState(() {
                      year = year + 1;
                      selectedYear = year;
                      onChangeYear(context, year);
                    });
                  },
                ),
              ],
            ),
          ),
          if (isNeedAll) ...[
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                setState(() {
                  onSelectMonth(context, -1, year);
                });
              },
              child: Container(
                width: (screen.width - 10) / 5,
                child: formatMonth(
                    -1, (calType == "tm") ? "அனைத்து" : "All", selectedMonth),
              ),
            ),
          ],
          Container(
            color: AppColor.colorWhite,
            width: double.maxFinite,
            padding: EdgeInsets.only(top: 10, bottom: 10),
            child: Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 20,
                children: Constants.MonthPickerData.map((item) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        onSelectMonth(context, item.id, year);
                      });
                    },
                    child: Container(
                      width: (screen.width - 10) / 5,
                      child: formatMonth(
                          item.id,
                          (calType == "tm") ? item.tmMonth : item.enMonth,
                          selectedMonth),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget loadCustomsecondMonthCalender(
    {required BuildContext context,
    required String calType,
    required int selectedMonth,
    required int selectedYear,
    required bool isNeedAll,
    required String pagdename,
    required String dropdownvalue,
    required List<int> dropdownItems,
    required VoidCallback? Function(
            BuildContext context, int selectedMonth, int selectedYear)
        onSelectMonth,
    required VoidCallback? Function(BuildContext context, int selectedYear)
        onChangeYear}) {
  var screen = MediaQuery.of(context).size;
  int year = selectedYear;
  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setState) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        // border: Border.all(color: AppColor.darkGrey)
      ),
      // margin: EdgeInsets.all(10),
      child: Column(
        children: [
          Container(
            width: screen.width / 1.2,
            height: 50,
            padding: EdgeInsets.all(10),
            // margin: EdgeInsets.symmetric(),
            decoration: BoxDecoration(
                color: AppColor.colorthirdPrimary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(5),
                  topRight: Radius.circular(5),
                ),
                border: Border.all(color: AppColor.colorthirdPrimary)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  child: Icon(Icons.calendar_month_outlined,
                      color: AppColor.colorsecondPrimary),
                ),
                SizedBox(
                  width: 10,
                ),
                appText(
                    text: pagdename.toString(),
                    style: AppStyle.txtHeader.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: AppColor.colorsecondPrimary),
                    textAlign: TextAlign.center),
                Row(
                  children: [
                    Container(
                      height: 35,
                      // color: AppColor.colorViolet,
                      child: DropdownButton2(
                        iconStyleData: IconStyleData(
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColor.colorsecondPrimary,
                          ),
                        ),
                        dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                                color: AppColor.colorthirdPrimary)),
                        underline: SizedBox.shrink(),
                        value: selectedYear,
                        selectedItemBuilder: (BuildContext context) {
                          return dropdownItems.map((int value) {
                            return Container(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                " ${value.toString()}",
                                style: TextStyle(
                                  color: AppColor.colorsecondPrimary,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        items: dropdownItems.map((int items) {
                          return DropdownMenuItem(
                            value: items,
                            child: Text(
                              items.toString(),
                              style: AppStyle.colorBlack12
                                  .copyWith(color: AppColor.colorsecondPrimary),
                            ),
                          );
                        }).toList(),
                        onChanged: (int? newValue) {
                          setState(() {
                            year = newValue!;
                            selectedYear = newValue!;
                            print(selectedYear);

                            print(year);
                            onChangeYear(context, year);
                            // formatFilterData(dropdownvalue);
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isNeedAll) ...[
            SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        onSelectMonth(context, -1, year);
                      });
                    },
                    child: Container(
                      width: (screen.width - 10) / 5,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: formatMonth(
                        -1,
                        (calType == "tm") ? "அனைத்து" : "All",
                        selectedMonth,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Scrollable Month List
          Container(
            color: AppColor.colorWhite,
            width: double.infinity,
            margin: EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: Constants.MonthPickerData.map((item) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        onSelectMonth(context, item.id, year);
                      });
                    },
                    child: Container(
                      width: (screen.width - 10) / 5,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: formatMonth(
                        item.id,
                        (calType == "tm") ? item.tmMonth : item.enMonth,
                        selectedMonth,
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
  );
}

Widget loadCustomselectmonth(
    {required BuildContext context,
    required String calType,
    required int selectedMonth,
    required int selectedYear,
    required bool isNeedAll,
    required String pagdename,
    required String dropdownvalue,
    required List<int> dropdownItems,
    required VoidCallback? Function(
            BuildContext context, int selectedMonth, int selectedYear)
        onSelectMonth,
    required VoidCallback? Function(BuildContext context, int selectedYear)
        onChangeYear}) {
  var screen = MediaQuery.of(context).size;
  int year = selectedYear;
  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setState) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        // border: Border.all(color: AppColor.darkGrey)
      ),
      // margin: EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    height: 35,
                    decoration: BoxDecoration(
                        color: AppColor.calenderprimay,
                        borderRadius: BorderRadius.circular(5)),
                    child: DropdownButton2(
                      iconStyleData: IconStyleData(
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.colorwhite,
                        ),
                      ),
                      dropdownStyleData: DropdownStyleData(
                          decoration:
                              BoxDecoration(color: AppColor.calenderprimay)),
                      underline: SizedBox.shrink(),
                      value: selectedYear,
                      selectedItemBuilder: (BuildContext context) {
                        return dropdownItems.map((int value) {
                          return Container(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              " ${value.toString()}",
                              style: TextStyle(
                                color: AppColor.colorwhite,
                              ),
                            ),
                          );
                        }).toList();
                      },
                      items: dropdownItems.map((int items) {
                        return DropdownMenuItem(
                          value: items,
                          child: Text(
                            items.toString(),
                            style: AppStyle.colorBlack12.copyWith(
                              color: AppColor.colorwhite,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        setState(() {
                          year = newValue!;
                          selectedYear = newValue!;
                          print(selectedYear);

                          print(year);
                          onChangeYear(context, year);
                          // formatFilterData(dropdownvalue);
                        });
                      },
                    ),
                  ),
                ],
              ),
              if (isNeedAll) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            onSelectMonth(context, -1, year);
                          });
                        },
                        child: Container(
                          width: (screen.width - 10) / 5,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: formatMonth(
                            -1,
                            (calType == "tm") ? "அனைத்து" : "All",
                            selectedMonth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Scrollable Month List
              Expanded(
                child: Container(
                  color: AppColor.colorWhite,
                  // width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: Constants.MonthPickerData.map((item) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              onSelectMonth(context, item.id, year);
                            });
                          },
                          child: Container(
                            width: (screen.width - 10) / 5,
                            // margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: formatMonth(
                              item.id,
                              (calType == "tm") ? item.tmMonth : item.enMonth,
                              selectedMonth,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

formatMonth(int id, String monthName, int selectedMonth) {
  return Container(
    height: 35,
    decoration: BoxDecoration(
      color:
          (id == selectedMonth) ? AppColor.calenderprimay : AppColor.colorTrans,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Center(
      child: appText(
          text: monthName,
          style: GoogleFonts.anekTamil(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: (id == selectedMonth)
                ? AppColor.colorWhite
                : AppColor.colorBlack,
          )),
    ),
  );
}

isSelectedDate(int id, int selectedMonth) {
  return (id == selectedMonth);
}
