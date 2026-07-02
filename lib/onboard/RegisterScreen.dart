// ignore_for_file: file_names, non_constant_identifier_names, avoid_print
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';

import '../api_services/APIServices.dart';
import '../core/APIConfig.dart';
import '../core/ui/BottomCurveClipper.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../views/MainHomeScreen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

TextEditingController _mobileController = TextEditingController();

class _RegisterScreenState extends State<RegisterScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  String mobile = '';
  bool isChecked = false;
  String name = '';
  String token = '';
  String email = '';
  String dob = '';
  String referal_code = '';
  int onboarding = 0;
  String mobilenumber = '';

  String userId = '';
  late TextEditingController usermobileController;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  final _referralCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    usermobileController = TextEditingController();
    _loadProfileData();
  }

  _registerUser({required BuildContext buildContext}) async {
    showProgress(buildContext);
    final name = _nameController.text;
    final email = _emailController.text;
    final referralCode = _referralCodeController.text;
    final dob = _dobController.text;

    final Map<String, dynamic> body = {
      'name': name,
      'email': email,
      'referal_name': referralCode,
      'dob': dob,
    };

    APIServices().postRegister(body).then((value) {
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

        successPopupMessage(context: context);
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  void successPopupMessage({required BuildContext context}) {
    var dialog = AlertDialog(
        backgroundColor: AppColor.colorWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        surfaceTintColor: Color(0xAA808080),
        title: Column(
          children: [
            Image.asset(
              AppImage.login,
              height: 70,
              width: 70,
            ),
            const SizedBox(height: 10),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'எங்களுடன் பதிவு செய்ததற்காக உங்களுக்கு பெரிய நன்றி! உங்கள் பதிவு நிச்சயமாக சிறந்த அனுபவத்தை வழங்கும், எங்கள் சேவைகளை உங்களுக்காக சிறந்த முறையில் வழங்க உங்களுக்கு உதவும். நாங்கள் உங்கள் அனுபவத்தை மேம்படுத்த, உங்கள் கருத்துக்களையும் சந்தேகங்களையும் எப்போதும் வரவேற்கிறோம். உங்கள் புதிய பயணத்திற்கு நாங்கள் உங்களுடன் இருக்கிறோம் மற்றும் உங்களுக்கு சிறந்த அனுபவத்தை வழங்க ஆவலாக இருக்கிறோம். நன்றி மற்றும் வாழ்த்துகள்!',
              style: AppStyle.txtFieldValue,
              textAlign: TextAlign.center,
            )
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('சரி'),
            onPressed: () {
              navigatePushAndRemoveUntil(context, MainHomeScreen());
            },
          ),
        ]);

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog,
      barrierDismissible: false,
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _loadProfileData() async {
    setState(() {
      usermobileController.text = Constants.strMobileNumber;
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    usermobileController.dispose();
    super.dispose();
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
                margin: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Form(
                      key: _loginFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          TextFormField(
                            keyboardType: TextInputType.text,
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'பெயர்',
                              hintText: 'உங்கள் பெயரை உள்ளிடவும்',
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
                              errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.red, width: 2.0)),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 10.0),
                              suffixIcon: Icon(Icons.person,
                                  color: AppColor.colorPrimary),
                            ),
                            validator: (textValue) {
                              if (textValue == null || textValue.isEmpty) {
                                return 'தயவுசெய்து களத்தில் நுழையவும்!';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            keyboardType: TextInputType.phone,
                            readOnly: true,
                            controller: usermobileController,
                            decoration: const InputDecoration(
                              labelText: 'கைபேசி எண்',
                              hintText: 'மொபைல் எண்ணை உள்ளிடவும்',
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
                            validator: (textValue) {
                              if (textValue == null || textValue.isEmpty) {
                                return 'தயவுசெய்து களத்தில் நுழையவும்!';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'மின்னஞ்சல் முகவரி',
                              hintText: 'மின்னஞ்சலை உள்ளிடவும்',
                              labelStyle:
                                  TextStyle(fontSize: 14, color: Colors.black),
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
                              errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.red, width: 2.0)),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 10.0),
                              suffixIcon: Icon(Icons.email,
                                  color: AppColor.colorPrimary),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'தயவுசெய்து உங்கள் மின்னஞ்சலை உள்ளிடவும்';
                              }
                              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                  .hasMatch(value)) {
                                return 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: _dobController,
                            decoration: const InputDecoration(
                              labelText: 'பிறந்த தேதி',
                              hintText: 'பிறந்த தேதி உள்ளிடவும்',
                              labelStyle:
                                  TextStyle(fontSize: 14, color: Colors.black),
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
                              errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.red, width: 2.0)),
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
                                _dobController.text = formattedDate;
                              }
                            },
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            validator: (value) {
                              return null;
                            },
                            keyboardType: TextInputType.text,
                            maxLength: 9,
                            controller: _referralCodeController,
                            decoration: const InputDecoration(
                              labelText: 'பரிந்துரை குறியீடு',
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
                          Row(
                            children: [
                              Checkbox(
                                activeColor: AppColor.colorPrimary,
                                value: isChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isChecked = value!;
                                  });
                                },
                              ),
                              GestureDetector(
                                onTap: () async {
                                  const url = APIConfig.appTerms;

                                  if (url.isNotEmpty) {
                                    if (await canLaunch(url)) {
                                      await launch(url);
                                    } else {
                                      print('Could not launch $url');
                                    }
                                  } else {
                                    print('No URL provided');
                                  }
                                },
                                child: const Text(
                                  'Terms and Conditions',
                                  style: TextStyle(
                                    color: AppColor.colorPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: primaryButton(
                          context: context,
                          strButtonName: 'சமர்ப்பிக்கவும்',
                          callback: () {
                            if (_loginFormKey.currentState!.validate()) {
                              if (isChecked) {
                                _registerUser(buildContext: buildContext);
                              }
                            }
                          },
                        )),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
