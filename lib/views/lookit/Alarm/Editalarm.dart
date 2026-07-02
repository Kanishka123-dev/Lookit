import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';

enum AlarmMode { add, edit, view }

class AlarmFormPage extends StatefulWidget {
  final AlarmMode mode;

  // EDIT / VIEW inputs
  final int? alarmId;
  final DateTime? alarmDateTime;
  final int? beforeMinutes;
  final String? title;
  final String? description;

  const AlarmFormPage({
    super.key,
    required this.mode,
    this.alarmId,
    this.alarmDateTime,
    this.beforeMinutes,
    this.title,
    this.description,
  });

  @override
  State<AlarmFormPage> createState() => _AlarmFormPageState();
}

class _AlarmFormPageState extends State<AlarmFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late DateTime selectedDate;
  late TimeOfDay selectedTime;
  late int selectedMinutes;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  bool get isView => widget.mode == AlarmMode.view;
  bool get isEdit => widget.mode == AlarmMode.edit;

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();

    if (widget.mode != AlarmMode.add && widget.alarmDateTime != null) {
      selectedDate = DateTime(
        widget.alarmDateTime!.year,
        widget.alarmDateTime!.month,
        widget.alarmDateTime!.day,
      );
      selectedTime = TimeOfDay.fromDateTime(widget.alarmDateTime!);
      selectedMinutes = widget.beforeMinutes ?? 0;
      titleController.text = widget.title ?? '';
      descController.text = widget.description ?? '';
    } else {
      selectedDate = DateTime.now();
      selectedTime = TimeOfDay.fromDateTime(
        DateTime.now().add(const Duration(minutes: 10)),
      );
      selectedMinutes = 0;
    }
  }

  // ---------------- DATE + TIME ----------------
  DateTime get combinedDateTime => DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

  DateTime get finalTriggerDateTime {
    DateTime trigger =
        combinedDateTime.subtract(Duration(minutes: selectedMinutes));

    if (trigger.isBefore(DateTime.now())) {
      trigger = trigger.add(const Duration(days: 1));
    }
    return trigger;
  }

  // ---------------- PICKERS ----------------
  Future<void> pickDate() async {
    if (isView) return;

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

  Future<void> pickTime() async {
    if (isView) return;

    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  // ---------------- SAVE / UPDATE ----------------
  Future<void> saveAlarm() async {
    if (!_formKey.currentState!.validate()) return;

    final int id = isEdit
        ? widget.alarmId!
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (isEdit) {
      await Alarm.stop(id);
    }

    final alarmSettings = AlarmSettings(
      id: id,
      dateTime: finalTriggerDateTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      allowAlarmOverlap: false,
      volumeSettings: VolumeSettings.fade(
        volume: 0.8,
        fadeDuration: Duration(seconds: 5),
        volumeEnforced: true,
      ),
      notificationSettings: NotificationSettings(
        title: titleController.text,
        body:
            descController.text.isEmpty ? "Alarm ringing" : descController.text,
        stopButton: "STOP",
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
        title: Text(
          widget.mode == AlarmMode.add
              ? "Add Alarm"
              : widget.mode == AlarmMode.edit
                  ? "Edit Alarm"
                  : "Alarm Details",
        ),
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
                enabled: !isView,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => !isView && (v == null || v.isEmpty)
                    ? "Title required"
                    : null,
              ),

              const SizedBox(height: 12),

              // DESCRIPTION
              TextFormField(
                controller: descController,
                enabled: !isView,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // DATE
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text("Date"),
                subtitle: Text(
                  "${selectedDate.day.toString().padLeft(2, '0')}-"
                  "${selectedDate.month.toString().padLeft(2, '0')}-"
                  "${selectedDate.year}",
                ),
                onTap: pickDate,
              ),

              // TIME
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text("Time"),
                subtitle: Text(selectedTime.format(context)),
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
                onChanged: isView
                    ? null
                    : (v) => setState(() => selectedMinutes = v ?? 0),
              ),

              const SizedBox(height: 16),

              // PREVIEW
              Text(
                "Reminder at: ${TimeOfDay.fromDateTime(finalTriggerDateTime).format(context)}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // ACTIONS
              if (!isView)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saveAlarm,
                    child: Text(isEdit ? "Update Alarm" : "Save Alarm"),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlarmFormPage(
                                mode: AlarmMode.edit,
                                alarmId: widget.alarmId,
                                alarmDateTime: widget.alarmDateTime,
                                beforeMinutes: widget.beforeMinutes,
                                title: widget.title,
                                description: widget.description,
                              ),
                            ),
                          );
                        },
                        child: const Text("Edit"),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
