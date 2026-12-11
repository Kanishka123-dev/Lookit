import 'dart:convert';
import 'dart:io';
import 'package:makkalcalendar/NewSplashscreen.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Channelprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/PremiumProvider.dart';
import 'package:makkalcalendar/Providers/calendar_provider.dart';
import 'package:makkalcalendar/Providers/Collegeprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Hiveservices.dart';
import 'package:makkalcalendar/hive/alarm_model.dart';
import 'package:makkalcalendar/hive/app_notification.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:makkalcalendar/SplashScreen.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:alarm/alarm.dart';
import 'package:makkalcalendar/views/lookit/Alarm/app_lifecycle_service.dart';
import 'package:makkalcalendar/views/lookit/Alarm/ringing_page.dart';
import 'package:makkalcalendar/views/lookit/Firebasealarm/Ringpage.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:provider/provider.dart';
import 'Providers/BaseProvider.dart';
import 'core/res/AppColor.dart';
import 'core/utils/Constants.dart';
import 'core/utils/NotificationUtils.dart';
import 'core/widgets/WidgetSupport.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

AndroidNotificationChannel? channel;
BuildContext? buildContext;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
late FirebaseMessaging messaging;

// Future<void> notificationTapBackground(
//     NotificationResponse notificationResponse) async {
//   if (notificationResponse.actionId == 'view_action') {
//     Map<String, dynamic> notificationData =
//         jsonDecode(notificationResponse.payload.toString());
//     Constants.notificationType = notificationData["notification_type"];
//     Constants.notificationId = notificationData["notification_type_id"];
//     Constants.notificationImage = notificationData["image"];
//     Constants.notificationContent = notificationData["content"];
//   }

//   if (notificationResponse.actionId == 'dismiss_action') {}
// }

Future<void> notificationTapBackground(
  NotificationResponse notificationResponse,
) async {
  if (notificationResponse.payload == null) return;

  final Map<String, dynamic> notificationData = jsonDecode(
    notificationResponse.payload!,
  );

  Constants.notificationType = notificationData["notification_type"];

  Constants.notificationId = notificationData["notification_type_id"];

  Constants.notificationImage = notificationData["image"];

  Constants.notificationContent = notificationData["content"];

  print("Notification Clicked");

  Get.offAll(() => const NewSplashscreen());
}

