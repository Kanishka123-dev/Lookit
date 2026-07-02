import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/onboard/VerifyOTPScreen.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:vibration/vibration.dart';

class Referrallogin extends StatefulWidget {
  final String id;
  const Referrallogin({Key? key, required this.id}) : super(key: key);

  @override
  _ReferralloginState createState() => _ReferralloginState();
}

class _ReferralloginState extends State<Referrallogin> {
  late TextEditingController _nameController = TextEditingController();
  late TextEditingController _referralCodeController = TextEditingController();
  late TextEditingController _ttfMobileNumber = TextEditingController();
  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91'}
  ];
  String? _selectedCountryCode = '+91';
  final _loginFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _referralCodeController.text = widget.id;
    // _centerController = ConfettiController(duration: Duration(seconds: 10));
  }

  _verifyotp(String strMobileNumber, String strName, String strReferral) async {
    // var strDeviceId = await getDeviceId();
    // var strFCMToken = Constants.fcmToken;
    // var strDeviceInfo = "";

    APIServices()
        .postMobilereferLogin("+91" + strMobileNumber, strName, strReferral)
        .then((value) {
      if (value.code == 200) {
        _apiAccessUserInfo();

        // postUpdateDeviceInfo(buildContext: context);
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: value.message);
      }
    });
  }

  _apiAccessUserInfo() {
    APIServices().getAccessUserInfo().then((value) async {
      // hideProgress(context);
      if (value.code == 200) {
        Constants.userInfo = value.data[0];
        print(Constants.userInfo.profileImage);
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
        navigatePushAndRemoveUntil(context, MainHomeScreen());
        // navigatePushAndRemoveUntil(context, MainHomeScreen());
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "error" ?? '');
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
  Widget build(BuildContext context) {
    BuildContext buildContext = context;
    return Scaffold(
      appBar: AppBar(
        title: Text("Referral",
            style: GoogleFonts.anekTamil(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            )),
        backgroundColor: AppColor.colorPrimary,
        centerTitle: true,
        leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            )),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: AppColor.colorPrimary,
              // padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              width: double.infinity,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        height: 10,
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "Create an account or log in to explore about our app",
                          // textAlign: TextAlign.start,
                          style: GoogleFonts.anekTamil(
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: AppColor.colorWhite,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width / 1.5,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        child: Text(
                            "Refer your friends and earn amazing rewards on their purchases!",
                            style: GoogleFonts.anekTamil(
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontSize: 11,
                            )),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                  Positioned(
                    right: -5,
                    // left: 10,
                    bottom: 0,
                    child: Image.asset(
                      "assets/images/lookithome/referavatar.png",
                      width: 120,
                      height: 120,
                    ),
                  ),
                ],
              ),
            ),
            _buildStatusSection()
          ],
        ),
      ),
      bottomNavigationBar: InkWell(
        onTap: () {
          if (!_loginFormKey.currentState!.validate()) {
            toast("enter your number");
            // log("Enter Number is Empty");
          } else {
            _verifyotp(
                _ttfMobileNumber.text.toString(),
                _nameController.text.toString(),
                _referralCodeController.text.toString());
          }
        },
        child: Container(
          height: 60,
          color: AppColor.colorPrimary,
          child: Center(
            child: Text(
              "Sign In",
              style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  color: AppColor.colorWhite),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection() {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 15),
        child: Form(
          key: _loginFormKey,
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
                    borderSide: BorderSide(
                        color: AppColor.loginBordercolor, width: 1.0),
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
                          borderSide:
                              BorderSide(color: Colors.black38, width: 1.0),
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
                readOnly: true,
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
        ),
      ),
    );
  }
}
