import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';

class AppSettingsHiveService {
  static const String boxName = 'appBox';

  static const String isOnboardingCompleted = 'isOnboardingCompleted';

  static const String isTutorialCompleted = 'isTutorialCompleted';

  static const String isLoggedIn = 'isloggedin';

  static const String autoPlay = 'Autoplay';

  static const String dataSaver = 'datasaver';

  static const String isCreator = 'isCreator';

  static const String Applanguage = 'Applanguage';

  static const String userProfiledata = 'userProfiledata';

  static Box get _box => Hive.box(boxName);

  // ================= ONBOARDING =================

  static Future<void> setOnboardingCompleted(bool value) async {
    await _box.put(isOnboardingCompleted, value);
  }

  static bool getOnboardingCompleted() {
    return _box.get(isOnboardingCompleted, defaultValue: false);
  }

  // ================= TUTORIAL =================

  static Future<void> setTutorialCompleted(bool value) async {
    await _box.put(isTutorialCompleted, value);
  }

  static bool getTutorialCompleted() {
    return _box.get(isTutorialCompleted, defaultValue: false);
  }

  // ================= LOGIN =================

  static Future<void> setLoggedIn(bool value) async {
    await _box.put(isLoggedIn, value);
    Constants.isLoggedIn = value;
  }

  static bool getLoggedIn() {
    return _box.get(isLoggedIn, defaultValue: false);
  }

  // ================= AUTOPLAY =================

  static Future<void> setAutoPlay(bool value) async {
    await _box.put(autoPlay, value);
  }

  static bool getAutoPlay() {
    return _box.get(autoPlay, defaultValue: true);
  }

  // ================= DATA SAVER =================

  static Future<void> setDataSaver(bool value) async {
    await _box.put(dataSaver, value);
  }

  static bool getDataSaver() {
    return _box.get(dataSaver, defaultValue: false);
  }

  // ================= CREATOR =================

  static Future<void> setCreator(String value) async {
    await _box.put(isCreator, value);
  }

  static bool getCreator() {
    return _box.get(isCreator, defaultValue: "");
  }

  // ================= Language =================

  static Future<void> setAppLanguage(bool value) async {
    await _box.put(Applanguage, value);
  }

  static String getAppLanguage() {
    return _box.get(Applanguage, defaultValue: "English");
  }

  // ================= CLEAR =================

  static Future<void> clearAll() async {
    await _box.clear();
  }
}
