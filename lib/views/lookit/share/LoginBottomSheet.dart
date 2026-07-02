// import 'dart:async';

// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:makkalcalendar/Providers/Authprovider.dart';
// import 'package:makkalcalendar/Providers/Followprovider.dart';
// import 'package:makkalcalendar/api_services/APIServices.dart';
// import 'package:makkalcalendar/core/res/AppColor.dart';
// import 'package:makkalcalendar/core/res/AppImage.dart';
// import 'package:makkalcalendar/core/utils/AppNavigator.dart';
// import 'package:makkalcalendar/core/utils/Constants.dart';
// import 'package:makkalcalendar/core/utils/Googlesignservice.dart';
// import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
// import 'package:makkalcalendar/core/utils/Support.dart';
// import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
// import 'package:makkalcalendar/hive/Hivekeys.dart';
// import 'package:makkalcalendar/hive/Userhiveservice.dart';
// import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
// import 'package:makkalcalendar/views/MainHomeScreen.dart';
// import 'package:pinput/pinput.dart';
// import 'package:provider/provider.dart';
// import 'package:sms_autofill/sms_autofill.dart';
// import 'package:vibration/vibration.dart';

// class LoginBottomSheet extends StatefulWidget {
//   const LoginBottomSheet({Key? key}) : super(key: key);

//   @override
//   State<LoginBottomSheet> createState() => _LoginBottomSheetState();
// }

// class _LoginBottomSheetState extends State<LoginBottomSheet>
//     with TickerProviderStateMixin, CodeAutoFill {
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _otpController = TextEditingController();

//   final _loginFormKey = GlobalKey<FormState>();
//   final List<Map<String, String>> _countries = [
//     {'name': 'இந்தியா', 'code': '+91', 'flag': '🇮🇳'},
//   ];
//   String? _selectedCountryCode = '+91';
//   late TextEditingController _ttfMobileNumber = TextEditingController();
//   final FocusNode _focusNode = FocusNode();

//   bool isOtpVisible = false;
//   bool isLoading = false;
//   int resendSeconds = 30;
//   Timer? _timer;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   void initState() {
//     super.initState();

//     _animationController =
//         AnimationController(vsync: this, duration: Duration(milliseconds: 400));

//     _fadeAnimation =
//         CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//   }

//   @override
//   void dispose() {
//     cancel();
//     _timer?.cancel();
//     _mobileController.dispose();
//     _otpController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   // 🔥 START RESEND TIMER
//   void startResendTimer() {
//     resendSeconds = 30;
//     _timer?.cancel();

//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       if (resendSeconds == 0) {
//         timer.cancel();
//       } else {
//         setState(() => resendSeconds--);
//       }
//     });
//   }

//   Future<void> googleSignIn() async {
//     setState(() => isLoading = true);
//     // showProgress(context);

//     try {
//       final GoogleSignInAuthentication? user =
//           await LoginService().signInWithGooglecrendial();

//       if (user == null) {
//         throw Exception("Google sign-in cancelled");
//       }

//       debugPrint("Name : ${user.idToken}");
//       // debugPrint("Email: ${user.email}");
//       // debugPrint("Phone: ${user.phoneNumber}");
//       // debugPrint("Photo: ${user.photoURL}");

//       final String deviceId = await getDeviceId();
//       final String fcmToken = Constants.fcmToken ?? "";
//       final String deviceInfo = "";

//       final response = await APIServices().postMobilegooglelogin(
//           user.idToken,
//           // user.email ?? "",
//           // user.phoneNumber ?? "",
//           // user.photoURL ?? "",
//           deviceId,
//           fcmToken,
//           deviceInfo);

