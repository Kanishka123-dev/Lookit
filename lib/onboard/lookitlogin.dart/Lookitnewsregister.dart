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
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewverifyotp.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:vibration/vibration.dart';

class Lookitnewregister extends StatefulWidget {
  Lookitnewregister({Key? key}) : super(key: key);

  @override
  _LookitnewregisterState createState() => _LookitnewregisterState();
}

class _LookitnewregisterState extends State<Lookitnewregister> {
  final _loginFormKey = GlobalKey<FormState>();
  final List<Map<String, String>> _countries = [
    {'name': 'இந்தியா', 'code': '+91', 'flag': '🇮🇳'},
  ];
  String? _selectedCountryCode = '+91';
  final FocusNode _focusNode = FocusNode();

  TextEditingController _mobileController = TextEditingController();
  TextEditingController _EmailController = TextEditingController();
  TextEditingController _nameController = TextEditingController();

  bool isOtpVisible = false;
  bool isloading = false;

  _verifyotp(
      {required BuildContext buildContext,
      required String strMobileNumber,
      required String name,
      required String email}) async {
    setState(() {
      isloading = true;
    });
    print(name);
    print(strMobileNumber);

    APIServices()
        .postMobilelookitchecklogin("+91" + strMobileNumber, name, email)
        .then((value) async {
      if (value.status == true) {
        if (value.register == true) {
          setState(() {
            isloading = false;
          });
          successtoast(value.message);
          showSingleContinuePopup(
            context: context,
            onContinue: () {
              navigatePush(
                  context,
                  OtpVerificationScreen(
                    mobilenumber:
                        "${_selectedCountryCode}${_mobileController.text}",
                  ));
            },
          );
        } else {
          setState(() {
            isloading = false;
          });
          successtoast(value.message);
          navigatePush(
              context,
              OtpVerificationScreen(
                mobilenumber:
                    "${_selectedCountryCode}${_mobileController.text}",
              ));
        }
      } else {
        setState(() {
          isloading = false;
        });
        Vibration.vibrate();
        failedSnackBar(context: buildContext, strMessage: value.message);
      }
    });
  }

