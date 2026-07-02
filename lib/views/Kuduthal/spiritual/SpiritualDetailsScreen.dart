// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter_svg/svg.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart' as html_style;
import 'package:flutter_html/flutter_html.dart';
import 'package:share_plus/share_plus.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/APIConfig.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/res/AppImage.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Constants.dart';
import '../../../core/widgets/WidgetSupport.dart';
import '../../../models/spiritual/ResultSpiritualTypeDetails.dart';

class SpiritualDetailsScreen extends StatefulWidget {
  final String type;
  final String typeName;

  const SpiritualDetailsScreen(
      {Key? key, required this.type, required this.typeName})
      : super(key: key);

  @override
  State<SpiritualDetailsScreen> createState() => _SpiritualDetailsScreenState();
}

class _SpiritualDetailsScreenState extends State<SpiritualDetailsScreen> {
  bool isLoading = true;
  List<ResSpiritualTypeDetails> listSpiritualDetails = [];

  String detailsName = '';
  String detailsDescription = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessSpiritualTypeDetails(buildContext: context, types: widget.type);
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
          actions: [
            Container(
              alignment: Alignment.centerRight,
              child: IconButton(
                padding: EdgeInsets.all(0),
                onPressed: () {
                  String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
                  String baseURL =
                      'http://play.google.com/store/apps/details?id=com.makkal.calendar';

                  String slug = listSpiritualDetails
                      .map((data) => "${data.name} \n\n (${data.description})")
                      .join("\n");

                  if (!slug.contains("https://www")) {
                    slug = slug.replaceAll(
                      "https://",
                      "https://www.",
                    );
                    slug = slug.replaceAll(
                      "<p>",
                      "",
                    );
                    slug = slug.replaceAll(
                      "</p>",
                      "",
                    );
                    slug = slug.replaceAll(
                      "<br>",
                      "",
                    );
                  }
                  Share.share('$appName\n$baseURL' +
                      "\n\n" +
                      widget.typeName! +
                      "\n\n" +
                      slug.toString());
                },
                icon: SvgPicture.asset(
                  AppImage.ic_share_post,
                  height: 30,
                  color: AppColor.colorPrimary,
                ),
              ),
            ),

            //   Container(
            //     margin: EdgeInsets.only(right: 5),
            //     child: GestureDetector(
            //       onTap: () async {
            //         try {
            //           await Share.share(APIConfig.shareDeepLinkURL +
            //               "spiritual-info/" +
            //               widget.type +
            //               "/" +
            //               (widget.typeName).replaceAll(" ", "%20"));
            //         } catch (e) {
            //           print('=====>ShareError$e');
            //         }
            //       },
            //       child: Padding(
            //         padding: const EdgeInsets.all(7),
            //         child: Icon(
            //           Icons.share,
            //           color: AppColor.colorPrimary,
            //           size: 25,
            //         ),
            //       ),
            //     ),
            //   ),
          ]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          formatPageHeader(widget.typeName),
          isLoading
              ? Expanded(child: fullScreenLoader())
              : listSpiritualDetails.length == 0
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: appText(
                            text: "No Data Found",
                            style: AppStyle.textAppStyle.copyWith(
                                color: AppColor.colorTextMedium,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                    )
                  : Expanded(
                      child: ListView.separated(
                        itemCount: listSpiritualDetails.length,
                        shrinkWrap: true,
                        physics: AlwaysScrollableScrollPhysics(),
                        scrollDirection: Axis.vertical,
                        itemBuilder: (context, index) {
                          // detailsName = listSpiritualDetails[index].name.toString();
                          // detailsDescription = listSpiritualDetails[index].description.toString();
                          return Padding(
                            padding: const EdgeInsets.only(
                                top: 10, left: 10, right: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all()),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: AppColor.colorthirdPrimary
                                        // gradient: LinearGradient(
                                        //   colors: [
                                        //     Constants.listColors[7],
                                        //     Constants.listColors[7],
                                        //     Colors.white
                                        //   ],
                                        //   begin: Alignment.topLeft,
                                        //   end: Alignment.bottomRight,
                                        // ),
                                        // color: Constants.listColors[index].withOpacity(0.5),
                                        ),
                                    width: double.maxFinite,
                                    padding: const EdgeInsets.only(
                                        left: 16.0,
                                        right: 10,
                                        bottom: 5,
                                        top: 10),
                                    child: appText(
                                      textAlign: TextAlign.center,
                                      text: listSpiritualDetails[index].name,
                                      style: AppStyle.txtFieldHeader.copyWith(
                                          fontSize: 18,
                                          color: AppColor.colorsecondPrimary),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 16.0, right: 10),
                                    child: html_style.Html(
                                      data: listSpiritualDetails[index]
                                          .description,
                                      style: {
                                        "p": html_style.Style(
                                            fontSize: FontSize(15)),
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return Container(height: 2);
                        },
                      ),
                    ),
          SizedBox(height: 10)
        ],
      ),
    );
  }

  accessSpiritualTypeDetails(
      {required BuildContext buildContext, required String types}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessSpiritualTypeDetails(types).then((response) {
      listSpiritualDetails = response.masterdat;
      setState(() {
        isLoading = false;
      });
    });
  }
}
