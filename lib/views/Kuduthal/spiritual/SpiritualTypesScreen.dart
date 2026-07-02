// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/spiritual/ResultSpiritualTypes.dart';
import 'package:flutter/material.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Constants.dart';
import '../../../core/widgets/WidgetSupport.dart';
import 'SpiritualDetailsScreen.dart';

class SpiritualTypesScreen extends StatefulWidget {
  final String type;
  final String title;

  const SpiritualTypesScreen(
      {Key? key, required this.type, required this.title})
      : super(key: key);

  @override
  State<SpiritualTypesScreen> createState() => _SpiritualTypesScreenState();
}

class _SpiritualTypesScreenState extends State<SpiritualTypesScreen> {
  bool isLoading = true;
  List<ResSpiritualTypes> listSpiritualTypes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessSpiritualTypesList(buildContext: context);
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
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            formatPageHeader(widget.title),
            isLoading
                ? Expanded(child: fullScreenLoader())
                : listSpiritualTypes.length == 0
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
                        child: Container(
                          margin: EdgeInsets.all(20),
                          child: ListView.separated(
                            itemCount: listSpiritualTypes.length,
                            shrinkWrap: true,
                            physics: AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  navigatePush(
                                      context,
                                      SpiritualDetailsScreen(
                                          type: listSpiritualTypes[index]
                                              .type
                                              .toString(),
                                          typeName: listSpiritualTypes[index]
                                              .tamilname
                                              .toString()));
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Color(0xFFF5DBF5).withOpacity(0.8),
                                    // gradient: LinearGradient(
                                    //   colors: [Constants.listColors[6], Colors.white],
                                    //   begin: Alignment.topLeft,
                                    //   end: Alignment.bottomRight,
                                    // ),
                                    // boxShadow: const [
                                    //   BoxShadow(
                                    //     color: Colors.grey,
                                    //     offset: Offset(
                                    //       1.0,
                                    //       1.0,
                                    //     ),
                                    //     blurRadius: 0.5,
                                    //     spreadRadius: 0.0,
                                    //   )
                                    // ]
                                    // color: Constants.listColors[index].withOpacity(0.5),
                                  ),
                                  padding: EdgeInsets.only(top: 15, bottom: 15),
                                  margin: EdgeInsets.only(bottom: 16, right: 1),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10, right: 5, bottom: 5),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                appText(
                                                  text:
                                                      listSpiritualTypes[index]
                                                          .tamilname,
                                                  style: AppStyle.txtFieldHeader
                                                      .copyWith(fontSize: 16),
                                                ),
                                                SizedBox(height: 5),
                                                appText(
                                                  text:
                                                      listSpiritualTypes[index]
                                                          .description,
                                                  style: AppStyle.textStyleLight
                                                      .copyWith(fontSize: 14),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Icon(
                                              Icons.arrow_forward_ios_rounded),
                                        )
                                      ]),
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) {
                              return Container(height: 2);
                            },
                          ),
                        ),
                      )
          ],
        ),
      ),
    );
  }

  accessSpiritualTypesList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessSpiritualTypes(widget.type).then((response) {
      listSpiritualTypes = response.masterdat;
      setState(() {
        isLoading = false;
      });
    });
  }
}
