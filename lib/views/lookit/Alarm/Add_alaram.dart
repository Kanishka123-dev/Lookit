import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';

class AddAlarmPage extends StatefulWidget {
  const AddAlarmPage({super.key});

  @override
  State<AddAlarmPage> createState() => _AddAlarmPageState();
}

class _AddAlarmPageState extends State<AddAlarmPage> {
  // Date & Time
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  int selectedMinutes = 0;

  // Text controllers
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  // Combine date + time automatically
  DateTime get combinedDateTime => DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

  // 📅 Pick Date
  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  // ⏰ Pick Time (Clock UI)
  Future<void> pickTime() async {
    final time = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        
        // barrierColor: AppColor.calenderprimay
        );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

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

  // 💾 Save Alarm
  Future<void> saveAlarm() async {
    if (finalTriggerDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select future time")),
      );
      return;
    }

    print(finalTriggerDateTime);
    final alarmSettings = AlarmSettings(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      dateTime: finalTriggerDateTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      allowAlarmOverlap: false,
      androidStopAlarmOnTermination: false,
      volumeSettings: VolumeSettings.fade(
        volume: 0.5,
        fadeDuration: Duration(seconds: 5),
        volumeEnforced: true,
      ),
      notificationSettings: NotificationSettings(
        title: titleController.text.isEmpty ? "Alarm" : titleController.text,
        body:
            descController.text.isEmpty ? "Alarm ringing" : descController.text,
        stopButton: "STOP",
        icon: 'notification_icon',
        iconColor: Color(0xff862778),
      ),
    );

    await Alarm.set(alarmSettings: alarmSettings);
    navigatePushAndRemoveUntil(context, MainHomeScreen());
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Reminder",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w500),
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔤 Title
              TextFormField(
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "Title",
                  labelStyle:
                      GoogleFonts.poppins(color: AppColor.calenderprimay),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  // prefixIcon: Icon(Icons.title),
                ),
              ),

              const SizedBox(height: 10),

              // 📅 Date Picker
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: pickDate,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                              width: 1, color: AppColor.colorbordercolor),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            const Icon(Icons.calendar_today),
                            Text(
                              "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: pickTime,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                width: 1, color: AppColor.colorbordercolor)),
                        margin: EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            const Icon(Icons.access_time),
                            Text(selectedTime.format(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // BEFORE MINUTES
              DropdownButtonFormField<int>(
                value: selectedMinutes,
                dropdownColor: AppColor.colorWhite,
                decoration: InputDecoration(
                  labelText: "Notify before",
                  labelStyle:
                      GoogleFonts.anekTamil(color: AppColor.calenderprimay),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                      value: 0,
                      child: Text(
                        "On time",
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: AppColor.colorBlack,
                            fontWeight: FontWeight.w500),
                      )),
                  DropdownMenuItem(
                      value: 5,
                      child: Text(
                        "5 minutes before",
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: AppColor.colorBlack,
                            fontWeight: FontWeight.w500),
                      )),
                  DropdownMenuItem(
                      value: 10,
                      child: Text(
                        "10 minutes before",
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: AppColor.colorBlack,
                            fontWeight: FontWeight.w500),
                      )),
                  DropdownMenuItem(
                      value: 15,
                      child: Text(
                        "15 minutes before",
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: AppColor.colorBlack,
                            fontWeight: FontWeight.w500),
                      )),
                ],
                onChanged: (v) {
                  setState(() => selectedMinutes = v ?? 0);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descController,
                validator: (value) {
                  if (value != null && value.length > 100) {
                    return "Description ";
                  }
                  return null;
                },
                maxLines: 2,
                decoration: InputDecoration(
                  labelStyle:
                      GoogleFonts.poppins(color: AppColor.calenderprimay),
                  labelText: "Notes",
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColor.colorbordercolor, width: 1),
                  ),
                  // prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 10),

              // // ⏱ Combined DateTime Preview
              // Text(
              //   "Alarm Time: $finalTriggerDateTime",
              //   style: const TextStyle(fontWeight: FontWeight.bold),
              // ),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    // CANCEL
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          navigatePop(context);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // APPLY
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }
                          saveAlarm();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F1E3A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "Apply",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
