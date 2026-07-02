import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:vibration/vibration.dart';

import '../api_services/APIServices.dart';
import '../core/ui/BottomCurveClipper.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/Constants.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../views/MainHomeScreen.dart';
import 'ProfileScreen.dart';
import 'RegisterScreen.dart';
import 'VerifyOTPScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _nameController = TextEditingController();
  late TextEditingController _referralCodeController = TextEditingController();
  late TextEditingController _ttfMobileNumber = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  String mobile = '';
  bool existingUser = true;

  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91'}
  ];
  String? _selectedCountryCode = '+91';

  @override
  void initState() {
    super.initState();
    Constants.isProfileCalled = false;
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
          Navigator.pushReplacement(
            buildContext,
            MaterialPageRoute(
                builder: (context) => Verifyotp(mobileNumber: mobilenumber)),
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
          )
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

        if (Constants.userInfo.onBoarding == "0" ||
            Constants.userInfo.onBoarding == "") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const RegisterScreen()),
          );
        } else if (Constants.userInfo.name == "") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        } else {
          navigatePushAndRemoveUntil(context, MainHomeScreen());
        }
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  @override
  void dispose() {
    _ttfMobileNumber.dispose();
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
            strTitle: "வெளியேறு",
            strMessage: "நீங்கள் வெளியேற விரும்புகிறீர்களா?",
            yesButtonName: "ஆம்",
            noButtonName: "இல்லை",
            yesCallBack: (conte) {
              navigatePushAndRemoveUntil(context, MainHomeScreen());
            },
            noCallBack: (context) {
              return null;
            });
        return Future.value(false);
      },
      child: Scaffold(
        // appBar: AppBar(
        //   backgroundColor: AppColor.colorPrimary,
        //   leading: IconButton(
        //     icon: const Icon(Icons.arrow_back, color: AppColor.colorwhite),
        //     onPressed: () {
        //       navigatePush(context, MainHomeScreen());
        //     },
        //   ),
        // ),
        body: Column(
          children: [
            // SizedBox(
            //   height: 220,
            //   child: Stack(
            //     children: [
            //       ClipPath(
            //         clipper: BottomCurveClipper(),
            //         child: Container(
            //           height: 200,
            //           color: AppColor.colorPrimary,
            //         ),
            //       ),
            //       Positioned(
            //         bottom: 0,
            //         left: 0,
            //         right: 0,
            //         child: Center(
            //           child: CircleAvatar(
            //               radius: 55,
            //               backgroundColor: AppColor.colorWhite,
            //               child: Image.asset(AppImage.login, height: 75)),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            formatcurvedlayer(),
            Container(
                height: 80,
                width: screenWidth,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Expanded(
                    child: ClipPath(
                      clipper: TopCurvedClipper(),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 40, vertical: 20),
                          backgroundColor: existingUser == true
                              ? AppColor.colorPrimary
                              : AppColor.colorwhite, // Change color as needed
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.zero, // Ensures bottom is flat
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            existingUser = true;
                          });
                        },
                        child: Text("உள்நுழைக",
                            style: AppStyle.textStyleBold.copyWith(
                                color: existingUser == true
                                    ? AppColor.colorWhite
                                    : AppColor.colorBlack,
                                fontSize: 15)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipPath(
                      clipper: TopCurvedClipper(),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 40, vertical: 20),
                          backgroundColor: existingUser == false
                              ? AppColor.colorPrimary
                              : AppColor.colorwhite,
                          // Change color as needed
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.zero, // Ensures bottom is flat
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            existingUser = false;
                          });
                        },
                        child: Text("பதிவு செய்",
                            style: AppStyle.textStyleBold.copyWith(
                                color: existingUser == false
                                    ? AppColor.colorWhite
                                    : AppColor.colorBlack,
                                fontSize: 15)),
                      ),
                    ),
                  ),
                ])),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: 10,
                  ),
                  child: Form(
                    key: _loginFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        if (existingUser == false) ...[
                          const Text(
                            'பெயர்',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 5),
                          TextFormField(
                            keyboardType: TextInputType.text,
                            controller: _nameController,
                            decoration: const InputDecoration(
                              // labelText: 'பெயர்',
                              hintText: 'உங்கள் பெயரை உள்ளிடவும்',
                              labelStyle:
                                  TextStyle(fontSize: 13, color: Colors.black),
                              hintStyle: TextStyle(fontSize: 13),
                              errorBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: AppColor.loginBordercolor)),
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: AppColor.loginBordercolor,
                                    width: 1.0),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),
                              focusedErrorBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 10.0),
                              suffixIcon: Icon(Icons.person,
                                  color: AppColor.colorPrimary),
                            ),
                            validator: (textValue) {
                              if (textValue == null || textValue.isEmpty) {
                                return 'பெயரை உள்ளிடவும்!';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 10),
                        if (existingUser == false) ...[
                          const Text(
                            'கைபேசி எண்',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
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
                                        borderSide: BorderSide(
                                            color: AppColor.loginBordercolor)),
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: AppColor.loginBordercolor)),
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 10),
                                  ),
                                  value: _selectedCountryCode,
                                  isExpanded: true,
                                  items: _countries
                                      .map<DropdownMenuItem<String>>(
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
                                    hintText: 'மொபைல் எண்ணை உள்ளிடவும்',
                                    hintStyle: const TextStyle(fontSize: 13),
                                    enabledBorder: const OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: AppColor.loginBordercolor,
                                          width: 1.0),
                                    ),
                                    focusedBorder: const OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.black38, width: 1.0),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 10.0, horizontal: 10.0),
                                    suffixIcon: Icon(Icons.mobile_friendly,
                                        color: AppColor.colorPrimary),
                                  ),
                                  validator: (textValue) {
                                    if (textValue == null ||
                                        textValue.isEmpty) {
                                      return 'மொபைல் எண்ணை உள்ளிடவும்!';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        if (existingUser == true) ...[
                          const Text(
                            'நாட்டின் குறியீடு',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<String>(
                            iconEnabledColor: AppColor.colorPrimary,
                            iconDisabledColor: AppColor.colorPrimary,
                            decoration: const InputDecoration(
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: AppColor.loginBordercolor)),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: AppColor.loginBordercolor)),
                              //    labelText: 'நாட்டின் குறியீடு',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 10),
                            ),
                            value: _selectedCountryCode,
                            isExpanded: true,
                            items: _countries.map<DropdownMenuItem<String>>(
                                (Map<String, String> country) {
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
                            'கைபேசி எண்',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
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
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500),
                              //   labelText: 'கைபேசி எண்',
                              hintText: 'மொபைல் எண்ணை உள்ளிடவும்',
                              labelStyle: const TextStyle(
                                  fontSize: 13, color: Colors.black),
                              hintStyle: const TextStyle(fontSize: 13),
                              errorBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: AppColor.loginBordercolor)),
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: AppColor.loginBordercolor,
                                    width: 1.0),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),
                              focusedErrorBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),

                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0, horizontal: 10.0),
                              suffixIcon: Icon(Icons.mobile_friendly,
                                  color: AppColor.colorPrimary),
                            ),
                            validator: (textValue) {
                              if (textValue == null || textValue.isEmpty) {
                                return 'மொபைல் எண்ணை உள்ளிடவும்!';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 10),
                        if (existingUser == false) ...[
                          const Text(
                            'பரிந்துரை குறியீடு (Optional)',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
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
                              hintText: 'பரிந்துரை குறியீட்டை உள்ளிடவும்',
                              labelStyle:
                                  TextStyle(fontSize: 13, color: Colors.black),
                              hintStyle: TextStyle(fontSize: 13),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Colors.black38, width: 1.0),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.red, width: 2.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 10.0),
                              suffixIcon: Icon(Icons.mobile_friendly,
                                  color: AppColor.colorPrimary),
                            ),
                          ),
                        ],
                        const SizedBox(height: 70),
                        Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: primaryButton(
                              context: context,
                              strButtonName: 'சமர்ப்பிக்கவும்',
                              callback: () {
                                if (!_loginFormKey.currentState!.validate()) {
                                  log("Enter Number is Empty");
                                } else {
                                  _handleLoginUser(
                                      buildContext,
                                      "+91",
                                      _ttfMobileNumber.text.toString(),
                                      _nameController.text.toString(),
                                      _referralCodeController.text.toString());
                                }
                              },
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

formatcurvedlayer() {
  return SizedBox(
    height: 150,
    child: Stack(
      children: [
        ClipPath(
          clipper: BottomCurveClipper(),
          child: Container(
            height: 130,
            color: AppColor.colorPrimary,
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColor.colorPrimary,
                    AppColor.colorwhite,
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColor.colorwhite,
                        AppColor.colorPrimary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Center(
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.transparent,
                          child: ClipRRect(
                              child: Image.asset(AppImage.login,
                                  height: 50)), // Replace with your image URL
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              //  CircleAvatar(
              //   radius: 50,
              //   backgroundColor: Colors.transparent,
              //   child: ClipRRect(
              //       child: Image.asset(AppImage.login,
              //           height: 50)), // Replace with your image URL
              // ),
            ),
          ),
        ),
      ],
    ),
  );
}
