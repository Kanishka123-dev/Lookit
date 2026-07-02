import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppDateUtils.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/profiles/ResultAstroProfile.dart';
import 'ProfileCreateUpdateScreen.dart';

class ProfileViewScreen extends StatefulWidget {
  String profileId;

  ProfileViewScreen({super.key, required this.profileId});

  @override
  State<ProfileViewScreen> createState() => _ProfileViewScreenState();
}

class _ProfileViewScreenState extends State<ProfileViewScreen> {
  bool isLoading = true;
  ResConnectedProfile selectedProfileInfo = ResConnectedProfile();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessProfileById(buildContext: context, profileId: widget.profileId);
    });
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
          title: Text(
            "",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),),
      body: SingleChildScrollView(
        child: isLoading
            ? fullScreenLoader()
            : Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        showCircularImage(
                            context: context,
                            height: 50,
                            width: 50,
                            border: true,
                            placeholder: AppImage.login,
                            imageURL:
                                selectedProfileInfo.fullImgPath.toString()),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              appText(
                                  text:
                                      selectedProfileInfo.childName.toString(),
                                  style: AppStyle.textStyleMedium.copyWith(
                                      color: AppColor.colorBlack,
                                      fontSize: 14)),
                              appText(
                                  text: AppDateUtils.formatDateFromString(
                                      selectedProfileInfo.dob.toString() +
                                          " " +
                                          selectedProfileInfo.time.toString(),
                                      AppDateUtils.DatePattern1),
                                  style: AppStyle.textStyleNormal
                                      .copyWith(fontSize: 12)),
                              appText(
                                  text: selectedProfileInfo.birthLocation
                                      .toString(),
                                  style: AppStyle.textStyleNormal
                                      .copyWith(fontSize: 12))
                            ],
                          ),
                        ),
                        IconButton(
                            onPressed: () {
                              navigatePushCallBack(
                                      context,
                                  ProfileCreateUpdateScreen(
                                          profileId: widget.profileId))
                                  .then((value) {
                                accessProfileById(
                                    buildContext: context,
                                    profileId: widget.profileId);
                              });
                              ;
                            },
                            icon: SvgPicture.asset(AppImage.imgEditProfile,
                                height: 25,
                                width: 25,
                                colorFilter: const ColorFilter.mode(
                                    AppColor.colorPrimary, BlendMode.srcIn)))
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  accessProfileById(
      {required BuildContext buildContext, required String profileId}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessProfileById(profileId).then((response) {
      selectedProfileInfo = response.data!;
      setState(() {
        isLoading = false;
      });
    });
  }
}