initializePushNotification() async {
  messaging = FirebaseMessaging.instance;

  await messaging.requestPermission();

  Constants.fcmToken = (await messaging.getToken())!;

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    Constants.notificationType = message.data["notification_type"];
    Constants.notificationId = message.data["notification_type_id"];
    Constants.notificationImage = message.data["image"];
    Constants.notificationContent = message.data["content"];
    print(" test3 ${Constants.notificationType}");
    print(Constants.notificationType);

    if (message.data["image"] == "no-image") {
      await NotificationAPI.instance.showNotification(
        title: message.notification?.title ?? 'New Notifications',
        body: message.notification?.body ?? 'Check the app',
        imagePath: "https://media.mpdatahub.com/happythoughts/lookit.jpeg",
        payload: jsonEncode(message.data),
      );
    } else {
      await NotificationAPI.instance.showImageNotification(
        title: message.notification?.title ?? 'New Notifications',
        body: message.notification?.body ?? 'Check the app',
        payload: jsonEncode(message.data),
        imagePath: message.data["image"],
      );
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
    Constants.notificationType = message.data["notification_type"];
    Constants.notificationId = message.data["notification_type_id"];
    Constants.notificationImage = message.data["image"];
    Constants.notificationContent = message.data["content"];

    print(Constants.notificationType);
    print(Constants.notificationId);
    print(Constants.notificationContent);
    Get.offAll(() => const NewSplashscreen());
  });

  messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  messaging.getInitialMessage().then((RemoteMessage? message) async {
    if (message != null) {
      Constants.notificationType = message.data["notification_type"];
      Constants.notificationId = message.data["notification_type_id"];
      Constants.notificationImage = message.data["image"];
      Constants.notificationContent = message.data["content"];
    }
  });

  channel = const AndroidNotificationChannel(
    'makkal-calendar', // id
    'makkal-calendar', // title
    importance: Importance.high,
    enableLights: true,
    enableVibration: true,
    showBadge: true,
    playSound: true,
  );

  const android = AndroidInitializationSettings('@mipmap/ic_notification');
  const iOS = DarwinInitializationSettings();
  const initSettings = InitializationSettings(android: android, iOS: iOS);

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin!.initialize(
    settings: initSettings,
    onDidReceiveNotificationResponse: notificationTapBackground,
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  final NotificationAppLaunchDetails? details =
      await flutterLocalNotificationsPlugin!.getNotificationAppLaunchDetails();

  if (details?.didNotificationLaunchApp ?? false) {
    notificationTapBackground(details!.notificationResponse!);
  }

  await messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // WidgetsBinding.instance.addObserver(AppLifecycleObserver());
  // await MobileAds.instance.initialize();
  // await MobileAds.instance.updateRequestConfiguration(
  //   RequestConfiguration(testDeviceIds: ['E868F2FAFF90CAF85C4278442B929496']),
  // );
  await NotificationAPI.instance.init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await Hive.initFlutter();
  await HiveInitService.init();
  await FollowHiveService.init();

  // Hive.registerAdapter(ResPostHiveAdapter());

  // Hive.registerAdapter(AppNotificationAdapter());
  // Hive.registerAdapter(UserProfileModelAdapter());
  // await Hive.openBox<UserProfileModel>('userBox');
  // await Hive.openBox<ResPostHive>('saved_articles');
  // await Hive.openBox<AppNotification>('notifications');
  // await Hive.openBox('articlereaction');
  // await Hive.openBox('followBox');
  // await Hive.openBox('updatereaction');
  // await Hive.openBox('updateviews');
  // await Hive.openBox('appBox');

  if (Platform.isAndroid) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCGb7jt6Rt9BKvhi_wTx_Of4zMwJRPEkOg",
        appId: "1:418591956683:android:992e6800ef1eba9919c54e",
        messagingSenderId: "418591956683",
        projectId: "makkal-calendar",
      ),
    );
  } else if (Platform.isIOS) {
    await Firebase.initializeApp();
  }
  try {
    await initializePushNotification();
    print("initialize completd");
  } catch (e) {
    e.printError();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => FollowStore()),
        ChangeNotifierProvider(create: (_) => Channelstore()),
        ChangeNotifierProvider(create: (_) => fetchAuthprovider()),
        // ChangeNotifierProvider(create: (_) => PremiumProvider()),
        ChangeNotifierProvider(create: (_) => Collegeprovider()),
        ChangeNotifierProvider<PremiumProvider>(
          lazy: false,
          create: (_) {
            debugPrint('🔥 PREMIUM PROVIDER CREATED SUCCESSFULLY');
            return PremiumProvider();
          },
        ),
        ChangeNotifierProvider(
          create: (context) => BaseProvider(context, "", ""),
        ),
      ],
      child: ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (_, isDark, __) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Lookit',
            color: AppColor.colorPrimary,
            localizationsDelegates: const [
              FlutterQuillLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en', ''), Locale('ta', '')],
            theme: ThemeData(
              primaryColor: AppColor.colorPrimary,
              checkboxTheme: CheckboxThemeData(
                visualDensity: zeroVisualDensity(),
                fillColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return AppColor.colorPrimary;
                  }
                  return AppColor.colorWhite;
                }),
                checkColor: MaterialStateProperty.resolveWith((states) {
                  return AppColor.colorWhite;
                }),
              ),
              radioTheme: RadioThemeData(
                fillColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return AppColor.colorPrimary;
                  }
                  return AppColor.colorGray;
                }),
                visualDensity: zeroVisualDensity(),
              ),
              useMaterial3: true,
            ),
            home: const NewSplashscreen(),
          );
        },
      ),
    ),
  );
  // child: GetMaterialApp(
  //   debugShowCheckedModeBanner: false,
  //   debugShowMaterialGrid: false,
  //   title: 'Lookit',
  //   color: AppColor.colorPrimary,
  //   supportedLocales: [
  //     Locale('en', ''),
  //     Locale('ta', ''),
  //   ],
  //   builder: (context, child) {
  //     return MediaQuery(
  //       data: MediaQuery.of(context).copyWith(
  //           // textScaler: TextScaler.noScaling,/
  //           devicePixelRatio: 1.0,
  //           textScaleFactor: 1.0
  //           // 🔒 Disable system font scaling
  //           ),
  //       child: child!,
  //     );
  //   },
  //   theme: ThemeData(
  //     primaryColor: AppColor.colorPrimary,
  //     checkboxTheme: CheckboxThemeData(
  //         visualDensity: zeroVisualDensity(),
  //         fillColor: MaterialStateProperty.resolveWith((states) {
  //           if (states.contains(MaterialState.selected)) {
  //             return AppColor.colorPrimary;
  //           }
  //           return AppColor.colorWhite;
  //         }),
  //         checkColor: MaterialStateProperty.resolveWith((states) {
  //           return AppColor.colorWhite;
  //         })),
  //     radioTheme: RadioThemeData(
  //       fillColor: MaterialStateProperty.resolveWith((states) {
  //         if (states.contains(MaterialState.selected)) {
  //           return AppColor.colorPrimary;
  //         }
  //         return AppColor.colorGray;
  //       }),
  //       visualDensity: zeroVisualDensity(),
  //     ),
  //     useMaterial3: true,
  //   ),
  //   // navigatorKey: navigatorKey,
  //   // navigatorObservers: [
  //   //   AlarmNavigationObserver(),
  //   // ],
  //   home: const SplashScreen(),
  // ),
  // )));
}

// class AlarmNavigationObserver extends NavigatorObserver {
//   AlarmNavigationObserver() {
//     Alarm.ringStream.stream.listen((alarmSettings) async {
//       // ⏱ Auto stop after 1 minute
//       Future.delayed(const Duration(minutes: 1), () async {
//         if (await Alarm.isRinging(alarmSettings.id)) {
//           await Alarm.stop(alarmSettings.id);
//         }
//       });

//       // 🔐 VERY IMPORTANT CHECK
//       if (!AppLifecycle.isForeground) {
//         debugPrint(
//           "🔒 Alarm ringing in background/lock screen – UI blocked",
//         );
//         return; // ❌ STOP HERE
//       }

//       // 📱 Only foreground
//       navigatorKey.currentState?.push(
//         MaterialPageRoute(
//           builder: (_) => RingingPage(alarmSettings: alarmSettings),
//         ),
//       );
//     });
//   }

//   void _autoStopAlarm(int alarmId) {
//     Future.delayed(const Duration(minutes: 1), () async {
//       if (await Alarm.isRinging(alarmId)) {
//         await Alarm.stop(alarmId);
//         debugPrint("⏱️ Alarm auto-stopped after 1 minute");
//       }
//     });
//   }
// }
