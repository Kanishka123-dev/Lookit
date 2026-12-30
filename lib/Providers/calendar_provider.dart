// lib/providers/calendar_provider.dart

import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../core/utils/Support.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/models/ModelCalendar.dart';

enum CalendarState { idle, loading, loaded, error }

class CalendarProvider extends ChangeNotifier {
  CalendarState _state = CalendarState.idle;
  String _error = '';

  CalendarState get state => _state;
  String get error => _error;
  bool get isLoaded => _state == CalendarState.loaded;

  // ─── Public entry point ───────────────────────────────────────────────────

  Future<void> load() async {
    if (_state == CalendarState.loading) return; // prevent double-call
    _setState(CalendarState.loading);

    try {
      await format2025Menu1();
      await _readAppPrefs();
      await _parseCalendarJson();
      await _subscribeToTopics();
      _setState(CalendarState.loaded);
    } catch (e, st) {
      debugPrint('CalendarProvider error: $e\n$st');
      _error = e.toString();
      _setState(CalendarState.error);
    }
  }

  // ─── Prefs ────────────────────────────────────────────────────────────────

  Future<void> _readAppPrefs() async {
    final box = Hive.box('appBox');
    Constants.Applanguage = box.get('Applanguage', defaultValue: 'English');
  }

  Future<void> _parseCalendarJson() async {
    // Load both calendar JSON files
    final calendarFiles = [
      'assets/json/month2025.json',
      'assets/json/month2027.json',
    ];

    Constants.calendarData.clear();

    for (final filePath in calendarFiles) {
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);

      final ModelCalendar data = ModelCalendar.fromJson(jsonData);

      for (final month in data.calendar) {
        month.days = _buildMonthGrid(month.days);
        Constants.calendarData.add(month);
      }
    }
  }

  // ─── Grid builder ─────────────────────────────────────────────────────────

  List<DayElement> _buildMonthGrid(List<DayElement> rawDays) {
    final grid = <DayElement>[..._headerRow()];

    // Leading empty cells until the first day's weekday
    var started = false;
    for (final date in rawDays) {
      if (!started) {
        for (final name in Constants.daysName) {
          if (name == date.day) {
            started = true;
            break;
          }
          grid.add(_emptyDay());
        }
      }
      grid.add(date);
    }

    // Trailing empty cells to complete the last week row
    final lastDayIndex = Constants.daysName.indexOf(grid.last.day);
    var nextDate = 1;
    for (var i = lastDayIndex; i < 6; i++) {
      grid.add(_emptyDay(label: (nextDate++).toString()));
    }

    return grid;
  }

  List<DayElement> _headerRow() {
    const enDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const tmDays = ['ஞா', 'தி', 'செ', 'பு', 'வி', 'வெ', 'ச'];

    return List.generate(
      enDays.length,
      (i) => DayElement(
        date: enDays[i],
        tamilDate: tmDays[i],
        tamilMonth: '',
        day: '',
        tamilDay: '',
        type: 'header',
        specialDay: [],
        govtholiday: '',
        Emptyday: '',
      ),
    );
  }

  DayElement _emptyDay({String label = ''}) => DayElement(
    date: label,
    tamilDate: '',
    tamilMonth: '',
    day: '',
    tamilDay: '',
    type: 'empty',
    specialDay: [],
    govtholiday: '',
    Emptyday: '',
  );

  // ─── FCM topics ───────────────────────────────────────────────────────────

  Future<void> _subscribeToTopics() async {
    await FirebaseMessaging.instance.subscribeToTopic('MakkalCalendar');
    await FirebaseMessaging.instance.subscribeToTopic('MPeoplesNEWS');
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  void _setState(CalendarState s) {
    _state = s;
    notifyListeners();
  }
}
