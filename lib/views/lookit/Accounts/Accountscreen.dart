import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/onboardingscreen.dart';
import 'package:makkalcalendar/views/Creatersection/Savedposterdetails.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountupdate.dart';
import 'package:makkalcalendar/views/Creatersection/Languageseletionscreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Notificationsetting.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Profileview.dart';
import 'package:makkalcalendar/views/lookit/Accounts/ReferralPage.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Rewardgraph.dart';
import 'package:makkalcalendar/views/lookit/Accounts/settingscreen.dart';

import 'package:makkalcalendar/views/lookit/Accounts/Referlist.dart';
import 'package:makkalcalendar/views/lookit/Calender/listcategories.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';

class Accountscreen extends StatefulWidget {
  const Accountscreen({Key? key}) : super(key: key);

  @override
  _AccountscreenState createState() => _AccountscreenState();
}

class _AccountscreenState extends State<Accountscreen> {
  String username = "";
  String Mobile = "";
  String email = "";
  String referralcode = "";
  int randomIndex = 0;

  @override
  void initState() {
    super.initState();
    randomIndex = Random().nextInt(Constants.profileiamge.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchaccountdetails();
    });
  }

  fetchaccountdetails() async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      print("return");

      if (APIConfig.authToken == "") {
        showLoginBottomSheet() {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const LoginBottomSheet(),
          );
        }

        return;
        // navigatePush(context, LoginLookit());
        // return;
      }

      print("isloggedin");
    }

    _loadProfileData();
  }

  _loadProfileData() async {
    await PreferenceManager.getUserInfo();

    setState(() {
      username = Constants.strUserName;

      Mobile = Constants.strMobileNumber;
      email = Constants.strEmailAddress;
      referralcode = Constants.strReferralCode;
    });
  }

  final List<_SettingsItem> menuItems = [
    _SettingsItem(Icons.person_outline, "Profile"),
    _SettingsItem(Icons.person_outline, "Language Setting"),
    // _SettingsItem(Icons.notifications_none, "Notification"),
    _SettingsItem(Icons.local_offer_outlined, "Referral"),
    _SettingsItem(Icons.save_as, "Saved post"),
    // _SettingsItem(Icons.local_offer_outlined, "Earn Coins"),
    _SettingsItem(Icons.star_border, "Rate app"),
    _SettingsItem(Icons.privacy_tip_outlined, "Privacy Policy"),
    _SettingsItem(Icons.bookmark_border, "Terms & Conditions"),
    _SettingsItem(Icons.feedback_outlined, "Feedback"),
    // _SettingsItem(Icons.delete, "Temporarily Disable Account"),
    // _SettingsItem(Icons.delete_forever_rounded, "Permanently Delete Account"),
    _SettingsItem(Icons.settings_outlined, "Settings"),
    _SettingsItem(Icons.logout, "Logout"),
  ];

  apiAccessTemporarilyDisable(BuildContext context) {
    // showProgress(context);
    // APIServices().getAccessTemporarilyDisable().then((response) {
    //   hideProgress(context);
    //   logout(context: context);
    // });
  }

  apiAccessDeleteAccount(BuildContext context) {
    showProgress(context);
    // APIServices()..then((response) {
    //   hideProgress(context);
    //   logout(context: context);
    // });
  }

  int viewanme = 2;

  @override
  Widget build(BuildContext context) {
    var mainContext = context;
    final listlast = menuItems.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0XFFF6F6F6),
        title: Text(
          "Account",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          formatAccountBar(context, username, Mobile, email),
          SizedBox(
            height: 10,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 13),
                    padding: EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                            color: AppColor.colorbordercolor, width: 0.8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Any optional top content

                        ...menuItems.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final isLast = index == menuItems.length - 1;
                          return Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  if (item.title == "Profile") {
                                    navigatePush(context, Profileview());
                                  } else if (item.title == "Language Setting") {
                                    navigatePush(context, OnboardingPage());
                                    // navigatePush(
                                    //     context, LanguageScreen());
                                  } else if (item.title == "Notification") {
                                    navigatePush(
                                        context, NotificationSetting());
                                  } else if (item.title == "Privacy Policy") {
                                    Uri strURL = Uri.parse(
                                        "https://lookit.mpeoplesnet.com/privacy-policy");
                                    launchURL(strURL);
                                  } else if (item.title ==
                                      "Terms & Conditions") {
                                    Uri strURL = Uri.parse(
                                        "https://lookit.mpeoplesnet.com/terms-and-conditions");
                                    launchURL(strURL);
                                  } else if (item.title == "Rate app") {
                                    final url =
                                        Uri.parse(Constants.playStoreURL);
                                    launchInBrowser(url);
                                  } else if (item.title == "Referral") {
                                    navigatePush(context, ReferralPage());
                                  } else if (item.title == "Earn Coins") {
                                    navigatePush(context, Rewardgraph());
                                  } else if (item.title == "Settings") {
                                    navigatePush(
                                        context,
                                        ListCategories(
                                          strName: "Settings",
                                          strType: "settings",
                                        ));
                                  } else if (item.title == "Saved post") {
                                    navigatePush(context, Savedposterslist());
                                  } else if (item.title ==
                                      "Temporarily Disable Account") {
                                    final url =
                                        Uri.parse(Constants.deleteaccountUrl);
                                    launchInBrowser(url);
                                    // customDoubleButtonPopup(
                                    //     context: context,
                                    //     strTitle: "Temporarily Disable Account",
                                    //     strMessage:
                                    //         "Are you sure you want to temporarily deactivate your account? \n\nIf you deactivate it, your data will be hidden but not deleted and can be restored when you reactivate your account.",
                                    //     yesButtonName: "Yes",
                                    //     noButtonName: "Cancel",
                                    //     yesCallBack: (con) {
                                    //       // apiAccessTemporarilyDisable(context);
                                    //       return null;
                                    //     },
                                    //     noCallBack: (context) {
                                    //       return null;
                                    //     });
                                  } else if (item.title ==
                                      "Permanently Delete Account") {
                                    final url =
                                        Uri.parse(Constants.deleteaccountUrl);
                                    launchInBrowser(url);
                                    // customDoubleButtonPopup(
                                    //     context: context,
                                    //     strTitle: "Permanently Delete Account",
                                    //     strMessage:
                                    //         "Are you sure you want to permanently delete your account? \n\nThis action cannot be undone and all your data will be lost.",
                                    //     yesButtonName: "Yes",
                                    //     noButtonName: "Cancel",
                                    //     yesCallBack: (con) {
                                    //       apiAccessDeleteAccount(context);
                                    //       return null;
                                    //     },
                                    //     noCallBack: (context) {
                                    //       return null;
                                    //     });
                                  } else if (item.title == "Logout") {
                                    customDoubleButtonPopup(
                                      context: mainContext,
                                      strTitle: "Logout",
                                      strMessage:
                                          "Are you sure want to logout?",
                                      yesButtonName: "Yes",
                                      noButtonName: "Cancel",
                                      yesCallBack: (conte) {
                                        PreferenceManager.clearUserInfo();
                                        navigatePushAndRemoveUntil(
                                            mainContext, MainHomeScreen());
                                      },
                                      noCallBack: (context) => null,
                                    );
                                  }
                                },
                                child: Container(
                                  height: 35,
                                  child: Row(
                                    children: [
                                      Icon(item.icon, color: Colors.black87),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: GoogleFonts.poppins(),
                                        ),
                                      ),
                                      const Icon(Icons.arrow_forward_ios,
                                          size: 16, color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ),
                              if (!isLast)
                                const SizedBox(
                                  height: 13,
                                  child: Divider(
                                    color: AppColor.colorbordercolor,
                                    height: 0.3,
                                    indent: 2,
                                    endIndent: 2,
                                  ),
                                ),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  socialIcon(
                      "Lookit",
                      "",
                      "https://www.facebook.com/profile.php?id=61563438916723",
                      "https://youtube.com/@readers_menu?si=PpaBxSaqr7HJBJAE"),
                  const SizedBox(height: 10),
                  socialIcon(
                      "Makkal Naatkaatti",
                      "",
                      "https://www.facebook.com/profile.php?id=61563438916723",
                      "https://www.youtube.com/@Makkalnaatkaati"),
                  Center(
                    child: appText(
                      text:
                          "Version: ${Constants.versionCode}+${Constants.versionId}",
                      style: AppStyle.txtFieldValue.copyWith(fontSize: 10),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showGradientProfileDialog(
  BuildContext context,
  String profileImage,
  String username,
  String mobile,
  String email,
) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "",
    barrierColor: AppColor.colorPrimary.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: Container(
            // margin: const EdgeInsets.symmetric(horizontal: 25),
            // padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              // gradient: const LinearGradient(
              //   colors: [
              //     Color(0xFF6A11CB), // Purple
              //     Color(0xFF2575FC), // Blue
              //   ],
              //   begin: Alignment.topLeft,
              //   end: Alignment.bottomRight,
              // ),
              borderRadius: BorderRadius.circular(25),
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.black.withOpacity(0.25),
              //     blurRadius: 20,
              //     offset: const Offset(0, 10),
              //   )
              // ],
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: SizedBox(
                  width: 250,
                  height: 250,
                  child: CachedNetworkImage(
                    imageUrl: profileImage,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                        Image.asset(AppImage.lookitprofile),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget formatAccountBar(
    BuildContext context, String username, String mobile, String email) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
    decoration: BoxDecoration(
      color: const Color(0XFFF6F6F6),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 4),
        )
      ],
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(12),
        bottomRight: Radius.circular(12),
      ),
      border: Border(
        bottom: BorderSide(
          color: AppColor.colorbordercolor,
          width: 1.0,
        ),
      ),
    ),
    child: Row(
      children: [
        /// 👤 USER DETAILS
        Expanded(
          flex: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username.isEmpty ? "Guest User" : username,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: GoogleFonts.anekTamil(
                  fontSize: 16,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mobile,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: GoogleFonts.anekTamil(
                  fontSize: 13,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                email,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: GoogleFonts.anekTamil(
                  fontSize: 13,
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 15),

        /// 🖼 PROFILE IMAGE
        ClipOval(
          child: SizedBox(
            width: 90,
            height: 90,
            child: GestureDetector(
              onTap: () {
                showGradientProfileDialog(
                    context, Constants.strprofileicon, username, mobile, email);
              },
              child: CachedNetworkImage(
                imageUrl: Constants.strprofileicon,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 400),
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => Image.asset(
                  AppImage.lookitprofile,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// formataccountbar(String username, String mobile, String email) {
//   return Container(
//       height: 120,
//       padding: EdgeInsets.symmetric(horizontal: 20.0),
//       decoration: BoxDecoration(
//         color: Color(0XFFF6F6F6),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(12),
//           bottomRight: Radius.circular(12),
//         ),
//         border: Border(
//           bottom: BorderSide(
//             color: AppColor.colorbordercolor,
//             width: 1.0,
//           ),
//         ),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//               flex: 2,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(height: 10),
//                   Text(
//                     username,
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                     style: GoogleFonts.anekTamil(
//                         fontSize: 15,
//                         color: AppColor.colorBlack,
//                         fontWeight: FontWeight.w700),
//                   ),
//                   Text(
//                     mobile,
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                     style: GoogleFonts.anekTamil(
//                         fontSize: 13,
//                         color: AppColor.colorBlack,
//                         fontWeight: FontWeight.w500),
//                   ),
//                   Text(
//                     email,
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                     style: GoogleFonts.anekTamil(
//                         fontSize: 13,
//                         color: AppColor.colorBlack,
//                         fontWeight: FontWeight.w500),
//                   ),
//                 ],
//               )),
//           Expanded(
//               flex: 1,
//               child: Container(
//                 width: 100,
//                 height: 105,
//                 child: ClipOval(
//                   child: CachedNetworkImage(
//                     imageUrl: Constants.strprofileicon,

//                     fit: BoxFit.cover,

//                     // ✨ Fade-in effect
//                     fadeInDuration: const Duration(milliseconds: 500),

//                     // 🌊 Shimmer loading
//                     placeholder: (context, url) => Container(
//                       width: 100,
//                       height: 100,
//                       decoration: const BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.grey,
//                       ),
//                       child: const Center(
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       ),
//                     ),

//                     // ❌ Error fallback
//                     errorWidget: (context, url, error) => Image.asset(
//                       width: 100,
//                       height: 100,
//                       AppImage.lookitprofile,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               ))
//         ],
//       ));
// }

socialIcon(String tilte, String fblink, String instaLink, String youbeLink) {
  return Container(
      height: 110,
      width: double.infinity,
      padding: EdgeInsets.all(15),
      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColor.colorbordercolor,
          width: 0.8,
        ),
        // shape: BoxShape.circle,
        color: AppColor.colorboxcolor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Follow Us $tilte",
            style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColor.colorBlack,
                fontWeight: FontWeight.w500),
          ),
          SizedBox(
            height: 5,
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  Uri strURL = Uri.parse(fblink);
                  launchURL(strURL);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                          width: 1, color: AppColor.colorbordercolor),
                      shape: BoxShape.circle),
                  padding: EdgeInsets.all(10),
                  child: Image.asset(
                    "assets/images/categoryicon/readerins.webp",
                    height: 24,
                    width: 24,
                  ),
                ),
              ),
              SizedBox(
                width: 20,
              ),
              InkWell(
                onTap: () {
                  Uri strURL = Uri.parse(instaLink);
                  launchURL(strURL);
                },
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border:
                        Border.all(width: 1, color: AppColor.colorbordercolor),
                  ),
                  child: Image.asset(
                    AppImage.lookitfbicon,
                    height: 24,
                    width: 24,
                  ),
                ),
              ),
              SizedBox(
                width: 20,
              ),
              InkWell(
                onTap: () {
                  Uri strURL = Uri.parse(youbeLink);
                  launchURL(strURL);
                },
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border:
                        Border.all(width: 1, color: AppColor.colorbordercolor),
                  ),
                  child: Image.asset(
                    "assets/images/categoryicon/readeryt.webp",
                    height: 24,
                    width: 24,
                  ),
                ),
              ),
            ],
          )
        ],
      ));
}

