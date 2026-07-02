import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
// import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
// import 'package:makkalcalendar/views/service_provider/ServiceBookingUserHistoryScreen.dart';
// import 'package:makkalcalendar/views/service_provider/ServiceProfileCreateUpdateScreen.dart';
// import 'package:makkalcalendar/views/service_provider/ServiceProfileViewScreen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';

class NotificationSetting extends StatefulWidget {
  NotificationSetting({super.key});

  @override
  State<NotificationSetting> createState() => _NotificationSettingState();
}

class _NotificationSettingState extends State<NotificationSetting> {
  bool isLoading = false;
  bool isPushEnabled = true;
  bool isKatturaiOpen = false;
  bool isThokupuOpen = false;

  @override
  void initState() {
    PreferenceManager.isLoggedIn().then((value) async {
      setState(() {
        Constants.isLoggedIn = value;
      });
    });
    PreferenceManager.isNotificationEnabled().then((value) async {
      setState(() {
        isPushEnabled = value;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            "Push notification Settings",
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 16, color: AppColor.colorBlack),
          ),
          leading: IconButton(
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            ),
            onPressed: () {
              Navigator.pop(context);
              // Your cancel action
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                      child: appText(
                    text: "Push Notification",
                    style: AppStyle.textStyleMedium
                        .copyWith(fontSize: 14, color: AppColor.colorTextDark),
                  )),
                  Transform.scale(
                    scale: 0.8,
                    // Adjust the scale factor to resize the switch
                    child: Switch(
                      value: isPushEnabled,
                      onChanged: (value) {
                        setState(() {
                          updatePushNotification(value);
                          isPushEnabled = value;
                        });
                      },
                      activeTrackColor: AppColor.colorBlack,
                      activeColor: AppColor.colormain,
                    ),
                  ),
                ],
              ),

              // Row(
              //   children: [
              //     Expanded(
              //         child: appText(
              //       text: "Onboarding",
              //       style: AppStyle.textStyleMedium
              //           .copyWith(fontSize: 14, color: AppColor.colorTextDark),
              //     )),
              //     Transform.scale(
              //       scale: 0.8,
              //       // Adjust the scale factor to resize the switch
              //       child: Switch(
              //         value: Constants.isonboarding,
              //         onChanged: (value) {
              //           setState(() {
              //             Constants.isonboarding =
              //                 value; // set directly from switch
              //             PreferenceManager.setPrefboolean(
              //               PreferenceManager.PREF_ONBOARD,
              //               Constants.isonboarding,
              //             );
              //           });

              //           print("Onboarding: ${Constants.isonboarding}");

              //           // print
              //         },
              //         activeTrackColor: AppColor.colorwhite,
              //         activeColor: AppColor.colorPrimary,
              //       ),
              //     ),
              //   ],
              // ),
              // Row(
              //   children: [
              //     Expanded(
              //         child: appText(
              //       text: "Onboarding",
              //       style: AppStyle.textStyleMedium
              //           .copyWith(fontSize: 14, color: AppColor.colorTextDark),
              //     )),
              //     Transform.scale(
              //       scale: 0.8,
              //       // Adjust the scale factor to resize the switch
              //       child: Switch(
              //         value: Constants.isswiping,
              //         onChanged: (value) {
              //           setState(() {
              //             Constants.isswiping =
              //                 value; // set directly from switch
              //             PreferenceManager.setPrefboolean(
              //               PreferenceManager.PREF_ONBOARD,
              //               Constants.isswiping,
              //             );
              //           });

              //           print("Onboarding: ${Constants.isswiping}");

              //           // print
              //         },
              //         activeTrackColor: AppColor.colorwhite,
              //         activeColor: AppColor.colorPrimary,
              //       ),
              //     ),
              //   ],
              // )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> updatePushNotification(bool value) async {
    if (value) {
      await PreferenceManager.setPrefString(
          PreferenceManager.PREF_PUSH_NOTIFICATION, "1");
      await FirebaseMessaging.instance.subscribeToTopic("MakkalCalendar");
      await FirebaseMessaging.instance.subscribeToTopic("MPeoplesNEWS");
    } else {
      await PreferenceManager.setPrefString(
          PreferenceManager.PREF_PUSH_NOTIFICATION, "0");
      await FirebaseMessaging.instance.unsubscribeFromTopic("MakkalCalendar");
      await FirebaseMessaging.instance.unsubscribeFromTopic("MPeoplesNEWS");
    }
  }
}
