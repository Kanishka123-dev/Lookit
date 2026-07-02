import 'dart:convert';

import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';

import '../api_services/APIServices.dart';
import '../core/ui/BottomCurveClipper.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _signupFormKey = GlobalKey<FormState>();

  late TextEditingController userNameController = TextEditingController();
  late TextEditingController userEmailController = TextEditingController();
  late TextEditingController referralCodeController = TextEditingController();
  late TextEditingController dobController = TextEditingController();
  late TextEditingController usermobileController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      _loadProfileData();
    });
  }

  _loadProfileData() async {
    await PreferenceManager.getUserInfo();

    setState(() {
      userNameController.text = Constants.strUserName;
      dobController.text = Constants.strDOB;
      usermobileController.text = Constants.strMobileNumber;
      userEmailController.text = Constants.strEmailAddress;
      referralCodeController.text = Constants.strReferralCode;
    });
  }

  _registerUser({required BuildContext buildContext}) async {
    showProgress(buildContext);
    final name = userNameController.text;
    final email = userEmailController.text;
    final dob = dobController.text;

    final Map<String, dynamic> body = {
      'name': name,
      'email': email,
      'dob': dob,
    };

    APIServices().postUpdateProfile(body).then((value) {
      if (value.code == 200) {
        apiAccessUserInfo(buildContext);
      } else {
        hideProgress(buildContext);
        Vibration.vibrate();
        failedSnackBar(context: buildContext, strMessage: value.message);
      }
    });
  }

  apiAccessUserInfo(BuildContext context) {
    showProgress(context);
    APIServices().getAccessUserInfo().then((value) {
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!',
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.green,
          ),
        );
        navigatePushAndRemoveUntil(context, MainHomeScreen());
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  void _sharePost() async {
    final referralCode = referralCodeController.text;
    const playStoreLink =
        'https://play.google.com/store/apps/details?id=com.makkal.calendar&pcampaignid=web_share';

    Share.share(
        "நான் சமீபத்தில் இந்த செயலியைப் பயன்படுத்தி மிகவும் நல்ல அனுபவத்தைப் பெற்றேன். எனக்கு மிகவும் பயனுள்ளதாகவும் எளிமையாகவும் இருந்தது.அதில் உள்ள அம்சங்கள் எளிய நடைமுறையில் அமைகின்றன. உங்கள் அனுபவத்தை மேம்படுத்த  $playStoreLink, தயவுசெய்து என் பரிந்துரை குறியீட்டைப் பயன்படுத்துங்கள்: $referralCode");
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    userNameController.dispose();
    usermobileController.dispose();
    userEmailController.dispose();
    dobController.dispose();
    referralCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'சுயவிவரம்',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        // centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 180,
            child: Stack(
              children: [
                ClipPath(
                  clipper: BottomCurveClipper(),
                  child: Container(
                    height: 150,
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
                margin: EdgeInsets.all(20),
                child: Form(
                  key: _signupFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: userNameController,
                        decoration: const InputDecoration(
                          labelText: 'பெயர்',
                          hintText: 'பெயரை உள்ளிடுக',
                          labelStyle:
                              TextStyle(fontSize: 14, color: Colors.black),
                          hintStyle: TextStyle(fontSize: 13),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.red, width: 1.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 10.0),
                          suffixIcon:
                              Icon(Icons.person, color: AppColor.colorPrimary),
                        ),
                        validator: (textValue) {
                          if (textValue == null || textValue.isEmpty) {
                            return 'பெயர் புலம் தேவை!';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: dobController,
                        decoration: const InputDecoration(
                          labelText: 'பிறந்த தேதி',
                          hintText: 'பிறந்த தேதி உள்ளிடவும்',
                          labelStyle:
                              TextStyle(fontSize: 14, color: Colors.black),
                          hintStyle: TextStyle(fontSize: 13),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.red, width: 2.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 10.0),
                          suffixIcon: Icon(Icons.calendar_month,
                              color: AppColor.colorPrimary),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'தயவுசெய்து உங்கள் பிறந்த தேதி உள்ளிடவும்';
                          }
                          return null;
                        },
                        readOnly: true,
                        // So that the field is not editable but still allows the calendar to be shown
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.light().copyWith(
                                  primaryColor: AppColor.colorPrimary,
                                  hintColor: AppColor.colorPrimary,
                                  colorScheme: const ColorScheme.light(
                                      primary: AppColor.colorPrimary),
                                  buttonTheme: const ButtonThemeData(
                                      textTheme: ButtonTextTheme.primary),
                                ),
                                child: child!,
                              );
                            },
                          );

                          if (pickedDate != null) {
                            String formattedDate =
                                DateFormat('dd-MM-yyyy').format(pickedDate);
                            dobController.text = formattedDate;
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: userEmailController,
                        readOnly:
                            Constants.strEmailAddress != "" ? true : false,
                        decoration: const InputDecoration(
                          labelText: 'மின்னஞ்சல் முகவரி',
                          hintText: 'மின்னஞ்சலை உள்ளிடவும்',
                          labelStyle:
                              TextStyle(fontSize: 14, color: Colors.black),
                          hintStyle: TextStyle(fontSize: 13),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.red, width: 2.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 10.0),
                          suffixIcon:
                              Icon(Icons.email, color: AppColor.colorPrimary),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'தயவுசெய்து உங்கள் மின்னஞ்சலை உள்ளிடவும்';
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                            return 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        keyboardType: TextInputType.phone,
                        readOnly: true,
                        controller: usermobileController,
                        decoration: const InputDecoration(
                          labelText: 'தொலைபேசி எண்',
                          hintText: 'தொலைபேசி எண்ணை உள்ளிடவும்',
                          labelStyle:
                              TextStyle(fontSize: 14, color: Colors.black),
                          hintStyle: TextStyle(fontSize: 13),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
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
                        validator: (textValue) {
                          if (textValue == null || textValue.isEmpty) {
                            return 'தயவுசெய்து புலத்தில் நுழைய வேண்டும்!';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: referralCodeController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'பரிந்துரை குறியீடு',
                          hintText: 'பரிந்துரை குறியீட்டை உள்ளிடவும்',
                          labelStyle: const TextStyle(
                              fontSize: 14, color: Colors.black),
                          hintStyle: const TextStyle(fontSize: 13),
                          enabledBorder: const OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.black38, width: 1.0),
                          ),
                          focusedErrorBorder: const OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.red, width: 2.0),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 10.0),
                          suffixIcon: IconButton(
                            onPressed: _sharePost,
                            icon: const Icon(Icons.share,
                                color: AppColor.colorPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: primaryButton(
                            context: context,
                            strButtonName: 'சுயவிவரத்தை திருத்தவும்',
                            callback: () {
                              _registerUser(buildContext: context);
                            },
                          )),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