//       debugPrint(response.message);
//       context.read<fetchAuthprovider>().fetchProfile();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Google Sign-In failed")),
//       );
//       debugPrint("Google SignIn Error: $e");
//     } finally {
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   Future<void> backupReactionsToHive() async {
//     final box = Hive.box('appbox');
//     bool isbackup = box.get('isbackup');
//     final articlebox = Hive.box('articlereaction');
//     final updatebox = Hive.box('updatereaction');
//     List<Map<String, dynamic>> ariticlereactionList = [];
//     List<Map<String, dynamic>> updatereactionList = [];

//     if (articlebox.isNotEmpty) {
//       Map<String, dynamic> allReactions =
//           Map<String, dynamic>.from(articlebox.toMap());

//       ariticlereactionList = allReactions.entries.map((entry) {
//         return {
//           "postId": entry.key,
//           "reaction": entry.value,
//         };
//       }).toList();
//     }

//     if (updatebox.isNotEmpty) {
//       Map<String, dynamic> allReactions =
//           Map<String, dynamic>.from(updatebox.toMap());

//       updatereactionList = allReactions.entries.map((entry) {
//         return {
//           "postId": entry.key,
//           "reaction": entry.value,
//         };
//       }).toList();
//     }

//     print(ariticlereactionList.length);
//     print(updatereactionList.length);

//     var request = {
//       'updaterequset': updatereactionList,
//       'articlerequest': ariticlereactionList
//     };

//     // try {
//     //   final response = await APIServices().fetchpostbackuplikes(request);

//     //   List<dynamic> data = response['data'];

//     //   final box = Hive.box('updatereaction');

//     //   for (var item in data) {
//     //     int postId = item['postid'];
//     //     String reaction = item['reaction'];

//     //     await box.put(postId, reaction); // auto update if exists
//     //   }
//     //   print("All Reactions Backed Up Successfully");
//     // } catch (e) {
//     //   if (!mounted) return;

//     //   ScaffoldMessenger.of(context).showSnackBar(
//     //     const SnackBar(content: Text("Login failed")),
//     //   );
//     //   debugPrint("Login Error: $e");
//     // }
//   }

//   Future<void> bottompopuplogin(String mobilenumber) async {
//     if (mobilenumber.length != 10) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Enter valid mobile number")),
//       );
//       return;
//     }

//     setState(() => isLoading = true);

//     try {
//       final String deviceId = await getDeviceId();
//       final String fcmToken = Constants.fcmToken ?? "";

//       final response = await APIServices().postMobilehomelogin(
//         mobilenumber,
//         deviceId,
//         fcmToken,
//       );

//       debugPrint("Login response: ${response.message}");

//       if (!mounted) return;
//       print(response.message);
//       // 🔴 User Not Found
//       if (response.message == "usernotfound") {
//         setState(() => isLoading = false);
//         showDoubleButtonPopup(context);
//         return;
//       }

//       // 🟢 Success
//       if (response.message == "userfound") {
//         setState(() {
//           isOtpVisible = true;
//         });

//         // Play animation safely
//         if (!_animationController.isCompleted) {
//           _animationController.forward();
//         }

//         startResendTimer();
//         return;
//       }
//     } catch (e) {
//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Login failed")),
//       );
//       debugPrint("Login Error: $e");
//     } finally {
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }

//   // _verifyotp(
//   //     BuildContext buildContext, String strMobileNumber, String strOTP) async {
//   //   final box = Hive.box('appbox');
//   //   bool isbackup = box.get('isbackup', defaultValue: false);
//   //   var strDeviceId = await getDeviceId();
//   //   var strFCMToken = Constants.fcmToken;
//   //   var strDeviceInfo = "";
//   //   print(strFCMToken);
//   //   print(strOTP);
//   //   print(strMobileNumber);

//   //   APIServices()
//   //       .postMobilenewlikelogin("+91" + strMobileNumber, strOTP.toString(),
//   //           strDeviceId, strFCMToken, strDeviceInfo)
//   //       .then((value) async {
//   //     if (value.code == 200) {
//   //       print(value.message);
//   //       _apiAccessUserInfo();
//   //     } else {
//   //       hideProgress(buildContext);
//   //       Vibration.vibrate();
//   //       failedSnackBar(context: buildContext, strMessage: value.message);
//   //     }
//   //   });
//   // }

//   emptylogin(BuildContext buildContext, String strMobileNumber) async {
//     final box = Hive.box('appbox');
//     bool isbackup = box.get('isbackup', defaultValue: false);
//     var strDeviceId = await getDeviceId();
//     var strFCMToken = Constants.fcmToken;
//     var strDeviceInfo = "";
//     print(strFCMToken);
//     // print(strOTP);
//     print(strMobileNumber);

