import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetButton.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountscreen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';

class Accountupdate extends StatefulWidget {
  const Accountupdate({Key? key}) : super(key: key);

  @override
  _AccountupdateState createState() => _AccountupdateState();
}

class _AccountupdateState extends State<Accountupdate> {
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
        navigatePushAndRemoveUntil(context, Accountscreen());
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
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          // backgroundColor: Colors.white,
          title: Text(
            "Account",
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
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                formatInputField(
                  userNameController,
                  'Name',
                  'Please enter your name',
                  Icons.person,
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                  TextInputType.name,
                ),
                formatInputField(
                  dobController,
                  "DOB",
                  'Please enter your DOB',
                  Icons.date_range,
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your DOB';
                    }
                    return null;
                  },
                  TextInputType.name,
                ),
                formatInputFieldreadable(
                  userEmailController,
                  'Email',
                  'Please enter your Email',
                  Icons.person,
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Email';
                    }
                    return null;
                  },
                  TextInputType.name,
                ),
                formatInputFieldreadable(
                  usermobileController,
                  'Mobile',
                  'Please enter your Mobile',
                  Icons.person,
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Mobile';
                    }
                    return null;
                  },
                  TextInputType.name,
                ),
                formatInputFieldreadable(
                  referralCodeController,
                  'Referral Code',
                  'Please enter your Referral Code',
                  Icons.person,
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Referral Code';
                    }
                    return null;
                  },
                  TextInputType.name,
                ),
                const SizedBox(height: 30),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: primaryButton(
                      context: context,
                      strButtonName: 'Update Profile',
                      callback: () {
                        _registerUser(buildContext: context);
                      },
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget formatInputField(
  TextEditingController controller,
  String label,
  String hint,
  IconData icon,
  String? Function(String?)? validator,
  TextInputType keyboardType, {
  bool isDatePicker = false,
  BuildContext? context,
}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 12, color: AppColor.colorPrimary)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isDatePicker ? TextInputType.none : keyboardType,
          readOnly: isDatePicker,
          style: TextStyle(
            color: AppColor.colorAppHint,
            fontSize: 14,
          ),
          onTap: isDatePicker
              ? () async {
                  if (context != null) {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      controller.text = DateFormat('dd-MM-yyyy').format(picked);
                    }
                  }
                }
              : null,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            labelStyle: const TextStyle(fontSize: 14, color: Colors.black),
            hintStyle: const TextStyle(fontSize: 13),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColor.colorAppHint, width: 1.0),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColor.colorAppHint, width: 1.0),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 1.0),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 10.0,
            ),
            suffixIcon: Icon(icon, color: AppColor.colorPrimary),
          ),
          validator: validator,
        ),
      ],
    ),
  );
}

Widget formatInputFieldreadable(
  TextEditingController controller,
  String label,
  String hint,
  IconData icon,
  String? Function(String?)? validator,
  TextInputType keyboardType, {
  bool isDatePicker = false,
  BuildContext? context,
}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 12, color: AppColor.colorPrimary)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isDatePicker ? TextInputType.none : keyboardType,
          readOnly: true,
          style: TextStyle(
            color: AppColor.colorAppHint, // ✅ change text color here
            fontSize: 14,
          ),
          onTap: isDatePicker
              ? () async {
                  if (context != null) {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      controller.text = DateFormat('dd-MM-yyyy').format(picked);
                    }
                  }
                }
              : null,
          decoration: InputDecoration(
            // labelText: label,
            // hintText: hint,

            labelStyle: const TextStyle(fontSize: 14, color: Colors.black),
            hintStyle: const TextStyle(fontSize: 13),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColor.colorAppHint, width: 1.0),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColor.colorAppHint, width: 1.0),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 1.0),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 10.0,
            ),
            suffixIcon: Icon(icon, color: Colors.blue),
          ),
          validator: validator,
        ),
      ],
    ),
  );
}