class _SettingsItem {
  final IconData icon;
  final String title;

  _SettingsItem(this.icon, this.title);
}

// Expanded(
//     child: ListView.separated(
//   shrinkWrap: true,
//   // physics: const NeverScrollableScrollPhysics(),
//   padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
//   itemCount: menuItems.length,
//   separatorBuilder: (_, __) => SizedBox(height: 13),
//   itemBuilder: (context, index) {
//     final item = menuItems[index];
//     return InkWell(
//         onTap: () {
//           if (item.title == "Accounts") {
//             navigatePush(context, Accountupdate());
//           } else if (item.title == "Notification") {
//             navigatePush(context, PushNotificationSettingScreen());
//           } else if (item.title == "Privacy Policy") {
//             Uri strURL = Uri.parse(
//                 "https://makkalcalendar.mpeoples.in/privacy-policy");
//             launchURL(strURL);
//           } else if (item.title == "Terms & Conditions") {
//             Uri strURL = Uri.parse(
//                 "https://makkalcalendar.mpeoples.in/terms-conditions");
//             launchURL(strURL);
//           } else if (item.title == "Rate app") {
//             final url = Uri.parse(Constants.playStoreURL);
//             launchInBrowser(url);
//           } else if (item.title == "Referral") {
//             navigatePush(context, ReferAndEarnPage());
//           } else if (item.title == "Earn Coins") {
//             navigatePush(context, Rewardgraph());
//           } else if (item.title == "Logout") {
//             customDoubleButtonPopup(
//                 context: mainContext,
//                 strTitle: "Logout",
//                 strMessage: "Are you sure want to logout?",
//                 yesButtonName: "Yes",
//                 noButtonName: "Cancel",
//                 yesCallBack: (conte) {
//                   PreferenceManager.clearUserInfo();
//                   navigatePushAndRemoveUntil(
//                       mainContext, MainHomeScreen());
//                 },
//                 noCallBack: (context) {
//                   return null;
//                 });
//           }
//         },
//         child: Container(
//           height: 35,
//           child: Row(
//             children: [
//               Icon(item.icon, color: Colors.black87),
//               SizedBox(width: 16),
//               Expanded(
//                 child: Text(
//                   item.title,
//                   style: AppStyle.textStyleNormal.copyWith(
//                       fontSize: 15, color: AppColor.colorBlack),
//                 ),
//               ),
//               Icon(Icons.arrow_forward_ios,
//                   size: 16, color: Colors.black54),
//             ],
//           ),
//         ));
//   },
// )),

centertext(String text, String mobile, String referralcode, int fontsize) {
  return Center(
    child: Column(
      children: [
        Text(
          text,
          style: AppStyle.textStyleSemiBold.copyWith(
            fontSize: fontsize.toDouble(), // or fontsize if it's already double
            color: AppColor.colorBlack,
          ),
        ),
      ],
    ),
  );
}
