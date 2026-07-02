import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetButton.dart';
import '../../core/widgets/WidgetPopup.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceProvider.dart';
import '../../onboard/LoginScreen.dart';
import '../MainHomeScreen.dart';
import 'ServiceBookingProviderHistoryScreen.dart';
import 'ServiceProfileCreateUpdateScreen.dart';

class ServiceProfileViewScreen extends StatefulWidget {
  String profileId;

  ServiceProfileViewScreen({super.key, required this.profileId});

  @override
  State<ServiceProfileViewScreen> createState() =>
      _ServiceProfileViewScreenState();
}

class _ServiceProfileViewScreenState extends State<ServiceProfileViewScreen> {
  bool isLoading = true;
  String title = "";
  ResServiceProvider selectedProfileInfo = ResServiceProvider();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessServiceProfileById(buildContext: context);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery
        .of(context)
        .size;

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
        actions: [
          isLoading
              ? Container()
              : (selectedProfileInfo.userId == Constants.strUserId)
              ? IconButton(
              onPressed: () {
                navigatePushCallBack(
                    context,
                    ServiceProfileCreateUpdateScreen(
                      profileId: selectedProfileInfo.id.toString(),
                      type: selectedProfileInfo.serviceTypeId
                          .toString(),
                    )).then((value) {
                  apiAccessServiceProfileById(buildContext: context);
                });
                ;
              },
              icon: SvgPicture.asset(AppImage.imgEditProfile,
                  height: 25,
                  width: 25,
                  colorFilter: const ColorFilter.mode(
                      AppColor.colorPrimary, BlendMode.srcIn)))
              : Container()
        ],
      ),
      body: isLoading
          ? Container()
          : SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              showSquareImageNonFit(
              context: context,
              height: 250,
              width: screen.width,
              border: false,
              placeholder: getServicePlaceHolderImage(selectedProfileInfo.serviceTypeId.toString()),
              imageURL: selectedProfileInfo.fullImgPath.toString()),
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
                              fontSize: 22)),
                      RatingBarIndicator(
                        rating: convertToDouble(
                            selectedProfileInfo.ratting),
                        itemBuilder: (context, index) =>
                            Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                        itemCount: 5,
                        itemSize: 20.0,
                        unratedColor:
                        AppColor.colorPrimary.withAlpha(50),
                        direction: Axis.horizontal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.only(left: 10, right: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColor.colorPrimary),
              child: appText(
                  text:
                  selectedProfileInfo.experience.toString() +
                      "yrs",
                  style: AppStyle.textStyleMedium.copyWith(
                      color: AppColor.colorWhite, fontSize: 14)),
            ),
            SizedBox(height: 10),
            appTextWithImage(
                prefix: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FaIcon(
                    FontAwesomeIcons.locationPin,
                    size: 14,
                    color: AppColor.colorGrayDark,
                  ),
                ),
                text: selectedProfileInfo.address.toString(),
                style: AppStyle.textStyleMedium.copyWith(
                    color: AppColor.colorGrayDark, fontSize: 16)),
            SizedBox(height: 10),
            appTextWithImage(
                prefix: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FaIcon(
                    FontAwesomeIcons.transgender,
                    size: 14,
                    color: AppColor.colorGrayDark,
                  ),
                ),
                text: selectedProfileInfo.gender.toString(),
                style: AppStyle.textStyleMedium.copyWith(
                    color: AppColor.colorGrayDark, fontSize: 16)),
            SizedBox(height: 10),
            appText(
              text: selectedProfileInfo.expDesc.toString(),
              style: AppStyle.textStyleNormal
                  .copyWith(fontSize: 14, height: 1.8),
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
    child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
    if (selectedProfileInfo.userId == Constants.strUserId) ...[
    selectedProfileInfo.approved == "1"
    ? Container(
    margin: EdgeInsets.all(10),
    child: primaryButton(
    context: context,
    strButtonName: "My Bookings",
    callback: () {
    navigatePush(
    context,
    ServiceBookingProviderHistoryScreen(
    profileId: selectedProfileInfo.id
        .toString()));
    }),
    )
        : Container(
    padding: EdgeInsets.all(16),
    child: appText(
    text: "Under Verification. Please wait!",
    textAlign: TextAlign.center,
    style: AppStyle.textStyleMedium
        .copyWith(color: AppColor.colorPrimary)),
    ),
    ],
    if (selectedProfileInfo.userId != Constants.strUserId) ...[
    Row(
    children: [
    Container(
    height: 50,
    width: (screen.width /4) * 1,
    child: Center(
    child: appTextWithImage(
    prefix: Padding(
    padding: const EdgeInsets.only(right: 5.0),
    child: Image.asset(
    AppImage.imgRewardCoin,
    width: 24,
    ),
    ),
    text: formatResponseData(selectedProfileInfo
        .conslutingCoins
        .toString()),
    style: AppStyle.textStyleMedium.copyWith(
    color: AppColor.colorPrimary,
    fontWeight: FontWeight.w800,
    fontSize: 24)),
    ),
    ),
    GestureDetector(
    onTap: () {
    if (Constants.strUserToken != "") {
    apiBookService(buildContext: context);
    } else {
    navigatePush(context, LoginScreen());
    }
    },
    child: Container(
    height: 50,
    width: (screen.width /4) * 3,
    padding: EdgeInsets.only(top: 10, bottom: 10),
    decoration: BoxDecoration(
    color: AppColor.colorPrimary,
    borderRadius: BorderRadius.only(
    topLeft: Radius.circular(1000))),
    child: Center(
    child: appText(
    text: "முன்பதிவு செய்யுங்கள் ->",
    style: AppStyle.textStyleSemiBold.copyWith(
    fontSize: 14,
    color: AppColor.colorWhite)),
    ),
    ),
    )
    ],
    )
    ]
    ],
    ),
    )
    );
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
        if (selectedProfileInfo.serviceTypeId == Constants.serviceTypeJosiyar) {
          title = "ஜோதிடர்";
        } else if (selectedProfileInfo.serviceTypeId ==
            Constants.serviceTypeManaiyadiSasthiram) {
          title = "மனையடி சாஸ்த்திரர்";
        } else if (selectedProfileInfo.serviceTypeId ==
            Constants.serviceTypeIyer) {
          title = "ஐயர்";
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
