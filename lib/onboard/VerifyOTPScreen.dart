import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/onboard/RegisterScreen.dart';
import 'package:pinput/pinput.dart';
import 'package:vibration/vibration.dart';

import '../Core/res/AppStyle.dart';
import '../api_services/APIServices.dart';
import '../core/ui/BottomCurveClipper.dart';
import '../core/utils/Constants.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../views/MainHomeScreen.dart';
import 'ProfileScreen.dart';

class Verifyotp extends StatefulWidget {
  String mobileNumber;

  Verifyotp({super.key, required this.mobileNumber});

  @override
  State<Verifyotp> createState() => _VerifyotpState();
}

class _VerifyotpState extends State<Verifyotp> {
  final _loginFormKey = GlobalKey<FormState>();

  String name = '';
  String token = '';
  String email = '';
  String dob = '';
  String referal_code = '';
  int onboarding = 0;
  String error = "Please verify your OTP";

  final TextEditingController _ttfPin = TextEditingController();

  bool _isResendButtonEnabled = false;
  Timer? _timer;
  bool iserror = false;
  int _remainingSeconds = 120;
  late ConfettiController _centerController;

  @override
  void initState() {
    super.initState();
    Constants.isProfileCalled = false;
    _centerController =
        ConfettiController(duration: const Duration(seconds: 10));
    _startResendOtpTimer();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _startResendOtpTimer() {
    setState(() {
      _isResendButtonEnabled = false;
      _remainingSeconds = 120;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _isResendButtonEnabled = true;
          _timer?.cancel();
        }
      });
    });
  }

  _verifyotp({required BuildContext buildContext}) async {
    showProgress(buildContext);
    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = "";
    String strMobileNumber = widget.mobileNumber;
    String strOTP = _ttfPin.text;

    APIServices()
        .postMobileLogin(
            strMobileNumber, strOTP, strDeviceId, strFCMToken, strDeviceInfo)
        .then((value) {
      if (value.code == 200) {
        postUpdateDeviceInfo(buildContext: context);
      } else {
        hideProgress(buildContext);
        Vibration.vibrate();
        setState(() {
          iserror = true;
        });
        failedSnackBar(
          context: buildContext,
          strMessage: value.message,
        );
      }
    });
  }

  postUpdateDeviceInfo({required BuildContext buildContext}) async {
    showProgress(context);
    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = "";

    APIServices()
        .postUpdateDeviceInfo(strDeviceId, strFCMToken, strDeviceInfo)
        .then((value) {
      if (value.code == 200) {
        PreferenceManager.setPrefString(
            PreferenceManager.PREF_FCM_TOKEN, Constants.fcmToken);
      }
      apiAccessUserInfo(buildContext);
    });
  }

  apiAccessUserInfo(BuildContext context) {
    APIServices().getAccessUserInfo().then((value) async {
      hideProgress(context);
      if (value.code == 200) {
        Constants.userInfo = value.data[0];
        PreferenceManager.updateUserInfo(
          formatResponseData(Constants.userInfo.id.toString()),
          formatResponseData(Constants.userInfo.name.toString()),
          formatResponseData(Constants.userInfo.mobile.toString()),
          formatResponseData(Constants.userInfo.email.toString()),
          formatResponseData(Constants.userInfo.dob.toString()),
          formatResponseData(Constants.userInfo.referalCode.toString()),
          formatResponseData(Constants.userInfo.couponExist.toString()),
          formatResponseData(Constants.userInfo.userRights.toString()),
          formatResponseData(Constants.userInfo.contentRequest.toString()),
          formatResponseData(Constants.userInfo.userRole.toString()),
          formatResponseData(Constants.userInfo.profileImage.toString()),
          formatResponseData(Constants.userInfo.gender.toString()),
          formatResponseData(Constants.userInfo.marriagestatus.toString()),
          formatResponseData(Constants.userInfo.district.toString()),
          formatResponseData(Constants.userInfo.city.toString()),
          formatResponseData(Constants.userInfo.rasi.toString()),
          formatResponseData(
            Constants.userInfo.natchathiram.toString(),
          ),
          formatResponseData(
            Constants.userInfo.isCreater.toString(),
          ),
        );

        PreferenceManager.getUserInfo();

        if (Constants.userInfo.userRole == "1" ||
            Constants.userInfo.userRole == "2" ||
            Constants.userInfo.userRole == "3") {
          String last10Digits = Constants.userInfo.mobile.length >= 10
              ? Constants.userInfo.mobile
                  .substring(Constants.userInfo.mobile.length - 10)
              : Constants.userInfo.mobile;

          await FirebaseMessaging.instance.subscribeToTopic(last10Digits);
        }

        navigatePushAndRemoveUntil(context, MainHomeScreen());

        // if (Constants.userInfo.onBoarding == "0" ||
        //     Constants.userInfo.onBoarding == "") {
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(builder: (context) => const RegisterScreen()),
        //   );
        // } else if (Constants.userInfo.name == ""){
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(builder: (context) => const ProfileScreen()),
        //   );
        // } else {
        //   navigatePushAndRemoveUntil(context, MainHomeScreen());
        // }
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  void showpopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConfettiWidget(
                  confettiController: _centerController,
                  blastDirection: pi / 2,
                  maxBlastForce: 5,
                  minBlastForce: 1,
                  emissionFrequency: 0.05,
                  numberOfParticles: 10,
                  shouldLoop: true,
                  gravity: 0,
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                      color: AppColor.colorWhite,
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/app_icon.png',
                        height: 70,
                      ),
                      Text(
                        'எங்களுடன் பதிவு செய்ததற்கு நன்றி',
                        style: TextStyle(fontSize: 15),
                      ),
                      SizedBox(height: 30),
                      Image.asset(
                        'assets/images/png/thumbs_up.png',
                        height: 30,
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    Future.delayed(Duration(seconds: 5), () {
      Navigator.of(context).pop(); // Close the dialog
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainHomeScreen()),
      );
    });
  }

  _resendOtp(BuildContext buildContext) async {
    showProgress(context);
    String strName = "";
    String strReferral = "";
    final mobilenumber = widget.mobileNumber;
    final strDeviceId = await getDeviceId();
    APIServices()
        .postSendOTP(mobilenumber, strName, strReferral, strDeviceId)
        .then((value) {
      hideProgress(context);
      if (value.code == 200) {
        _startResendOtpTimer();
        successSnackBar(context: context, strMessage: "OTP Sent Successfully");
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: value.message!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    BuildContext buildContext = context;
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 230,
            child: Stack(
              children: [
                ClipPath(
                  clipper: BottomCurveClipper(),
                  child: Container(
                    height: 200,
                    color: AppColor.colorPrimary,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: CircleAvatar(
                        radius: 55,
                        backgroundColor: AppColor.colorWhite,
                        child: Image.asset(AppImage.login, height: 75)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
              child: SingleChildScrollView(
            child: Container(
              margin: EdgeInsets.all(16),
              child: Form(
                key: _loginFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Please enter the OTP sent to your number',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        Pinput(
                          controller: _ttfPin,
                          length: 4,
                          focusedPinTheme: PinTheme(
                              height: 60,
                              width: 60,
                              textStyle: AppStyle.txtTitle.copyWith(
                                  fontSize: 25, color: AppColor.colorBlack),
                              decoration: BoxDecoration(
                                  color: AppColor.colorGrayLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: AppColor.colorBlack))),
                          defaultPinTheme: PinTheme(
                              height: 55,
                              width: 55,
                              textStyle: AppStyle.txtTitle.copyWith(
                                  fontSize: 25, color: AppColor.colorBlack),
                              decoration: BoxDecoration(
                                  color: AppColor.colorGrayLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.transparent))),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Text(
                              "Didn't receive an OTP?",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            // const SizedBox(height: 5),
                            TextButton(
                              onPressed: () {
                                _resendOtp(buildContext);
                              },
                              child: Text(
                                _isResendButtonEnabled
                                    ? 'Resend OTP'
                                    : 'Resend OTP in ${_remainingSeconds ~/ 60}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _isResendButtonEnabled
                                      ? Colors.black
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25),
                        Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: primaryButton(
                              context: context,
                              strButtonName: 'சமர்ப்பிக்கவும்',
                              callback: () {
                                if (_ttfPin.text.length < 4) {
                                  toast("Please enter the otp");
                                } else {
                                  _verifyotp(buildContext: buildContext);
                                }
                              },
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }
}
