import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:flutter/material.dart';

import '../../models/ModelCalendar.dart';
import '../res/AppColor.dart';
import '../res/AppStyle.dart';
import '../widgets/WidgetText.dart';
import 'Constants.dart';

class WidgetCustomCalender extends StatelessWidget {
  const WidgetCustomCalender({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

double _currentPageHeight = 530.0; // Default height for the first page
int selectedIndex = 0; // Default height for the first page

Widget loadCustomCalender({
  required BuildContext context,
  required PageController monthController,
  required String selectedDate,
  bool isShowHeader = true,
  required VoidCallback? Function(
    BuildContext context,
    String selectedDate,
    List<SpecialDay> specialDay,
  )
  onSelectDate,
  required VoidCallback? Function(
    BuildContext context,
    int month,
    String monthName,
    String year,
  )
  onMonthChange,
}) {
  var screen = MediaQuery.of(context).size;

  // No calendar data available.
  if (Constants.calendarData.isEmpty) {
    return const SizedBox.shrink();
  }

  // Keep selectedIndex within the available calendar pages.
  selectedIndex = selectedIndex
      .clamp(0, Constants.calendarData.length - 1)
      .toInt();

  Constants.currentMonthIndex = selectedIndex;

  if (Constants.calendarData[selectedIndex].days.length > 42) {
    _currentPageHeight = isShowHeader ? 620 : 535;
  } else {
    _currentPageHeight = isShowHeader ? 560 : 465;
  }
  int getCurrentPage() {
    if (!monthController.hasClients) {
      return Constants.currentMonthIndex;
    }

    final page = monthController.page;

    return (page ?? Constants.currentMonthIndex.toDouble()).round().clamp(
      0,
      Constants.calendarData.length - 1,
    );
  }

  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setState) => AnimatedContainer(
      duration: Duration(milliseconds: 100),
      height: _currentPageHeight,
      child: PageView.builder(
        controller: monthController,
        itemCount: Constants.calendarData.length, // Number of pages
        onPageChanged: (index) {
          if (index < 0 || index >= Constants.calendarData.length) {
            return;
          }

          selectedIndex = index;
          Constants.currentMonthIndex = index;

          setState(() {
            if (Constants.calendarData[index].days.length > 42) {
              _currentPageHeight = isShowHeader ? 650 : 530;
            } else {
              _currentPageHeight = isShowHeader ? 553 : 450;
            }
          });

          final monthSplit = Constants.calendarData[index].monthName.split(" ");

          if (monthSplit.length < 2) {
            debugPrint(
              'Invalid month name: ${Constants.calendarData[index].monthName}',
            );
            return;
          }

          final month = convertToInteger(Constants.calendarData[index].month);

          final monthName = monthSplit[0];
          final year = monthSplit[1];

          debugPrint('MONTH CHANGED => $monthName $year');

          onMonthChange(context, month, monthName, year);
        },
        itemBuilder: (context, index) {
          final days = Constants.calendarData[index].days;
          print(
            "CALENDAR DEBUG => "
            "${Constants.calendarData[index].monthName} | "
            "Total cells: ${days.length} | "
            "Rows: ${(days.length / 7).ceil()}",
          );
          return Container(
            // margin: EdgeInsets.all(10),
            child: Column(
              children: [
                if (isShowHeader) ...[
                  Stack(
                    children: [
                      Column(
                        children: [
                          Container(
                            width: double.maxFinite,
                            color: AppColor.calenderprimay,
                            padding: EdgeInsets.all(10),
                            child: Column(
                              children: [
                                appText(
                                  text: Constants.calendarData[index].monthName,
                                  style: AppStyle.txtHeader.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 22,
                                    color: AppColor.colortextyellow,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.maxFinite,
                            color: AppColor.calenderprimay,
                            padding: EdgeInsets.all(10),
                            margin: EdgeInsets.only(bottom: 10),
                            child: Column(
                              children: [
                                appText(
                                  text: Constants
                                      .calendarData[index]
                                      .monthNameTamil,
                                  style: AppStyle.txtHeader.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColor.colorWhite,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: 10,
                        child: InkWell(
                          onTap: () {
                            int currentPage = getCurrentPage();
                            if (currentPage > 0) {
                              monthController.animateToPage(
                                currentPage - 1,
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          child: Container(
                            height: 35,
                            width: 35,
                            child: Center(
                              child: Image.asset(
                                'assets/leftarrrow.png',
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 10,
                        child: InkWell(
                          onTap: () {
                            int currentPage = getCurrentPage();
                            if (currentPage <
                                (Constants.calendarData.length - 1)) {
                              monthController.animateToPage(
                                currentPage + 1,
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          child: Container(
                            height: 35,
                            width: 35,
                            child: Center(
                              child: Image.asset(
                                'assets/rightarrow.png',
                                color: AppColor.colorWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                Wrap(
                  spacing: 3,
                  runSpacing: 3,
                  children: Constants.calendarData[index].days.map((item) {
                    print(item.day);
                    return GestureDetector(
                      onTap: () {
                        if (item.type == null) {
                          var monthNameSplit = Constants
                              .calendarData[index]
                              .monthName
                              .split(" ");
                          var year = monthNameSplit[1];
                          var month =
                              "00" + Constants.calendarData[index].month;
                          var day = "00" + item.date;

                          var date =
                              year +
                              "-" +
                              month.substring(month.length - 2) +
                              "-" +
                              day.substring(day.length - 2);

                          onSelectDate(context, date, item.specialDay);
                        }
                      },
                      child: Container(
                        // color: AppColor.colorAppHint,
                        width: (screen.width - 40) / 7,
                        child: formatDate(
                          item,
                          Constants.calendarData[index],
                          selectedDate,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

formatDate(
  DayElement dayElement,
  MonthElement monthElement,
  String selectedDate,
) {
  return Column(
    children: [
      Visibility(
        visible: dayElement.type != null && dayElement.type == "header",
        child: Container(
          height: 50,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: Color(0xFFFFDA82),
            borderRadius: BorderRadius.circular(1),
          ),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayElement.date,
                  style: GoogleFonts.anekTamil(
                    fontSize: 12,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  dayElement.tamilDate,
                  style: GoogleFonts.anekTamil(
                    fontSize: 12,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // appText(
                //     text: dayElement.date,
                //     style: AppStyle.txtHeader.copyWith(
                //       fontSize: 10,
                //       color: AppColor.colorBlack,
                //       fontWeight: FontWeight.w700,
                //     )),
                // appText(
                //     text: dayElement.tamilDate,
                //     style: AppStyle.txtSubTitle
                //         .copyWith(fontSize: 10, color: AppColor.colorBlack))
              ],
            ),
          ),
        ),
      ),
      Visibility(
        visible: dayElement.type != null && dayElement.type == "empty",
        child: Container(
          width: double.maxFinite,
          height: 70,
          decoration: BoxDecoration(
            color: AppColor.colorwhite,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              appText(
                text: dayElement.day,
                style: AppStyle.txtHeader.copyWith(
                  color: Color(0xFFFAFAFA),
                  fontSize: 8,
                ),
              ),
            ],
          ),
        ),
      ),
      Visibility(
        visible: dayElement.type == null || dayElement.type == "",
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            // border: Border.all(width: 0.5, color: AppColor.colorGrayLight),
            color: formatBoxColor(dayElement, monthElement, selectedDate),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2.0, left: 2, right: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: appText(
                        text: dayElement.tamilMonth,
                        style: AppStyle.textStyleBold.copyWith(
                          // fontWeight: FontWeight.w600,
                          fontSize: 5,
                          color:
                              isSelectedDate(
                                    dayElement,
                                    monthElement,
                                    selectedDate,
                                  ) ||
                                  (dayElement.govtholiday == "yes")
                              ? AppColor.colorWhite
                              : AppColor.colorfourthPrimary,
                        ),
                      ),
                    ),
                    formatsmalltextcolor(
                      dayElement,
                      monthElement,
                      selectedDate,
                      dayElement.govtholiday,
                      dayElement.Emptyday,
                    ),
                  ],
                ),
              ),
              Center(
                child: formattextcolor(
                  dayElement,
                  monthElement,
                  selectedDate,
                  dayElement.govtholiday,
                  dayElement.Emptyday,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 3, top: 5),
                  child: Wrap(
                    spacing: 1,
                    runSpacing: 1,
                    children: dayElement.specialDay.map((item) {
                      final imagePath = formatCalenderImage(item.icon);

                      if (imagePath.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Image.asset(imagePath, height: 13);
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Color formatBoxColor(
  DayElement dayElement,
  MonthElement monthElement,
  String selectedDate,
) {
  if (isSelectedDate(dayElement, monthElement, selectedDate)) {
    return AppColor.colorsecondPrimary;
  }

  if (dayElement.govtholiday == "yes") {
    return AppColor.calenderprimay;
  }

  if (dayElement.Emptyday == "yes") {
    return Color(0xFFFAFAFA);
  }

  return const Color(0xFFF0F0F0);
}

formattextcolor(
  DayElement dayElement,
  MonthElement monthElement,
  String selectedDate,
  String govt,
  String empty,
) {
  return appText(
    text: dayElement.date,
    style: AppStyle.txtHeader.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      color:
          (isSelectedDate(dayElement, monthElement, selectedDate) ||
              (govt == "yes"))
          ? Color(0xFFFFDA82)
          : (empty == "yes")
          ? Color(0xFFC8C7C7)
          : (dayElement.day == "Sun")
          ? AppColor.colorBlack
          : AppColor.colorBlack,
    ),
  );
}

formatsmalltextcolor(
  DayElement dayElement,
  MonthElement monthElement,
  String selectedDate,
  String govt,
  String empty,
) {
  return appText(
    text: dayElement.tamilDate,
    style: GoogleFonts.poppins(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color:
          (isSelectedDate(dayElement, monthElement, selectedDate) ||
              (govt == "yes"))
          ? AppColor.colorWhite
          : (empty == "yes")
          ? AppColor.colorGray.withOpacity(0.5)
          : (dayElement.day == "Sun")
          ? Color(0xFF8B8585)
          : Color(0xFF8B8585),
    ),
  );
}

formatCalenderImage(String name) {
  if (name == "அமாவாசை") {
    return AppImage.imgAmmavasai1;
    // return "assets/images/calendar_icons/ammavasai.png";
  } else if (name == "அஷ்டமி") {
    return AppImage.imgastamai;
  } else if (name == "தேய்பிறை_அஷ்டமி") {
    return AppImage.imgtheipiraiastamai;
  } else if (name == "ஏகாதசி") {
    return AppImage.imgEkadhasi1;
    // return "assets/images/calendar_icons/yekathesi.png";
  } else if (name == "கிருத்திகை") {
    return AppImage.imgkarthukai;
    // return "assets/images/calendar_icons/kirthikai.png";
  } else if (name == "சங்கடஹர_சதுர்த்தி") {
    return AppImage.imgSchadhurthi1;
    // return "assets/images/calendar_icons/sathurthi.png";
  } else if (name == "சதுர்த்தி") {
    return AppImage.imgSchadhurthi1;
    // return "assets/images/calendar_icons/sathurthi.png";
  } else if (name == "மாத_சிவராத்திரி") {
    return AppImage.imgMaadhaSivarathiri1;
    // return "assets/images/calendar_icons/sivarathiri.png";
  } else if (name == "தசமி") {
    // return "assets/images/calendar_icons/dhasami.png";
    return "assets/images/calendar_icons/thasami.png";
  } else if (name == "தேய்பிறை") {
    return AppImage.imgtheipirai;
    // return "assets/images/calendar_icons/theyipriai.png";
  } else if (name == "நவமி") {
    return AppImage.imgnavami;
  } else if (name == "பிரதோஷம்") {
    return AppImage.imgPradosham1;
    // return "assets/images/calendar_icons/pirathosam.png";
  } else if (name == "பௌர்ணமி") {
    return AppImage.imgPournami1;
    // return "assets/images/calendar_icons/powrnami.png";
  } else if (name == "சஷ்டி") {
    return AppImage.imgShasti1;
    // return "assets/images/calendar_icons/sasti.png";
  } else if (name == "தீபாவளி") {
    return "assets/images/calendar_icons/diwali.png";
  } else if (name == "திருவோணம்") {
    return AppImage.imgthiruvonam;
  } else if (name == "சரசுவதி பூஜை") {
    return "assets/images/calendar_icons/sarasvathi_poojai.png";
  } else if (name == "ஆயுத பூஜை") {
    return "assets/images/calendar_icons/auytha_poojai.png";
  } else if (name == "முகுர்த்தம்") {
    return "assets/images/thithi_images/weddingdays.png";
  } else if (name == "புத்தாண்டு_தினம்") {
    return "assets/images/thithi_images/happynewyear.png";
  } else if (name == "பொங்கல்") {
    return "assets/images/thithi_images/pongal.png";
  } else if (name == "மாட்டுப்_பொங்கல்") {
    return "assets/images/thithi_images/mattupongal.png";
  } else if (name == "") {
    return "assets/images/calendar_icons/kali_poojai.png";
  } else {
    return "";
  }
}

isSelectedDate(
  DayElement dayElement,
  MonthElement monthElement,
  String selectedDate,
) {
  var monthNameSplit = monthElement.monthName.split(" ");
  var year = monthNameSplit[1];
  var month = "00" + monthElement.month;
  var day = "00" + dayElement.date;
  var date =
      year +
      "-" +
      month.substring(month.length - 2) +
      "-" +
      day.substring(day.length - 2);
  return (selectedDate == date);
}
