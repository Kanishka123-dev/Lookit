import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ResultInfoNotification.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:webview_flutter/webview_flutter.dart';

import '../../Core/res/AppColor.dart';
import '../api_services/APIServices.dart';
import '../core/utils/AppNavigator.dart';
import 'InfoNotificationScreen.dart';

class InfoNotificationListScreen extends StatefulWidget {
  String type = "";

InfoNotificationListScreen({super.key, required this.type});

  @override
  _InfoNotificationListScreenState createState() =>
      _InfoNotificationListScreenState();
}

class _InfoNotificationListScreenState
    extends State<InfoNotificationListScreen> {
  bool isAPILoading = true;

  late final WebViewController controller;
  List<ResInfoNotification> listNotification = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if (widget.type == "Information") {
        apiAccessNotificationInformation();
      }
      if (widget.type == "இன்றைய ராசி பலன்") {
        apiAccessDailyRasiInformation();
      }
      if (widget.type == "இன்றைய சிறப்பு") {
        apiAccessTodaySpecialsInformation();
      }
      if (widget.type == "பரிகாரங்கள்") {
        apiAccessParigarangalInformation();
      }
      if (widget.type == "பலன்கள்") {
        apiAccessPalangalInformation();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  String extractTextFromHtml(String htmlString) {
    dom.Document document = parse(htmlString);
    return document.body?.text ?? '';
  }

  apiAccessNotificationInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoNotificationList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessParigarangalInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoParigarangalList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessPalangalInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoPalangalList().then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessTodaySpecialsInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices()
        .getAccessInfoTodaySpecialsList(
            AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10))
        .then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  apiAccessDailyRasiInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices()
        .getAccessInfoDailyRasiList(
            AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10))
        .then((response) {
      listNotification = response.notificationcontent!;
      setState(() {
        isAPILoading = false;
      });
    });
  }


  // Inject JavaScript to adjust viewport for proper scaling

  @override
  Widget build(BuildContext context) {
    return Container(
      
      child: Scaffold(
        backgroundColor: AppColor.colorGrayLightHigh,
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
            widget.type,
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        ),
        body: isAPILoading
            ? fullScreenLoader()
            : Container(
                child: ListView.builder(
                itemCount: listNotification.length,
                itemBuilder: (context, index) {
                  final notification = listNotification[index];
                  return InkWell(
                    onTap: () {
                      navigatePush(
                          context,
                          InfoNotificationScreen(
                              id: notification.seoSlug.toString()));
                    },
                    child: Container(
                        margin: EdgeInsets.only(
                            left: 10, right: 10, top: 3, bottom: 3),
                        decoration: AppStyle.cardDecoration,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: appText(
                                        text: notification.notificationTitle
                                            .toString(),
                                        maxLines: 10,
                                        style: AppStyle.textStyleMedium),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 10.0, bottom: 10),
                                    child: appText(
                                        text: AppDateUtils.formatDateFromString(
                                            notification.notifyDate.toString(),
                                            AppDateUtils.DatePattern6),
                                        maxLines: 10,
                                        style: AppStyle.textStyleMedium.copyWith(
                                            fontSize: 10,
                                            color: AppColor.colorGrayDark)),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.arrow_forward_ios_outlined,
                                color: AppColor.colorGray,
                              ),
                            )
                          ],
                        )),
                  );
                },
              )),
      ),
    );
  }
}
