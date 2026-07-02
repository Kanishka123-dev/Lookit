import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/hive/alarm_model.dart';
import 'package:makkalcalendar/main.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:http/http.dart' as http;

class NotificationAPI {
  NotificationAPI._internal();

  static NotificationAPI get instance => NotificationAPI._internal();

  /// Initialize notification variables
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// INIT (call once in main)
  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    const settings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _flutterLocalNotificationsPlugin.initialize(settings);

    const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
      'alarm_channel',
      'Alarm Notifications',
      importance: Importance.max,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(alarmChannel);
  }

  /// Show notification
  showNotification(
      {required String title,
      required String body,
      Importance? notificationImportance,
      String? payload,
      required String imagePath}) async {
    Uint8List bytes =
        (await NetworkAssetBundle(Uri.parse(imagePath)).load(imagePath))
            .buffer
            .asUint8List();
    NotificationDetails noti =
        _getNotificationDetails(false, bytes, null, null);
    await _flutterLocalNotificationsPlugin.show(
      2,
      title,
      body,
      noti,
      payload: payload,
    );
  }

  /// Show notification
  showImageNotification(
      {required String title,
      required String body,
      String? payload,
      required String imagePath}) async {
    Uint8List bytes =
        (await NetworkAssetBundle(Uri.parse(imagePath)).load(imagePath))
            .buffer
            .asUint8List();
    NotificationDetails noti = _getNotificationDetails(true, bytes, null, null);
    await _flutterLocalNotificationsPlugin.show(
      2,
      title,
      body,
      noti,
      payload: payload,
    );
  }

  /// Auto-Generated notification details
  NotificationDetails _getNotificationDetails(
      bool isShowBigPicture,
      Uint8List? image,
      Importance? notificationImportance,
      Priority? priority) {
    AndroidNotificationDetails androidNoti = AndroidNotificationDetails(
      "Basic",
      "Basic Notifications",
      icon: "@drawable/ic_notifications_icon",
      largeIcon: ByteArrayAndroidBitmap(image!),
      channelShowBadge: true,
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFFE65100),
      playSound: true,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'view',
          'View',
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'dismiss',
          'Dismiss',
          cancelNotification: true,
        ),
      ],
      styleInformation: isShowBigPicture
          ? BigPictureStyleInformation(
              ByteArrayAndroidBitmap(
                image!,
              ),
            )
          : null,
    );
    DarwinNotificationDetails iosNoti = const DarwinNotificationDetails(
      presentSound: true,
    );
    return NotificationDetails(
      android: androidNoti,
      iOS: iosNoti,
    );
  }

  Future<void> scheduleAlarm({
    required int id,
    required String title,
    required DateTime alarmTime,
    required int beforeMinutes,
    String? description,
    Map<String, dynamic>? payload,
  }) async {
    final scheduledTime = alarmTime.subtract(Duration(minutes: beforeMinutes));

    /// 1️⃣ Schedule notification
    await flutterLocalNotificationsPlugin!.zonedSchedule(
      id,
      title,
      description ?? 'Reminder ⏰',
      tz.TZDateTime.from(scheduledTime, tz.local),
      _getSafeReminderDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload != null ? jsonEncode(payload) : null,
    );

    /// 2️⃣ Save to Hive
    final alarm = AlarmModel(
      id: id,
      title: title,
      description: description ?? '',
      dateTime: alarmTime,
      beforeMinutes: beforeMinutes,
      isEnabled: true,
      notificationType: 'reminder',
      functionType: 'schedule',
      functionValue: null,
    );

    final box = Hive.box<AlarmModel>('alarms');
    await box.put(id, alarm);
  }

  NotificationDetails _getSafeReminderDetails() {
    const android = AndroidNotificationDetails(
      'reminder_channel',
      'Reminders',
      channelDescription: 'Productivity reminders',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'open',
          'open',
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'snooze',
          'snooze',
          cancelNotification: true,
        ),
      ],
    );

    const ios = DarwinNotificationDetails(
      presentSound: true,
    );

    return const NotificationDetails(
      android: android,
      iOS: ios,
    );
  }

  Future<String> downloadImage(String url) async {
    final response = await http.get(Uri.parse(url));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/gradient.png');
    await file.writeAsBytes(response.bodyBytes);
    return file.path;
  }

  Future<void> showGradientNotification(Map<String, dynamic> data) async {
    final imagePath = await downloadImage(data['image']);

    final style = BigPictureStyleInformation(
      FilePathAndroidBitmap(imagePath),
      contentTitle: "<b>${data['date']} - ${data['event']}</b>",
      summaryText: data['note'],
      htmlFormatContentTitle: true,
      htmlFormatSummaryText: true,
    );

    final android = AndroidNotificationDetails(
      'calendar_channel',
      'Tamil Calendar',
      channelDescription: 'Gradient calendar notification',
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: style,
    );

    flutterLocalNotificationsPlugin!.show(
      2001,
      "நித்ரா காலண்டர்",
      "${data['date']} | ${data['event']}",
      NotificationDetails(android: android),
    );
  }

  stopAllNotification() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Show notification
  showarticleImageNotification(
      {required String title,
      required String body,
      String? payload,
      required String imagePath}) async {
    Uint8List bytes =
        (await NetworkAssetBundle(Uri.parse(imagePath)).load(imagePath))
            .buffer
            .asUint8List();
    NotificationDetails noti = _getNotificationDetails(true, bytes, null, null);
    await _flutterLocalNotificationsPlugin.show(
      2,
      title,
      body,
      noti,
      payload: payload,
    );
  }

  /// Auto-Generated notification details
  NotificationDetails _getimageNotificationDetails(
    bool isShowBigPicture,
    Uint8List? image,
    Importance? notificationImportance,
    Priority? priority,
  ) {
    AndroidNotificationDetails androidNoti = AndroidNotificationDetails(
      "Basic",
      "Basic Notifications",
      icon: "@drawable/ic_notifications_icon",

      // ✅ THIS shows image in collapsed view
      largeIcon: image != null ? ByteArrayAndroidBitmap(image) : null,

      importance: notificationImportance ?? Importance.max,
      channelShowBadge: true,
      priority: priority ?? Priority.max,

      // ✅ THIS shows image in expanded view
      styleInformation: isShowBigPicture && image != null
          ? BigPictureStyleInformation(
              ByteArrayAndroidBitmap(image),

              // ✅ IMPORTANT: avoid duplicate image
              hideExpandedLargeIcon: true,
            )
          : null,
    );

    DarwinNotificationDetails iosNoti = const DarwinNotificationDetails(
      presentSound: true,
    );

    return NotificationDetails(
      android: androidNoti,
      iOS: iosNoti,
    );
  }
}