//     APIServices()
//         .postMobileemptylogin(context, "+91" + strMobileNumber)
//         .then((value) async {
//       if (value.code == 200) {
//         print(value.message);
//         context.read<fetchAuthprovider>().fetchProfile();
//         print(Constants.isLoggedIn);
//         context.read<FollowStore>().initFollowingFromApi();
//         context.read<FollowStore>().initarticleLikeFromApi();
//         context.read<FollowStore>().initpostLikeFromApi();
//       } else {
//         hideProgress(buildContext);
//         Vibration.vibrate();
//         failedSnackBar(context: buildContext, strMessage: value.message);
//       }
//     });
//   }

//   showDoubleButtonPopup(BuildContext context) {
//     showGeneralDialog(
//       context: context,
//       barrierDismissible: false,
//       barrierLabel: "double_btn",
//       barrierColor: Colors.black.withOpacity(0.4),
//       transitionDuration: const Duration(milliseconds: 100),
//       pageBuilder: (context, anim1, anim2) {
//         return Center(
//           child: Material(
//             color: Colors.transparent,
//             child: Container(
//               width: MediaQuery.of(context).size.width * 0.85,
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // 🔔 Title
//                   Container(
//                     height: 50,
//                     width: 50,
//                     decoration: BoxDecoration(
//                         color: AppColor.colorwhite,
//                         border: Border.all(
//                             width: 1, color: AppColor.colorbordercolor),
//                         shape: BoxShape.circle),
//                     child: Image.asset(
//                       AppImage.lookitexcesmarkicon,
//                     ),
//                   ),

//                   const SizedBox(height: 12),

//                   // 📝 Message
//                   Text(
//                     "No account found for this number. Let’s create one to continue.",
//                     textAlign: TextAlign.center,
//                     style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w500,
//                         color: AppColor.colorBlack,
//                         fontSize: 14),
//                   ),

//                   const SizedBox(height: 24),

//                   // 🔘 Buttons
//                   Row(
//                     children: [
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: () {
//                             navigatePop(context);
//                           },
//                           child: Container(
//                             height: 45,
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(10),
//                               color: AppColor.colorboxcolor,
//                               border:
//                                   Border.all(color: AppColor.colorbordercolor),
//                             ),
//                             child: Text(
//                               "Cancel",
//                               style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.w500,
//                                   color: AppColor.colorBlack,
//                                   fontSize: 14),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: () {
//                             navigatePushAndRemoveUntil(context, LoginLookit());
//                           },
//                           child: Container(
//                             height: 45,
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               color: Color(0XFF540C97),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: Text(
//                               "Continue",
//                               style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.w500,
//                                   color: AppColor.colorBlack,
//                                   fontSize: 14),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Future<void> verifyOtp(String otp) async {
//     setState(() => isLoading = true);

//     await Future.delayed(Duration(seconds: 1));

//     var box = Hive.box('appBox');
//     await box.put('isloggedin', true);

//     // await box.put('mobile', _mobileController.text);

//     Navigator.pop(context);
//   }

//   @override
//   void codeUpdated() {
//     _otpController.text = code ?? "";
//     if (code?.length == 4) {
//       verifyOtp(code!);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding:
//           EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//       decoration: BoxDecoration(
//         color: AppColor.colorWhite,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       child: Form(
//         key: _loginFormKey,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             SizedBox(
//               height: 10,
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 15),
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 "Login",
//                 textAlign: TextAlign.left,
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//             SizedBox(
//               height: 10,
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 15),
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 'Phone number',
//                 textAlign: TextAlign.left,
//                 style: GoogleFonts.poppins(
//                     color: AppColor.colorGray,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w400),
//               ),
//             ),
//             // const SizedBox(height: 5),
//             Container(
//               margin: EdgeInsets.symmetric(
//                 horizontal: 15,
//               ),
//               decoration: BoxDecoration(
//                 border:
//                     Border.all(color: AppColor.colorbordercolor, width: 1.0),
//                 borderRadius: BorderRadius.circular(5.0),
//               ),
//               child: IntrinsicHeight(
//                 child: Row(
//                   children: [
//                     // 🇮🇳 FLAG / COUNTRY CODE → 20%
//                     Expanded(
//                       flex: 2, // ✅ 20%
//                       child: DropdownButtonFormField2<String>(
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           isDense: true,
//                           // border: OutlineInputBorder(),
//                           contentPadding:
//                               EdgeInsets.symmetric(vertical: 6, horizontal: 6),
//                         ),
//                         dropdownStyleData: const DropdownStyleData(
//                           padding: EdgeInsets.zero,
//                         ),
//                         iconStyleData: const IconStyleData(
//                           iconSize: 18,
//                         ),

