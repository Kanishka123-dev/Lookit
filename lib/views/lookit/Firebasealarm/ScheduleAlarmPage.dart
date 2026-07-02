import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/utils/NotificationUtils.dart';

class ScheduleAlarmPage extends StatefulWidget {
  const ScheduleAlarmPage({super.key});

  @override
  State<ScheduleAlarmPage> createState() => _ScheduleAlarmPageState();
}

class _ScheduleAlarmPageState extends State<ScheduleAlarmPage> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  DateTime selectedDateTime = DateTime.now().add(const Duration(minutes: 5));
  int beforeMinutes = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Reminder')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),

            /// Date Time picker
            ListTile(
              title: const Text('Reminder Time'),
              subtitle: Text(selectedDateTime.toString()),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                  initialDate: selectedDateTime,
                );
                if (date == null) return;

                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                );
                if (time == null) return;

                setState(() {
                  selectedDateTime = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                });
              },
            ),

            const SizedBox(height: 8),

            /// Before minutes
            DropdownButtonFormField<int>(
              value: beforeMinutes,
              decoration: const InputDecoration(labelText: 'Notify before'),
              items: const [
                DropdownMenuItem(value: 0, child: Text('At time')),
                DropdownMenuItem(value: 5, child: Text('5 minutes before')),
                DropdownMenuItem(value: 10, child: Text('10 minutes before')),
                DropdownMenuItem(value: 30, child: Text('30 minutes before')),
              ],
              onChanged: (v) => setState(() => beforeMinutes = v!),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: () async {
                final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
                final payloadData = {
                  'title': titleCtrl.text,
                  'message': descCtrl.text,
                  'notification_type': "",
                  'notification_type_id': id,
                  'image': "" ?? '',
                  'content': "",
                };

                await NotificationAPI.instance.scheduleAlarm(
                    id: id,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    alarmTime: selectedDateTime,
                    beforeMinutes: beforeMinutes,
                    payload: payloadData);

                Navigator.pop(context);
              },
              child: const Text('Save Reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
