import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

@HiveType(typeId: 6)
class AlarmModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  DateTime dateTime;

  @HiveField(2)
  bool isEnabled;

  @HiveField(3)
  int beforeMinutes; // ⏳ notify before minutes

  @HiveField(4)
  String title; // 🔔 notification title

  @HiveField(5)
  String description; // 📝 notification description

  @HiveField(6)
  String notificationType; 
  // ex: "alarm" | "event" | "reminder"

  @HiveField(7)
  String functionType;
  // ex: "open_page" | "api_call" | "none"

  @HiveField(8)
  String? functionValue;
  // ex: page route / api url / id

  AlarmModel({
    required this.id,
    required this.dateTime,
    this.isEnabled = true,
    this.beforeMinutes = 0,
    required this.title,
    required this.description,
    required this.notificationType,
    required this.functionType,
    this.functionValue,
  });
}
