import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:flutter/material.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceBookingHistory.dart';
import 'ServiceBookingDetailsScreen.dart';

class ServiceBookingUserHistoryScreen extends StatefulWidget {
  ServiceBookingUserHistoryScreen({super.key});

  @override
  State<ServiceBookingUserHistoryScreen> createState() =>
      _ServiceBookingUserHistoryScreenState();
}

class _ServiceBookingUserHistoryScreenState
    extends State<ServiceBookingUserHistoryScreen> {
  bool isLoading = true;
  List<ResServiceBookingHistory> listBooking = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessAstrologerBookings(buildContext: context);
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
          : Container(
              padding: EdgeInsets.all(5),
              child: listBooking.length == 0
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: appText(
                            text: "No Booking Found",
                            style: AppStyle.textAppStyle.copyWith(
                                color: AppColor.colorTextMedium,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                    )
                  : ListView.separated(
                      itemCount: listBooking.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () {
                            navigatePush(
                                context,
                                ServiceBookingDetailsScreen(
                                    id: listBooking[index].id.toString()));
                          },
                          child: Container(
                              margin:
                                  EdgeInsets.only(left: 10, right: 10, top: 10),
                              width: double.maxFinite,
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: AppColor.colorPrimary),
                                  color: AppColor.colorWhite,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      showCircularImage(
                                          context: context,
                                          height: 45,
                                          width: 45,
                                          border: true,
                                          placeholder:
                                              getServicePlaceHolderImage(
                                                  listBooking[index]
                                                      .serviceTypeId
                                                      .toString()),
                                          imageURL: listBooking[index]
                                              .providerInfo
                                              .fullImgPath
                                              .toString()),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            appText(
                                                text: listBooking[index]
                                                            .providerInfo
                                                            .name
                                                            .toString() ==
                                                        "null"
                                                    ? "Awaiting?"
                                                    : listBooking[index]
                                                        .providerInfo
                                                        .name
                                                        .toString(),
                                                style: AppStyle
                                                    .textStyleSemiBold
                                                    .copyWith(
                                                        color:
                                                            AppColor.colorBlack,
                                                        fontSize: 16)),
                                            SizedBox(height: 5),
                                            Container(
                                              padding: EdgeInsets.only(
                                                  left: 5,
                                                  top: 2,
                                                  bottom: 2,
                                                  right: 5),
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                  color:
                                                      AppColor.colorSecondary),
                                              child: appText(
                                                  text: listBooking[index]
                                                      .typeTmname
                                                      .toString(),
                                                  style: AppStyle
                                                      .textStyleNormal
                                                      .copyWith(
                                                          color: AppColor
                                                              .colorWhite,
                                                          fontSize: 12)),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          appText(
                                              text: AppDateUtils
                                                  .formatDateTimeFromString(
                                                      listBooking[index]
                                                          .bookingDate
                                                          .toString(),
                                                      AppDateUtils
                                                          .DatePattern1),
                                              style: AppStyle.textStyleMedium
                                                  .copyWith(fontSize: 10)),
                                          SizedBox(height: 5),
                                          formatBookingStatus(listBooking[index]
                                              .status
                                              .toString())
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              )),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return Container(height: 10);
                      },
                    ),
            ),
    );
  }

  accessAstrologerBookings({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices()
        .getAccessServiceHistoryByUser(20, 0, Constants.strUserId)
        .then((response) {
      if (response.status == true) {
        listBooking = response.data!;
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
              formatBillingValue("Name", info.userInfo.name.toString()),
              formatBillingValue(
                  "Phone Number", info.userInfo.mobile.toString()),
              formatBillingValue(
                  "Booking At",
                  AppDateUtils.formatDateTimeFromString(
                      info.bookingDate.toString(), AppDateUtils.DatePattern1)),
              if (info.scheduleDate.toString() != "")
                formatBillingValue(
                    "Schedule At",
                    AppDateUtils.formatDateTimeFromString(
                        info.scheduleDate.toString(),
                        AppDateUtils.DatePattern1)),
              if (info.completedDate.toString() != "")
                formatBillingValue(
                    "Completed At",
                    AppDateUtils.formatDateTimeFromString(
                        info.completedDate.toString(),
                        AppDateUtils.DatePattern1)),
              formatBillingValue("Spend Coins", info.coins.toString()),
              formatBillingValue("Status", info.status.toString()),
              if (info.comments.toString() != "")
                formatBillingValue("Comments", info.comments.toString()),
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

  Widget formatBillingValue(String name, String value) {
    return Container(
      padding: const EdgeInsets.only(left: 10.0, right: 10, bottom: 10),
      child: Row(
        children: [
          appText(text: name, style: AppStyle.labelStyle),
          Spacer(),
          appText(text: value, style: AppStyle.valueStyle)
        ],
      ),
    );
  }
}
