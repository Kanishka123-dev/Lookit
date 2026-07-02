// reminder_model.dart
class ReminderModel {
  final int id;
  final String title;
  final DateTime eventTime;
  final int notifyBeforeMinutes;
  final String soundPath;

  ReminderModel({
    required this.id,
    required this.title,
    required this.eventTime,
    required this.notifyBeforeMinutes,
    required this.soundPath,
  });
}
