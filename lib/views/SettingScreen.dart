import 'package:makkalcalendar/views/service_provider/ServiceBookingUserHistoryScreen.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileCreateUpdateScreen.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileViewScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/res/AppColor.dart';
import '../../core/res/AppImage.dart';
import '../../core/res/AppStyle.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../Faq.dart';
import '../Invitebonus.dart';
import '../Referrals.dart';
import '../api_services/APIServices.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../core/widgets/WidgetPopup.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/WidgetText.dart';
import '../onboard/LoginScreen.dart';
import '../onboard/ProfileScreen.dart';
import '../onboard/RegisterScreen.dart';
import 'AnmekaPathipu/AnmekaPathipukalScreen.dart';
import 'AnmekaPathipu/AnmekaPathivalarScreen.dart';
import 'MainHomeScreen.dart';
import 'PushNotificationSettingScreen.dart';
import 'family_members/MyFamilyListScreen.dart';

class SettingScreen extends StatefulWidget {
  SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool isLoading = false;
  bool isPushEnabled = true;
  bool isKatturaiOpen = false;
  bool isThokupuOpen = false;

  @override
  void initState() {
    PreferenceManager.getUserInfo();
    PreferenceManager.isLoggedIn().then((value) async {
      setState(() {
        Constants.isLoggedIn = value;
      });
    });
    PreferenceManager.isNotificationEnabled().then((value) async {
      setState(() {
        isPushEnabled = value;
      });
    });
    super.initState();
  }

