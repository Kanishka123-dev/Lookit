import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/views/Assets/AddAssetsScreen.dart';
import 'package:makkalcalendar/views/Assets/AssetsManageScreen.dart';
import 'package:makkalcalendar/views/katturaikal/KatturaiAddScreen.dart';
import 'package:makkalcalendar/views/katturaikal/KatturiaManageScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetSupport.dart';

class AnmekaPathipukalScreen extends StatefulWidget {
  AnmekaPathipukalScreen({super.key});

  @override
  State<AnmekaPathipukalScreen> createState() => _AnmekaPathipukalScreenState();
}

class _AnmekaPathipukalScreenState extends State<AnmekaPathipukalScreen> {
  bool isKatturaiOpen = false;
  bool isThokupuOpen = false;
  bool isWhatsappThokupuOpen = false;
  bool isSpecialOpen = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: Column(
        children: [
          formatPageHeader("ஆன்மீக பதிப்புகள்"),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        profileCommonButton(
                          iconStart: AppImage.ic_profile_user,
                          buttonTitle: "கட்டுரைகள்",
                          onTap: () {
                            setState(() {
                              isKatturaiOpen = !isKatturaiOpen;
                            });
                          },
                        ),
                        Visibility(
                            visible: isKatturaiOpen,
                            child: Column(
                              children: [
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.add_box_outlined,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "உருவாக்கு",
                                  onTap: () {
                                    navigatePush(context, KatturaiAddScreen());
                                  },
                                ),
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.list_alt,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "நிர்வகிக்கவும்",
                                  onTap: () {
                                    navigatePush(
                                        context, KatturiaManageScreen());
                                  },
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                  Divider(
                    height: 10,
                    color: AppColor.colorGrayLight,
                    thickness: 1,
                  ),
                  Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        profileCommonButton(
                          iconStart: AppImage.ic_profile_user,
                          buttonTitle: "தொகுப்பு",
                          onTap: () {
                            setState(() {
                              isThokupuOpen = !isThokupuOpen;
                            });
                          },
                        ),
                        Visibility(
                            visible: isThokupuOpen,
                            child: Column(
                              children: [
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.add_box_outlined,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "உருவாக்கு",
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        AddAssetsScreen(
                                            categoryId: Constants
                                                .galleryCategory
                                                .toString(),
                                            title: "கேலரி தொகுப்பு சேர்க்க"));
                                  },
                                ),
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.list_alt,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "நிர்வகிக்கவும்",
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        AssetsManageScreen(
                                            category:
                                                Constants.galleryCategory));
                                  },
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                  Divider(
                    height: 10,
                    color: AppColor.colorGrayLight,
                    thickness: 1,
                  ),
                  Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        profileCommonButton(
                          iconStart: AppImage.ic_profile_user,
                          buttonTitle: "Whatsapp தொகுப்பு",
                          onTap: () {
                            setState(() {
                              isWhatsappThokupuOpen = !isWhatsappThokupuOpen;
                            });
                          },
                        ),
                        Visibility(
                            visible: isWhatsappThokupuOpen,
                            child: Column(
                              children: [
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.add_box_outlined,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "உருவாக்கு",
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => AddAssetsScreen(
                                                categoryId: Constants
                                                    .whatsappCategory
                                                    .toString(),
                                                title:
                                                    "Whatsapp தொகுப்பு சேர்க்க")));
                                  },
                                ),
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.list_alt,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "நிர்வகிக்கவும்",
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        AssetsManageScreen(
                                            category:
                                                Constants.whatsappCategory));
                                  },
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                  Divider(
                    height: 10,
                    color: AppColor.colorGrayLight,
                    thickness: 1,
                  ),
                  Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        profileCommonButton(
                          iconStart: AppImage.ic_profile_user,
                          buttonTitle: "விசேஷ தகவல்கள்",
                          onTap: () {
                            setState(() {
                              isSpecialOpen = !isSpecialOpen;
                            });
                          },
                        ),
                        Visibility(
                            visible: isSpecialOpen,
                            child: Column(
                              children: [
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.add_box_outlined,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "உருவாக்கு",
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => AddAssetsScreen(
                                                categoryId: Constants
                                                    .specialInfoCategory
                                                    .toString(),
                                                title:
                                                    "விசேஷ தகவல்கள் சேர்க்க")));
                                  },
                                ),
                                SizedBox(height: 10),
                                profileSubButton(
                                  iconStart: Icon(
                                    Icons.list_alt,
                                    color: AppColor.colorPrimary,
                                  ),
                                  buttonTitle: "நிர்வகிக்கவும்",
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        AssetsManageScreen(
                                            category:
                                                Constants.specialInfoCategory));
                                  },
                                ),
                              ],
                            )),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

profileCommonButton({
  required String iconStart,
  required String buttonTitle,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 5),
          Container(
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
                color: AppColor.colorPrimary,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: AppColor.colorPrimary)),
            child: SvgPicture.asset(
              iconStart,
              height: 30,
              colorFilter:
                  const ColorFilter.mode(AppColor.colorWhite, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            buttonTitle,
            // 'நாள்',
            style: const TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontWeight: FontWeight.w500,
                fontSize: 14),
            textAlign: TextAlign.start,
          ),
          const Spacer(),
          const Icon(
            Icons.arrow_forward_ios,
            color: AppColor.colorPrimary,
            size: 15,
          ),
          const SizedBox(width: 10),
        ],
      ),
    ),
  );
}

profileSubButton({
  required Widget iconStart,
  required String buttonTitle,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      margin: EdgeInsets.only(left: 45),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          iconStart,
          const SizedBox(width: 5),
          Text(
            buttonTitle,
            // 'நாள்',
            style: const TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontWeight: FontWeight.w500,
                fontSize: 14),
            textAlign: TextAlign.start,
          ),
          const Spacer(),
          const Icon(
            Icons.arrow_forward_ios,
            color: AppColor.colorPrimary,
            size: 15,
          ),
          const SizedBox(width: 10),
        ],
      ),
    ),
  );
}