//                         // customButton: Image.asset(
//                         //   AppImage.lookitrightarrow,
//                         //   height: 5,
//                         // ),
//                         buttonStyleData: const ButtonStyleData(
//                           padding: EdgeInsets.zero, // 🔥 important
//                           height: 35,
//                         ),
//                         value: _selectedCountryCode,
//                         items: _countries.map((country) {
//                           return DropdownMenuItem<String>(
//                             value: country['code'],
//                             alignment: Alignment.center, // 🔥 center flag
//                             child: Text(
//                               country['flag'] ?? '',
//                               style: const TextStyle(fontSize: 18),
//                             ),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setState(() => _selectedCountryCode = value);
//                         },
//                       ),
//                     ),

//                     VerticalDivider(
//                       color: AppColor.colorbordercolor,
//                       thickness: 1,
//                       width: 1,
//                     ),

//                     // const SizedBox(width: 10),

//                     // 📱 MOBILE NUMBER → 80%
//                     Expanded(
//                       flex: 8,
//                       child: TextFormField(
//                         controller: _ttfMobileNumber,
//                         keyboardType: TextInputType.phone,
//                         maxLength: 10,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         decoration: const InputDecoration(
//                           hintText: 'Please enter your Mobile Number',
//                           isDense: true,
//                           counterText: "", // 🔥 hide 0/10
//                           contentPadding: EdgeInsets.symmetric(
//                             vertical: 12,
//                             horizontal: 10,
//                           ),
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Mobile Number required';
//                           }
//                           if (value.length != 10) {
//                             return 'Enter valid 10 digit mobile number';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             isOtpVisible
//                 ? Container(
//                     alignment: Alignment.center,
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         SizedBox(height: 20),
//                         Pinput(
//                           length: 4,
//                           controller: _otpController,
//                           onCompleted: (pin) async {
//                             // await _verifyotp(
//                             //   context,
//                             //   _ttfMobileNumber.text,
//                             //   pin,
//                             // );
//                           },
//                           errorText: "Please enter correct OTP",
//                           defaultPinTheme: PinTheme(
//                             width: 55,
//                             height: 55,
//                             textStyle: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: AppColor.colorPrimary,
//                             ),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: AppColor.colorPrimary),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 15),
//                         resendSeconds == 0
//                             ? GestureDetector(
//                                 onTap: () {
//                                   bottompopuplogin(
//                                       _ttfMobileNumber.text.trim());
//                                 },
//                                 child: Text(
//                                   "Resend OTP",
//                                   style: TextStyle(
//                                     color: AppColor.colorPrimary,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               )
//                             : Text(
//                                 "Resend in $resendSeconds sec",
//                                 style: TextStyle(color: Colors.grey),
//                               ),
//                       ],
//                     ),
//                   )
//                 : SizedBox(),

//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 10),
//                     height: 1,
//                     color: AppColor.colorbordercolor,
//                   ),
//                 ),
//                 Text(
//                   "OR",
//                   style: GoogleFonts.poppins(
//                       color: AppColor.colorGray,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500),
//                 ),
//                 Expanded(
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 10),
//                     height: 1,
//                     color: AppColor.colorbordercolor,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             GestureDetector(
//               onTap: () {
//                 googleSignIn();
//               },
//               child: Container(
//                 height: 50,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8),
//                   border:
//                       Border.all(color: AppColor.colorbordercolor, width: 1.0),
//                 ),
//                 margin:
//                     const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
//                 child: isLoading
//                     ? Center(child: CircularProgressIndicator())
//                     : Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Image.asset(AppImage.lookitgoogleicon,
//                               width: 30, height: 30),
//                           const SizedBox(width: 10),
//                           Text("Continue with Google",
//                               style: GoogleFonts.poppins(
//                                   fontSize: 16, fontWeight: FontWeight.w500)),
//                         ],
//                       ),
//               ),
//             ),
//             SizedBox(
//               height: 6,
//             ),
//             GestureDetector(
//               onTap: () {
//                 if (!_loginFormKey.currentState!.validate()) return;

