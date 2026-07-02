import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceBookingHistory.dart';

class ServiceBookingDetailsScreen extends StatefulWidget {
  String id;

  ServiceBookingDetailsScreen({super.key, required this.id});

  @override
  State<ServiceBookingDetailsScreen> createState() =>
      _ServiceBookingDetailsScreenState();
}

class _ServiceBookingDetailsScreenState
    extends State<ServiceBookingDetailsScreen> {
  bool isLoading = true;
  ResServiceBookingHistory? bookingInfo;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessBookingById(buildContext: context);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.colorGrayLightHigh,
      appBar: AppBar(
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        centerTitle: true,
        title: Text(
          "History",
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
          ? fullScreenLoader()
          : SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppColor.colorWhite),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  appText(
                                      text: bookingInfo!.typeEnname,
                                      style: AppStyle.textStyleBold
                                          .copyWith(fontSize: 20)),
                                  appText(
                                      text: "Booking ID: " +
                                          bookingInfo!.id.toString(),
                                      style: AppStyle.textStyleNormal
                                          .copyWith(fontSize: 12)),
                                ],
                              ),
                              Spacer(),
                              appTextWithImage(
                                  prefix: Padding(
                                    padding: const EdgeInsets.only(right: 5.0),
                                    child: Image.asset(
                                      AppImage.imgRewardCoin,
                                      width: 24,
                                    ),
                                  ),
                                  text: formatResponseData(
                                      bookingInfo!.coins.toString()),
                                  style: AppStyle.textStyleMedium.copyWith(
                                      color: AppColor.colorPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 24)),
                            ],
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              appText(
                                  text: AppDateUtils.formatDateTimeFromString(
                                      bookingInfo!.bookingDate.toString(),
                                      AppDateUtils.DatePattern5),
                                  style: AppStyle.textStyleNormal),
                              Spacer(),
                              formatBookingStatus(
                                  bookingInfo!.status.toString()),
                            ],
                          ),
                          if (bookingInfo!.bookingDesc.toString() != "") ...[
                            Divider(height: 20, thickness: 0.5),
                            appText(
                                text: bookingInfo!.bookingDesc.toString(),
                                style: AppStyle.textStyleNormal),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppColor.colorWhite),
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              showSquareImage(
                                  context: context,
                                  height: 50,
                                  width: 50,
                                  border: true,
                                  placeholder: AppImage.imgUserPlaceHolder,
                                  imageURL: bookingInfo!.userInfo.profileImage
                                      .toString()),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    appText(
                                        text: "User",
                                        style: AppStyle.textStyleNormal
                                            .copyWith(
                                                color: AppColor.colorBlack,
                                                fontSize: 12)),
                                    appText(
                                        text: bookingInfo!.userInfo.name
                                            .toString(),
                                        style: AppStyle.textStyleSemiBold
                                            .copyWith(
                                                color: AppColor.colorBlack,
                                                fontSize: 16)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (bookingInfo!.providerId != "0") ...[
                            Divider(
                              color: AppColor.colorGrayLight,
                              thickness: 1,
                              height: 30,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                showSquareImage(
                                    context: context,
                                    height: 50,
                                    width: 50,
                                    border: true,
                                    placeholder: getServicePlaceHolderImage(
                                        bookingInfo!.serviceTypeId.toString()),
                                    imageURL: bookingInfo!
                                        .providerInfo.fullImgPath
                                        .toString()),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      appText(
                                          text: "Provider",
                                          style: AppStyle.textStyleNormal
                                              .copyWith(
                                                  color: AppColor.colorBlack,
                                                  fontSize: 12)),
                                      appText(
                                          text: bookingInfo!.providerInfo.name
                                              .toString(),
                                          style: AppStyle.textStyleSemiBold
                                              .copyWith(
                                                  color: AppColor.colorBlack,
                                                  fontSize: 16)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    if (bookingInfo!.scheduleDate.toString() != "") ...[
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: AppColor.colorWhite),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (bookingInfo!.scheduleDate.toString() != "")
                              formatRowValue(
                                  "Scheduled At",
                                  AppDateUtils.formatDateTimeFromString(
                                      bookingInfo!.scheduleDate.toString(),
                                      AppDateUtils.DatePattern1)),
                            if (bookingInfo!.serviceProvidedDate.toString() !=
                                "")
                              formatRowValue(
                                  "Provided At",
                                  AppDateUtils.formatDateTimeFromString(
                                      bookingInfo!.scheduleDate.toString(),
                                      AppDateUtils.DatePattern1)),
                            if (bookingInfo!.comments.toString() != "") ...[
                              formatRowValue(
                                  "Completed At",
                                  AppDateUtils.formatDateTimeFromString(
                                      bookingInfo!.completedDate.toString(),
                                      AppDateUtils.DatePattern1)),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (bookingInfo!.comments.toString() != "") ...[
                      SizedBox(height: 10),
                      Container(
                        width: double.maxFinite,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: AppColor.colorWhite),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            appText(
                                text: "Completed Comments",
                                style: AppStyle.textStyleSemiBold),
                            SizedBox(height: 10),
                            appText(
                                text: bookingInfo!.comments.toString(),
                                style: AppStyle.textStyleNormal),
                          ],
                        ),
                      )
                    ],
                    if (bookingInfo!.userRating.toString() != "0") ...[
                      SizedBox(height: 10),
                      Container(
                        width: double.maxFinite,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: AppColor.colorWhite),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                appText(
                                    text: "User Feedback",
                                    style: AppStyle.textStyleSemiBold),
                                Spacer(),
                                RatingBarIndicator(
                                  rating:
                                      convertToDouble(bookingInfo!.userRating),
                                  itemBuilder: (context, index) => Icon(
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
                            SizedBox(height: 10),
                            appText(
                                text: bookingInfo!.userComment.toString(),
                                style: AppStyle.textStyleNormal),
                          ],
                        ),
                      )
                    ],
                    if (bookingInfo!.providerRating.toString() != "0") ...[
                      SizedBox(height: 10),
                      Container(
                        width: double.maxFinite,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: AppColor.colorWhite),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                appText(
                                    text: "Provider Feedback",
                                    style: AppStyle.textStyleSemiBold),
                                Spacer(),
                                RatingBarIndicator(
                                  rating: convertToDouble(
                                      bookingInfo!.providerRating),
                                  itemBuilder: (context, index) => Icon(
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
                            SizedBox(height: 10),
                            appText(
                                text: bookingInfo!.providerComment.toString(),
                                style: AppStyle.textStyleNormal),
                          ],
                        ),
                      )
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  accessBookingById({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessServiceHistoryById(widget.id).then((response) {
      if (response.status == true) {
        bookingInfo = response.data!;
      } else {}
      setState(() {
        isLoading = false;
      });
    });
  }

  showHistoryInfoSheet(
      BuildContext mainContext, ResServiceBookingHistory info) async {
    final res = await showModalBottomSheet(
      context: mainContext,
      backgroundColor: AppColor.colorWhite,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding:
              const EdgeInsets.only(left: 25.0, right: 25, bottom: 25, top: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  height: 2,
                  width: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: AppColor.colorGrayDark,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  appText(
                      text: "History",
                      style: AppStyle.textStyleBold.copyWith(fontSize: 18)),
                  Spacer(),
                  Align(
                      alignment: Alignment.topRight,
                      child: formatBookingStatus(info.status.toString())),
                ],
              ),
              const SizedBox(height: 16),
              formatRowValue("Name", info.userInfo.name.toString()),
              formatRowValue("Phone Number", info.userInfo.mobile.toString()),
              formatRowValue("Status", info.status.toString()),
              if (info.comments.toString() != "")
                formatRowValue("Comments", info.comments.toString()),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
    if (res != null) {
      return Future.value(res);
    }
  }

  Widget formatBookingStatus(String name) {
    if (name == "CREATED") {
      return Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), color: Color(0xFF2B81FA)),
        child: appText(
            text: name,
            style: AppStyle.labelStyle
                .copyWith(fontSize: 10, color: AppColor.colorWhite)),
      );
    } else if (name == "SCHEDULED") {
      return Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), color: Color(0xFFB16705)),
        child: appText(
            text: name,
            style: AppStyle.labelStyle
                .copyWith(fontSize: 10, color: AppColor.colorWhite)),
      );
    } else if (name == "PROCESSED") {
      return Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), color: Color(0xFF004712)),
        child: appText(
            text: name,
            style: AppStyle.labelStyle
                .copyWith(fontSize: 10, color: AppColor.colorWhite)),
      );
    } else if (name == "COMPLETED") {
      return Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), color: Color(0xB305C536)),
        child: appText(
            text: name,
            style: AppStyle.labelStyle
                .copyWith(fontSize: 10, color: AppColor.colorWhite)),
      );
    } else if (name == "CANCELLED") {
      return Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), color: Color(0xFFFA2B2B)),
        child: appText(
            text: name,
            style: AppStyle.labelStyle
                .copyWith(fontSize: 10, color: AppColor.colorWhite)),
      );
    } else {
      return Container();
    }
  }

  Widget formatRowValue(String name, String value) {
    return Container(
      padding: const EdgeInsets.only(left: 10.0, right: 10, top: 5, bottom: 5),
      child: Row(
        children: [
          appText(text: name, style: AppStyle.labelStyle),
          Spacer(),
          appText(text: value, style: AppStyle.valueStyle)
        ],
      ),
    );
  }

  Widget formatColumnValue(String name, String value) {
    return Container(
      padding: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          appText(text: name, style: AppStyle.labelStyle),
          SizedBox(height: 3),
          appText(text: value, style: AppStyle.valueStyle)
        ],
      ),
    );
  }
}
