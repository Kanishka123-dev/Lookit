import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart' as html_style;
import 'package:flutter_html/flutter_html.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetPopup.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceProvider.dart';
import '../../onboard/LoginScreen.dart';
import '../MainHomeScreen.dart';

class ServiceKurukalViewScreen extends StatefulWidget {
  String profileId;

  ServiceKurukalViewScreen({super.key, required this.profileId});

  @override
  State<ServiceKurukalViewScreen> createState() =>
      _ServiceKurukalViewScreenState();
}

class _ServiceKurukalViewScreenState extends State<ServiceKurukalViewScreen> {
  bool isLoading = true;
  String title = "";
  ResServiceProvider selectedProfileInfo = ResServiceProvider();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessServiceProfileById(buildContext: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.of(context).size;

    return Scaffold(
        backgroundColor: AppColor.colorWhite,
        appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          centerTitle: true,
          title: Text(
            title,
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: isLoading
            ? Container()
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      color: AppColor.colorGrayLightHigh1,
                      child: showSquareImageNonFit(
                          context: context,
                          height: 250,
                          width: screen.width,
                          border: false,
                          placeholder: AppImage.login,
                          imageURL: selectedProfileInfo.fullImgPath.toString()),
                    ),
                    Container(
                      margin: EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    appText(
                                        text:
                                            selectedProfileInfo.name.toString(),
                                        style: AppStyle.textStyleMedium
                                            .copyWith(
                                                color: AppColor.colorBlack,
                                                fontSize: 20)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          html_style.Html(
                            data: selectedProfileInfo.expDesc.toString(),
                            style: {
                              "p": html_style.Style(fontSize: FontSize(15)),
                            },
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: isLoading
            ? Container()
            : Container(
                child: GestureDetector(
                  onTap: () {
                    if (Constants.strUserToken != "") {
                      customDoubleButtonPopup(
                          context: context,
                          strTitle: "தொடர்பு கொள்ள",
                          strMessage: "நீங்கள் \'" +
                              selectedProfileInfo.name.toString() +
                              "\' அணுக நினைக்கிறீர்களா?",
                          yesButtonName: "Yes",
                          noButtonName: "No",
                          yesCallBack: (con) {
                            apiBookService(buildContext: context);
                          },
                          noCallBack: (con) {});
                    } else {
                      navigatePush(context, LoginScreen());
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.all(10),
                    height: 50,
                    width: screen.width,
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    decoration: BoxDecoration(
                        color: AppColor.colorPrimary,
                        borderRadius: BorderRadius.circular(10)),
                    child: Center(
                      child: appText(
                          text: "தொடர்பு கொள்ள",
                          style: AppStyle.textStyleSemiBold.copyWith(
                              fontSize: 20, color: AppColor.colorWhite)),
                    ),
                  ),
                ),
              ));
  }

  apiAccessServiceProfileById({required BuildContext buildContext}) {
    showProgress(context);
    setState(() {
      isLoading = true;
    });
    APIServices()
        .getAccessServiceProfileById(widget.profileId)
        .then((response) {
          hideProgress(context);
      if (response.status == true) {
        selectedProfileInfo = response.data!;
        if (selectedProfileInfo.serviceTypeId == Constants.serviceTypeKurukal) {
          title = "குருக்கள்";
        }
      } else {}
      setState(() {
        isLoading = false;
      });
    });
  }

  apiBookService({required BuildContext buildContext}) {
    showProgress(buildContext);

    var bookingInfo = {
      'user_id': Constants.strUserId,
      'service_type_id': selectedProfileInfo.serviceTypeId,
      'provider_id': widget.profileId,
      'coins': selectedProfileInfo.conslutingCoins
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
            okCallBack: (context) {
              navigatePushAndRemoveUntil(context, MainHomeScreen());
            });
      } else {}
    });
  }
}
