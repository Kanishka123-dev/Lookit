import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/views/Assets/AddAssetsScreen.dart';
import 'package:makkalcalendar/views/katturaikal/KatturaiAddScreen.dart';
import 'package:flutter/material.dart';

import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';

class AnmekaPathivalarScreen extends StatefulWidget {
  AnmekaPathivalarScreen({super.key});

  @override
  State<AnmekaPathivalarScreen> createState() => _AnmekaPathivalarScreenState();
}

class _AnmekaPathivalarScreenState extends State<AnmekaPathivalarScreen> {
  var imageList1 = [
    "assets/images/png/img_temple.png",
    "assets/images/png/ic_menu_moonday.png",
    AppImage.img_button_list5,
    "assets/images/png/whatsapp.png",
  ];
  var navigatList1 = [
    AddAssetsScreen(
        categoryId: Constants.galleryCategory.toString(),
        title: "கோவில்களை சேர்க்க"),
    KatturaiAddScreen(),
    AddAssetsScreen(
        categoryId: Constants.galleryCategory.toString(),
        title: "விசேஷ தகவல்கள் சேர்க்க"),
    AddAssetsScreen(
        categoryId: Constants.whatsappCategory.toString(),
        title: "Whatsapp தகவல்கள் சேர்க்க"),
  ];

  var listStartColor = [
    Color(0xFFB9D7E5),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
  ];

