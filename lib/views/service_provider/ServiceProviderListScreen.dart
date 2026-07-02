import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/service_provider/ServiceProfileViewScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceProvider.dart';

class ServiceProviderListScreen extends StatefulWidget {
  String type;

  ServiceProviderListScreen({super.key, required this.type});

  @override
  State<ServiceProviderListScreen> createState() =>
      _ServiceProviderListScreenState();
}

class _ServiceProviderListScreenState extends State<ServiceProviderListScreen> {
  bool isLoading = true;
  List<ResServiceProvider> listProfile = [];
  String title = "";

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessAstrologyProfileList(buildContext: context);
    });
    if (widget.type == Constants.serviceTypeJosiyar) {
      title = "ஜோதிடர்";
    } else if (widget.type == Constants.serviceTypeManaiyadiSasthiram) {
      title = "மனையடி சாஸ்த்திரர்";
    } else if (widget.type == Constants.serviceTypeIyer) {
      title = "ஐயர்";
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
          ? fullScreenLoader()
          : Container(
              padding: EdgeInsets.all(16),
              child: listProfile.length == 0
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: appText(
                            text: "No Profile Found",
                            style: AppStyle.textAppStyle.copyWith(
                                color: AppColor.colorTextMedium,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                    )
                  : ListView.separated(
                      itemCount: listProfile.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () {
                            navigatePushCallBack(
                                context,
                                ServiceProfileViewScreen(
                                    profileId:
                                        listProfile[index].id.toString()));
                          },
                          child: Container(
                              width: double.maxFinite,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: AppColor.colorWhite,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    color: AppColor.colorGrayLightHigh1,
                                    child: Center(
                                      child: showSquareImage(
                                          context: context,
                                          height: 150,
                                          width: 150,
                                          border: false,
                                          placeholder: getServicePlaceHolderImage(widget.type),
                                          imageURL: listProfile[index]
                                              .fullImgPath
                                              .toString()),
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Row(
                                    children: [
                                      appText(
                                          text: listProfile[index]
                                              .name
                                              .toString(),
                                          style: AppStyle.textStyleMedium
                                              .copyWith(
                                                  color:
                                                      AppColor.colorBlack,
                                                  fontSize: 20)),
                                      Spacer(),
                                      appText(
                                          text: listProfile[index]
                                              .experience
                                              .toString() +
                                              "yrs",
                                          style: AppStyle.textStyleMedium
                                              .copyWith(
                                              color: AppColor.colorPrimary,
                                              fontSize: 14)),
                                    ],
                                  ),
                                  RatingBarIndicator(
                                    rating: convertToDouble(
                                        listProfile[index].ratting),
                                    itemBuilder: (context, index) =>
                                        Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                    itemCount: 5,
                                    itemSize: 18.0,
                                    unratedColor: AppColor
                                        .colorPrimary
                                        .withAlpha(50),
                                    direction: Axis.horizontal,
                                  ),
                                  SizedBox(height: 10),
                                  appText(
                                    text:
                                        listProfile[index].expDesc.toString(),
                                    maxLines: 3,
                                    style: AppStyle.textStyleNormal
                                        .copyWith(fontSize: 12, height: 1.8),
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

  accessAstrologyProfileList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessApprovedProfileList(widget.type).then((response) {
      if (response.status == true) {
        listProfile = response.data!;
      } else {}
      setState(() {
        isLoading = false;
      });
    });
  }


}
