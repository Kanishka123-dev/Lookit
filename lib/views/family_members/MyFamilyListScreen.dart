import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/views/family_members/ProfileCreateUpdateScreen.dart';
import 'package:flutter/material.dart';

import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppDateUtils.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultAstroProfile.dart';
import 'ProfileViewScreen.dart';

class MyFamilyListScreen extends StatefulWidget {
  MyFamilyListScreen({super.key});

  @override
  State<MyFamilyListScreen> createState() => _MyFamilyListScreenState();
}

class _MyFamilyListScreenState extends State<MyFamilyListScreen> {
  bool isLoading = true;
  List<ResConnectedProfile> listConnectedProfile = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessProfileList(buildContext: context);
    });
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
            "குடும்ப உறுப்பினர்கள்",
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
            Container(
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColor.colorPrimary),
              padding: EdgeInsets.only(bottom: 2),
              child: IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: Colors.white, size: 22),
                onPressed: () {
                  navigatePush(
                      context, ProfileCreateUpdateScreen(profileId: "0"));
                },
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            isLoading
                ? Expanded(child: fullScreenLoader())
                : listConnectedProfile.length == 0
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
                        itemCount: listConnectedProfile.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              navigatePushCallBack(
                                  context,
                                  ProfileViewScreen(
                                      profileId: listConnectedProfile[index]
                                          .id
                                          .toString()));
                            },
                            child: Container(
                                width: double.maxFinite,
                                padding: EdgeInsets.all(16),
                                color: AppColor.colorWhite,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    showCircularImage(
                                        context: context,
                                        height: 50,
                                        width: 50,
                                        border: true,
                                        placeholder: AppImage.login,
                                        imageURL: listConnectedProfile[index]
                                            .fullImgPath
                                            .toString()),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          appText(
                                              text: listConnectedProfile[index]
                                                  .childName
                                                  .toString(),
                                              style: AppStyle.textStyleMedium
                                                  .copyWith(
                                                      color:
                                                          AppColor.colorBlack,
                                                      fontSize: 16)),
                                          appText(
                                              text: AppDateUtils
                                                  .formatDateFromString(
                                                      listConnectedProfile[
                                                                  index]
                                                              .dob
                                                              .toString() +
                                                          " " +
                                                          listConnectedProfile[
                                                                  index]
                                                              .time
                                                              .toString(),
                                                      AppDateUtils
                                                          .DatePattern1),
                                              style: AppStyle.textStyleNormal
                                                  .copyWith(fontSize: 12)),
                                          appText(
                                              text: listConnectedProfile[index]
                                                  .birthLocation
                                                  .toString(),
                                              style: AppStyle.textStyleNormal
                                                  .copyWith(fontSize: 12))
                                        ],
                                      ),
                                    ),
                                  ],
                                )),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return Divider(
                            thickness: 1,
                            color: AppColor.colorGrayLight,
                            height: 2,
                          );
                        },
                      )
          ],
        ));
  }

  accessProfileList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessConnectedProfileList().then((response) {
      listConnectedProfile = response.data;
      setState(() {
        isLoading = false;
      });
    });
  }
}
