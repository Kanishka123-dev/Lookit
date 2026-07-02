// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/schedule/ResultScheduleDetails.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/APIConfig.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/widgets/WidgetSupport.dart';

class ScheduleDetailsScreen extends StatefulWidget {
  final String type;
  final String typeName;

  const ScheduleDetailsScreen(
      {Key? key, required this.type, required this.typeName})
      : super(key: key);

  @override
  State<ScheduleDetailsScreen> createState() => _ScheduleDetailsScreenState();
}

class _ScheduleDetailsScreenState extends State<ScheduleDetailsScreen> {
  bool isLoading = true;
  List<ResScheduleDetails> listScheduleDetails = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessScheduleDetailsByLocation(
          buildContext: context, location: widget.type);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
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
        // actions: [
        //   Container(
        //     margin: EdgeInsets.only(right: 5),
        //     child: GestureDetector(
        //       onTap: () async {
        //         try {
        //           await Share.share(APIConfig.shareDeepLinkURL+"schedule-info/"+widget.type+"/"+(widget.typeName).replaceAll(" ", "%20"));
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
        // ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          formatPageHeader(widget.typeName),
          isLoading
              ? fullScreenLoader()
              : listScheduleDetails.length == 0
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
                        itemCount: listScheduleDetails.length,
                        shrinkWrap: true,
                        physics: AlwaysScrollableScrollPhysics(),
                        scrollDirection: Axis.vertical,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(
                                top: 10, left: 10, right: 10),
                            child: Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all()),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  appText(
                                    textAlign: TextAlign.center,
                                    text: listScheduleDetails[index]
                                        .description
                                        .toString()
                                        .replaceAll("\n", ""),
                                    style: AppStyle.txtFieldHeader,
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      appText(
                                        textAlign: TextAlign.center,
                                        text: AppDateUtils.formatDateFromString(
                                            listScheduleDetails[index]
                                                .date
                                                .toString(),
                                            AppDateUtils.DatePattern16),
                                        style: AppStyle.textStyleLight,
                                      ),
                                      appText(
                                        textAlign: TextAlign.center,
                                        text: "  ( "+listScheduleDetails[index]
                                            .tamilInfo
                                            .toString()+" )",
                                        style: AppStyle.textStyleLight.copyWith(fontSize: 12),
                                      ),
                                    ],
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

  accessScheduleDetailsByLocation(
      {required BuildContext buildContext, required String location}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessScheduleByLocations(location).then((response) {
      listScheduleDetails = response.masterdat;
      setState(() {
        isLoading = false;
      });
    });
  }
}
