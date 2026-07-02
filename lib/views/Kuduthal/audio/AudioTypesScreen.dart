// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/gallery/ResultAssetsTypes.dart';
import 'package:flutter/material.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Constants.dart';
import '../../../core/widgets/WidgetSupport.dart';
import 'AudioScreen.dart';


class AudioTypesScreen extends StatefulWidget {
  const AudioTypesScreen({Key? key}) : super(key: key);

  @override
  State<AudioTypesScreen> createState() => _AudioTypesScreenState();
}

class _AudioTypesScreenState extends State<AudioTypesScreen> {
  bool isLoading = true;
  List<ResAssetsType> listAudioTypes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessAudioTypesList(buildContext: context);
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
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          formatPageHeader("ஆடியோ தொகுப்பு"),
          isLoading
              ? Expanded(child: fullScreenLoader())
              : listAudioTypes.length == 0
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
                  : Container(
                      margin: EdgeInsets.all(20),
                      child: ListView.separated(
                        itemCount: listAudioTypes.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              navigatePush(
                                  context,
                                  AudioScreen(
                                      type: listAudioTypes[index]
                                          .name
                                          .toString(),
                                      typeName: listAudioTypes[index]
                                          .displayName
                                          .toString()));
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: [
                                      Constants.listColors[1],
                                      Colors.white
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.grey,
                                      offset: Offset(
                                        1.0,
                                        1.0,
                                      ),
                                      blurRadius: 0.5,
                                      spreadRadius: 0.0,
                                    )
                                  ]
                                  // color: Constants.listColors[index].withOpacity(0.5),
                                  ),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            appText(
                                              textAlign: TextAlign.center,
                                              text: listAudioTypes[index]
                                                  .displayName,
                                              style: AppStyle.txtFieldHeader,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child:
                                          Icon(Icons.arrow_forward_ios_rounded),
                                    )
                                  ]),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return Container(height: 2);
                        },
                      ),
                    )
        ],
      ),
    );
  }

  accessAudioTypesList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessAudioTypes().then((response) {
      listAudioTypes = response.masterdat;
      setState(() {
        isLoading = false;
      });
    });
  }
}