//                 if (isOtpVisible) {
//                   if (_otpController.text.length == 4) {
//                     // _verifyotp(
//                     //     context, _ttfMobileNumber.text, _otpController.text);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("Enter valid OTP")),
//                     );
//                   }
//                 } else {
//                   emptylogin(context, _ttfMobileNumber.text);
//                   // bottompopuplogin(_ttfMobileNumber.text.trim());
//                 }
//               },
//               child: Container(
//                 height: 50,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [
//                       Color.fromARGB(255, 117, 17, 211),
//                       Color.fromARGB(255, 105, 15, 189),
//                       Color(0XFF540C97)
//                     ],
//                   ),
//                   color: Color(0XFF540C97),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Color(0XFFC1AAF0), width: 1.0),
//                 ),
//                 margin:
//                     const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
//                 alignment: Alignment.center,
//                 child: isLoading
//                     ? Center(
//                         child: CircularProgressIndicator(
//                         color: AppColor.colorWhite,
//                       ))
//                     : Text(isOtpVisible ? "Verify OTP" : "Continue",
//                         style: GoogleFonts.poppins(
//                             color: AppColor.colorWhite,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600)),
//               ),
//             ),
//             SizedBox(
//               height: 50,
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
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
    setState(() {
      sendOtpLoading = true;
    });
    var strDeviceId = await getDeviceId();
    var strFCMToken = Constants.fcmToken;
    var strDeviceInfo = await getDeviceInfo();
    print(strDeviceId);
    print(strDeviceInfo);
    print(strFCMToken);

    if (otppin.isEmpty && otppin.length > 5) {
      failedSnackBar(context: context, strMessage: "Enter otp");
    }

    APIServices()
        .postMobilelookit2otpverify(
            strMobileNumber: "+91$strMobileNumber",
            strotp: otppin,
            strFCMToken: strFCMToken,
            deviceinfo: strDeviceInfo,
            deviceid: strDeviceId)
        .then((value) async {
      if (value.code == 200) {
        print(value.message);
        await fetchProfile();
        // await context.read<fetchAuthprovider>().fetchProfile();
        final follow = context.read<FollowStore>();
        await follow.initFollowingFromApi();
        await follow.initarticleLikeFromApi();
        await follow.initpostLikeFromApi();

        setState(() {
          sendOtpLoading = false;
        });
        successSnackBar(context: context, strMessage: value.message);
        Future.delayed(Duration(seconds: 2), () {
          navigatePop(context);
        });
      } else {
        setState(() {
          sendOtpLoading = false;
        });
        Vibration.vibrate();
        navigatePop(context);
        failedSnackBar(context: buildContext, strMessage: value.message);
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
          Container(
            child: Row(
              children: [
                /// Country Code Dropdown
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField2<String>(
                    isExpanded: true,
                    value: _selectedCountryCode,
                    decoration: InputDecoration(
                      counterText: "",
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                      ),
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
                    ),
                    buttonStyleData: const ButtonStyleData(
                      height: 50,
                      padding: EdgeInsets.zero,
                    ),
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    iconStyleData: const IconStyleData(
                      iconSize: 18,
                      icon: Icon(Icons.keyboard_arrow_down),
                    ),
                    items: _countries.map((country) {
                      return DropdownMenuItem<String>(
                        value: country['code'],
                        child: Center(
                          child: Text(
                            country['flag'] ?? '',
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCountryCode = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 8),

                /// Mobile Number Field
                Expanded(
                  flex: 8,
                  child: TextFormField(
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
                          borderSide: const BorderSide(
                            color: Color(0xFF9700B8),
                          ),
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
                            ))),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Mobile Number required";
                      }

                      if (value.length != 10) {
                        return "Enter valid 10 digit mobile number";
                      }

                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: "Enter your name",
              hintStyle: GoogleFonts.poppins(
                color: Colors.black38,
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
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
          const SizedBox(height: 20),
          sendOtpLoading
              ? LoadingButton(context)
              : commonButton(
                  context: context,
                  text: "Continue",
                  onTap: () {
                    if (_loginFormKey.currentState!.validate()) {
                      print("Login / Send OTP Button Clicked");

                      sendOtpApi(
                          mobile: _mobileController.text,
                          name: _nameController.text);
                    }
                  },
                ),
          const SizedBox(height: 15),
        ],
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
        const SizedBox(height: 22),
        sendOtpLoading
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
