import 'dart:io';

import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Add_alaram.dart';
import 'package:makkalcalendar/views/lookit/Alarm/Editalarm.dart';

class AlarmListPage extends StatefulWidget {
  const AlarmListPage({super.key});

  @override
  State<AlarmListPage> createState() => _AlarmListPageState();
}

class _AlarmListPageState extends State<AlarmListPage>
    with WidgetsBindingObserver {
  List<AlarmSettings> alarms = [];

  @override
  void initState() {
    super.initState();
    loadAlarms();
  }

  Future<void> loadAlarms() async {
    final list = await Alarm.getAlarms();

    setState(() {
      alarms = list;
    });
  }

  Future<void> deleteAlarm(int id) async {
    await Alarm.stop(id);
    loadAlarms();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6F6F6),
        title: Text(
          "Reminder",
          style: GoogleFonts.anekTamil(
              fontSize: 17,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          alarms.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    navigatePush(context, AddAlarmPage());
                  },
                  child: Container(
                      decoration: BoxDecoration(
                          color: AppColor.calenderprimay,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                              width: 1, color: AppColor.colorbordercolor)),
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "+ Reminder",
                        style: GoogleFonts.anekTamil(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: AppColor.colorwhite),
                      )),
                )
              : SizedBox.shrink()
        ],
      ),
      body: alarms.isEmpty
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppImage.lookitnotification,
                    height: 100,
                    width: 100,
                  ),
                ),
                Text(
                  "No Reminders Yet",
                  style: GoogleFonts.anekTamil(
                      fontSize: 17,
                      color: AppColor.colorBlack,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  "Stay on track with quick reminders for what matters most.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.anekTamil(
                      fontSize: 14, color: AppColor.colorBlack),
                ),
                SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () {
                    navigatePush(context, AddAlarmPage());
                  },
                  child: Container(
                      decoration: BoxDecoration(
                          color: AppColor.calenderprimay,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                              width: 1, color: AppColor.colorbordercolor)),
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Add Your First Reminder",
                        style: GoogleFonts.anekTamil(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: AppColor.colorwhite),
                      )),
                )
              ],
            )
          : ListView.builder(
              itemCount: alarms.length,
              itemBuilder: (context, index) {
                final alarm = alarms[index];
                return formatalaramlist(alarm);
                //  ListTile(
                //   leading: const Icon(Icons.alarm),
                //   title: Text(alarm.notificationSettings.title ?? "Alarm"),
                //   subtitle: Text(alarm.dateTime.toString()),
                //   trailing: IconButton(
                //       icon: const Icon(Icons.delete, color: Colors.red),
                //       onPressed: () {
                //         navigatePush(
                //             context, AlarmFormPage(mode: AlarmMode.view));
                //       }
                //       // =>

                //       ),
                // );
              },
            ),
    );
  }

  formatalaramlist(AlarmSettings alaram) {
    return GestureDetector(
      onTap: () {
        showAlarmDetailPopup(
          context,
          id: alaram.id,
          date: formatdate(alaram.dateTime),
          time: formattime(alaram.dateTime),
          title: alaram.notificationSettings.title,
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColor.colorwhite,
            border: Border.all(color: AppColor.colorbordercolor, width: 1)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                    flex: 2,
                    child: Text(
                      alaram.notificationSettings.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack,
                      ),
                    )),
                Expanded(
                    flex: 1,
                    child: IconButton(
                        icon: Icon(
                          Icons.delete,
                          color: AppColor.colorRed,
                        ),
                        onPressed: () {
                          showAlarmDetailPopup(
                            context,
                            id: alaram.id,
                            date: formatdate(alaram.dateTime),
                            time: formattime(alaram.dateTime),
                            title: alaram.notificationSettings.title,
                          );
                        })),
              ],
            ),
            Row(
              children: [
                Expanded(
                    // flex: 1,

                    child: Row(
                  children: [
                    const Icon(
                      Icons.date_range,
                      color: AppColor.colorRed,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      // textAlign: TextAlign.center,
                      formatdate(alaram.dateTime),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColor.colorBlack,
                      ),
                    ),
                  ],
                )),
                Expanded(
                    // flex: 2,
                    child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: AppColor.colorRed,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      textAlign: TextAlign.center,
                      formattime(alaram.dateTime),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColor.colorBlack,
                      ),
                    ),
                  ],
                )),
              ],
            )
          ],
        ),
      ),
    );
  }

  String formatdate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
// print(today); // 02-01-2026
  }

  String formattime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
// print(today); // 02-01-2026
  }

  void showAlarmDetail(
    BuildContext context, {
    required String title,
    required int id,
    required String desc,
    required String time,
    required String date,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColor.colorwhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.alarm, color: AppColor.calenderprimay),
              SizedBox(width: 8),
              Text(
                "Alarm Details",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow("Title", title),
              const SizedBox(height: 8),
              _detailRow("Time", desc),
              const SizedBox(height: 8),
              _detailRow("Time", time),
              const SizedBox(height: 8),
              _detailRow("Date", date),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                "Cancel",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.calenderprimay,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                deleteAlarm(id);
                Navigator.pop(context);
                // 👉 Call delete alarm logic here
                // deleteAlarm();
              },
              child: Text(
                "Delete",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorwhite,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showAlarmDetailPopup(
    BuildContext context, {
    required String title,
    required int id,
    required String time,
    required String date,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColor.colorwhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.alarm, color: AppColor.calenderprimay),
              SizedBox(width: 8),
              Text(
                "Alarm Details",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorBlack,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow("Title", title),
              const SizedBox(height: 8),
              _detailRow("Time", time),
              const SizedBox(height: 8),
              _detailRow("Date", date),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                "Cancel",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.calenderprimay,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                deleteAlarm(id);
                Navigator.pop(context);
                // 👉 Call delete alarm logic here
                // deleteAlarm();
              },
              child: Text(
                "Delete",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorwhite,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            "${label}:",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColor.colorBlack,
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColor.colorBlack,
            ),
          ),
        ),
      ],
    );
  }
}
