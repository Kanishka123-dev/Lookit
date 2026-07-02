import 'dart:async';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/models/game/wordhunt.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RewardProvider with ChangeNotifier {
  int _coins = 0;
  int currentDay = 1;
  DateTime? lastClaimed;
  bool popupShownToday = false; // 👈 track popup status
  Timer? _timer;

  int get coins => _coins;

  RewardProvider() {
    _loadSavedcoins();
    // _loadPopupStatus();
    _startTimer();
  }

  final List<DailyReward> rewards = [
    DailyReward(day: 1, type: "coins", amount: 10),
    DailyReward(day: 2, type: "coins", amount: 15),
    DailyReward(day: 3, type: "coins", amount: 20),
    DailyReward(day: 4, type: "coins", amount: 25),
    DailyReward(day: 5, type: "coins", amount: 30),
    DailyReward(day: 6, type: "coins", amount: 35),
    DailyReward(day: 7, type: "coins", amount: 40),
  ];

  /// ---------------- STORAGE ----------------
  Future<void> _loadSavedcoins() async {
    final prefs = await SharedPreferences.getInstance();
    _coins = prefs.getInt('coins') ?? 0;
    currentDay = prefs.getInt("currentDay") ?? 1;
    final lastDate = prefs.getString("lastClaimed");
    if (lastDate != null) lastClaimed = DateTime.parse(lastDate);

    // check if already shown today
    final shownDate = prefs.getString("hasShownToday");
    if (shownDate != null) {
      popupShownToday = DateTime.parse(shownDate).day == DateTime.now().day;
    }

    notifyListeners();
  }

  Future<void> _savecoins() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coins', _coins);
    await prefs.setInt("currentDay", currentDay);
    if (lastClaimed != null) {
      await prefs.setString("lastClaimed", lastClaimed!.toIso8601String());
    }

    if (popupShownToday) {
      await prefs.setString("hasShownToday", DateTime.now().toIso8601String());
    }
  }

  void markShownToday() {
    popupShownToday = true;
    _savecoins();
    notifyListeners();
  }

  /// ---------------- REWARD LOGIC ----------------
  Duration get timeUntilNextClaim {
    if (lastClaimed == null) return Duration.zero;

    final now = DateTime.now();
    final diff = now.difference(lastClaimed!);
    if (diff.inHours >= 24) return Duration.zero;
    return Duration(hours: 24) - diff;
  }

  bool get isEligible {
    if (lastClaimed == null) return true;
    final now = DateTime.now();
    return now.difference(lastClaimed!).inHours >= 24;
  }

  void addCoins(int amount) {
    _coins += amount;
    _savecoins();
    notifyListeners();
  }

  void claimReward() {
    if (!isEligible) return;

    final reward = rewards[currentDay - 1];
    if (reward.type == "coins") {
      _coins += reward.amount;
    }

    lastClaimed = DateTime.now();

    if (currentDay >= rewards.length) {
      currentDay = 1; // reset cycle
    } else {
      currentDay++;
    }

    _savecoins();
    notifyListeners();
  }

  /// ---------------- TIMER FOR LIVE COUNTDOWN ----------------
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
