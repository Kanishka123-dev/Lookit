import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';

class EditAlarmPage extends StatefulWidget {
  final int alarmId;
  final DateTime alarmDateTime;
  final int beforeMinutes;
  final String title;
  final String description;

  const EditAlarmPage({
    super.key,
    required this.alarmId,
    required this.alarmDateTime,
    required this.beforeMinutes,
    required this.title,
    required this.description,
  });

  @override
  State<EditAlarmPage> createState() => _EditAlarmPageState();
}

class _EditAlarmPageState extends State<EditAlarmPage> {
  // ---------------- STATE ----------------
  late DateTime selectedAlarmDate;
  late TimeOfDay selectedTime;
  late int selectedMinutes;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descController;

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();

    selectedAlarmDate = DateTime(
      widget.alarmDateTime.year,
      widget.alarmDateTime.month,
      widget.alarmDateTime.day,
    );

    selectedTime = TimeOfDay.fromDateTime(widget.alarmDateTime);
    selectedMinutes = widget.beforeMinutes;

    titleController = TextEditingController(text: widget.title);
    descController = TextEditingController(text: widget.description);
  }

  // ---------------- DATE + TIME ----------------
  DateTime get combinedDateTime => DateTime(
        selectedAlarmDate.year,
        selectedAlarmDate.month,
        selectedAlarmDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

  // ---------------- FINAL TRIGGER ----------------
  DateTime get finalTriggerDateTime {
    DateTime trigger =
        combinedDateTime.subtract(Duration(minutes: selectedMinutes));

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
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  // ---------------- SAVE (UPDATE) ----------------
  Future<void> updateAlarm() async {
    if (!_formKey.currentState!.validate()) return;

    // STOP old alarm
    await Alarm.stop(widget.alarmId);

    final alarmSettings = AlarmSettings(
      id: widget.alarmId, // ✅ SAME ID
      dateTime: finalTriggerDateTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      allowAlarmOverlap: false,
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

    Navigator.pop(context);
  }

 
  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Alarm"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // TITLE
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Title required" : null,
              ),

              const SizedBox(height: 12),

              // DESCRIPTION
              TextFormField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // TIME PICKER
              ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(selectedTime.format(context)),
                trailing: const Icon(Icons.edit),
                onTap: pickTime,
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

              const SizedBox(height: 20),

              // PREVIEW
              Text(
                "Alarm at: ${TimeOfDay.fromDateTime(finalTriggerDateTime).format(context)}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // UPDATE BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: updateAlarm,
                  child: const Text("Update Alarm"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
