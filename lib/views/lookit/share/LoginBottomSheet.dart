import 'dart:async';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewsregister.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import 'package:sms_autofill/sms_autofill.dart';

class LoginBottomSheet extends StatefulWidget {
  const LoginBottomSheet({
    super.key,
  });

  @override
  State<LoginBottomSheet> createState() => _LoginnewBottomSheetState();
}

class _LoginnewBottomSheetState extends State<LoginBottomSheet>
    with TickerProviderStateMixin, CodeAutoFill {
  final _loginFormKey = GlobalKey<FormState>();
  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91', 'flag': '🇮🇳'},
  ];
  String? _selectedCountryCode = '+91';
  final FocusNode _focusNode = FocusNode();
  bool iserror = false;
  bool verifyotp = false;
  String? errorMessage;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool showOtp = false;
  bool sendOtpLoading = false;

  Future<void> sendOtpApi({
    required String name,
    required String mobile,
  }) async {
    print(name);
    print(mobile);
    setState(() {
      sendOtpLoading = true;
    });

    APIServices()
        .postMobilelookit2login("+91" + mobile, name, "")
        .then((value) async {
      if (value.code == 200) {
        print(value.message);
        successSnackBar(context: context, strMessage: value.message);
        startTimer();
        setState(() {
          showOtp = true;
          sendOtpLoading = false;
        });
        // navigatePush(
        //     context,
        //     OtpVerificationScreen(
        //       mobilenumber: "${_selectedCountryCode}${_mobileController.text}",
        //       name: name,
        //     ));
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: value.message);
        setState(() {
          showOtp = false;
          sendOtpLoading = false;
        });
      }
    });
  }

  Future<void> bottompopuplogin(String mobilenumber) async {
    setState(() => sendOtpLoading = true);
    try {
      final String deviceId = await getDeviceId();
      final String fcmToken = Constants.fcmToken ?? "";
      final response = await APIServices().postMobilehomelogin(
        mobilenumber,
        deviceId,
        fcmToken,
      );

      debugPrint("Login response: ${response.message}");

      if (!mounted) return;
      print(response.message);
      // 🔴 User Not Found
      if (response.message == "usernotfound") {
        setState(() => sendOtpLoading = false);
        showDoubleButtonPopup(context);
        return;
      }

      if (response.message == "userfound") {
        setState(() => showOtp = true);
        return;
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login failed")),
      );
      debugPrint("Login Error: $e");
    } finally {
      if (mounted) {
        setState(() => sendOtpLoading = false);
      }
    }
  }

  showDoubleButtonPopup(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "double_btn",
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
                    "No account found for this number. Let’s create one to continue.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack,
                        fontSize: 14),
                  ),

                  const SizedBox(height: 24),

                  // 🔘 Buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColor.colorboxcolor,
                              border:
                                  Border.all(color: AppColor.colorbordercolor),
                            ),
                            child: Text(
                              "Cancel",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.colorBlack,
                                  fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            navigatePop(context);
                            navigatePush(context, Lookitnewregister());
                          },
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF820093),
                                  Color(0xFFD414F5),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "Continue",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.colorwhite,
                                  fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Future<void> verifyOtp() async {
  //   if (otpController.text.trim().length != 6) {
  //     return;
  //   }

  //   FocusScope.of(context).unfocus();

  //   setState(() => verifyOtpLoading = true);
  // }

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
      verifyotp = true;
    });

    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = await getDeviceInfo();
    print(strDeviceId);
    print(strFCMToken);

    APIServices()
        .postMobilelookit2otpverify(
            strMobileNumber: "+91$strMobileNumber",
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
          verifyotp = false;
        });
        successtoast(value.message);
        // await context.read<fetchAuthprovider>().fetchProfile();

        Future.delayed(Duration(seconds: 2), () {
          navigatePop(context);
        });
      } else if (value.code == 500) {
        setState(() {
          iserror = true;
          verifyotp = false;
          errorMessage = value.message;
        });
        Vibration.vibrate();
      }
    });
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

  final StreamController<int> _timerController =
      StreamController<int>.broadcast();

  Timer? _timer;

  int seconds = 30;

  /// START TIMER
  void startTimer() {
    /// reset value
    seconds = 30;

    /// add initial value
    _timerController.add(seconds);

    /// cancel old timer
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (seconds > 0) {
          seconds--;

          /// update stream
          _timerController.add(seconds);
        } else {
          timer.cancel();
        }
      },
    );
  }

  @override
  void codeUpdated() {
    print("OTP Code: $code");
    listenForCode();
  }

  @override
  void dispose() {
    cancel();
    _timer?.cancel();
    _nameController.dispose();
    _mobileController.dispose();

    _otpController.dispose();
    // _animationController.dispose();
    super.dispose();
  }

  final TextEditingController _otpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight * (showOtp ? 0.50 : 0.50),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                width: 45,
                height: 5,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: showOtp ? otpView() : loginView(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget loginView() {
    return Form(
      key: _loginFormKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          key: const ValueKey("loginView"),
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            Text(
              "Login Screen",
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Welcome Back",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Phone No.",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.black,
              ),
              decoration: InputDecoration(
                prefixIcon: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      '🇮🇳',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                counterText: "",
                hintText: "Phone No.",
                hintStyle: GoogleFonts.poppins(
                  color: Colors.black38,
                  fontSize: 14,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Colors.black26),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF9700B8)),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 184, 0, 0),
                    width: 1.5,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 184, 0, 0),
                    width: 1.5,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Mobile number is required";
                }
                if (value.length != 10) {
                  return "Enter valid 10 digit mobile number";
                }
                return null;
              },
            ),
            // Container(
            //   child: Row(
            //     children: [
            /// Country Code Dropdown
            // Expanded(
            //   flex: 2,
            //   child: DropdownButtonFormField2<String>(
            //     isExpanded: true,
            //     value: _selectedCountryCode,
            //     decoration: InputDecoration(
            //       counterText: "",
            //       contentPadding: const EdgeInsets.symmetric(
            //         horizontal: 6,
            //       ),
            //       enabledBorder: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(6),
            //         borderSide: const BorderSide(color: Colors.black26),
            //       ),
            //       focusedBorder: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(6),
            //         borderSide: const BorderSide(
            //           color: Color(0xFF9700B8),
            //         ),
            //       ),
            //     ),
            //     buttonStyleData: const ButtonStyleData(
            //       height: 50,
            //       padding: EdgeInsets.zero,
            //     ),
            //     dropdownStyleData: DropdownStyleData(
            //       maxHeight: 250,
            //       decoration: BoxDecoration(
            //         borderRadius: BorderRadius.circular(10),
            //       ),
            //     ),
            //     iconStyleData: const IconStyleData(
            //       iconSize: 18,
            //       icon: Icon(Icons.keyboard_arrow_down),
            //     ),
            //     items: _countries.map((country) {
            //       return DropdownMenuItem<String>(
            //         value: country['code'],
            //         child: Center(
            //           child: Text(
            //             country['flag'] ?? '',
            //             style: const TextStyle(fontSize: 20),
            //           ),
            //         ),
            //       );
            //     }).toList(),
            //     onChanged: (value) {
            //       setState(() {
            //         _selectedCountryCode = value!;
            //       });
            //     },
            //   ),
            // ),

            // const SizedBox(width: 8),

            /// Mobile Number Field
            // Expanded(
            //   flex: 8,
            //   child:

            // ),
            //     ],
            //   ),
            // ),

            // const SizedBox(height: 10),
            // Align(
            //   alignment: Alignment.centerLeft,
            //   child: Text(
            //     "Name",
            //     style: GoogleFonts.poppins(
            //       fontSize: 11,
            //       color: Colors.black87,
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 6),
            // TextFormField(
            //   controller: _nameController,
            //   validator: (value) {
            //     if (value == null || value.isEmpty) {
            //       return 'Please enter your name';
            //     }
            //     return null;
            //   },
            //   decoration: InputDecoration(
            //     hintText: "Enter your name",
            //     hintStyle: GoogleFonts.poppins(
            //       color: Colors.black38,
            //       fontSize: 14,
            //     ),
            //     contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            //     enabledBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(6),
            //       borderSide: const BorderSide(color: Colors.black26),
            //     ),
            //     errorBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(6),
            //       borderSide: const BorderSide(
            //         color: Color.fromARGB(255, 184, 0, 0),
            //         width: 1.5, // full visible border
            //       ),
            //     ),
            //     focusedErrorBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(6),
            //       borderSide: const BorderSide(
            //         color: Color.fromARGB(255, 184, 0, 0),
            //         width: 1.5,
            //       ),
            //     ),
            //     focusedBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(6),
            //       borderSide: const BorderSide(
            //         color: Color(0xFF9700B8),
            //       ),
            //     ),
            //   ),
            // ),
            const SizedBox(height: 20),
            sendOtpLoading
                ? LoadingButton(context)
                : commonButton(
                    context: context,
                    text: "Continue",
                    onTap: () {
                      if (_loginFormKey.currentState!.validate()) {
                        print("Login / Send OTP Button Clicked");
                        bottompopuplogin(_mobileController.text);

                        // sendOtpApi(
                        //     mobile: _mobileController.text,
                        //     name: _nameController.text);
                      }
                    },
                  ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget otpView() {
    return Column(
      key: const ValueKey("otpView"),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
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
              "Code sent to ${_mobileController.text}",
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () {
                setState(() {
                  showOtp = false;
                });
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
          onCompleted: (pin) async {
            await _verifyotp(
              context,
              _mobileController.text,
              pin,
            );
          },
          errorText: "Please enter correct OTP",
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
        verifyotp
            ? LoadingButton(context)
            : commonButton(
                context: context,
                text: "Verify OTP",
                onTap: () {
                  _verifyotp(
                    context,
                    _mobileController.text,
                    _otpController.text,
                  );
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
                    color: currentSeconds == 0 ? Colors.purple : Colors.black54,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                    onTap: () {
                      _resndotp(context, _mobileController.text,
                          _nameController.text);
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
    );
  }

  Widget commonButton({
    required BuildContext context,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF820093),
              Color(0xFFD414F5),
            ],
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          validator: validator,
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Colors.deepPurple,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
