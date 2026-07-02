import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';

class RingingPage extends StatelessWidget {
  final AlarmSettings alarmSettings;

  const RingingPage({
    super.key,
    required this.alarmSettings,
  });

  Future<void> stopAlarm(BuildContext context) async {
    await Alarm.stop(alarmSettings.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Reminder",
              style: GoogleFonts.anekTamil(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 26,
              ),
            ),
            Padding(
                padding: EdgeInsets.all(5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(),
                      child: Image.asset(
                        "assets/images/lookithome/lookitloader.gif",
                        // height: 150,
                        // width: 150,
                      ),
                    ),
                  ],
                )),
            const SizedBox(height: 20),
            Text(
              alarmSettings.notificationSettings.title ?? "Alarm",
              style: GoogleFonts.anekTamil(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => stopAlarm(context),
              child: Container(
                width: 100,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColor.calenderprimay,
                    border:
                        Border.all(width: 1, color: AppColor.colorbordercolor)),
                child: Center(
                  child: Text(
                    "STOP",
                    style: GoogleFonts.anekTamil(
                        color: AppColor.colorWhite,
                        fontWeight: FontWeight.w700,
                        fontSize: 20),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
