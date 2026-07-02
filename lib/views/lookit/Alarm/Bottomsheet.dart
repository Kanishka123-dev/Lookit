import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/offline_datewise_home_info_model.dart';

class ReminderBottomSheet extends StatefulWidget {
  final HomedateDate? homedates;
  final PanchangamInfoData? offlinePanchangam;
  final DailyInfo? daily;
  final String selectedDate;
  // dd-MM-yyyy

  ReminderBottomSheet({
    super.key,
    required this.homedates,
    required this.offlinePanchangam,
    required this.daily,
    required this.selectedDate,
  });

  @override
  State<ReminderBottomSheet> createState() => _ReminderBottomSheetState();
}

class _ReminderBottomSheetState extends State<ReminderBottomSheet> {
  // ---------------- STATE ----------------
  TimeOfDay selectedTime =
      TimeOfDay.fromDateTime(DateTime.now().add(const Duration(minutes: 10)));

  int selectedMinutes = 0;

  bool isGoodTime = true;
  HomedateDate? offlineHomedates;
  PanchangamInfoData? offlinePanchangamInfo;
  DailyInfo? dailyInfo;
  late DateTime selectedAlarmDate;
  String title = "நல்ல நாள்";
  List<String> titles = ["நல்ல நாள்", "திருமண நாள்", "பிறந்த நாள்"];
  int selectedIndex = 0;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();
    selectedAlarmDate = parseDate(widget.selectedDate);
    offlineHomedates = widget.homedates;
    offlinePanchangamInfo = widget.offlinePanchangam;
    dailyInfo = widget.daily;
  }

  // ---------------- DATE PARSE ----------------
  DateTime parseDate(String date) {
    final parts = date.trim().split("-");

    if (parts[0].length == 4) {
      // yyyy-MM-dd
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } else {
      // dd-MM-yyyy
      return DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
    }
  }

  // ---------------- DATE + TIME ----------------
  DateTime get combinedDateTime => DateTime(
        selectedAlarmDate.year,
        selectedAlarmDate.month,
        selectedAlarmDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

  // ---------------- FINAL TRIGGER TIME ----------------
  DateTime get finalTriggerDateTime {
    DateTime trigger =
        combinedDateTime.subtract(Duration(minutes: selectedMinutes));

    // Auto-fix past time → move to next day
    if (trigger.isBefore(DateTime.now())) {
      trigger = trigger.add(const Duration(days: 1));
    }
    return trigger;
  }

  // ---------------- TIME PICKER ----------------
  Future<void> pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0F1E3A),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  // ---------------- SAVE ALARM ----------------
  Future<void> saveAlarm() async {
    showProgress(context);
    print(combinedDateTime);
    // if (combinedDateTime.isBefore(DateTime.now())) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Please select future time")),
    //   );
    //   print("ssr");
    //   return;
    // }

    print("ssw");

    final alarmSettings = AlarmSettings(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      dateTime: finalTriggerDateTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      allowAlarmOverlap: false,
      androidStopAlarmOnTermination: false,
      volumeSettings: VolumeSettings.fade(
        volume: 0.8,
        fadeDuration: Duration(seconds: 5),
        volumeEnforced: true,
      ),
      notificationSettings: NotificationSettings(
        title: title,
        body:
            descController.text.isEmpty ? "Alarm ringing" : descController.text,
        stopButton: "STOP",
        icon: 'notification_icon',
        iconColor: AppColor.calenderprimay,
      ),
    );
    print("ssv");
    await Alarm.set(alarmSettings: alarmSettings);

    Navigator.pop(context);
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
            color: AppColor.colorwhite,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10), topRight: Radius.circular(10))),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // HEADER
            const Text(
              "Reminder",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),
            SizedBox(
              height: 10,
            ),
            Container(
              // margin: const EdgeInsets.symmetric(horizontal:2),
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                  color: AppColor.calenderprimay,
                  borderRadius: const BorderRadius.all(Radius.circular(10))),
              width: double.maxFinite,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Expanded(
                      child: (offlineHomedates == null)
                          ? Container()
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  // color: Colors.blue,
                                  width: double.maxFinite,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.anekTamil(
                                                color: AppColor.colorwhite,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          // SizedBox(width: 5),
                                        ],
                                      ),
                                      Container(
                                        width: 2,
                                        height: 10,
                                        color: Color(0XFF219EBC),
                                        margin: EdgeInsetsDirectional.symmetric(
                                            horizontal: 5),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            '${offlinePanchangamInfo!.tyear}, ${offlinePanchangamInfo!.tdate}, ${offlinePanchangamInfo!.tmonth}',
                                            // textAlign: TextAlign.center,
                                            style: GoogleFonts.anekTamil(
                                                color: AppColor.colorwhite,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  child: Text(
                                    widget.selectedDate,
                                    style: GoogleFonts.poppins(
                                      color: AppColor.colorsecondarytexttext,
                                      fontSize: 35,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                appText(
                                  text: '${dailyInfo!.dayDetails}',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.anekTamil(
                                    color: AppColor.colorwhite,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              ],
                            )),
                  SizedBox(width: 10),
                ],
              ),
            ),

            // // GOOD / BAD TIME TOGGLE
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       "நல்ல நேரம்",
            //       style: TextStyle(
            //         color: isGoodTime ? Colors.green : Colors.grey,
            //       ),
            //     ),
            //     Switch(
            //       value: isGoodTime,
            //       onChanged: (v) => setState(() => isGoodTime = v),
            //     ),
            //     Text(
            //       "கௌரி நல்ல நேரம்",
            //       style: TextStyle(
            //         color: !isGoodTime ? Colors.green : Colors.grey,
            //       ),
            //     ),
            //   ],
            // ),

            // TIME PICKER
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(selectedTime.format(context)),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: pickTime,
            ),
            Container(
              child: Row(
                children: [],
              ),
            ),

            // BEFORE MINUTES
            DropdownButtonFormField<int>(
              value: selectedMinutes,
              decoration: const InputDecoration(
                labelText: "Notify before",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text("On time")),
                DropdownMenuItem(value: 5, child: Text("5 minutes before")),
                DropdownMenuItem(value: 10, child: Text("10 minutes before")),
                DropdownMenuItem(value: 15, child: Text("15 minutes before")),
              ],
              onChanged: (v) {
                setState(() => selectedMinutes = v ?? 0);
              },
            ),

            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.all(4),
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColor.colorbordercolor, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: List.generate(titles.length, (index) {
                  final bool isSelected = selectedIndex == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                          title = titles[index];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColor.calenderprimay
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          titles[index],
                          style: GoogleFonts.anekTamil(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            // DESCRIPTION
            TextField(
              controller: descController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: "Notes",
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // PREVIEW
            Text(
              "Reminder at: ${TimeOfDay.fromDateTime(finalTriggerDateTime).format(context)}",
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  color: Colors.green,
                  fontSize: 15),
            ),

            const SizedBox(height: 16),

            // ACTION BUTTONS
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: AppColor.colorwhite,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                width: 1, color: AppColor.calenderprimay)),
                        child: Text(
                          "Cancel",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: AppColor.colorBlack,
                              fontSize: 15),
                        )),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: saveAlarm,
                    child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: AppColor.calenderprimay,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                width: 1, color: AppColor.colorwhite)),
                        child: Text(
                          "Apply",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: AppColor.colorwhite,
                              fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 40,
            ),
          ],
        ),
      ),
    );
  }
}


  // showModalBottomSheet(
    //   context: context,
    //   backgroundColor: Colors.white,
    //   isScrollControlled: true,
    //   shape: const RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    //   ),
    //   builder: (context) {
    //     int counter = 0;
    //     bool isChecked = false;

    //     return StatefulBuilder(
    //       builder: (context, setState) {
    //         return Container(
    //           height: MediaQuery.of(context).size.height * 0.7,
    //           child: SingleChildScrollView(
    //             child: Column(
    //               mainAxisSize: MainAxisSize.min,
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 Container(
    //                   margin: const EdgeInsets.symmetric(horizontal: 10),
    //                   padding: const EdgeInsets.symmetric(vertical: 5),
    //                   decoration: BoxDecoration(
    //                       color: AppColor.calenderprimay,
    //                       borderRadius:
    //                           const BorderRadius.all(Radius.circular(10))),
    //                   width: double.maxFinite,
    //                   child: Row(
    //                     children: [
    //                       const SizedBox(width: 10),
    //                       Expanded(
    //                           child: (offlineHomedates == null)
    //                               ? Container()
    //                               : Column(
    //                                   mainAxisAlignment:
    //                                       MainAxisAlignment.center,
    //                                   children: [
    //                                     if (!_isDateLoading) ...[
    //                                       Container(
    //                                         // color: Colors.blue,
    //                                         width: double.maxFinite,
    //                                         child: Row(
    //                                           mainAxisAlignment:
    //                                               MainAxisAlignment.center,
    //                                           children: [
    //                                             Row(
    //                                               children: [
    //                                                 Text(
    //                                                   '${offlineHomedates?.engMonth} - ${offlineHomedates?.tamilWeekDay}',
    //                                                   textAlign:
    //                                                       TextAlign.center,
    //                                                   style: GoogleFonts
    //                                                       .anekTamil(
    //                                                           color: AppColor
    //                                                               .colorwhite,
    //                                                           fontSize: 13,
    //                                                           fontWeight:
    //                                                               FontWeight
    //                                                                   .w500),
    //                                                 ),
    //                                                 // SizedBox(width: 5),
    //                                               ],
    //                                             ),
    //                                             Container(
    //                                               width: 2,
    //                                               height: 10,
    //                                               color: Color(0XFF219EBC),
    //                                               margin: EdgeInsetsDirectional
    //                                                   .symmetric(horizontal: 5),
    //                                             ),
    //                                             Row(
    //                                               children: [
    //                                                 Text(
    //                                                   '${offlinePanchangamInfo!.tyear}, ${offlinePanchangamInfo!.tdate}, ${offlinePanchangamInfo!.tmonth}',
    //                                                   // textAlign: TextAlign.center,
    //                                                   style: GoogleFonts
    //                                                       .anekTamil(
    //                                                           color: AppColor
    //                                                               .colorwhite,
    //                                                           fontSize: 13,
    //                                                           fontWeight:
    //                                                               FontWeight
    //                                                                   .w500),
    //                                                 ),
    //                                               ],
    //                                             ),
    //                                           ],
    //                                         ),
    //                                       ),
    //                                     ],
    //                                     Container(
    //                                       child: Text(
    //                                         AppDateUtils.formatDateFromString(
    //                                             selectedDate,
    //                                             AppDateUtils.DatePattern9),
    //                                         style: GoogleFonts.poppins(
    //                                           color: AppColor
    //                                               .colorsecondarytexttext,
    //                                           fontSize: 35,
    //                                           fontWeight: FontWeight.w700,
    //                                         ),
    //                                       ),
    //                                     ),
    //                                     if (!_isDateLoading) ...[
    //                                       appText(
    //                                         text: '${dailyInfo!.dayDetails}',
    //                                         textAlign: TextAlign.center,
    //                                         style: GoogleFonts.anekTamil(
    //                                           color: AppColor.colorwhite,
    //                                           fontSize: 14,
    //                                           fontWeight: FontWeight.w600,
    //                                         ),
    //                                       )
    //                                     ],
    //                                   ],
    //                                 )),
    //                       SizedBox(width: 10),
    //                     ],
    //                   ),
    //                 ),

    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 // TOGGLE
    //                 Container(
    //                   margin: EdgeInsets.symmetric(horizontal: 10),
    //                   child: Row(
    //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                     children: [
    //                       Expanded(
    //                         child: Text(
    //                           "நல்ல நேரம்",
    //                           textAlign: TextAlign.center,
    //                           style: GoogleFonts.anekTamil(
    //                             fontSize: 13,
    //                             color: isGoodTime ? Colors.green : Colors.red,
    //                             fontWeight: FontWeight.bold,
    //                           ),
    //                         ),
    //                       ),
    //                       Padding(
    //                         padding:
    //                             const EdgeInsets.symmetric(horizontal: 10.0),
    //                         child: ToggleSwitch(
    //                           minWidth: 20.0,
    //                           minHeight: 20.0,
    //                           cornerRadius: 20.0,
    //                           radiusStyle: true,
    //                           activeBgColors: [
    //                             [Colors.green.shade800], // True
    //                             [Colors.green.shade800], // False
    //                           ],
    //                           activeFgColor: Colors.white,
    //                           inactiveBgColor: Colors.grey.shade400,
    //                           inactiveFgColor: Colors.white,
    //                           initialLabelIndex: isGoodTime ? 0 : 1,
    //                           totalSwitches: 2,
    //                           labels: const ['', ''],
    //                           onToggle: (index) {
    //                             setState(() {
    //                               isGoodTime =
    //                                   index == 0; // ✅ correct toggle logic
    //                             });
    //                           },
    //                         ),
    //                       ),
    //                       Expanded(
    //                         child: Text(
    //                           "கௌரி நல்ல நேரம்",
    //                           textAlign: TextAlign.center,
    //                           style: GoogleFonts.anekTamil(
    //                             fontSize: 13,
    //                             color: !isGoodTime ? Colors.green : Colors.red,
    //                             fontWeight: FontWeight.bold,
    //                           ),
    //                         ),
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 GestureDetector(
    //                   onTap: () {
    //                     pickTime();
    //                   },
    //                   child: Container(
    //                       margin: EdgeInsets.symmetric(horizontal: 10),
    //                       padding:
    //                           EdgeInsets.symmetric(horizontal: 15, vertical: 5),
    //                       decoration: BoxDecoration(
    //                         color: Colors.white,
    //                         border: Border.all(
    //                             color: AppColor.colorbordercolor, width: 1),
    //                         borderRadius: BorderRadius.circular(10),
    //                       ),
    //                       child: // Time Picker
    //                           Row(
    //                         children: [
    //                           const Icon(Icons.access_time),
    //                           Text(selectedTime.format(context)),
    //                         ],
    //                       )),
    //                 ),

    //                 Container(
    //                   margin: const EdgeInsets.all(12),
    //                   decoration: BoxDecoration(
    //                     color: Colors.white,
    //                     borderRadius: BorderRadius.circular(16),
    //                     border: Border.all(color: Colors.grey.shade300),
    //                   ),
    //                   child: Column(
    //                     children: [
    //                       /// HEADER
    //                       InkWell(
    //                         onTap: () {
    //                           setState(() {
    //                             isExpanded = !isExpanded;
    //                           });
    //                         },
    //                         child: Padding(
    //                           padding: const EdgeInsets.symmetric(
    //                             horizontal: 10,
    //                             vertical: 4,
    //                           ),
    //                           child: Row(
    //                             mainAxisAlignment:
    //                                 MainAxisAlignment.spaceBetween,
    //                             children: [
    //                               /// TITLE + SELECTED VALUE
    //                               Column(
    //                                 crossAxisAlignment:
    //                                     CrossAxisAlignment.start,
    //                                 children: [
    //                                   Text(
    //                                     "Set Reminder",
    //                                     style: GoogleFonts.poppins(
    //                                       fontSize: 16,
    //                                       fontWeight: FontWeight.w600,
    //                                     ),
    //                                   ),
    //                                   const SizedBox(height: 4),
    //                                   Text(
    //                                     "$selectedMinutes Minutes Before",
    //                                     style: TextStyle(
    //                                       fontSize: 14,
    //                                       color: Colors.grey.shade600,
    //                                     ),
    //                                   ),
    //                                 ],
    //                               ),

    //                               Icon(
    //                                 isExpanded
    //                                     ? Icons.keyboard_arrow_up
    //                                     : Icons.keyboard_arrow_down,
    //                                 size: 28,
    //                               ),
    //                             ],
    //                           ),
    //                         ),
    //                       ),

    //                       /// LIST
    //                       if (isExpanded)
    //                         Column(
    //                           children: reminderTimes.map((minutes) {
    //                             final bool isSelected =
    //                                 minutes == selectedMinutes;

    //                             return Column(
    //                               children: [
    //                                 InkWell(
    //                                   onTap: () {
    //                                     setState(() {
    //                                       selectedMinutes = minutes;
    //                                       isExpanded =
    //                                           false; // ✅ FIX: close dropdown
    //                                     });
    //                                   },
    //                                   child: Padding(
    //                                     padding: const EdgeInsets.symmetric(
    //                                       horizontal: 10,
    //                                       vertical: 4,
    //                                     ),
    //                                     child: Row(
    //                                       mainAxisAlignment:
    //                                           MainAxisAlignment.spaceBetween,
    //                                       children: [
    //                                         Text(
    //                                           "$minutes Minutes Before",
    //                                           style: TextStyle(
    //                                             fontSize: 15,
    //                                             fontWeight: isSelected
    //                                                 ? FontWeight.w600
    //                                                 : FontWeight.w400,
    //                                           ),
    //                                         ),
    //                                         Radio<int>(
    //                                           value: minutes,
    //                                           groupValue: selectedMinutes,
    //                                           onChanged: (value) {
    //                                             setState(() {
    //                                               selectedMinutes = value!;
    //                                               isExpanded = false; // ✅ FIX
    //                                             });
    //                                           },
    //                                         ),
    //                                       ],
    //                                     ),
    //                                   ),
    //                                 ),
    //                                 Divider(color: Colors.grey.shade300),
    //                               ],
    //                             );
    //                           }).toList(),
    //                         ),
    //                     ],
    //                   ),
    //                 ),

    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 Container(
    //                   margin: const EdgeInsets.symmetric(horizontal: 10),
    //                   padding: const EdgeInsets.all(4),
    //                   height: 40,
    //                   decoration: BoxDecoration(
    //                     color: Colors.white,
    //                     border: Border.all(
    //                         color: AppColor.colorbordercolor, width: 1),
    //                     borderRadius: BorderRadius.circular(10),
    //                   ),
    //                   child: Row(
    //                     children: List.generate(titles.length, (index) {
    //                       final bool isSelected = selectedIndex == index;

    //                       return Expanded(
    //                         child: GestureDetector(
    //                           onTap: () {
    //                             setState(() {
    //                               selectedIndex = index;
    //                               title = titles[index];
    //                             });
    //                           },
    //                           child: AnimatedContainer(
    //                             duration: const Duration(milliseconds: 200),
    //                             alignment: Alignment.center,
    //                             decoration: BoxDecoration(
    //                               color: isSelected
    //                                   ? AppColor.calenderprimay
    //                                   : Colors.transparent,
    //                               borderRadius: BorderRadius.circular(8),
    //                             ),
    //                             child: Text(
    //                               titles[index],
    //                               style: GoogleFonts.anekTamil(
    //                                 fontSize: 13,
    //                                 fontWeight: FontWeight.w500,
    //                                 color: isSelected
    //                                     ? Colors.white
    //                                     : Colors.black87,
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                       );
    //                     }),
    //                   ),
    //                 ),
    //                 Container(
    //                   margin:
    //                       EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    //                   child: TextFormField(
    //                     controller: desccontroler,
    //                     maxLines: 4,
    //                     keyboardType: TextInputType.multiline,
    //                     validator: (value) {
    //                       if (value == null || value.trim().isEmpty) {
    //                         return 'Description is required';
    //                       }
    //                       return null;
    //                     },
    //                     decoration: InputDecoration(
    //                       hintText: 'Add Notes',
    //                       hintStyle: TextStyle(
    //                         color: AppColor.colorbordercolor,
    //                         fontSize: 14,
    //                       ),
    //                       filled: true,
    //                       fillColor: Colors.white,
    //                       contentPadding: const EdgeInsets.symmetric(
    //                         horizontal: 14,
    //                         vertical: 12,
    //                       ),
    //                       enabledBorder: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),
    //                         borderSide: BorderSide(
    //                           color: AppColor.colorbordercolor,
    //                           width: 1.2,
    //                         ),
    //                       ),
    //                       focusedBorder: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),
    //                         borderSide: const BorderSide(
    //                           color: Colors.green,
    //                           width: 1.5,
    //                         ),
    //                       ),
    //                       errorBorder: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),
    //                         borderSide: const BorderSide(
    //                           color: Colors.red,
    //                           width: 1.2,
    //                         ),
    //                       ),
    //                       focusedErrorBorder: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),
    //                         borderSide: const BorderSide(
    //                           color: Colors.red,
    //                           width: 1.5,
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                 ),
    //                 Container(
    //                   padding: const EdgeInsets.all(12),
    //                   decoration: BoxDecoration(
    //                     color: Colors.white,
    //                     borderRadius: BorderRadius.circular(16),
    //                     boxShadow: [
    //                       BoxShadow(
    //                         color: Colors.black.withOpacity(0.1),
    //                         blurRadius: 8,
    //                         offset: const Offset(0, 4),
    //                       ),
    //                     ],
    //                   ),
    //                   child: Row(
    //                     children: [
    //                       // CANCEL
    //                       Expanded(
    //                         child: InkWell(
    //                           onTap: () {
    //                             navigatePop(context);
    //                           },
    //                           borderRadius: BorderRadius.circular(12),
    //                           child: Container(
    //                             height: 48,
    //                             alignment: Alignment.center,
    //                             decoration: BoxDecoration(
    //                               borderRadius: BorderRadius.circular(12),
    //                               border: Border.all(color: Colors.grey),
    //                             ),
    //                             child: const Text(
    //                               "Cancel",
    //                               style: TextStyle(
    //                                 fontSize: 16,
    //                                 fontWeight: FontWeight.w600,
    //                                 color: Colors.black,
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                       ),

    //                       const SizedBox(width: 12),

    //                       // APPLY
    //                       Expanded(
    //                         child: InkWell(
    //                           onTap: () => saveAlarm(),
    //                           borderRadius: BorderRadius.circular(12),
    //                           child: Container(
    //                             height: 48,
    //                             alignment: Alignment.center,
    //                             decoration: BoxDecoration(
    //                               color: const Color(0xFF0F1E3A),
    //                               borderRadius: BorderRadius.circular(12),
    //                             ),
    //                             child: const Text(
    //                               "Apply",
    //                               style: TextStyle(
    //                                 fontSize: 16,
    //                                 fontWeight: FontWeight.w600,
    //                                 color: Colors.white,
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //                 SizedBox(height: 100),
    //               ],
    //             ),
    //           ),
    //         );
    //       },
    //     );
    //   },
    // );