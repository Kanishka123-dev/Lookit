import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';

import '../api_services/APIServices.dart';
import '../core/res/AppImage.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetSupport.dart';
import '../core/widgets/WidgetText.dart';
import '../models/ResultInfoNotification.dart';

class YoutubeVideoListScreen extends StatefulWidget {
  const YoutubeVideoListScreen({super.key});

  @override
  _YoutubeVideoListScreenState createState() => _YoutubeVideoListScreenState();
}

class _YoutubeVideoListScreenState extends State<YoutubeVideoListScreen>
    with TickerProviderStateMixin {
  List<ResInfoNotification> listVideos = [];
  bool isLoading = true;
  int currentPage = 1;
  int pageSize = 100;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessGalleryList();
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("மக்கள் நாட்காட்டி",
              style: AppStyle.textStyleBold.copyWith(
                color: AppColor.colorPrimary,
                fontSize: 18,
              )),
          backgroundColor: Colors.transparent,
          // centerTitle: true,
          leading: IconButton(
              onPressed: () {
                navigatePop(context);
              },
              icon: Image.asset(
                AppImage.lookitnavback,
                height: 24,
                width: 24,
              )),
        ),
        body: isLoading
            ? fullScreenLoader()
            : listVideos.length == 0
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
                : ListView.separated(
                    shrinkWrap: false,
                    itemCount: listVideos.length,
                    itemBuilder: (context, index) {
                      return showGalleryImage(
                          context: context,
                          info: listVideos[index],
                          onViewImage: () {
                            {
                              Uri strURL = Uri.parse(
                                  listVideos[index].youtubelink.toString());
                              launchURL(strURL);
                            }
                          });
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return Divider(
                        height: 10,
                        color: AppColor.colorGray,
                        thickness: 0.2,
                      );
                    },
                  ),
      ),
    );
  }

  accessGalleryList() {
    setState(() {
      if (currentPage == 1) isLoading = true;
    });
    APIServices().getAccessYoutubeVideoList(currentPage).then((response) {
      List<ResInfoNotification> galleryImages = response.notificationcontent!;

      if (currentPage == 1) {
        listVideos.clear();
      }
      if (galleryImages.isNotEmpty) {
        for (int i = 0; i < galleryImages.length; i++) {
          listVideos.add(galleryImages[i]);
        }
      }
      setState(() {
        isLoading = false;
      });
    });
  }

  Widget showGalleryImage(
      {required BuildContext context,
      required ResInfoNotification info,
      required VoidCallback onViewImage}) {
    return Container(
      margin: EdgeInsets.all(10),
      child: GestureDetector(
        onTap: () {
          onViewImage();
        },
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: double.maxFinite,
                  decoration: BoxDecoration(
                      color: AppColor.colorWhite,
                      border: Border.all(color: AppColor.colorPrimary),
                      borderRadius: BorderRadius.circular(5.0),
                      image: DecorationImage(
                        image:
                            NetworkImage(info.fullImagePathUpdate.toString()),
                        fit: BoxFit.fitWidth,
                      )),
                  height: 185,
                  margin: const EdgeInsets.all(5),
                  padding: const EdgeInsets.all(2),
                  // child: Image.network(
                  //   info.fullImagePathUpdate.toString(),
                  //   fit: BoxFit.contain,
                  //   loadingBuilder: (BuildContext context, Widget child,
                  //       ImageChunkEvent? loadingProgress) {
                  //     if (loadingProgress == null) {
                  //       return child;
                  //     } else {
                  //       return Center(
                  //           child: CircularProgressIndicator(
                  //         color: Color(0xFFE65100),
                  //       )); // Return an empty widget during loading
                  //     }
                  //   },
                  //   errorBuilder: (context, error, stackTrace) {
                  //     return Image.asset(AppImage.login,
                  //         fit: BoxFit
                  //             .cover); // Display an error icon if loading fails
                  //   },
                  // ),
                ),
                // Container(
                //   width: double.maxFinite,
                //   margin: const EdgeInsets.only(top: 5, left: 6, right: 6),
                //   padding: EdgeInsets.all(2),
                //   decoration: BoxDecoration(
                //       color: AppColor.colorPrimary,
                //       border: Border.all(color: AppColor.colorPrimary),
                //       borderRadius: BorderRadius.only(
                //           topLeft: Radius.circular(9),
                //           topRight: Radius.circular(9))),
                //   child: appText(
                //       maxLines: 2,
                //       text: info.notificationTitle.toString(),
                //       textAlign: TextAlign.center,
                //       style: AppStyle.textStyleMedium
                //           .copyWith(color: AppColor.colorWhite)),
                // ),
              ],
            ),
            Container(
              width: double.maxFinite,
              margin: const EdgeInsets.only(bottom: 5, left: 6, right: 6),
              padding: EdgeInsets.all(2),
              child: appText(
                  text: info.notificationContent.toString(),
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  style: AppStyle.textStyleSemiBold
                      .copyWith(fontSize: 12, color: AppColor.colorBlack)),
            ),
          ],
        ),
      ),
    );
  }
}
