import 'package:hive/hive.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';

class UserHiveService {
  static Box<UserProfileModel> get _box =>
      Hive.box<UserProfileModel>(HiveBoxes.userBox);

  static Future<void> saveUser(UserProfileModel user) async {
    await _box.put(HiveBoxes.userProfileKey, user);
  }

  static UserProfileModel? getUser() {
    return _box.get(HiveBoxes.userProfileKey);
  }

  static Future<void> clearUser() async {
    await _box.delete(HiveBoxes.userProfileKey);
  }

  static bool get hasUser {
    return _box.containsKey(HiveBoxes.userProfileKey);
  }
}