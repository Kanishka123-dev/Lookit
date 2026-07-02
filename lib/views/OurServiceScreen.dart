import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileCreateUpdateScreen.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProviderListScreen.dart';
import 'package:flutter/material.dart';

import 'AnmekaPathipu/AnmekaPathivalarScreen.dart';
import '../api_services/APIServices.dart';
import '../core/APIConfig.dart';
import '../core/res/AppImage.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/Constants.dart';
import '../core/utils/PreferencesManager.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetButton.dart';
import '../core/widgets/WidgetPopup.dart';
import '../onboard/LoginScreen.dart';
import '../onboard/RegisterScreen.dart';

class OurServiceScreen extends StatefulWidget {
  const OurServiceScreen({super.key});

  @override
  State<OurServiceScreen> createState() => _OurServiceScreenState();
}

class _OurServiceScreenState extends State<OurServiceScreen> {
  @override
  void initState() {
    PreferenceManager.isLoggedIn().then((value) async {
      setState(() {
        Constants.isLoggedIn = value;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: AppColor.colorGrayLightHigh1,
        body: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.all(10),
            child: Column(
              children: [
                formatMenuRight(
                    context: context,
                    strBackImage: AppImage.imgServiceBack1,
                    strMainImage: AppImage.imgService1,
                    strTitle: "ஜோதிடம் பார்க்க",
                    object: "1",
                    strMessage:
                        "நீங்கள் ஜோதிடரை அணுக நினைக்கிறீர்களா, எங்களது வாடிக்கையாளர் சேவையை தொடர்பு கொள்ள பதிவு செய்யவும்",
                    strButton: "உள்நுழைய",
                    strButton1: "சமர்ப்பிக்க",
                    color: AppColor.colorPrimary),
                SizedBox(height: 20),
                formatMenuLeft(
                    context: context,
                    strBackImage: AppImage.imgServiceBack2,
                    strMainImage: AppImage.imgService2,
                    strTitle: "ஜோதிடரை அணுக",
                    object: "2",
                    strMessage:
                        "எங்கள் மக்கள் நாட்காட்டியில் இணைந்துள்ள ஜோதிடர்களை தொடர்பு கொள்ள பதிவு செய்யவும்",
                    strButton: "உள்நுழைய",
                    strButton1: "தேர்வு செய்யுங்கள்",
                    color: AppColor.colorSecondary),
                SizedBox(height: 20),
                formatMenuRight(
                    context: context,
                    strBackImage: AppImage.imgServiceBack5,
                    strMainImage: AppImage.imgService5,
                    strTitle: "மனையடி சாஸ்திர நிபுணரை தொடர்பு கொள்ள ",
                    object: "5",
                    strMessage:
                        "நீங்கள் மனையடி சாஸ்திர நிபுணரை அணுக நினைக்கிறீர்களா!",
                    strButton: "உள்நுழைய",
                    strButton1: "சமர்ப்பிக்க",
                    color: AppColor.colorPrimary),
                SizedBox(height: 20),
                formatMenuLeft(
                    context: context,
                    strBackImage: AppImage.imgServiceBack5,
                    strMainImage: AppImage.imgService5,
                    strTitle: "மனையடி சாஸ்திர நிபுணரை அணுக",
                    object: "6",
                    strMessage:
                        "எங்கள் மக்கள் நாட்காட்டியில் இணைந்துள்ள மனையடி சாஸ்திர நிபுணரை தொடர்பு கொள்ள பதிவு செய்யவும்.",
                    strButton: "உள்நுழைய",
                    strButton1: "தேர்வு செய்யுங்கள்",
                    color: AppColor.colorSecondary),
                SizedBox(height: 20),
                formatMenuRight(
                    context: context,
                    strBackImage: AppImage.imgServiceBack3,
                    strMainImage: AppImage.imgService3,
                    strTitle: "ஆன்மீக பதிவாளராக இணைய",
                    object: "3",
                    strMessage:
                        "ஆன்மீக பதிவாளராக மக்கள் நாட்காட்டி சேவையுடன் இணைந்து செயல்பட விரும்புகிறீர்களா எங்களை தொடர்பு  கொள்ளுங்கள்",
                    strButton: "உள்நுழைய",
                    strButton1: "சமர்ப்பிக்க",
                    color: AppColor.colorPrimary),
                SizedBox(height: 20),
                formatMenuLeft(
                    context: context,
                    strBackImage: AppImage.imgServiceBack4,
                    strMainImage: AppImage.imgService4,
                    strTitle: "சிறப்பு கோவில்களை இணைக்க",
                    object: "4",
                    strMessage:
                        "உங்கள் பகுதி கோயில் சிறப்புகளை மக்கள் நாட்காட்டி செயலி மூலம் உலக மக்களுக்கு கொண்டு சென்று அடையாளப்படுத்த விரும்புகிறீர்களா எங்களுடன் இணையுங்கள்",
                    strButton: "உள்நுழைய",
                    strButton1: "சமர்ப்பிக்க",
                    color: AppColor.colorSecondary),
              ],
            ),
          ),
        ));
  }

  Widget formatMenuLeft(
      {required BuildContext context,
      required String strBackImage,
      required String strMainImage,
      required String strTitle,
      required String strMessage,
      required String strButton,
      required String strButton1,
      required String object,
      required Color color}) {
    return Container(
      height: 250,
      child: Stack(
        children: [
          Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.only(right: 10),
                height: 250,
                width: (MediaQuery.of(context).size.width / 3) * 1.80,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(strBackImage), // Your asset image
                    fit: BoxFit
                        .cover, // This ensures the image covers the entire container
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Stack(
                  children: [
                    Align(
                        alignment: Alignment.centerRight,
                        child:
                            Image.asset(strMainImage, height: 120, width: 120)),
                  ],
                ),
              )),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: (MediaQuery.of(context).size.width / 3) * 1.80,
              child: Card(
                child: Container(
                  height: 230,
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Center(
                        child: appText(
                            text: strTitle,
                            textAlign: TextAlign.start,
                            style:
                                AppStyle.textStyleBold.copyWith(fontSize: 13)),
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: appText(
                            maxLines: 10,
                            text: strMessage,
                            style: AppStyle.textStyleNormal
                                .copyWith(fontSize: 12)),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (!Constants.isLoggedIn) {
                            navigatePush(context, LoginScreen());
                          } else if (object == "1") {
                            customDoubleButtonPopup(
                                context: context,
                                strTitle: "ஜோதிடம் பாக்க",
                                strMessage:
                                    "நீங்கள் ஜோதிடரை அணுக நினைக்கிறீர்களா?",
                                yesButtonName: "Yes",
                                noButtonName: "No",
                                yesCallBack: (con) {
                                  apiBookService(
                                      context, Constants.serviceTypeJosiyar);
                                },
                                noCallBack: (con) {});
                          } else if (object == "2") {
                            navigatePush(
                                context,
                                ServiceProviderListScreen(
                                    type: Constants.serviceTypeJosiyar));
                          } else if (object == "3" || object == "4") {
                            if (Constants.strRoleId == "3" ||
                                Constants.strUserRights == "Y") {
                              // navigatePush(context, AnmekaPathivalarScreen());
                            } else if (Constants.strContentRequest == "") {
                              showAnmekamPopup(buildContext: context);
                            } else if (Constants.strContentRequest != "") {
                              customSingleButtonPopup(
                                  context: context,
                                  strTitle: "",
                                  strMessage:
                                      "ஆன்மீக செய்தியாளர் படிவம் சமர்ப்பிக்க பட்டுள்ளது",
                                  yesButtonName: "Ok",
                                  okCallBack: (con) {});
                            }
                          } else if (object == "5") {
                            customDoubleButtonPopup(
                                context: context,
                                strTitle: "ஜோதிடம் பாக்க",
                                strMessage:
                                    "நீங்கள் மனையடி சாஸ்திர நிபுணரை அணுக நினைக்கிறீர்களா?",
                                yesButtonName: "Yes",
                                noButtonName: "No",
                                yesCallBack: (con) {
                                  apiBookService(context,
                                      Constants.serviceTypeManaiyadiSasthiram);
                                },
                                noCallBack: (con) {});
                          } else if (object == "6") {
                            navigatePush(
                                context,
                                ServiceProviderListScreen(
                                    type: Constants
                                        .serviceTypeManaiyadiSasthiram));
                          }
                        },
                        child: Container(
                          width: double.maxFinite,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.0),
                            color: color,
                          ),
                          child: Center(
                            child: appText(
                                text: Constants.isLoggedIn
                                    ? strButton1
                                    : strButton,
                                style: AppStyle.textStyleMedium
                                    .copyWith(color: AppColor.colorWhite)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget formatMenuRight(
      {required BuildContext context,
      required String strBackImage,
      required String strMainImage,
      required String strTitle,
      required String strMessage,
      required String strButton,
      required String strButton1,
      required String object,
      required Color color}) {
    return Container(
      height: 250,
      child: Stack(
        children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.only(right: 10),
                height: 250,
                width: (MediaQuery.of(context).size.width / 3) * 1.80,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(strBackImage), // Your asset image
                    fit: BoxFit
                        .cover, // This ensures the image covers the entire container
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Stack(
                  children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child:
                            Image.asset(strMainImage, height: 120, width: 120)),
                  ],
                ),
              )),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: (MediaQuery.of(context).size.width / 3) * 1.80,
              child: Card(
                child: Container(
                  height: 220,
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Center(
                        child: appText(
                            text: strTitle,
                            textAlign: TextAlign.start,
                            style:
                                AppStyle.textStyleBold.copyWith(fontSize: 13)),
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: appText(
                            maxLines: 10,
                            text: strMessage,
                            style: AppStyle.textStyleNormal
                                .copyWith(fontSize: 12)),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (!Constants.isLoggedIn) {
                            navigatePush(context, LoginScreen());
                          } else if (object == "1") {
                            customDoubleButtonPopup(
                                context: context,
                                strTitle: "ஜோதிடம் பாக்க",
                                strMessage:
                                    "நீங்கள் ஜோதிடரை அணுக நினைக்கிறீர்களா?",
                                yesButtonName: "Yes",
                                noButtonName: "No",
                                yesCallBack: (con) {
                                  apiBookService(
                                      context, Constants.serviceTypeJosiyar);
                                },
                                noCallBack: (con) {});
                          } else if (object == "2") {
                            navigatePush(
                                context,
                                ServiceProviderListScreen(
                                    type: Constants.serviceTypeJosiyar));
                          } else if (object == "3" || object == "4") {
                            if (Constants.strRoleId == "3" ||
                                Constants.strUserRights == "Y") {
                              navigatePush(context, AnmekaPathivalarScreen());
                            } else if (Constants.strContentRequest == "") {
                              showAnmekamPopup(buildContext: context);
                            } else if (Constants.strContentRequest != "") {
                              customSingleButtonPopup(
                                  context: context,
                                  strTitle: "",
                                  strMessage:
                                      "ஆன்மீக செய்தியாளர் படிவம் சமர்ப்பிக்க பட்டுள்ளது",
                                  yesButtonName: "Ok",
                                  okCallBack: (con) {});
                            }
                          } else if (object == "5") {
                            customDoubleButtonPopup(
                                context: context,
                                strTitle: "ஜோதிடம் பாக்க",
                                strMessage:
                                    "நீங்கள் மனையடி சாஸ்திர நிபுணரை அணுக நினைக்கிறீர்களா?",
                                yesButtonName: "Yes",
                                noButtonName: "No",
                                yesCallBack: (con) {
                                  apiBookService(context,
                                      Constants.serviceTypeManaiyadiSasthiram);
                                },
                                noCallBack: (con) {});
                          } else if (object == "6") {
                            navigatePush(
                                context,
                                ServiceProviderListScreen(
                                    type: Constants
                                        .serviceTypeManaiyadiSasthiram));
                          }
                        },
                        child: Container(
                          width: double.maxFinite,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.0),
                            color: color,
                          ),
                          child: Center(
                            child: appText(
                                text: Constants.isLoggedIn
                                    ? strButton1
                                    : strButton,
                                style: AppStyle.textStyleMedium
                                    .copyWith(color: AppColor.colorWhite)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  apiBookService(BuildContext buildContext, String typeId) {
    showProgress(buildContext);

    var bookingInfo = {
      'user_id': Constants.strUserId,
      'service_type_id': typeId,
      'provider_id': "0",
      'coins': "0"
    };

    APIServices().postBookService(bookingInfo).then((response) {
      hideProgress(buildContext);
      if (response.status == true) {
        customSingleButtonPopup(
            context: buildContext,
            strTitle: "Success!",
            strMessage:
                "Booking request sent successfully, Our team will contact you shortly",
            yesButtonName: "Ok",
            okCallBack: (context) {});
      } else {}
    });
  }

  apiSendRightsRequest({required BuildContext mainContext}) {
    var request = {'userId': Constants.strUserId, 'applyFrom': "calendarapp"};

    showProgress(mainContext);
    APIServices().getSendApplyForCreator(request).then((response) {
      hideProgress(mainContext);
      if (response.code == 200) {
        customSingleButtonPopup(
            context: context,
            strTitle: "கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது",
            strMessage:
                "உங்கள் கோரிக்கை வெற்றிகரமாக அனுப்பப்பட்டது, கோரிக்கை புதுப்பிக்கப்பட்டதும் உங்களுக்குத் தெரிவிப்போம்",
            yesButtonName: "Ok",
            okCallBack: (con) {
              accessUserInfo();
            });
      }
    });
  }

  void showAnmekamPopup({required BuildContext buildContext}) {
    var dialog1 = AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        surfaceTintColor: AppColor.colorWhite,
        content:
            StatefulBuilder(builder: (BuildContext con, StateSetter setState) {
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
                        apiSendRightsRequest(mainContext: buildContext);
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

  accessUserInfo() async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    APIServices().getAccessUserInfo().then((response) {
      if (response.code == 200) {
        Constants.userInfo = response.data[0];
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
          )
        );

        PreferenceManager.getUserInfo();

        // if (Constants.userInfo.onBoarding == "0" ||
        //     Constants.userInfo.onBoarding == "") {
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(builder: (context) => const RegisterScreen()),
        //   );
        // }
      }
    });
  }
}
