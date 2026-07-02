import 'package:makkalcalendar/views/service_provider/ServiceBookingUserHistoryScreen.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileCreateUpdateScreen.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileViewScreen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppImage.dart';
import '../../core/res/AppStyle.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../Faq.dart';
import '../Invitebonus.dart';
import '../Referrals.dart';
import '../api_services/APIServices.dart';
import '../core/APIConfig.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../core/widgets/WidgetPopup.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/WidgetText.dart';
import '../onboard/LoginScreen.dart';
import '../onboard/ProfileScreen.dart';
import '../onboard/RegisterScreen.dart';
import 'AnmekaPathipu/AnmekaPathivalarScreen.dart';
import 'MainHomeScreen.dart';
import 'family_members/MyFamilyListScreen.dart';

class PushNotificationSettingScreen extends StatefulWidget {
  PushNotificationSettingScreen({super.key});

  @override
  State<PushNotificationSettingScreen> createState() => _PushNotificationSettingScreenState();
}

class _PushNotificationSettingScreenState extends State<PushNotificationSettingScreen> {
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

    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          centerTitle: true,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
            onPressed: () {
              navigatePop(context);
            },
          )),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: appText(text:
                    "Push Notification",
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
                    activeTrackColor: AppColor.colorPrimary,
                    activeColor: AppColor.colorPrimaryDark,
                  ),
                ),
              ],
            )
          ],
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
