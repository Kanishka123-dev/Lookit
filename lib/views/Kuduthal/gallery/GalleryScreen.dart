import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/models/gallery/ResultAssets.dart';
import 'package:flutter/material.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/widgets/WidgetSupport.dart';
import '../../../core/widgets/WidgetText.dart';
import '../../ImageViewerScreen.dart';

class GalleryScreen extends StatefulWidget {
  final String type;
  final String typeName;

  const GalleryScreen({Key? key, required this.type, required this.typeName})
      : super(key: key);

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<String> listImage = [];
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: isLoading
          ? fullScreenLoader()
          : listImage.length == 0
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
              : GridView.builder(
                  padding: const EdgeInsets.all(10),
                  shrinkWrap: false,
                  itemCount: listImage.length,
                  itemBuilder: (context, index) {
                    return showGalleryImage(
                        context: context,
                        gallery: listImage[index],
                        onViewImage: () {
                          {
                            int length = listImage.length;
                            List<String> listImages = [];
                            for (int i = 0; i < length; i++) {
                              listImages.add(listImage[i]);
                            }
                            navigatePushCallBack(
                                context,
                                ImageViewerScreen(
                                  imageIndex: index,
                                  listImages: listImages,
                                ));
                          }
                        });
                  },
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                  ),
                ),
    );
  }

  accessGalleryList() {
    setState(() {
      if (currentPage == 1) isLoading = true;
    });
    APIServices()
        .getAccessGalleryImages(pageSize, currentPage, widget.type)
        .then((response) {
      List<ResAssets> galleryImages = response.data;

      if (currentPage == 1) {
        listImage.clear();
      }
      if (galleryImages.isNotEmpty) {
        for (int i = 0; i < galleryImages.length; i++) {
          listImage.add(galleryImages[i].fullImgPath.toString());
        }
      }
      setState(() {
        isLoading = false;
      });
      if (galleryImages.isNotEmpty) {
        currentPage++;
        accessGalleryList();
      }
    });
  }

  Widget showGalleryImage(
      {required BuildContext context,
      required String gallery,
      required VoidCallback onViewImage}) {
    return GestureDetector(
      onTap: () {
        onViewImage();
      },
      child: Container(
        color: AppColor.colorTrans,
        child: Container(
          decoration: BoxDecoration(
              color: AppColor.colorWhite,
              border: Border.all(color: AppColor.colorPrimary),
              borderRadius: BorderRadius.circular(5.0),
              image: DecorationImage(
                image: NetworkImage(gallery),
                fit: BoxFit.cover,
              )),
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(2),
          child: Image.network(
            gallery,
            fit: BoxFit.cover,
            loadingBuilder: (BuildContext context, Widget child,
                ImageChunkEvent? loadingProgress) {
              if (loadingProgress == null) {
                return child;
              } else {
                return Center(
                    child: CircularProgressIndicator(
                  color: Color(0xFFE65100),
                )); // Return an empty widget during loading
              }
            },
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(AppImage.login,
                  fit: BoxFit.cover); // Display an error icon if loading fails
            },
          ),
        ),
      ),
    );
  }
}
