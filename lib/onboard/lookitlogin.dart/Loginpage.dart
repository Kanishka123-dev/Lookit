import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/BottomCurveClipper.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetButton.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/onboard/ProfileScreen.dart';
import 'package:makkalcalendar/onboard/RegisterScreen.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:vibration/vibration.dart';

class LoginLookit extends StatefulWidget {
  const LoginLookit({super.key});

  @override
  _LoginLookitState createState() => _LoginLookitState();
}

class _LoginLookitState extends State<LoginLookit> {
  late TextEditingController _nameController = TextEditingController();
  late TextEditingController _referralCodeController = TextEditingController();
  late TextEditingController _ttfMobileNumber = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  String mobile = '';
  bool existingUser = false;

  // late ConfettiController _centerController;

  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91'}
  ];
  String? _selectedCountryCode = '+91';

  @override
  void initState() {
    super.initState();
    Constants.isProfileCalled = false;
    // _centerController = ConfettiController(duration: Duration(seconds: 10));
  }

  _handleLoginUser(BuildContext buildContext, String strCountryCode,
      String strMobileNumber, String strName, String strReferral) async {
    showProgress(context);
    final mobilenumber = '$strCountryCode$strMobileNumber';
    final strDeviceId = await getDeviceId();

    APIServices()
        .postSendOTP(mobilenumber, strName, strReferral, strDeviceId)
        .then((value) {
      hideProgress(context);
      if (value.code == 200) {
        if (strReferral != "") {
          _verifyotp(context, strMobileNumber, value.otp.toString());
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) => OtpBottomSheet(mobileNumber: mobilenumber),
          );

          successSnackBar(
              context: context, strMessage: "OTP Sent Successfully");
        }
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: value.message!);
      }
    });
  }

  _verifyotp(
      BuildContext buildContext, String strMobileNumber, String strOTP) async {
    showProgress(buildContext);
    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = "";

    APIServices()
        .postMobileLogin("+91" + strMobileNumber, strOTP, strDeviceId,
            strFCMToken, strDeviceInfo)
        .then((value) {
      if (value.code == 200) {
        postUpdateDeviceInfo(buildContext: context);
      } else {
        hideProgress(buildContext);
        Vibration.vibrate();
        failedSnackBar(context: buildContext, strMessage: value.message);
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
        print(Constants.userInfo);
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
        navigatePushAndRemoveUntil(context, MainHomeScreen());
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  @override
  void dispose() {
    _ttfMobileNumber.dispose();
    // _centerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    var mainContext = context;
    BuildContext buildContext = context;
    return WillPopScope(
        onWillPop: () {
          customDoubleButtonPopup(
              context: mainContext,
              strTitle: "Exit",
              strMessage: "Are you sure?",
              yesButtonName: "Yes",
              noButtonName: "No",
              yesCallBack: (conte) {
                navigatePushAndRemoveUntil(context, MainHomeScreen());
              },
              noCallBack: (context) {
                return null;
              });
          return Future.value(false);
        },
        child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/lookithome/Star.png"),
                fit: BoxFit.contain, // optional: make the image fill the box
              ),
              borderRadius: BorderRadius.circular(8.0),
              gradient: LinearGradient(
                colors: [Color(0xff460075), Color.fromARGB(255, 20, 16, 39)],
                stops: [0, 1],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
            child: SafeArea(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      // height: 100,
                      child: Column(
                          // mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Image.asset(
                                AppImage.lookitappbaricon,
                                height: 70,
                                width: 70,
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                "Get Start Now",
                                // textAlign: TextAlign.start,
                                style: AppStyle.textStyleSemiBold.copyWith(
                                  fontSize: 40,
                                  color: AppColor.colorWhite,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                "Create an account or log in to explore about our app",
                                // textAlign: TextAlign.start,
                                style: AppStyle.textStyleMedium.copyWith(
                                  fontSize: 13,
                                  color: AppColor.colorWhite,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                          ]),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColor.colorwhite,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              color: AppColor.colorGraydarkscale,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        // setState(() {
                                        //   existingUser = true;
                                        // });
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        decoration: BoxDecoration(
                                          color: existingUser
                                              ? AppColor.colorPrimary
                                              : AppColor.colorGraydarkscale,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: Center(
                                          child: Text(
                                            "Login",
                                            style: AppStyle.textStyleSemiBold
                                                .copyWith(
                                              fontSize: 16,
                                              color: existingUser
                                                  ? AppColor.colorwhite
                                                  : AppColor.colorBlack,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        // setState(() {
                                        //   existingUser = false;
                                        // });
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        decoration: BoxDecoration(
                                          color: !existingUser
                                              ? AppColor.colorPrimary
                                              : AppColor.colorGraydarkscale,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: Center(
                                          child: Text(
                                            "Register",
                                            style: AppStyle.textStyleSemiBold
                                                .copyWith(
                                              fontSize: 16,
                                              color: !existingUser
                                                  ? AppColor.colorwhite
                                                  : AppColor.colorBlack,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Form(
                                key: _loginFormKey,
                                child: SingleChildScrollView(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    transitionBuilder: (Widget child,
                                        Animation<double> animation) {
                                      final offsetAnimation = Tween<Offset>(
                                        begin: existingUser
                                            ? const Offset(1.0, 0.0)
                                            : const Offset(-1.0, 0.0),
                                        end: Offset.zero,
                                      ).animate(animation);
                                      return SlideTransition(
                                          position: offsetAnimation,
                                          child: child);
                                    },
                                    child: existingUser
                                        ? _buildInviteSection(
                                            key: const ValueKey("Login"))
                                        : _buildStatusSection(
                                            key: const ValueKey("Register")),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: InkWell(
                  onTap: () {
                    if (_loginFormKey.currentState!.validate()) {
                      _handleLoginUser(
                        context,
                        "+91",
                        _ttfMobileNumber.text.trim(),
                        _nameController.text.trim(),
                        _referralCodeController.text.trim(),
                      );
                    }
                  },
                  child: Container(
                    height: 60,
                    child: Center(
                      child: Text(
                        existingUser ? "Login" : "Sign In",
                        style: AppStyle.textStyleBold
                            .copyWith(fontSize: 18, color: AppColor.colorWhite),
                      ),
                    ),
                  ),
                ),
                // bottomNavigationBar: primaryButton(

                //   context: context,
                //   strButtonName: existingUser ? "Login" : "Sign In",
                //   callback: () {

                //   },
                // ),
              ),
            )));
  }

  Widget _buildInviteSection({Key? key}) {
    return Container(
      key: key,
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Country Code',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            iconEnabledColor: AppColor.colorPrimary,
            iconDisabledColor: AppColor.colorPrimary,
            decoration: const InputDecoration(
              focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColor.loginBordercolor)),
              enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColor.loginBordercolor)),
              //    labelText: 'நாட்டின் குறியீடு',
              border: OutlineInputBorder(),
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            ),
            value: _selectedCountryCode,
            isExpanded: true,
            items: _countries
                .map<DropdownMenuItem<String>>((Map<String, String> country) {
              return DropdownMenuItem<String>(
                value: country['code'],
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Text(
                      '${country['name']} (${country['code']})',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCountryCode = newValue;
              });
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'Mobile Number',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          TextFormField(
            keyboardType: TextInputType.phone,
            controller: _ttfMobileNumber,
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              FilteringTextInputFormatter.digitsOnly
            ],
            decoration: InputDecoration(
              helperStyle: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.w500),
              //   labelText: 'கைபேசி எண்',
              hintText: 'Please enter your Mobile Number',
              labelStyle: const TextStyle(fontSize: 13, color: Colors.black),
              hintStyle: const TextStyle(fontSize: 13),
              errorBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppColor.loginBordercolor)),
              enabledBorder: const OutlineInputBorder(
                borderSide:
                    BorderSide(color: AppColor.loginBordercolor, width: 1.0),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),

              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
              suffixIcon:
                  Icon(Icons.mobile_friendly, color: AppColor.colorPrimary),
            ),
            validator: (textValue) {
              if (textValue == null || textValue.isEmpty) {
                return 'Mobile Number required';
              }
              return null;
            },
          ),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }

  Widget _buildStatusSection({Key? key}) {
    return Container(
      key: key,
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Name',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          TextFormField(
            keyboardType: TextInputType.text,
            controller: _nameController,
            decoration: const InputDecoration(
              // labelText: 'பெயர்',
              hintText: 'Please enter your Name',
              labelStyle: TextStyle(fontSize: 13, color: Colors.black),
              hintStyle: TextStyle(fontSize: 13),
              errorBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppColor.loginBordercolor)),
              enabledBorder: const OutlineInputBorder(
                borderSide:
                    BorderSide(color: AppColor.loginBordercolor, width: 1.0),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),
              contentPadding:
                  EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
              suffixIcon: Icon(Icons.person, color: AppColor.colorPrimary),
            ),
            validator: (textValue) {
              if (textValue == null || textValue.isEmpty) {
                return 'Name is required!';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'Phone number',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Flexible(
                flex: 3, // 20% width
                child: DropdownButtonFormField<String>(
                  iconEnabledColor: AppColor.colorPrimary,
                  iconDisabledColor: AppColor.colorPrimary,
                  decoration: const InputDecoration(
                    focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppColor.loginBordercolor)),
                    enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppColor.loginBordercolor)),
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  ),
                  value: _selectedCountryCode,
                  isExpanded: true,
                  items: _countries.map<DropdownMenuItem<String>>(
                      (Map<String, String> country) {
                    return DropdownMenuItem<String>(
                      value: country['code'],
                      child: Text(
                        '${country['code']}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCountryCode = newValue;
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),

              // Space between dropdown & text field
              Flexible(
                flex: 9, // 80% width
                child: TextFormField(
                  keyboardType: TextInputType.phone,
                  controller: _ttfMobileNumber,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(10),
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  decoration: InputDecoration(
                    hintText: 'Please enter your Mobile Number',
                    hintStyle: const TextStyle(fontSize: 13),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(
                          color: AppColor.loginBordercolor, width: 1.0),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black38, width: 1.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 10.0, horizontal: 10.0),
                    suffixIcon: Icon(Icons.mobile_friendly,
                        color: AppColor.colorPrimary),
                  ),
                  validator: (textValue) {
                    if (textValue == null || textValue.isEmpty) {
                      return 'Mobile Number required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Referral Code (Optional)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          TextFormField(
            validator: (value) {
              return null;
            },
            keyboardType: TextInputType.text,
            controller: _referralCodeController,
            decoration: const InputDecoration(
              // labelText: 'பரிந்துரை குறியீடு',
              hintText: 'Enter your referral code',
              labelStyle: TextStyle(fontSize: 13, color: Colors.black),
              hintStyle: TextStyle(fontSize: 13),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black38, width: 1.0),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red, width: 2.0),
              ),
              contentPadding:
                  EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
              suffixIcon:
                  Icon(Icons.mobile_friendly, color: AppColor.colorPrimary),
            ),
          ),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }
}

class OtpBottomSheet extends StatefulWidget {
  final String mobileNumber;

  const OtpBottomSheet({super.key, required this.mobileNumber});

  @override
  State<OtpBottomSheet> createState() => _OtpBottomSheetState();
}

class _OtpBottomSheetState extends State<OtpBottomSheet> {
  final TextEditingController _otpController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();

  bool _isResendButtonEnabled = false;
  bool iserror = false;
  Timer? _timer;
  int _remainingSeconds = 120;
  late ConfettiController _centerController;

  @override
  void initState() {
    super.initState();
    Constants.isProfileCalled = false;
    _centerController = ConfettiController(duration: Duration(seconds: 5));

    listenForOtpCode(); // 👈 SMS listener with regex
    _startResendOtpTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _centerController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void listenForOtpCode() {
    // cancel(); // Just in case
    // SmsAutoFill().listenForCode(); // Starts listening
  }

  void _startResendOtpTimer() {
    setState(() {
      _isResendButtonEnabled = false;
      _remainingSeconds = 120;
    });

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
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

  // @override
  // void codeUpdated() {
  //   setState(() {
  //     _otpController.text = code ?? '';
  //   });
  //   _verifyOtp(code ?? '');
  // }

  void _verifyOtp(String otp) async {
    showProgress(context);

    final strDeviceId = await getDeviceId();
    final strFCMToken = Constants.fcmToken;
    const strDeviceInfo = "";
    final mobile = widget.mobileNumber;

    final response = await APIServices()
        .postMobileLogin(mobile, otp, strDeviceId, strFCMToken, strDeviceInfo);

    if (response.code == 200) {
      await _postUpdateDeviceInfo();
    } else {
      hideProgress(context);
      setState(() {
        iserror = true;
      });
      Vibration.vibrate();
      failedSnackBar(context: context, strMessage: response.message ?? '');
    }
  }

  Future<void> _postUpdateDeviceInfo() async {
    final strDeviceId = await getDeviceId();
    final strFCMToken = Constants.fcmToken;
    const strDeviceInfo = "";

    final response = await APIServices()
        .postUpdateDeviceInfo(strDeviceId, strFCMToken, strDeviceInfo);

    if (response.code == 200) {
      await PreferenceManager.setPrefString(
          PreferenceManager.PREF_FCM_TOKEN, Constants.fcmToken);
    }

    _apiAccessUserInfo();
  }

  void _apiAccessUserInfo() {
    APIServices().getAccessUserInfo().then((value) async {
      hideProgress(context);
      if (value.code == 200) {
        Constants.userInfo = value.data[0];

        await PreferenceManager.updateUserInfo(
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

        await PreferenceManager.getUserInfo();

        // if (["1", "2", "3"].contains(Constants.userInfo.userRole)) {
        //   final last10 = Constants.userInfo.mobile.length >= 10
        //       ? Constants.userInfo.mobile
        //           .substring(Constants.userInfo.mobile.length - 10)
        //       : Constants.userInfo.mobile;

        //   await FirebaseMessaging.instance.subscribeToTopic(last10);
        // }

        showpopup(context); // 🎉 Confetti + Navigate
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "error" ?? '');
      }
    });
  }

  void _resendOtp() async {
    showProgress(context);
    final deviceId = await getDeviceId();

    final response =
        await APIServices().postSendOTP(widget.mobileNumber, "", "", deviceId);

    hideProgress(context);

    if (response.code == 200) {
      _startResendOtpTimer();
      successSnackBar(context: context, strMessage: "OTP Sent Successfully");
    } else {
      Vibration.vibrate();
      failedSnackBar(context: context, strMessage: response.message ?? '');
    }
  }

  void showpopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConfettiWidget(
                  confettiController: _centerController..play(),
                  blastDirection: pi / 2,
                  maxBlastForce: 5,
                  minBlastForce: 1,
                  emissionFrequency: 0.05,
                  numberOfParticles: 10,
                  shouldLoop: true,
                  gravity: 0,
                ),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    // color: AppColor.darkGrey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        // color: AppColor.colorwhite,
                        padding: EdgeInsets.all(10),
                        child: Image.asset(
                          AppImage.lookitappbaricon,
                          height: 80,
                          width: 80,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        textAlign: TextAlign.center,
                        'Congratulations!',
                        style: AppStyle.textStyleSemiBold.copyWith(
                          fontSize: 20,
                          color: AppColor.colorWhite,
                        ),
                      ),
                      SizedBox(height: 20),
                      Image.asset('assets/images/png/thumbs_up.png',
                          height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(Duration(seconds: 0), () {
      Navigator.of(context).pop(); // Close dialog
      navigatePushAndRemoveUntil(context, MainHomeScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15), topRight: Radius.circular(15)),
          gradient: LinearGradient(
            colors: [
              AppColor.colormain,
              AppColor.colorWhite,
              AppColor.colorwhite,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        padding: EdgeInsets.all(20),
        // height: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.colorPrimary,
              ),
              child: Icon(
                Icons.lock,
                color: Colors.white,
                size: 30,
              ),
            ),
            SizedBox(height: 10),
            Text('Verification Code',
                style: AppStyle.textStyleBold.copyWith(
                  fontSize: 20,
                  color: AppColor.colorBlack,
                )),
            SizedBox(height: 10),
            Text(
                'We have sent the verification code to your Mobile Number ${widget.mobileNumber}',
                style: AppStyle.textStyleBold.copyWith(
                  fontSize: 12,
                  color: AppColor.colorGray,
                )),
            SizedBox(height: 20),
            PinCodeTextField(
                appContext: context,
                length: 4,
                obscureText: false,
                animationType: AnimationType.slide,
                keyboardType: TextInputType.number,
                autoDismissKeyboard: true,
                enablePinAutofill: true, // 👈 disable SMS autofill
                controller: _otpController,
                animationDuration: Duration(milliseconds: 300),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  fieldHeight: 50,
                  fieldWidth: 50,
                  activeFillColor: Colors.white,
                  inactiveColor: AppColor.colorGray,
                  activeColor: AppColor.colorPrimary,
                  selectedColor: Colors.black,
                ),
                onChanged: (value) {},
                onCompleted: (code) {
                  if (code != null && code.length == 4) {
                    //       _verifyOtp(code);
                    //     }
                    _verifyOtp(code);
                  }
                }),
            iserror
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        iserror = false;
                      });
                      _otpController.clear();
                    },
                    child: Text(
                      "Please verify your OTP",
                      style: AppStyle.textStyleSemiBold.copyWith(
                          color: AppColor.colorPrimaryDark, fontSize: 12),
                    ),
                  )
                : SizedBox(),
            // PinFieldAutoFill(
            //   controller: _otpController,
            //   codeLength: 4,
            //   decoration: UnderlineDecoration(
            //     textStyle: TextStyle(fontSize: 20, color: Colors.black),
            //     colorBuilder: FixedColorBuilder(Colors.black.withOpacity(0.3)),
            //   ),
            //   onCodeChanged: (code) {
            //     if (code != null && code.length == 4) {
            //       _verifyOtp(code);
            //     }
            //   },
            //   onCodeSubmitted: (code) {
            //     if (code != null && code.length == 4) {
            //       _verifyOtp(code);
            //     }
            //   },
            // ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Didn’t receive code? ",
                  style: AppStyle.textStyleSemiBold
                      .copyWith(color: AppColor.colorGray, fontSize: 12),
                ),
                // SizedBox(width: 20),
                _isResendButtonEnabled
                    ? TextButton(
                        onPressed: _resendOtp,
                        child: Text(
                          "Resend OTP",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              color: AppColor.colorPrimary, fontSize: 12),
                        ),
                      )
                    : Text("Resend OTP", style: TextStyle(color: Colors.grey)),
              ],
            ),
            SizedBox(height: 20),
            _isResendButtonEnabled
                ? SizedBox.shrink()
                : Text("Resend in $_remainingSeconds sec",
                    style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
