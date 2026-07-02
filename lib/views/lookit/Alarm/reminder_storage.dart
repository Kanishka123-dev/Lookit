import 'package:hive/hive.dart';
import 'package:makkalcalendar/hive/alarm_model.dart';

class ReminderStorage {
  static const boxName = 'alarms';

  static Box<AlarmModel> _box() {
    return Hive.box<AlarmModel>(boxName);
  }

  /// SAVE (Hive auto key)
  static Future<int> save(AlarmModel alarm) async {
    final box = _box();
    return await box.add(alarm); // ✅ SAFE
  }

  /// GET ALL
  static List<AlarmModel> getAll() {
    final box = _box();
    return box.values.toList();
  }

  /// DELETE (cancel notification before calling this)
  static Future<void> deleteByKey(int hiveKey) async {
    final box = _box();
    await box.delete(hiveKey);
  }

  /// UPDATE
  static Future<void> update(AlarmModel alarm) async {
    await alarm.save();
  }
}
