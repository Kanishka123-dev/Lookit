import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewsregister.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewverifyotp.dart';
import 'package:makkalcalendar/views/Creatersection/CreaterForm.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:vibration/vibration.dart';

class Lookitnewslogin extends StatefulWidget {
  Lookitnewslogin({Key? key}) : super(key: key);

  @override
  _LookitnewsloginState createState() => _LookitnewsloginState();
}

class _LookitnewsloginState extends State<Lookitnewslogin>
    with TickerProviderStateMixin {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();

  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91', 'flag': '🇮🇳'},
  ];
  String? _selectedCountryCode = '+91';
  late TextEditingController _ttfMobileNumber = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool isOtpVisible = false;
  bool isLoading = false;
  int resendSeconds = 30;
  Timer? _timer;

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

  bool isloading = false;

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

  Future<void> bottompopuplogin(String mobilenumber) async {
    setState(() => isloading = true);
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
        setState(() => isLoading = false);
        showDoubleButtonPopup(context);
        return;
      }

      // 🟢 Success
      if (response.message == "userfound") {
        navigatePush(
            context,
            OtpVerificationScreen(
              mobilenumber: "${_selectedCountryCode}${_mobileController.text}",
            ));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login failed")),
      );
      debugPrint("Login Error: $e");
    } finally {
      if (mounted) {
        setState(() => isloading = false);
      }
    }
  }

  _verifyotp(
      BuildContext buildContext, String strMobileNumber, String name) async {
    print(name);
    print(strMobileNumber);

    setState(() {
      isLoading = true;
    });

    APIServices()
        .postMobilelookit2login("+91" + strMobileNumber, name, "")
        .then((value) async {
      if (value.code == 200) {
        print(value.message);

        setState(() {
          isLoading = false;
        });
        successtoast(value.message);

        navigatePush(
            context,
            OtpVerificationScreen(
                mobilenumber:
                    "${_selectedCountryCode}${_mobileController.text}"));
      } else {
        setState(() {
          isLoading = false;
        });
        Vibration.vibrate();
        failedtoast(value.message);
      }
    });
  }

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  void initState() {
    super.initState();

    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));

    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mobileController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isToggle = Constants.Applanguage == "English" ? false : true;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: WaveClipper(),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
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
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          backButton(
                            onTap: () {
                              navigatePop(context);
                            },
                          ),
                          GlassToggleButton(
                            value: isToggle,
                            onChanged: (value) {
                              setState(() {
                                isToggle = value;
                              });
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _loginFormKey,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "Login Screen",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Welcome Back",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 22),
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
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: Colors.black26),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide:
                              const BorderSide(color: Color(0xFF9700B8)),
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

                    //     if (value.length < 3) {
                    //       return "Name should be at least 3 characters long.";
                    //     }
                    //     return null;
                    //   },
                    //   inputFormatters: [
                    //     FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                    //   ],
                    //   decoration: InputDecoration(
                    //     hintText: "Enter your name",
                    //     hintStyle: GoogleFonts.poppins(
                    //       color: Colors.black38,
                    //       fontSize: 14,
                    //     ),
                    //     contentPadding:
                    //         const EdgeInsets.symmetric(horizontal: 10),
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
                    const SizedBox(height: 26),
                    isloading
                        ? LoadingButton(context)
                        : commonButton(
                            context: context,
                            text: "Continue",
                            onTap: () {
                              final mobile = _mobileController.text.trim();
                              // final name = _nameController.text.trim();

                              if (_loginFormKey.currentState!.validate()) {
                                print("Login / Send OTP Button Clicked");
                                bottompopuplogin(mobile);
                              }
                            },
                          ),
                    const SizedBox(height: 28),
                    // orDivider(),
                    // const SizedBox(height: 22),
                    // outlineButton(
                    //   text: "Continue with Google",
                    //   icon: "G",
                    //   iconColor: const Color(0xFF1677FF),
                    //   onTap: () {},
                    // ),
                    // const SizedBox(height: 20),
                    // whatsappButton(
                    //   text: "Continue with WhatsApp",
                    //   onTap: () {},
                    // ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don’t have an account? ",
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () {
                            navigatePush(context, Lookitnewregister());
                          },
                          child: Text(
                            "Create Account",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: const Color(0xFF006DFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    orDivider(),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        navigatePushAndRemoveUntil(context, Mainpage());
                      },
                      child: Text(
                        "Continue as Guest",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: const Color(0xFF263C46),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    final baseHeight = size.height - 30;

    path.lineTo(0, baseHeight);

    /// 1 - UP
    path.cubicTo(
      size.width * 0.06,
      baseHeight - 25,
      size.width * 0.12,
      baseHeight - 25,
      size.width * 0.18,
      baseHeight,
    );

    /// 2 - DOWN
    path.cubicTo(
      size.width * 0.24,
      baseHeight + 25,
      size.width * 0.30,
      baseHeight + 25,
      size.width * 0.36,
      baseHeight,
    );

    /// 3 - UP
    path.cubicTo(
      size.width * 0.42,
      baseHeight - 25,
      size.width * 0.48,
      baseHeight - 25,
      size.width * 0.54,
      baseHeight,
    );

    /// 4 - DOWN
    path.cubicTo(
      size.width * 0.60,
      baseHeight + 25,
      size.width * 0.66,
      baseHeight + 25,
      size.width * 0.72,
      baseHeight,
    );

    /// 5 - UP
    path.cubicTo(
      size.width * 0.78,
      baseHeight - 25,
      size.width * 0.84,
      baseHeight - 25,
      size.width * 0.90,
      baseHeight,
    );

    /// 6 - DOWN
    path.cubicTo(
      size.width * 0.98,
      baseHeight + 25,
      size.width,
      baseHeight + 25,
      size.width,
      baseHeight,
    );

    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

BoxDecoration inputDecoration() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(6),
    border: Border.all(color: Colors.black26),
  );
}

InputDecoration fieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.poppins(
      color: Colors.black38,
      fontSize: 14,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Colors.black26),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: Color(0xFF9700B8)),
    ),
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

Widget LoadingButton(
  BuildContext context,
) {
  return Container(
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
        child: CircularProgressIndicator(
          strokeWidth: 0.7,
          color: Colors.white,
        ),
      ));
}

Widget outlineButton({
  required String text,
  required String icon,
  required Color iconColor,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 36,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.black26),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            icon,
            style: GoogleFonts.poppins(
              color: iconColor,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: const Color(0xFF006DFF),
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget whatsappButton({
  required String text,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 36,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF138F43),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
      ),
    ),
  );
}

Widget orDivider() {
  return Row(
    children: [
      const Expanded(child: Divider(color: Colors.black12)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          "Or",
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ),
      const Expanded(child: Divider(color: Colors.black12)),
    ],
  );
}

Widget glassBackButton({
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.18),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: const Icon(
        Icons.chevron_left_rounded,
        color: Colors.white,
        size: 24,
      ),
    ),
  );
}
