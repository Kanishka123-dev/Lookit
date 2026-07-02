import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';

class Tutorialscreen extends StatefulWidget {
  const Tutorialscreen({Key? key}) : super(key: key);

  @override
  _TutorialscreenState createState() => _TutorialscreenState();
}

class _TutorialscreenState extends State<Tutorialscreen> {
  late Box box;

  bool onboardingDone = false;
  bool tutorialDone = false;

  @override
  void initState() {
    super.initState();
    box = Hive.box('appBox');

    onboardingDone = box.get('onboardingDone', defaultValue: false);
    tutorialDone = box.get('tutorialDone', defaultValue: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Push Notification Settings",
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
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
        child: Column(
          children: [
            /// 🔹 ONBOARDING SWITCH
            Row(
              children: [
                Expanded(
                  child: appText(
                    text: "Onboarding",
                    style: AppStyle.textStyleMedium.copyWith(fontSize: 14),
                  ),
                ),
                Switch(
                  value: onboardingDone,
                  onChanged: (value) async {
                    setState(() => onboardingDone = value);
                    await box.put('onboardingDone', value);
                  },
                  activeTrackColor: AppColor.colorBlack,
                  activeColor: AppColor.colormain,
                ),
              ],
            ),

            /// 🔹 TUTORIAL SWITCH
            Row(
              children: [
                Expanded(
                  child: appText(
                    text: "Tutorial",
                    style: AppStyle.textStyleMedium.copyWith(fontSize: 14),
                  ),
                ),
                Switch(
                  value: tutorialDone,
                  onChanged: (value) async {
                    setState(() => tutorialDone = value);
                    await box.put('tutorialDone', value);
                  },
                  activeTrackColor: AppColor.colorBlack,
                  activeColor: AppColor.colormain,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