  apiAccessUserInfo(BuildContext context) {
    showProgress(context);
    APIServices().getAccessUserInfo().then((value) async {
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

        // if (Constants.userInfo.onBoarding == "0" ||
        //     Constants.userInfo.onBoarding == "") {
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(builder: (context) => const RegisterScreen()),
        //   );
        // } else if (Constants.userInfo.name == "") {
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(builder: (context) => const ProfileScreen()),
        //   );
        // }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var mainContext = context;
    var profileMenu = [];
    profileMenu = [
      "சுயவிவரத்தைத் திருத்து",
      "புஷ் அறிவிப்பு",
      "குடும்ப உறுப்பினர்கள் (ஜோதிடம்)",
      "எனது முன்பதிவுகள்",
      "பரிந்துரைகள்",
      'அழைப்பின் போனஸ்',
    ];

    var serviceMenu = [];
    serviceMenu = [
      "ஜோதிடம்",
      "மனையடி சாஸ்திரம்",
      "ஆன்மீக பதிவாளர்",
      "எனது பதிப்புகள்"
    ];

    var settingMenu = [
      "எங்களை பற்றி",
      "விதிமுறைகள் & நிபந்தனைகள்",
      "தனியுரிமைக் கொள்கை",
      "எங்களை மதிப்பிடுங்கள்",
      "அடிக்கடி கேட்கப்படும் கேள்விகள்",
      "Temporarily Disable Account",
      "Permanently Delete Account",
    ];

    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          centerTitle: true,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
            onPressed: () {
              navigatePop(context);
            },
          )),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Constants.isLoggedIn) ...[
              Material(
                child: InkWell(
                  onTap: () {
                    navigatePush(context, const ProfileScreen());
                  },
                  child: Container(
                    width: MediaQuery.sizeOf(context).width,
                    padding: const EdgeInsets.all(16),
                    decoration: AppStyle.cardDecoration,
                    child: Row(
                      children: [
                        showCircularImage(
                            context: context,
                            height: 50,
                            width: 50,
                            placeholder: AppImage.imgUserPlaceHolder,
                            imageURL: Constants.strUserImage,
                            border: false),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              appText(
                                text: "${Constants.strUserName}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyle.textStyleBold
                                    .copyWith(fontSize: 16),
                              ),
                              appText(
                                text: Constants.strMobileNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyle.textStyleNormal
                                    .copyWith(fontSize: 12),
                              )
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColor.colorGray,
                        )
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 15,
              ),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!Constants.isLoggedIn) ...[
                  Container(
                    decoration: AppStyle.cardDecoration,
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        appText(
                            text:
                                "உங்களுக்காக கணக்கை உருவாக்க விரும்புகிறீர்களா?",
                            style: AppStyle.txtTitle.copyWith(fontSize: 20)),
                        SizedBox(height: 10),
                        const Text(
                          'எங்கள் சேவையை பயன்படுத்துவதற்கு பதிவு செய்யவும். உங்கள் தகவல்களைப் பதிவு செய்யவும். உங்கள் பதிவு எங்களுக்கான முன்னுரிமை, மேலும் உங்களுக்கு சிறந்த மற்றும் தனிப்பட்ட அனுபவத்தை வழங்க உதவுகிறது. உங்கள் தகவல்களைப் பதிவு செய்த பிறகு, எங்களின் அனைத்து சிறப்பான அம்சங்களையும் பயனுள்ள முறையில் அணுகலாம். உங்கள் ஒத்துழைப்பிற்கும், ஆர்வத்திற்கும் நன்றி!',
                          style: TextStyle(
                              fontFamily: 'Bamini,Sans-serif',
                              fontSize: 12,
                              color: AppColor.colorGrayDark),
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 20),
                        InkWell(
                          onTap: () {
                            navigatePushAndRemoveUntil(context, LoginScreen());
                            // WidgetsBinding.instance.addPostFrameCallback((_) {
                            //   showDialog(
                            //     context: context,
                            //     builder: (BuildContext context) {
                            //       return AlertDialog(
                            //         backgroundColor: Colors.white,
                            //         title: Column(
                            //           children: [
                            //             Row(
                            //                 mainAxisAlignment:
                            //                     MainAxisAlignment.end,
                            //                 children: [
                            //                   InkWell(
                            //                     onTap: () {
                            //                       Navigator.pop(context);
                            //                     },
                            //                     child: SvgPicture.asset(
                            //                       AppImage.ic_cross_circle,
                            //                       height: 30,
                            //                     ),
                            //                   )
                            //                 ]),
                            //             Image.asset(
                            //               'assets/default_image.png',
                            //               height: 90,
                            //             ),
                            //             const SizedBox(height: 10),
                            //             const Text(
                            //               'எங்கள் சேவையை பயன்படுத்துவதற்கு பதிவு செய்யவும். உங்கள் தகவல்களைப் பதிவு செய்யவும். உங்கள் பதிவு எங்களுக்கான முன்னுரிமை, மேலும் உங்களுக்கு சிறந்த மற்றும் தனிப்பட்ட அனுபவத்தை வழங்க உதவுகிறது. உங்கள் தகவல்களைப் பதிவு செய்த பிறகு, எங்களின் அனைத்து சிறப்பான அம்சங்களையும் பயனுள்ள முறையில் அணுகலாம். உங்கள் ஒத்துழைப்பிற்கும், ஆர்வத்திற்கும் நன்றி!',
                            //               style: TextStyle(
                            //                   fontFamily: 'Bamini,Sans-serif',
                            //                   fontSize: 13,
                            //                   color: Colors.black,
                            //                   fontWeight: FontWeight.bold),
                            //               textAlign: TextAlign.start,
                            //             ),
                            //           ],
                            //         ),
                            //         actions: <Widget>[
                            //           Padding(
                            //             padding: const EdgeInsets.only(top: 10),
                            //             child: Center(
                            //               child: Container(
                            //                 width: MediaQuery.of(context)
                            //                     .size
                            //                     .width,
                            //                 decoration: BoxDecoration(
                            //                     border: Border.all(
                            //                         color:
                            //                             AppColor.colorPrimary),
                            //                     color: AppColor.colorPrimary,
                            //                     borderRadius:
                            //                         BorderRadius.circular(5)),
                            //                 child: TextButton(
                            //                   child: const Text(
                            //                     'உள்நுழைதல்',
                            //                     style: TextStyle(
                            //                         color: Colors.white),
                            //                   ),
                            //                   onPressed: () {

                            //                   },
                            //                 ),
                            //               ),
                            //             ),
                            //           ),
                            //         ],
                            //       );
                            //     },
                            //   );
                            // });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: AppColor.colorPrimary),
                                borderRadius: BorderRadius.circular(5),
                                color: AppColor.colorPrimary),
                            padding: EdgeInsets.all(10),
                            child: appText(
                                text: "உள்நுழைதல்",
                                style: AppStyle.txtTitle
                                    .copyWith(color: AppColor.colorWhite)),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  )
                ],
                if (Constants.isLoggedIn) ...[
                  const SizedBox(height: 15),
                  appText(
                    text: " Account",
                    style: AppStyle.txtTitle
                        .copyWith(fontSize: 16, color: AppColor.colorTextDark),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: MediaQuery.sizeOf(context).width,
                    decoration: AppStyle.cardDecoration,
                    padding: const EdgeInsets.all(2),
                    child: ListView.separated(
                      itemCount: profileMenu.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Material(
                          color: AppColor.colorWhite,
                          child: InkWell(
                            onTap: () {
                              if (profileMenu[index] ==
                                  "சுயவிவரத்தைத் திருத்து") {
                                navigatePush(context, const ProfileScreen());
                              } else if (profileMenu[index] ==
                                  "புஷ் அறிவிப்பு") {
                                navigatePush(
                                    context, PushNotificationSettingScreen());
                              } else if (profileMenu[index] ==
                                  "குடும்ப உறுப்பினர்கள் (ஜோதிடம்)") {
                                navigatePush(context, MyFamilyListScreen());
                              } else if (profileMenu[index] ==
                                  "எனது முன்பதிவுகள்") {
                                navigatePush(
                                    context, ServiceBookingUserHistoryScreen());
                              } else if (profileMenu[index] == "பரிந்துரைகள்") {
                                navigatePush(context, Referrals());
                              } else if (profileMenu[index] ==
                                  "அழைப்பின் போனஸ்") {
                                navigatePush(context, Invitebonus());
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                      child: appText(
                                    text: profileMenu[index],
                                    style: AppStyle.textStyleNormal.copyWith(
                                        color: AppColor.colorTextDark),
                                  )),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColor.colorGray,
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 10.0, right: 10),
                          child: Divider(
                              height: 5,
                              color: AppColor.colorGrayLight,
                              thickness: 0.5),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 25),
                  appText(
                    text: " எங்கள் சேவைகள்",
                    style: AppStyle.txtTitle
                        .copyWith(fontSize: 16, color: AppColor.colorTextDark),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: MediaQuery.sizeOf(context).width,
                    decoration: AppStyle.cardDecoration,
                    padding: const EdgeInsets.all(2),
                    child: ListView.separated(
                      itemCount: (Constants.strRoleId == "3" ||
                              Constants.strUserRights == "Y")
                          ? serviceMenu.length
                          : serviceMenu.length - 1,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Material(
                          color: AppColor.colorWhite,
                          child: InkWell(
                            onTap: () {
                              if (serviceMenu[index] == "ஜோதிடம்") {
                                apiCheckProfileExist(
                                    mainContext: context,
                                    strMyUserId: Constants.strUserId,
                                    strType: Constants.serviceTypeJosiyar);
                              } else if (serviceMenu[index] ==
                                  "மனையடி சாஸ்திரம்") {
                                apiCheckProfileExist(
                                    mainContext: context,
                                    strMyUserId: Constants.strUserId,
                                    strType: Constants
                                        .serviceTypeManaiyadiSasthiram);
                              } else if (serviceMenu[index] == "ஐயர்") {
                                apiCheckProfileExist(
                                    mainContext: context,
                                    strMyUserId: Constants.strUserId,
                                    strType: Constants.serviceTypeIyer);
                              } else if (serviceMenu[index] ==
                                  "ஆன்மீக பதிவாளர்") {
                                if (Constants.userInfo.userRole == "3" ||
                                    Constants.userInfo.contentRequest == "Y") {
                                  navigatePush(
                                      context, AnmekaPathivalarScreen());
                                } else if (Constants.userInfo.contentRequest ==
                                    "") {
                                  showAnmekamPopup(buildContext: context);
                                } else if (Constants.userInfo.contentRequest !=
                                    "") {
                                  customSingleButtonPopup(
                                      context: context,
                                      strTitle: "",
                                      strMessage:
                                          "ஆன்மீக செய்தியாளர் படிவம் சமர்ப்பிக்க பட்டுள்ளது",
                                      yesButtonName: "Ok",
                                      okCallBack: (con) {});
                                }
                              } else if (serviceMenu[index] ==
                                  "எனது பதிப்புகள்") {
                                navigatePush(context, AnmekaPathipukalScreen());
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                      child: appText(
                                    text: serviceMenu[index],
                                    style: AppStyle.textStyleNormal.copyWith(
                                        color: AppColor.colorTextDark),
                                  )),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColor.colorGray,
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 10.0, right: 10),
                          child: Divider(
                              height: 5,
                              color: AppColor.colorGrayLight,
                              thickness: 0.5),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 25),
            appText(
              text: " Support",
              style: AppStyle.txtTitle
                  .copyWith(fontSize: 16, color: AppColor.colorTextDark),
            ),
            const SizedBox(height: 10),
            Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: AppStyle.cardDecoration,
              padding: const EdgeInsets.all(2),
              child: ListView.separated(
                itemCount: settingMenu.length,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Material(
                    color: AppColor.colorWhite,
                    child: InkWell(
                      onTap: () {
                        if (settingMenu[index] == "எங்களை பற்றி") {
                          Uri strURL = Uri.parse(
                              "https://makkalcalendar.mpeoples.in/about-us");
                          launchURL(strURL);
                        } else if (settingMenu[index] ==
                            "விதிமுறைகள் & நிபந்தனைகள்") {
                          Uri strURL = Uri.parse(
                              "https://makkalcalendar.mpeoples.in/privacy-policy");
                          launchURL(strURL);
                        } else if (settingMenu[index] == "தனியுரிமைக் கொள்கை") {
                          Uri strURL = Uri.parse(
                              "https://makkalcalendar.mpeoples.in/terms-conditions");
                          launchURL(strURL);
                        } else if (settingMenu[index] ==
                            "எங்களை மதிப்பிடுங்கள்") {
                          final url = Uri.parse(Constants.playStoreURL);
                          launchInBrowser(url);
                        } else if (settingMenu[index] ==
                            "அடிக்கடி கேட்கப்படும் கேள்விகள்") {
                          navigatePush(context, Faq());
                        } else if (settingMenu[index] ==
                            "Temporarily Disable Account") {
                          customDoubleButtonPopup(
                              context: context,
                              strTitle: "Temporarily Disable Account",
                              strMessage:
                                  "Are you sure you want to temporarily deactivate your account? \n\nIf you deactivate it, your data will be hidden but not deleted and can be restored when you reactivate your account.",
                              yesButtonName: "Yes",
                              noButtonName: "Cancel",
                              yesCallBack: (con) {
                                apiAccessTemporarilyDisable(context);
                                return null;
                              },
                              noCallBack: (context) {
                                return null;
                              });
                        } else if (settingMenu[index] ==
                            "Permanently Delete Account") {
                          customDoubleButtonPopup(
                              context: context,
                              strTitle: "Permanently Delete Account",
                              strMessage:
                                  "Are you sure you want to delete your account permanently? \n\nIf you delete it, all your data will be permanently removed and cannot be recovered.",
                              yesButtonName: "Yes",
                              noButtonName: "Cancel",
                              yesCallBack: (con) {
                                apiAccessDeleteAccount(context);
                                return null;
                              },
                              noCallBack: (context) {
                                return null;
                              });
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                                child: appText(
                              text: settingMenu[index],
                              style: AppStyle.textStyleNormal.copyWith(
                                  color: (settingMenu[index] ==
                                              "Temporarily Disable Account" ||
                                          settingMenu[index] ==
                                              "Permanently Delete Account")
                                      ? AppColor.colorRed
                                      : AppColor.colorTextDark),
                            )),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColor.colorGray,
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.only(left: 10.0, right: 10),
                    child: Divider(
                        height: 5,
                        color: AppColor.colorGrayLight,
                        thickness: 0.5),
                  );
                },
              ),
            ),
            const SizedBox(height: 50),
            Center(
              child: GestureDetector(
                onTap: () async {
                  customDoubleButtonPopup(
                      context: mainContext,
                      strTitle: "Logout",
                      strMessage: "Are you sure want to logout?",
                      yesButtonName: "Yes",
                      noButtonName: "Cancel",
                      yesCallBack: (conte) {
                        PreferenceManager.clearUserInfo();
                        navigatePushAndRemoveUntil(
                            mainContext, MainHomeScreen());
                      },
                      noCallBack: (context) {
                        return null;
                      });
                },
                child: appText(
                  text: "Signout",
                  style: AppStyle.txtTitle.copyWith(
                    fontSize: 16,
                    color: AppColor.colorRed,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColor.colorRed,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Center(
              child: appText(
                  text: "version:" +
                      Constants.versionCode +
                      "+" +
                      (Constants.versionId.toString()),
                  style: AppStyle.txtFieldValue.copyWith(fontSize: 10)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: AppColor.colorWhite,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final url = Uri.parse(Constants.instagramURL);
                        launchInBrowser(url);
                      },
                      child: Image.asset(
                        'assets/images/png/instagram.png',
                        height: 25,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final url = Uri.parse(Constants.faceBoolURL);
                        launchInBrowser(url);
                      },
                      child: Image.asset(
                        'assets/images/png/facebook.png',
                        height: 25,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final url = Uri.parse(Constants.youtubeUrl);
                        launchInBrowser(url);
                      },
                      child: Image.asset(
                        'assets/images/png/youtube.png',
                        height: 25,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        try {
                          await Share.share(
                              'http://play.google.com/store/apps/details?id=com.makkal.calendar');
                        } catch (e) {
                          print('=====>ShareError$e');
                        }
                      },
                      child: Image.asset(
                        'assets/images/png/share.png',
                        height: 25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  apiCheckProfileExist(
      {required BuildContext mainContext,
      required String strMyUserId,
      required String strType}) {
    showProgress(mainContext);
    APIServices().getCheckProfileExist(strMyUserId, strType).then((response) {
      hideProgress(mainContext);
      if (response.status == true) {
        navigatePush(mainContext,
            ServiceProfileViewScreen(profileId: response.data!.id.toString()));
      } else {
        showRequestPopup(mainContext, strType);
      }
    });
  }

  apiAccessTemporarilyDisable(BuildContext context) {
    // showProgress(context);
    // APIServices().getAccessTemporarilyDisable().then((response) {
    //   hideProgress(context);
    //   logout(context: context);
    // });
  }

  apiAccessDeleteAccount(BuildContext context) {
    // showProgress(context);
    // APIServices().getAccessDeleteAccount().then((response) {
    //   hideProgress(context);
    //   logout(context: context);
    // });
  }

  void showAnmekamPopup({required BuildContext buildContext}) {
    var dialog1 = AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        surfaceTintColor: AppColor.colorWhite,
        content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
          return Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppImage.login,
                    height: 100,
                  ),
                  // appText(text: "மக்கள் நாட்காட்டி", style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                  const SizedBox(height: 20),
                  appText(
                      text:
                          "அன்பான ஆன்மீக செய்தியாளரே எங்களின் மக்கள் நாட்காட்டிக்கு உங்களை பெருமகிழ்வுடன் வரவேற்கிறோம்.\n\nஆன்மீக செய்தியாளராக இனைய விண்ணப்பிக்கவும்",
                      style: AppStyle.txtFieldValue,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  primaryButton(
                      context: buildContext,
                      strButtonName: "சமர்ப்பிக்கவும்",
                      callback: () {
                        navigatePop(buildContext);
                        apiSendRightsRequest(buildContext: buildContext);
                      })
                ],
              ),
              Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                      padding: const EdgeInsets.only(top: 0, right: 0),
                      child: InkWell(
                        onTap: () {
                          navigatePop(buildContext);
                        },
                        child: const Icon(Icons.cancel,
                            size: 30, color: AppColor.colorRed),
                      )))
            ],
          );
        }));

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog1,
      barrierDismissible: false,
    );
  }

  void showRequestPopup(BuildContext buildContext, String type) {
    String strMessage = "";
    if (type == Constants.serviceTypeJosiyar) {
      strMessage =
          "அன்பான ஜோதிடர்களே எங்களின் மக்கள் நாட்காட்டிக்கு உங்களை பெருமகிழ்வுடன் வரவேற்கிறோம்.\n\nஉங்களின் ஜோதிட அனுபவங்கள், தினசரி ராசி பலன்கள்,வார ராசி பலன்கள்,வருட ராசி பலன்கள், குரு பெயர்ச்சி பலன்கள், சனிப் பெயர்ச்சி பலன்கள், ராகு கேது பெயர்ச்சி பலன்கள், தசா புத்தி பலன்கள் மற்றும் பரிகாரங்களை  ஆடியோ வடிவிலும், வீடியோ வடிவிலும் மற்றும் செய்தியாகவும் கொடுப்பதன் மூலம் மக்கள் பயனடைந்து  தங்களை தொடர்பு கொள்வதன் மூலம் தாங்கள் அவர்களின் ஜாதகத்தை கணித்து பலன்கள் கூறுவதன் மூலம் மக்களின் வாழ்வில் ஒரு மாற்றம் உருவாக எமது மக்கள் நாட்காட்டி துணை நிற்கும்.\n\nஇதன் மூலம் உங்களின் ஜோதிட திறமை பல தரப்பட்ட மக்களை சென்றடையும் என்றும் மற்றும் தங்களின்  கட்டணமும் தாங்களுக்கு கிடைக்கும் என்பதை மகிழ்வுடன் தெரிவித்துக்கொள்கிறோம்.";
    } else if (type == Constants.serviceTypeManaiyadiSasthiram) {
      strMessage =
          "அன்பான மனையடி சாஸ்த்திரரே எங்களின் மக்கள் நாட்காட்டிக்கு உங்களை பெருமகிழ்வுடன் வரவேற்கிறோம்.\n\nஉங்களின் மனையடி சாஸ்த்திர அனுபவிங்களை ஆடியோ வடிவிலும், வீடியோ வடிவிலும் மற்றும் செய்தியாகவும் கொடுப்பதன் மூலம் மக்கள் பயனடைந்து தங்களை தொடர்பு கொள்வதன் மூலம் தாங்கள் அவர்களுக்கு மனையடி சாஸ்திர தகவல்களை கூறுவதன் மூலம் மக்களின் வாழ்வில் ஒரு மாற்றம் உருவாக எமது மக்கள் நாட்காட்டி துணை நிற்கும்.\n\nஇதன் மூலம் உங்களின் மனையடி சாஸ்த்திர திறமை பல தரப்பட்ட மக்களை சென்றடையும் என்றும் மற்றும் தங்களின் கட்டணமும் தாங்களுக்கு கிடைக்கும் என்பதை மகிழ்வுடன் தெரிவித்துக்கொள்கிறோம்.";
    } else if (type == Constants.serviceTypeIyer) {
      strMessage =
          "அன்பான ஜோதிடர்களே எங்களின் மக்கள் நாட்காட்டிக்கு உங்களை பெருமகிழ்வுடன் வரவேற்கிறோம்.\n\nஉங்களின் ஜோதிட அனுபவங்கள், தினசரி ராசி பலன்கள்,வார ராசி பலன்கள்,வருட ராசி பலன்கள், குரு பெயர்ச்சி பலன்கள், சனிப் பெயர்ச்சி பலன்கள், ராகு கேது பெயர்ச்சி பலன்கள், தசா புத்தி பலன்கள் மற்றும் பரிகாரங்களை  ஆடியோ வடிவிலும், வீடியோ வடிவிலும் மற்றும் செய்தியாகவும் கொடுப்பதன் மூலம் மக்கள் பயனடைந்து  தங்களை தொடர்பு கொள்வதன் மூலம் தாங்கள் அவர்களின் ஜாதகத்தை கணித்து பலன்கள் கூறுவதன் மூலம் மக்களின் வாழ்வில் ஒரு மாற்றம் உருவாக எமது மக்கள் நாட்காட்டி துணை நிற்கும்.\n\nஇதன் மூலம் உங்களின் ஜோதிட திறமை பல தரப்பட்ட மக்களை சென்றடையும் என்றும் மற்றும் தங்களின்  கட்டணமும் தாங்களுக்கு கிடைக்கும் என்பதை மகிழ்வுடன் தெரிவித்துக்கொள்கிறோம்.";
    }
    var dialog1 = AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        scrollable: true,
        surfaceTintColor: AppColor.colorWhite,
        content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AppImage.login,
                      height: 100,
                    ),
                    appText(
                        text: "மக்கள் நாட்காட்டி",
                        style: AppStyle.txtTitle.copyWith(fontSize: 18)),
                    const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    appText(
                        text: strMessage,
                        style: AppStyle.txtFieldValue,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    primaryButton(
                        context: buildContext,
                        strButtonName: "Update Profile",
                        callback: () {
                          Navigator.pop(buildContext);
                          navigatePushCallBack(
                              buildContext,
                              ServiceProfileCreateUpdateScreen(
                                profileId: "0",
                                type: type,
                              ));
                        })
                  ],
                ),
              ),
              Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                      padding: const EdgeInsets.only(top: 0, right: 0),
                      child: InkWell(
                        onTap: () {
                          navigatePop(buildContext);
                        },
                        child: const Icon(Icons.cancel,
                            size: 30, color: AppColor.colorRed),
                      )))
            ],
          );
        }));

    showDialog(
      context: context,
      builder: (BuildContext context) => dialog1,
      barrierDismissible: false,
    );
  }

  apiSendRightsRequest({required BuildContext buildContext}) {
    var request = {'userId': Constants.strUserId, 'applyFrom': "calendarapp"};
    showProgress(buildContext);
    APIServices().getSendApplyForCreator(request).then((response) {
      hideProgress(buildContext);
      if (response.code == 200) {
        customSingleButtonPopup(
            context: buildContext,
            strTitle: "கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது",
            strMessage:
                "உங்கள் கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது, கோரிக்கை புதுப்பிக்கப்பட்டதும் உங்களுக்குத் தெரிவிப்போம்",
            yesButtonName: "Ok",
            okCallBack: (con) {
              apiAccessUserInfo(buildContext);
            });
      }
    });
  }
}
