import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/BottomCurveClipper.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/ImageViewerScreen.dart';
import 'package:url_launcher/url_launcher.dart';

class Eventlist extends StatefulWidget {
  const Eventlist({Key? key}) : super(key: key);

  @override
  _EventlistState createState() => _EventlistState();
}

class _EventlistState extends State<Eventlist> {
  Map<String, dynamic>? jsonData;
  bool isloading = false;
  bool isFabOpen = false;

  @override
  void initState() {
    super.initState();
    getAccesssevents();
  }

  getAccesssevents() async {
    setState(() {
      isloading = true;
    });
    APIServices().getrasieventsrules().then((response) {
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey("competition")) {
        setState(() {
          jsonData = decodedData["competition"];
          isloading = false;
        });
        print("jsonData: $jsonData");
      } else {
        setState(() {
          jsonData = null; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            navigatePop(context);
          },
        ),
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
      ),
      body: isloading
          ? Column(
              children: [
                Expanded(child: fullScreenLoader()),
              ],
            )
          : SingleChildScrollView(
              child: Form(
                child: Column(children: [
                  formatcurvedlayer(),
                  SizedBox(height: 20),
                  formatevent(context, jsonData!),
                  SizedBox(height: 20),
                  jsonData!["payment_link"] != null
                      ? GestureDetector(
                          onTap: () {
                            final String url = jsonData!["payment_link"];
                            launchUrl(Uri.parse(url));
                            // launchUrlString(url, mode: LaunchMode.externalApplication);
                          },
                          child: Container(
                            height: 40,
                            width: double.infinity,
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              color: AppColor.colorGreen,
                              // border: Border.all(color: AppColor.colorPrimary),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                "பதிவு செய்ய",
                                style: AppStyle.textStyleSemiBold.copyWith(
                                    fontSize: 17, color: AppColor.colorwhite),
                              ),
                            ),
                          ),
                        )
                      : SizedBox(),
                  SizedBox(height: 20),
                ]),
              ),
            ),
    );
  }
}

formatcurvedlayer() {
  return SizedBox(
    height: 150,
    child: Stack(
      children: [
        ClipPath(
          clipper: BottomCurveClipper(),
          child: Container(
            height: 130,
            color: AppColor.colorPrimary,
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColor.colorPrimary,
                    AppColor.colorwhite,
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColor.colorwhite,
                        AppColor.colorPrimary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Center(
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.transparent,
                          child: ClipRRect(
                              child: Image.asset(AppImage.login,
                                  height: 50)), // Replace with your image URL
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              //  CircleAvatar(
              //   radius: 50,
              //   backgroundColor: Colors.transparent,
              //   child: ClipRRect(
              //       child: Image.asset(AppImage.login,
              //           height: 50)), // Replace with your image URL
              // ),
            ),
          ),
        ),
      ],
    ),
  );
}

