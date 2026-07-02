import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:makkalcalendar/Providers/RewardProvider.dart';

class TimeTrackerProvider with ChangeNotifier {
  DateTime? _startTime;
  int _totalSeconds = 0;

  TimeTrackerProvider() {
    _loadSavedTime();
  }

  Future<void> _loadSavedTime() async {
    final prefs = await SharedPreferences.getInstance();
    _totalSeconds = prefs.getInt('total_seconds') ?? 0;

    notifyListeners();
  }

  Future<void> _saveTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_seconds', _totalSeconds);
  }

  void startTimer() {
    _startTime = DateTime.now();
  }

  void stopTimer() {
    if (_startTime != null) {
      final seconds = DateTime.now().difference(_startTime!).inSeconds;
      _totalSeconds += seconds;
      _startTime = null;
      _saveTime(); // ✅ save to storage
      notifyListeners();
    }
  }

  int get totalSeconds => _totalSeconds;
  int get minutes => _totalSeconds ~/ 60;
  int get seconds => _totalSeconds % 60;

  bool get isEligible => _totalSeconds >= 600;

  void claimTaskReward(RewardProvider rewardProvider) {
    if (isEligible) {
      rewardProvider.addCoins(10);

      // _totalSeconds = 0;
      _totalSeconds = (_totalSeconds - 600).clamp(0, _totalSeconds);
      _saveTime(); // ✅ reset storage
      notifyListeners();
    }
  }

  void resetAll() {
    _totalSeconds = (_totalSeconds - 300).clamp(0, _totalSeconds);
    _saveTime(); // ✅ persist the new time
    notifyListeners(); // ✅ notify any listeners for UI update
  }
}
