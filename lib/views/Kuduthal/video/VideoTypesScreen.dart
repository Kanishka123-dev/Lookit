// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ResultInfoVideos.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/views/Kuduthal/video/Videocontrolplayer.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/res/AppImage.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/widgets/WidgetSupport.dart';
import 'VideoPlayerScreen.dart';

class VideoTypesScreen extends StatefulWidget {
  const VideoTypesScreen({Key? key}) : super(key: key);

  @override
  State<VideoTypesScreen> createState() => _VideoTypesScreenState();
}

class _VideoTypesScreenState extends State<VideoTypesScreen> {
  bool isLoading = true;
  List<ResInfoVideos> listVideos = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessVideoList(buildContext: context);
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
                  padding: const EdgeInsets.all(10),
                  shrinkWrap: false,
                  itemCount: listVideos.length,
                  itemBuilder: (context, index) {
                    return showGalleryImage(
                        context: context,
                        info: listVideos[index],
                        onViewImage: () {
                          navigatePush(
                            context,
                            // VideoPlayerScreen(
                            //     title: listVideos[index].title.toString(),
                            //     url: listVideos[index]
                            //         .FullVideoPath
                            //         .toString()));
                            VideoPlayerPage(
                              title: listVideos[index].title.toString(),
                              videoUrl:
                                  listVideos[index].FullVideoPath.toString(),
                              thumbnail: listVideos[index].thumbnail,
                            ),
                          );
                        });
                  },
                  separatorBuilder: (context, index) => SizedBox(
                        height: 10,
                      )),
    );
  }

  accessVideoList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessVideosList().then((response) {
      listVideos = response.videos;
      setState(() {
        isLoading = false;
      });
    });
  }

  Widget showGalleryImage({
    required BuildContext context,
    required ResInfoVideos info,
    required VoidCallback onViewImage,
  }) {
    return GestureDetector(
      onTap: onViewImage,
      child: Container(
        height: 180,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColor.colorWhite,
          border: Border.all(color: AppColor.colorPrimary),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Stack(
          children: [
            // Thumbnail
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  info.thumbnail ?? "",
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(child: Image.asset(AppImage.login)),
                    );
                  },
                ),
              ),
            ),

            // Title overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                alignment: Alignment.center,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(10),
                  ),
                ),
                padding: const EdgeInsets.all(4.0),
                child: appText(
                  text: info.title ?? "",
                  style: AppStyle.textStyleSemiBold
                      .copyWith(fontSize: 13, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // Play button
            Align(
              alignment: Alignment.center,
              child: CircleAvatar(
                backgroundColor: AppColor.colorBlack.withOpacity(0.1),
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColor.colorPrimaryDark, shape: BoxShape.circle),
                  child: Icon(
                    Icons.play_circle,
                    size: 40,
                    color: AppColor.colorwhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