  var listEndColor = [
    Color(0xFFA7EFFD),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        centerTitle: true,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: Column(
        children: [
          formatPageHeader("மக்கள் நாட்காட்டியில் இணைக்க"),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(10),
                child: Column(
                  children: [
                    formatMenuRight(
                        context: context,
                        strBackImage: AppImage.imgServiceBack1,
                        strMainImage: "assets/images/png/img_temple.png",
                        strTitle: "கோவில்கள்",
                        object: "1",
                        strMessage:
                            "உங்கள் ஊர் கோவில்கள் மற்றும் தல வரலாறு, மக்கள் நாட்காட்டியுடன் இணைப்பதன் மூலம் உலக மக்களுக்கு சென்றடைய தகவல்களை பதிவிடவும்.",
                        strButton: "பதிவு செய்ய",
                        strButton1: "பதிவு செய்ய",
                        color: AppColor.colorPrimary),
                    SizedBox(height: 20),
                    formatMenuLeft(
                        context: context,
                        strBackImage: AppImage.imgServiceBack2,
                        strMainImage: "assets/images/png/ic_menu_moonday.png",
                        strTitle: "ஆன்மீக குறிப்புகள்",
                        object: "2",
                        strMessage:
                            "உங்கள் ஊர் திருவிழாக்கள் மற்றும் கோவில் பண்டிகைகள், விசேஷ தினங்கள் ஆகியவற்றை மக்கள் நாட்காட்டி செயலி மூலம் உலக மக்களுக்கு தெரியப்படுத்தி அனைவருக்கும் ஆன்மீக அருள் கிடைக்க பதிவிடவும்.",
                        strButton: "பதிவு செய்ய",
                        strButton1: "பதிவு செய்ய",
                        color: AppColor.colorSecondary),
                    SizedBox(height: 20),
                    formatMenuRight(
                        context: context,
                        strBackImage: AppImage.imgServiceBack5,
                        strMainImage: AppImage.img_button_list5,
                        strTitle: "விசேஷ தகவல்கள்",
                        object: "3",
                        strMessage:
                            "ஆன்மீக குறிப்புகள், ஆன்மீக தலங்கள் மற்றும் ஆன்மீக சம்பந்தப்பட்ட கருத்துக்களை மக்கள் நாட்காட்டி செயலி மூலம் இணைத்து உலக மக்களுக்கு நீங்களும் ஆன்மீக வழிகாட்டியாக இருக்க உங்களின் ஆன்மிக கருத்துகளை பதிவிடவும்.",
                        strButton: "பதிவு செய்ய",
                        strButton1: "பதிவு செய்ய",
                        color: AppColor.colorPrimary),
                    SizedBox(height: 20),
                    formatMenuLeft(
                        context: context,
                        strBackImage: AppImage.imgServiceBack5,
                        strMainImage: "assets/images/png/whatsapp.png",
                        strTitle: "Whatsapp செய்திகள் (ஆன்மீகம்)",
                        object: "4",
                        strMessage:
                            "நீங்கள் தினசரி வாட்ஸ் அப் செயலியில் வரும் ஆன்மீக செய்திகளை இதில் இணைத்து மற்றவர்களும் பயனடைந்திட மக்கள் நாட்காட்டி செயலி மூலம் பகிரலாம்.",
                        strButton: "பதிவு செய்ய",
                        strButton1: "பதிவு செய்ய",
                        color: AppColor.colorSecondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget formatMenuLeft(
      {required BuildContext context,
      required String strBackImage,
      required String strMainImage,
      required String strTitle,
      required String strMessage,
      required String strButton,
      required String strButton1,
      required String object,
      required Color color}) {
    return Container(
      height: 250,
      child: Stack(
        children: [
          Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.only(right: 10),
                height: 250,
                width: (MediaQuery.of(context).size.width / 3) * 1.80,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(strBackImage), // Your asset image
                    fit: BoxFit
                        .cover, // This ensures the image covers the entire container
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Stack(
                  children: [
                    Align(
                        alignment: Alignment.centerRight,
                        child:
                            Image.asset(strMainImage, height: 120, width: 120)),
                  ],
                ),
              )),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: (MediaQuery.of(context).size.width / 3) * 1.80,
              child: Card(
                child: Container(
                  height: 230,
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Center(
                        child: appText(
                            text: strTitle,
                            textAlign: TextAlign.start,
                            style:
                                AppStyle.textStyleBold.copyWith(fontSize: 13)),
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: appText(
                            maxLines: 10,
                            text: strMessage,
                            style: AppStyle.textStyleNormal
                                .copyWith(fontSize: 11)),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (object == "1") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                        Constants.templeCategory.toString(),
                                    title: "கோவில்களை சேர்க்க"));
                          } else if (object == "2") {
                            navigatePush(context, KatturaiAddScreen());
                          } else if (object == "3") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                        Constants.specialInfoCategory.toString(),
                                    title: "விசேஷ தகவல்கள் சேர்க்க"));
                          } else if (object == "4") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                        Constants.whatsappCategory.toString(),
                                    title: "Whatsapp தகவல்கள் சேர்க்க"));
                          }
                        },
                        child: Container(
                          width: double.maxFinite,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.0),
                            color: color,
                          ),
                          child: Center(
                            child: appText(
                                text: strButton1,
                                style: AppStyle.textStyleMedium
                                    .copyWith(color: AppColor.colorWhite)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget formatMenuRight(
      {required BuildContext context,
      required String strBackImage,
      required String strMainImage,
      required String strTitle,
      required String strMessage,
      required String strButton,
      required String strButton1,
      required String object,
      required Color color}) {
    return Container(
      height: 250,
      child: Stack(
        children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.only(right: 10),
                height: 250,
                width: (MediaQuery.of(context).size.width / 3) * 1.80,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(strBackImage), // Your asset image
                    fit: BoxFit
                        .cover, // This ensures the image covers the entire container
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Stack(
                  children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child:
                            Image.asset(strMainImage, height: 120, width: 120)),
                  ],
                ),
              )),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: (MediaQuery.of(context).size.width / 3) * 1.80,
              child: Card(
                child: Container(
                  height: 220,
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Center(
                        child: appText(
                            text: strTitle,
                            textAlign: TextAlign.start,
                            style:
                                AppStyle.textStyleBold.copyWith(fontSize: 13)),
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: appText(
                            maxLines: 10,
                            text: strMessage,
                            style: AppStyle.textStyleNormal
                                .copyWith(fontSize: 11)),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (object == "1") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                    Constants.templeCategory.toString(),
                                    title: "கோவில்கள் சேர்க்க"));
                          } else if (object == "2") {
                            navigatePush(context, KatturaiAddScreen());
                          } else if (object == "3") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                    Constants.specialInfoCategory.toString(),
                                    title: "விசேஷ தகவல்கள் சேர்க்க"));
                          } else if (object == "4") {
                            navigatePush(
                                context,
                                AddAssetsScreen(
                                    categoryId:
                                    Constants.whatsappCategory.toString(),
                                    title: "Whatsapp தகவல்கள் சேர்க்க"));
                          }
                        },
                        child: Container(
                          width: double.maxFinite,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.0),
                            color: color,
                          ),
                          child: Center(
                            child: appText(
                                text: strButton1,
                                style: AppStyle.textStyleMedium
                                    .copyWith(color: AppColor.colorWhite)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
