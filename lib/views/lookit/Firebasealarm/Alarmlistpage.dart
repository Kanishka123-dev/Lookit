import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/hive/alarm_model.dart';
import 'package:makkalcalendar/views/lookit/Firebasealarm/ScheduleAlarmPage.dart';

class AlarmListdetails extends StatelessWidget {
  const AlarmListdetails({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<AlarmModel>('alarms');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScheduleAlarmPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<AlarmModel> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No reminders yet'));
          }

          final alarms = box.values.toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

          return ListView.builder(
            itemCount: alarms.length,
            itemBuilder: (_, i) {
              final alarm = alarms[i];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    alarm.isEnabled ? Icons.schedule : Icons.check_circle,
                    color: alarm.isEnabled ? Colors.orange : Colors.green,
                  ),
                  title: Text(alarm.title),
                  subtitle: Text(
                    alarm.dateTime.toString(),
                  ),
                  trailing: Switch(
                    value: alarm.isEnabled,
                    onChanged: (val) {
                      alarm.isEnabled = val;
                      alarm.save();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
