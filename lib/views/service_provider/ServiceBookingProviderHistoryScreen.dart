import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:flutter/material.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceBookingHistory.dart';
import 'ServiceBookingDetailsScreen.dart';

class ServiceBookingProviderHistoryScreen extends StatefulWidget {
  String profileId;

  ServiceBookingProviderHistoryScreen({super.key, required this.profileId});

  @override
  State<ServiceBookingProviderHistoryScreen> createState() =>
      _ServiceBookingProviderHistoryScreenState();
}

class _ServiceBookingProviderHistoryScreenState
    extends State<ServiceBookingProviderHistoryScreen> {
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
                  margin: EdgeInsets.all(10),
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
                              placeholder: AppImage.login,
                              imageURL: listBooking[index]
                                  .userInfo
                                  .profileImage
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
                                        .userInfo
                                        .name
                                        .toString(),
                                    style: AppStyle.textStyleSemiBold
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
        .getAccessServiceHistoryByProvider(20, 0, widget.profileId)
        .then((response) {
      if (response.status == true) {
        listBooking = response.data!;
      } else {}
      setState(() {
        isLoading = false;
      });
    });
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
