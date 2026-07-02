import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/app_notification.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';

class HiveInitService {
  static Future<void> init() async {
    await Hive.initFlutter();

    _registerAdapters();

    await Future.wait([
      Hive.openBox(HiveBoxes.appBox),
      Hive.openBox<UserProfileModel>(HiveBoxes.userBox),
      // Hive.openBox<FollowedChannel>(HiveBoxes.followBox),
      Hive.openBox(HiveBoxes.articleReaction),
      Hive.openBox(HiveBoxes.updateReaction),
      Hive.openBox(HiveBoxes.updateViews),
      Hive.openBox(HiveBoxes.updatehistory),
      Hive.openBox(HiveBoxes.votepollbox),
      Hive.openBox(HiveBoxes.savedArticles)
    ]);

    _openLazyBoxes();
  }

  static void _registerAdapters() {
    // if (!Hive.isAdapterRegistered(FollowedChannelAdapter().typeId)) {
    //   Hive.registerAdapter(FollowedChannelAdapter());
    // }

    if (!Hive.isAdapterRegistered(AppNotificationAdapter().typeId)) {
      Hive.registerAdapter(AppNotificationAdapter());
    }

    if (!Hive.isAdapterRegistered(UserProfileModelAdapter().typeId)) {
      Hive.registerAdapter(UserProfileModelAdapter());
    }
  }

  static Future<void> _openLazyBoxes() async {
    Future.microtask(() async {
      // if (!Hive.isBoxOpen(HiveBoxes.followBox)) {
      //   await Hive.openBox<FollowedChannel>(HiveBoxes.followBox);
      // }

      if (!Hive.isBoxOpen(HiveBoxes.notifications)) {
        await Hive.openBox<AppNotification>(HiveBoxes.notifications);
      }
    });
  }
}
