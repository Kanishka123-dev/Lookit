// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/gallery/ResultAssetsTypes.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../Kuduthal/gallery/GalleryScreen.dart';
import '../../../api_services/APIServices.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Constants.dart';
import '../../../core/widgets/WidgetSupport.dart';

class GallerygridScreen extends StatefulWidget {
  const GallerygridScreen({Key? key}) : super(key: key);

  @override
  State<GallerygridScreen> createState() => _GallerygridScreenState();
}

class _GallerygridScreenState extends State<GallerygridScreen> {
  bool isLoading = true;
  List<ResAssetsType> listGalleryTypes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessGalleryTypesList(buildContext: context);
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
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // formatPageHeader("புகைப்பட தொகுப்பு"),
            isLoading
                ? Expanded(child: fullScreenLoader())
                : listGalleryTypes.length == 0
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: appText(
                              text: "No Data Found",
                              style: AppStyle.textAppStyle.copyWith(
                                  color: AppColor.colorPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                        ),
                      )
                    : Expanded(
                        // height: MediaQuery.of(context).size.height * 0.8,
                        child: GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, // Number of columns
                            crossAxisSpacing:
                                15, // Horizontal space between items
                            mainAxisSpacing: 15, // Vertical space between items
                            childAspectRatio: 1.2, // Width/Height ratio
                          ),
                          itemCount: listGalleryTypes.length,
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                                onTap: () {
                                  navigatePush(
                                      context,
                                      GalleryScreen(
                                          type: listGalleryTypes[index]
                                              .name
                                              .toString(),
                                          typeName: listGalleryTypes[index]
                                              .displayName
                                              .toString()));
                                },
                                child: formatgridcontainer(
                                    listGalleryTypes[index].displayName,
                                    listGalleryTypes[index].fullImgPath)
                                //  Container(
                                //   margin: EdgeInsets.only(bottom: 16),
                                //   decoration: BoxDecoration(
                                //       borderRadius: BorderRadius.circular(20),
                                //       gradient: LinearGradient(
                                //         colors: [
                                //           Constants.listColors[1],
                                //           Colors.white
                                //         ],
                                //         begin: Alignment.topLeft,
                                //         end: Alignment.bottomRight,
                                //       ),
                                //       boxShadow: const [
                                //         BoxShadow(
                                //           color: Colors.grey,
                                //           offset: Offset(
                                //             1.0,
                                //             1.0,
                                //           ),
                                //           blurRadius: 0.5,
                                //           spreadRadius: 0.0,
                                //         )
                                //       ]
                                //       // color: Constants.listColors[index].withOpacity(0.5),
                                //       ),
                                //   child: Row(
                                //       mainAxisAlignment:
                                //           MainAxisAlignment.center,
                                //       children: [
                                //         Expanded(
                                //           child: Padding(
                                //             padding: const EdgeInsets.all(16),
                                //             child: Column(
                                //               crossAxisAlignment:
                                //                   CrossAxisAlignment.start,
                                //               children: [
                                //                 appText(
                                //                   textAlign: TextAlign.center,
                                //                   text: listGalleryTypes[index]
                                //                       .displayName,
                                //                   style:
                                //                       AppStyle.txtFieldHeader,
                                //                 ),
                                //               ],
                                //             ),
                                //           ),
                                //         ),
                                //         Padding(
                                //           padding: const EdgeInsets.all(8.0),
                                //           child: Icon(
                                //               Icons.arrow_forward_ios_rounded),
                                //         )
                                //       ]),
                                // ),
                                );
                          },
                        ),
                      )
          ],
        ),
      ),
    );
  }

  formatgridcontainer(String text, String image) {
    return Container(
      decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                spreadRadius: 0,
                blurRadius: 5,
                color: const Color.fromARGB(189, 128, 128, 128),
                offset: Offset(0, 1))
          ],
          border: Border.all(width: 0.5, color: AppColor.colorBlack),
          color: AppColor.colorwhite,
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: ClipRRect(
              // clipBehavior: Clip.hardEdge,

              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                  height: 100,
                  width: double.infinity,
                  imageUrl: image,
                  placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          color: Colors.white,
                        ),
                      ),
                  errorWidget: (context, url, error) =>
                      Icon(Icons.error) // Shows if failed

                  ),
            ),
          ),
          appText(
            textAlign: TextAlign.center,
            text: text,
            style: AppStyle.textStyleSemiBold.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  accessGalleryTypesList({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessGalleryTypes().then((response) {
      listGalleryTypes =
          response.masterdat.where((item) => item.status == "allow").toList();

      // listGalleryTypes = response.masterdat;
      print(listGalleryTypes.length);
      setState(() {
        isLoading = false;
      });
    });
  }
}
