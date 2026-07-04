import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/top_news_card.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:vibration/vibration.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String mobilenumber;
  final String name;
  const OtpVerificationScreen(
      {super.key, required this.mobilenumber, required this.name});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin, CodeAutoFill {
  late bool isToggle;
  bool iserror = false;
  bool isverifing = false;
  final TextEditingController _otpController = TextEditingController();
  String? mobilbenumer;
  String? errorMessage;
  String? name;
  final _loginFormKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final StreamController<int> _timerController =
      StreamController<int>.broadcast();
  Timer? _timer;
  int seconds = 30;
  bool isLoading = false;

  void startTimer() {
    seconds = 30;
    _timerController.add(seconds);
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (seconds > 0) {
          seconds--;
          _timerController.add(seconds);
        } else {
          timer.cancel();
        }
      },
    );
  }

  void resendOtp() async {
    print("Resend OTP API Called");
    startTimer();
  }

  void initState() {
    super.initState();
    mobilbenumer = widget.mobilenumber;
    isToggle = Constants.Applanguage == "English" ? false : true;
    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));

    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    startTimer();
  }

  @override
  void codeUpdated() {
    print("OTP Code: $code");
    listenForCode();
  }

  showsingleButtonPopup(BuildContext context, String message) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Single_btn",
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 100),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔔 Title
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                        color: AppColor.colorwhite,
                        border: Border.all(
                            width: 1, color: AppColor.colorbordercolor),
                        shape: BoxShape.circle),
                    child: Image.asset(
                      AppImage.lookitexcesmarkicon,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 📝 Message
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack,
                        fontSize: 14),
                  ),

                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      navigatePop(context);
                    },
                    child: Container(
                      height: 45,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColor.colorboxcolor,
                        border: Border.all(color: AppColor.colorbordercolor),
                      ),
                      child: Text(
                        "OK",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            color: AppColor.colorBlack,
                            fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _verifyotp(
      BuildContext buildContext, String strMobileNumber, String otppin) async {
    print(otppin);
    print(strMobileNumber);

    // if (otppin.isEmpty) {
    //   setState(() {
    //     iserror = true;
    //     errorMessage = "Please enter OTP";
    //   });
    //   showsingleButtonPopup(
    //     context,
    //     "Please enter OTP",
    //   );
    //   return;
    // }

    if (otppin.isEmpty || otppin.length < 6) {
      setState(() {
        iserror = true;
        errorMessage = "Please enter a 6-digit OTP";
      });
      return;
    } else {
      setState(() {
        iserror = false;
      });
    }

    setState(() {
      isverifing = true;
    });

    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = await getDeviceInfo();
    print(strDeviceId);
    print(strFCMToken);

    APIServices()
        .postMobilelookit2otpverify(
            strMobileNumber: "$strMobileNumber",
            strotp: otppin,
            strFCMToken: strFCMToken,
            deviceinfo: strDeviceInfo,
            deviceid: strDeviceId)
        .then((value) async {
      if (value.code == 200) {
        // print(value.message);
        await fetchProfile();
        final follow = context.read<FollowStore>();
        await follow.initFollowingFromApi();
        await follow.initarticleLikeFromApi();
        await follow.initpostLikeFromApi();
        setState(() {
          isverifing = false;
        });
        successSnackBar(context: context, strMessage: value.message);
        // await context.read<fetchAuthprovider>().fetchProfile();

        Future.delayed(Duration(seconds: 2), () {
          navigatePushAndRemoveUntil(context, Mainpage());
        });
      } else if (value.code == 500) {
        setState(() {
          iserror = true;
          isverifing = false;
          errorMessage = value.message;
        });
        Vibration.vibrate();
      }
    });
  }

  @override
  void dispose() {
    cancel();
    _timer?.cancel();

    _otpController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  _resndotp(
      BuildContext buildContext, String strMobileNumber, String name) async {
    print(name);
    print(strMobileNumber);

    APIServices()
        .postMobilelookit2login("+91" + strMobileNumber, name, "")
        .then((value) async {
      if (value.code == 200) {
        print(value.message);
        successSnackBar(context: context, strMessage: value.message);
        startTimer();
      } else {
        Vibration.vibrate();
        failedSnackBar(context: buildContext, strMessage: value.message);
      }
    });
  }

  Future<void> fetchProfile() async {
    print("profile fetcjhing");

    try {
      final response = await APIServices().getAccessUserInfo();

      if (response.code != 200) {
        Vibration.vibrate();
        return;
      }

      Constants.userInfo = response.data[0];
      final u = Constants.userInfo;

      await PreferenceManager.updateUserInfo(
        formatResponseData(u.id.toString()),
        formatResponseData(u.name.toString()),
        formatResponseData(u.mobile.toString()),
        formatResponseData(u.email.toString()),
        formatResponseData(u.dob.toString()),
        formatResponseData(u.referalCode.toString()),
        formatResponseData(u.couponExist.toString()),
        formatResponseData(u.userRights.toString()),
        formatResponseData(u.contentRequest.toString()),
        formatResponseData(u.userRole.toString()),
        formatResponseData(u.profileImage.toString()),
        formatResponseData(u.gender.toString()),
        formatResponseData(u.marriagestatus.toString()),
        formatResponseData(u.district.toString()),
        formatResponseData(u.city.toString()),
        formatResponseData(u.rasi.toString()),
        formatResponseData(u.natchathiram.toString()),
        formatResponseData(u.isCreater.toString()),
      );

      final userModel = UserProfileModel.fromApi(u);
      await UserHiveService.saveUser(userModel);
      await AppSettingsHiveService.setLoggedIn(true);
      await PreferenceManager.getUserInfo();
      await UserHiveService.getUser();
      Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Form(
          key: _loginFormKey,
          child: Column(
            children: [
              ClipPath(
                clipper: WaveClipper(),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF730A85),
                        Color.fromARGB(255, 155, 12, 181),
                        Color.fromARGB(255, 168, 14, 195),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 50),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            backButton(onTap: () => navigatePop(context)),
                            GlassToggleButton(
                              value: isToggle,
                              onChanged: (value) {
                                setState(() => isToggle = value);
                              },
                              isdark: false,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                "Enter Verification Code",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: Text(
                  "We’ve sent a secure 6-digit code to your\nmobile number to continue.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.3,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Code sent to $mobilbenumer",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      navigatePop(context);
                    },
                    child: const Icon(
                      Icons.edit,
                      size: 14,
                      color: Color(0xFF006DFF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              Pinput(
                length: 6,
                controller: _otpController,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                // validator: (value) {
                //   if (value == null || value.length < 6) {
                //     return "Please enter correct OTP";
                //   }
                //   return null;
                // },
                onCompleted: (pin) async {
                  await _verifyotp(
                    context,
                    widget.mobilenumber,
                    pin,
                  );
                },
                // errorText: "Please enter correct OTP",
                defaultPinTheme: PinTheme(
                  width: 40,
                  height: 50,
                  textStyle: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColor.colorPrimary,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColor.colorPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              iserror
                  ? Align(
                      alignment: Alignment.center,
                      child: Text(
                        errorMessage ?? "",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.red,
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
              const SizedBox(height: 22),
              isverifing
                  ? LoadingButton(context)
                  : commonButton(
                      context: context,
                      text: "Verify OTP",
                      onTap: () {
                        if (_loginFormKey.currentState!.validate()) {
                          _verifyotp(
                            context,
                            widget.mobilenumber,
                            _otpController.text,
                          );
                        }
                      },
                    ),
              const SizedBox(height: 22),
              StreamBuilder<int>(
                stream: _timerController.stream,
                initialData: 30,
                builder: (context, snapshot) {
                  int currentSeconds = snapshot.data ?? 30;

                  return Column(
                    children: [
                      Text(
                        currentSeconds == 0
                            ? "Didn’t receive the code?"
                            : "Didn’t receive the code? Resend in ${currentSeconds}s",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: currentSeconds == 0
                              ? Colors.purple
                              : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                          onTap: () {
                            currentSeconds == 0
                                ? _resndotp(
                                    context, widget.mobilenumber, widget.name)
                                : null;
                          },
                          child: currentSeconds == 0
                              ? Text(
                                  "Resend",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: const Color(0xFF006DFF),
                                  ),
                                )
                              : Text(
                                  "Resend",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: AppColor.colorGray,
                                  ),
                                ))
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}