formatevent(BuildContext context, Map<String, dynamic> jsonData) {
  return Container(
    child: Column(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Text(
            "ஆன்லைன் கோலப்போட்டிக்கான பொதுவான விதிமுறைகள் மற்றும் நிபந்தனைகள் :",
            style: AppStyle.textStyleBold
                .copyWith(fontSize: 16, color: AppColor.colorPrimary),
          ),
        ),
        SizedBox(height: 10),
        // InkWell(
        //   onTap: () {},
        //   child: ClipRRect(
        //     borderRadius: BorderRadius.circular(10),
        //     child: Image.network(
        //       jsonData["image"] ?? "https://via.placeholder.com/300",
        //       // height: 200,

        //       width: double.infinity,
        //       fit: BoxFit.cover,
        //     ),
        //   ),
        // ),
        GestureDetector(
            onTap: () {
              List<String> listImages = [];
              listImages.add(jsonData["image"].toString());
              navigatePushCallBack(
                  context,
                  ImageViewerScreen(
                    imageIndex: 0,
                    listImages: listImages,
                  ));
            },
            child: Container(
                child:
                    Image.network(jsonData["image"], width: 300, height: 300))),
        SizedBox(
          height: 10,
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          height: 40,
          decoration: BoxDecoration(
            color: AppColor.colorPrimary,
            border: Border.all(color: AppColor.colorPrimary),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "நுழைவு கட்டணம்:",
                style: AppStyle.txtTitle
                    .copyWith(fontSize: 18, color: AppColor.colorwhite),
              ),
              const SizedBox(width: 10),
              Text(
                jsonData["entry_fee"].toString(),
                style: AppStyle.txtTitle
                    .copyWith(fontSize: 20, color: AppColor.colorwhite),
              ),
              // Text(
              //   "மட்டும்",
              //   style: AppStyle.txtTitle
              //       .copyWith(fontSize: 14, color: AppColor.colorPrimary),
              // ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "தகுதி:",
                textAlign: TextAlign.left,
                style: AppStyle.textStyleBold
                    .copyWith(fontSize: 16, color: AppColor.colorPrimary),
              ),
              Divider(),
              Text(
                jsonData["eligibility"],
                style: AppStyle.textStyleMedium
                    .copyWith(fontSize: 14, color: AppColor.colorBlack),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "சமர்ப்பிக்கும் வழிமுறை :",
                textAlign: TextAlign.left,
                style: AppStyle.textStyleBold
                    .copyWith(fontSize: 16, color: AppColor.colorPrimary),
              ),
              Divider(),
              Text(
                jsonData["submission_process"],
                style: AppStyle.textStyleMedium
                    .copyWith(fontSize: 14, color: AppColor.colorBlack),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "சமர்ப்பிக்க கடைசி தேதி",
                textAlign: TextAlign.left,
                style: AppStyle.textStyleBold
                    .copyWith(fontSize: 16, color: AppColor.colorPrimary),
              ),
              Divider(),
              Text(
                jsonData["submission_deadline"],
                style: AppStyle.textStyleSemiBold
                    .copyWith(fontSize: 14, color: AppColor.colorBlack),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "பரிசு விவரம்",
                textAlign: TextAlign.left,
                style: AppStyle.textStyleBold
                    .copyWith(fontSize: 16, color: AppColor.colorPrimary),
              ),
              Divider(),
              Text(
                jsonData["prizes"],
                style: AppStyle.textStyleSemiBold
                    .copyWith(fontSize: 14, color: AppColor.colorBlack),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 15,
        ),
        // Container(
        //   margin: const EdgeInsets.only(left: 10, right: 10),
        //   child: Column(
        //     // mainAxisAlignment: MainAxisAlignment.start,
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Text(
        //         "சமர்ப்பிக்க கடைசி தேதி",
        //         textAlign: TextAlign.left,
        //         style: AppStyle.textStyleBold
        //             .copyWith(fontSize: 16, color: AppColor.colorPrimary),
        //       ),
        //       Divider(),
        //       Text(
        //         jsonData["submission_deadline"],
        //         style: AppStyle.textStyleSemiBold
        //             .copyWith(fontSize: 14, color: AppColor.colorBlack),
        //       ),
        //     ],
        //   ),
        // ),
        SizedBox(
          height: 10,
        ),
        Text(
          "போட்டியின் முடிவுகள்:",
          textAlign: TextAlign.start,
          style: AppStyle.textStyleBold
              .copyWith(fontSize: 16, color: AppColor.colorPrimary),
        ),
        Divider(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: jsonData["terms"].map<Widget>((item) {
            return Container(
              margin: const EdgeInsets.only(left: 10, right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "✦ ${item.toString()}",
                    textAlign: TextAlign.left,
                    style: AppStyle.textStyleSemiBold
                        .copyWith(fontSize: 14, color: AppColor.colorBlack),
                  ),
                  SizedBox(
                    height: 5,
                  )
                ],
              ),
            );
          }).toList(), // <-- Important to convert to a List!
        ),
        SizedBox(
          height: 10,
        ),
        Container(
            // height: 80,
            margin: const EdgeInsets.only(left: 10, right: 10),
            padding:
                const EdgeInsets.only(left: 10, right: 10, top: 3, bottom: 10),
            decoration: BoxDecoration(
              color: AppColor.colorPrimary,
              border: Border.all(color: AppColor.colorPrimary),
              borderRadius: BorderRadius.circular(10),
            ),
            // margin: const EdgeInsets.only(left: 10, right: 10),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    "குறிப்பு :",
                    textAlign: TextAlign.left,
                    style: AppStyle.textStyleBold
                        .copyWith(fontSize: 14, color: AppColor.colorwhite),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    jsonData["condition"],
                    style: AppStyle.textStyleBold
                        .copyWith(fontSize: 14, color: AppColor.colorwhite),
                  ),
                ])),
        SizedBox(
          height: 10,
        ),
      ],
    ),
  );
}