  showDoubleButtonPopup(
      BuildContext context, String name, String mobile, String email) {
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
                    "Let’s create your account! We will send an OTP to verify your mobile number. Do you want to continue?",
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
                                  fontWeight: FontWeight.w500,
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
                            _verifyotp(
                              buildContext: context,
                              strMobileNumber: _mobileController.text.trim(),
                              name: _nameController.text.trim(),
                              email: _EmailController.text.trim(),
                            );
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
                                  fontWeight: FontWeight.w500,
                                  color: AppColor.colorBlack,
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

  void showSingleContinuePopup({
    required BuildContext context,
    required VoidCallback onContinue,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "single_btn",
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
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: AppColor.colorwhite,
                      border: Border.all(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      AppImage.lookitexcesmarkicon,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "An account is already registered with this mobile number.\n\nTap Continue to verify your OTP and sign in.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        onContinue();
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
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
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

            /// LOGIN FORM
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _loginFormKey,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "Create Your Account",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      textAlign: TextAlign.center,
                      "Join Lookit to explore trending news,articles, and creators.",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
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
                    const SizedBox(height: 8),
                    // Container(
                    //   child: Row(
                    //     children: [
                    //       Expanded(
                    //         flex: 2,
                    //         child: DropdownButtonFormField2<String>(
                    //           isExpanded: true,
                    //           value: _selectedCountryCode,
                    //           decoration: InputDecoration(
                    //             counterText: "",
                    //             contentPadding: const EdgeInsets.symmetric(
                    //               horizontal: 1,
                    //             ),
                    //             enabledBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide:
                    //                   const BorderSide(color: Colors.black26),
                    //             ),
                    //             focusedBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide: const BorderSide(
                    //                 color: Color(0xFF9700B8),
                    //               ),
                    //             ),
                    //           ),
                    //           buttonStyleData: const ButtonStyleData(
                    //             height: 50,
                    //             padding: EdgeInsets.zero,
                    //           ),
                    //           dropdownStyleData: DropdownStyleData(
                    //             maxHeight: 250,
                    //             decoration: BoxDecoration(
                    //               borderRadius: BorderRadius.circular(10),
                    //             ),
                    //           ),
                    //           iconStyleData: const IconStyleData(
                    //             iconSize: 15,
                    //             icon: Icon(Icons.keyboard_arrow_down),
                    //           ),
                    //           items: _countries.map((country) {
                    //             return DropdownMenuItem<String>(
                    //               value: country['code'],
                    //               child: Center(
                    //                 child: Text(
                    //                   country['flag'] ?? '',
                    //                   style: const TextStyle(fontSize: 15),
                    //                 ),
                    //               ),
                    //             );
                    //           }).toList(),
                    //           onChanged: (value) {
                    //             setState(() {
                    //               _selectedCountryCode = value!;
                    //             });
                    //           },
                    //         ),
                    //       ),

                    //       const SizedBox(width: 8),

                    //       /// Mobile Number Field
                    //       Expanded(
                    //         flex: 8,
                    //         child: TextFormField(
                    //           // controller: mobileController,
                    //           keyboardType: TextInputType.phone,
                    //           maxLength: 10,

                    //           inputFormatters: [
                    //             FilteringTextInputFormatter.digitsOnly,
                    //           ],
                    //           style: GoogleFonts.poppins(
                    //             fontSize: 14,
                    //             color: Colors.black,
                    //           ),
                    //           controller: _mobileController,
                    //           decoration: InputDecoration(
                    //             counterText: "",
                    //             hintText: "Phone No.",
                    //             hintStyle: GoogleFonts.poppins(
                    //               color: Colors.black38,
                    //               fontSize: 14,
                    //             ),
                    //             contentPadding: const EdgeInsets.symmetric(
                    //                 horizontal: 12, vertical: 14),
                    //             enabledBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide:
                    //                   const BorderSide(color: Colors.black26),
                    //             ),
                    //             focusedBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide: const BorderSide(
                    //                 color: Color(0xFF9700B8),
                    //               ),
                    //             ),
                    //             errorBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide: const BorderSide(color: Colors.red),
                    //             ),
                    //             focusedErrorBorder: OutlineInputBorder(
                    //               borderRadius: BorderRadius.circular(6),
                    //               borderSide: const BorderSide(color: Colors.red),
                    //             ),
                    //           ),
                    //           validator: (value) {
                    //             if (value == null || value.trim().isEmpty) {
                    //               return "Mobile Number required";
                    //             }

                    //             if (value.length != 10) {
                    //               return "Enter valid 10 digit mobile number";
                    //             }

                    //             return null;
                    //           },
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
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
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Name",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }

                        if (value.length < 3) {
                          return "Name should be at least 3 characters long.";
                        }
                        return null;
                      },
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                      decoration: InputDecoration(
                        hintText: "Enter your name",
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.black38,
                          fontSize: 14,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: Colors.black26),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 184, 0, 0),
                            width: 1.5, // full visible border
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 184, 0, 0),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFF9700B8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Email Address (Optional)",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null; // Optional field
                        }
                        final emailRegex =
                            RegExp(r'^[\w.-]+@([\w-]+\.)+[A-Za-z]{2,}$');
                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Please enter a valid email address";
                        }
                        return null;
                      },
                      controller: _EmailController,
                      decoration: InputDecoration(
                          hintText: "Enter your email address",
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.black38,
                            fontSize: 14,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: Colors.black26),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFF9700B8),
                            ),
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
                          )),
                    ),
                    const SizedBox(height: 26),
                    isloading
                        ? LoadingButton(context)
                        : commonButton(
                            context: context,
                            text: "Create Account",
                            onTap: () {
                              final email = _EmailController.text.trim();
                              final mobile = _mobileController.text.trim();
                              final name = _nameController.text.trim();

                              if (_loginFormKey.currentState!.validate()) {
                                _verifyotp(
                                  buildContext: context,
                                  strMobileNumber:
                                      _mobileController.text.trim(),
                                  name: _nameController.text.trim(),
                                  email: _EmailController.text.trim(),
                                );
                                // showDoubleButtonPopup(
                                //     context, name, mobile, email);
                              }

                              // if (mobile.isEmpty) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Please enter a valid mobile number to continue.",
                              //   );
                              //   return;
                              // }

                              // if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Please enter a valid 10-digit mobile number.",
                              //   );
                              //   return;
                              // }

                              // if (name.isEmpty) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Please enter your name.",
                              //   );
                              //   return;
                              // }

                              // if (name.length < 3) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Name should be at least 3 characters long.",
                              //   );
                              //   return;
                              // }

                              // if (!RegExp(r'^[a-zA-Z]+$').hasMatch(name)) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Name should contain only alphabet letters.",
                              //   );
                              //   return;
                              // }

                              // if (email.isNotEmpty &&
                              //     !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              //         .hasMatch(email)) {
                              //   showsingleButtonPopup(
                              //     context,
                              //     "Please enter a valid email address.",
                              //   );
                              //   return;
                              // }
                            },
                          ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account? ",
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: Text(
                            "Sign In",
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
