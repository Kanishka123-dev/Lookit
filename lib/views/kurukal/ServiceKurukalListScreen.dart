import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/kurukal/ServiceKurukalViewScreen.dart';
import 'package:flutter/material.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultServiceProvider.dart';

class ServiceKurukalListScreen extends StatefulWidget {
  String type;

  ServiceKurukalListScreen({super.key, required this.type});

  @override
  State<ServiceKurukalListScreen> createState() =>
      _ServiceKurukalListScreenState();
}

class _ServiceKurukalListScreenState extends State<ServiceKurukalListScreen> {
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
    } else if (widget.type == Constants.serviceTypeKurukal) {
      title = "ஆன்மீக குருக்கள்";
    }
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
                                ServiceKurukalViewScreen(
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
                                children: [
                                  Center(
                                    child: showSquareImage(
                                        context: context,
                                        height: 150,
                                        width: 150,
                                        border: false,
                                        placeholder: AppImage.login,
                                        imageURL: listProfile[index]
                                            .fullImgPath
                                            .toString()),
                                  ),
                                  SizedBox(height: 16),
                                  appText(
                                      textAlign: TextAlign.center,
                                      text: listProfile[index].name.toString(),
                                      style: AppStyle.textStyleMedium.copyWith(
                                          color: AppColor.colorPrimary,
                                          fontSize: 15)),
                                  SizedBox(height: 10),
                                  appText(
                                    text:
                                        listProfile[index].shortDesc.toString(),
                                    style: AppStyle.textStyleNormal
                                        .copyWith(fontSize: 12, height: 1.8),
                                  ),
                                  SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Spacer(),
                                      Container(
                                        padding: EdgeInsets.only(
                                            top: 5,
                                            bottom: 5,
                                            left: 16,
                                            right: 16),
                                        decoration: BoxDecoration(
                                            color: AppColor.colorPrimary,
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        child: appTextWithImage(
                                            text: "Read More",
                                            style: AppStyle.textStyleMedium
                                                .copyWith(
                                                    color: AppColor.colorWhite),
                                            suffix: Icon(
                                              Icons.arrow_right_alt_sharp,
                                              color: AppColor.colorWhite,
                                            )),
                                      )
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
