import 'package:cached_network_image/cached_network_image.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../Core/res/AppColor.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../models/gallery/ResultAssets.dart';
import '../ImageViewerScreen.dart';

class AssetsDetailsScreen extends StatefulWidget {
  final String id;

  const AssetsDetailsScreen({super.key, required this.id});

  @override
  _AssetsDetailsScreenState createState() => _AssetsDetailsScreenState();
}

class _AssetsDetailsScreenState extends State<AssetsDetailsScreen> {
  late ResAssets newsDetail;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessAssetsDetails();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  apiAccessAssetsDetails() {
    setState(() {
      isLoading = true;
    });

    APIServices().getAccessAssetDetails(widget.id).then((response) async {
      newsDetail = response.data!;

      setState(() {
        isLoading = false;
      });
    });
  }

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('')),
      body: isLoading
          ? fullScreenLoader()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              color: Colors.white,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // image
                    InkWell(
                      onTap: () {
                        List<String> listImages = [];
                        listImages.add(newsDetail.fullImgPath.toString());
                        navigatePushCallBack(
                            context,
                            ImageViewerScreen(
                              imageIndex: 0,
                              listImages: listImages,
                            ));
                      },
                      child: ClipRRect(
                        // padding: EdgeInsets.all(10),
                        child: CachedNetworkImage(
                          imageUrl: newsDetail.fullImgPath!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              color: Colors.grey[300],
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: Center(child: Image.asset(AppImage.login)),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          appText(
                            text: DateFormat.yMMMd().format(DateTime.parse(
                                newsDetail.createdAt.toString())),
                            style: const TextStyle(
                              fontSize: 12.0,
                              color: AppColor.colorGray,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.only(top: 5),
                      child: Column(
                        spacing: 5,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          appText(
                            text: newsDetail.title.toString(),
                            style:
                                AppStyle.textStyleBold.copyWith(fontSize: 18),
                          ),
                          appText(
                              text: newsDetail.state.toString(),
                              style: AppStyle.textStyleMedium),
                          appText(
                              text: newsDetail.city.toString(),
                              style: AppStyle.textStyleMedium),
                          appText(
                              text: newsDetail.area.toString(),
                              style: AppStyle.textStyleMedium),
                          appText(
                              text: newsDetail.description.toString(),
                              style: AppStyle.textStyleNormal),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
