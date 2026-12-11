import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/res/AppColor.dart';
import '../../core/res/AppStyle.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/offline_datewise_home_info_model.dart';
import '../utils/Support.dart';

class WidgetSupport extends StatelessWidget {
  const WidgetSupport({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

Widget appBack({
  required BuildContext context,
  required Color color,
  required VoidCallbackAction? Function() callbackAction,
}) {
  return IconButton(
    padding: const EdgeInsets.all(14),
    icon: Image.asset(AppImage.ic_app_icon, height: 40, width: 40),
    onPressed: () {
      callbackAction();
    },
  );
}

Widget showColorFiltered(String image, Color color) {
  return Container(
    width: 30,
    height: 30,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColor.colorwhite,
      border: Border.all(color: AppColor.colorbordercolor, width: 1),
    ),
    // padding: const EdgeInsets.all(7),
    child: Image.asset(image, height: 30, width: 30),
  );
}

VisualDensity zeroVisualDensity() {
  return const VisualDensity(
    horizontal: VisualDensity.minimumDensity,
    vertical: VisualDensity.minimumDensity,
  );
}

Container showCircularImage({
  required BuildContext context,
  required double height,
  required double width,
  required bool border,
  required String placeholder,
  required String imageURL,
}) {
  return Container(
    height: height,
    width: width,
    padding: const EdgeInsets.all(1),
    decoration: border
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(width: 1, color: AppColor.colorPrimary),
            color: AppColor.colorWhite,
          )
        : BoxDecoration(borderRadius: BorderRadius.circular(999)),
    child: ClipOval(
      child: imageURL == ""
          ? Image.asset(placeholder, fit: BoxFit.cover)
          : FadeInImage.assetNetwork(
              placeholder: placeholder,
              image: formatImage(imageURL),
              fit: BoxFit.cover,
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset(placeholder, fit: BoxFit.cover);
              },
            ),
    ),
  );
}

Widget showNetworkImage(imageURL, placeholder) {
  return imageURL == ""
      ? Image.asset(placeholder)
      : FadeInImage.assetNetwork(
          placeholder: placeholder,
          image: formatImage(imageURL),
          imageErrorBuilder: (context, error, stackTrace) {
            return Image.asset(placeholder);
          },
        );
}

Container showCircularImageFromFile({
  required BuildContext context,
  required double height,
  required double width,
  required bool border,
  required String placeholder,
  required String imageURL,
}) {
  return Container(
    height: height,
    width: width,
    padding: const EdgeInsets.all(1),
    decoration: border
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(width: 1, color: AppColor.colorPrimary),
            color: AppColor.colorWhite,
          )
        : BoxDecoration(borderRadius: BorderRadius.circular(5)),
    child: ClipOval(child: Image.file(File(imageURL), fit: BoxFit.cover)),
  );
}

Widget uploadCamera({
  required BuildContext context,
  required VoidCallback callback,
}) {
  return Material(
    color: AppColor.colorPrimary,
    borderRadius: BorderRadius.circular(50),
    child: InkWell(
      onTap: () {
        callback();
      },
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SvgPicture.asset(
          AppImage.imgUploadCamera,
          height: 25,
          width: 25,
          colorFilter: const ColorFilter.mode(
            AppColor.colorWhite,
            BlendMode.srcIn,
          ),
        ),
      ),
    ),
  );
}

Widget ttfLabel(String label) {
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 5),
        child: appText(
          text: label,
          style: AppStyle.textAppStyle.copyWith(
            fontSize: 13,
            color: AppColor.colorTextLabel,
          ),
        ),
      ),
      const SizedBox(height: 5),
    ],
  );
}

// Widget CustomCachedImage(final String? imageUrl, final double? height,
//     final double? width, final BoxFit fit) {

//    final imageUrl =  imageUrl!;
// final isValid = imageUrl != null &&
//                 imageUrl.isNotEmpty &&
//                 imageUrl.toLowerCase() != 'nil';

//   return Container(
//     decoration: BoxDecoration(boxShadow: [
//       BoxShadow(
//         color: Colors.black.withOpacity(0.1),
//         blurRadius: 6,
//         spreadRadius: 2,
//         offset: const Offset(0, -3), // 👈 negative Y = shadow at top
//       ),
//     ]),
//     child: ClipRRect(
//       borderRadius: BorderRadius.circular(10),
//       child: CachedNetworkImage(
//         imageUrl: safeUrl(imageUrl!) ?? "",
//         fit: fit,
//         height: height,
//         width: width,
//         placeholder: (context, url) => Shimmer.fromColors(
//           highlightColor: Colors.white,
//           baseColor: Colors.grey.shade400,
//           child: Container(
//             color: Colors.grey,
//             height: height,
//             width: width,
//           ),
//         ),
//         errorWidget: (context, url, error) => Image.asset(
//           'assets/images/lookithome/emptywebthumbnail.webp',
//           fit: fit,
//           height: height,
//           width: width,
//         ),
//       ),
//     ),
//   );
// }

Widget CustomCachedImage(
  String? imageUrl,
  double? height,
  double? width,
  BoxFit fit,
) {
  // Check validity first
  final bool isValid =
      imageUrl != null &&
      imageUrl.isNotEmpty &&
      imageUrl.toLowerCase() != 'nil';

  // Pick a safe URL or show a local placeholder
  final String? finalUrl = isValid ? imageUrl : null;

  return Container(
    decoration: BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 6,
          spreadRadius: 2,
          offset: const Offset(0, -3),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(
        aspectRatio: 16 / 9, // Adjust as needed
        child: finalUrl != null
            ? CachedNetworkImage(
                imageUrl: finalUrl!,
                fit: fit,
                height: height,
                width: width,
                placeholder: (context, url) => Shimmer.fromColors(
                  highlightColor: Colors.white,
                  baseColor: Colors.grey.shade400,
                  child: Container(
                    color: Colors.grey,
                    height: height,
                    width: width,
                  ),
                ),
                errorWidget: (context, url, error) => Image.asset(
                  'assets/images/lookithome/emptywebthumbnail.webp',
                  fit: fit,
                  height: height,
                  width: width,
                ),
              )
            : Image.asset(
                'assets/images/lookithome/emptywebthumbnail.webp',
                fit: fit,
                height: height,
                width: width,
              ),
      ),
    ),
  );
}

Widget CustomCachednewImage(
  String? imageUrl,
  double? height,
  double? width,
  BoxFit fit,
) {
  // Check validity first
  final bool isValid =
      imageUrl != null &&
      imageUrl.isNotEmpty &&
      imageUrl.toLowerCase() != 'nil';

  // Pick a safe URL or show a local placeholder
  final String? finalUrl = isValid ? imageUrl : null;

  return Container(
    decoration: BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 6,
          spreadRadius: 2,
          offset: const Offset(0, -3),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(
        aspectRatio: 16 / 9, // Adjust as needed
        child: finalUrl != null
            ? CachedNetworkImage(
                imageUrl: finalUrl!,
                fit: fit,
                height: height,
                width: width,
                placeholder: (context, url) => Shimmer.fromColors(
                  highlightColor: Colors.white,
                  baseColor: Colors.grey.shade400,
                  child: Container(
                    color: Colors.grey,
                    height: height,
                    width: width,
                  ),
                ),
                errorWidget: (context, url, error) => Image.asset(
                  'assets/images/news.webp',
                  fit: fit,
                  height: height,
                  width: width,
                ),
              )
            : Image.asset(
                'assets/images/news.webp',
                fit: fit,
                height: height,
                width: width,
              ),
      ),
    ),
  );
}

String safeUrl(String? url) {
  if (url == null || url.isEmpty || url == "nil" || url == "N") {
    return "";
  }
  return url;
}

//
// Container showSquareImage(
//     {required BuildContext context,
//     required double height,
//     required double width,
//     required bool border,
//     required String placeholder,
//     required String imageURL}) {
//   return Container(
//       height: height,
//       width: width,
//       padding: const EdgeInsets.all(0.5),
//       decoration: border
//           ? BoxDecoration(
//               borderRadius: BorderRadius.circular(5),
//               border: Border.all(width: 1, color: AppColor.colorPrimary),
//               color: AppColor.colorWhite)
//           : BoxDecoration(borderRadius: BorderRadius.circular(5)),
//       child: imageURL == ""
//           ? Image.asset(
//               placeholder,
//               fit: BoxFit.cover,
//             )
//           : FadeInImage.assetNetwork(
//               placeholder: placeholder,
//               image: formatImage(imageURL),
//               fit: BoxFit.cover,
//               imageErrorBuilder: (context, error, stackTrace) {
//                 return Image.asset(
//                   placeholder,
//                   fit: BoxFit.cover,
//                 );
//               }));
// }
//
// Container showSquareImageFromFile(
//     {required BuildContext context,
//     required double height,
//     required double width,
//     required bool border,
//     required String imageURL}) {
//   return Container(
//       height: height,
//       width: width,
//       padding: const EdgeInsets.all(0.5),
//       decoration: border
//           ? BoxDecoration(
//               borderRadius: BorderRadius.circular(4),
//               border: Border.all(width: 1, color: AppColor.colorPrimary),
//               color: AppColor.colorWhite)
//           : BoxDecoration(borderRadius: BorderRadius.circular(4)),
//       child: Image.file(File(imageURL), fit: BoxFit.cover));
// }
//
// Widget loadImageFromInternet(
//     {required BuildContext context,
//     required String placeholder,
//     required String imageURL}) {
//   return FadeInImage.assetNetwork(
//       placeholder: placeholder,
//       image: formatImage(imageURL),
//       fit: BoxFit.cover,
//       imageErrorBuilder: (context, error, stackTrace) {
//         return Image.asset(placeholder);
//       });
// }
//
// Widget multipleImageViewer(
//     {required BuildContext context,
//     required String placeholder,
//     required String imageURL,
//     required bool canDelete,
//     required VoidCallback onViewImage,
//     required VoidCallback onDeleteImage}) {
//   return GestureDetector(
//     onTap: () {
//       onViewImage();
//     },
//     child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(8),
//           image: DecorationImage(
//               image: NetworkImage(formatImage(imageURL)), fit: BoxFit.cover),
//         ),
//         child: canDelete
//             ? GestureDetector(
//                 onTap: () {
//                   onDeleteImage();
//                 },
//                 child: const Align(
//                   alignment: Alignment.topRight,
//                   child: CircleAvatar(
//                       radius: 14,
//                       backgroundColor: AppColor.colorRed,
//                       child: Icon(
//                         Icons.clear,
//                         size: 20,
//                         color: AppColor.colorWhite,
//                       )),
//                 ),
//               )
//             : Container()),
//   );
// }

formatDayType(String thithiImage, String isMugurtham) {
  //SecoundOrangeContainer
  return Container(
    child: Column(
      children: [
        Row(
          spacing: 5,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (thithiImage.contains('theipirai'))
              showColorFiltered(
                'assets/images/thithi_images/theipiraimoon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('ekadasi'))
              showColorFiltered(
                'assets/images/thithi_images/ekadhasi.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('karthigai'))
              showColorFiltered(
                'assets/images/thithi_images/karthigai.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('chaturthi'))
              showColorFiltered(
                'assets/images/thithi_images/vinayagarchathurthi.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('downarrow'))
              showColorFiltered(
                'assets/images/thithi_images/kilnokkunal.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('valarpirai'))
              showColorFiltered(
                'assets/images/thithi_images/valarpiraimoon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('shasti_holo') ||
                thithiImage.contains('shasti'))
              showColorFiltered(
                'assets/images/thithi_images/shastiicon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('uparrow'))
              showColorFiltered(
                'assets/images/thithi_images/melnokkunal.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('pradosam_holo'))
              showColorFiltered(
                'assets/images/thithi_images/pradosam-icon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('bothside_arrow'))
              showColorFiltered(
                'assets/images/thithi_images/samanokkunal.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('shivaratri'))
              showColorFiltered(
                'assets/images/thithi_images/sivaratri-icon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('blackmoon'))
              showColorFiltered(
                'assets/images/thithi_images/empty-moon.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage.contains('fullmoon'))
              showColorFiltered(
                'assets/images/thithi_images/fullmoon.png',
                AppColor.colorPrimary,
              ),
            if (isMugurtham == 'Y')
              showColorFiltered(
                'assets/images/thithi_images/weddingdays.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage == 'thiruvonam')
              showColorFiltered(
                'assets/images/thithi_images/trivonam.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage == 'thiruvonam')
              showColorFiltered(
                'assets/images/thithi_images/trivonam.png',
                AppColor.colorPrimary,
              ),
            if (thithiImage == '')
              showColorFiltered(
                'assets/images/thithi_images/trivonam.png',
                AppColor.colorPrimary,
              ),
          ],
        ),
      ],
    ),
  );
}

formatNerams(
  String title,
  String mTime,
  String eTime,
  Color titleColor,
  Color color,
) {
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColor.colorBlack, width: 1),
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            color: color,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Text(
                    textAlign: TextAlign.center,
                    title,
                    style: AppStyle.textStyleSemiBold.copyWith(
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 10),
        Container(
          padding: EdgeInsets.only(left: 20),
          child: Text("${mTime}", style: AppStyle.txtFieldValue),
        ),
        const Divider(height: 10),
        Container(
          padding: EdgeInsets.only(left: 20),
          child: Text("${eTime}", style: AppStyle.txtFieldValue),
        ),
        SizedBox(height: 10),
      ],
    ),
  );
}

formatNerams1(String title, String mTime, Color titleColor, Color color) {
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColor.colorBlack, width: 1),
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            color: color,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Text(
                    title,
                    style: AppStyle.textStyleSemiBold.copyWith(
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 12),
        Center(
          child: Text(
            mTime.replaceAll("-", "\n-\n"),
            textAlign: TextAlign.center,
            style: AppStyle.txtFieldValue.copyWith(height: 1),
          ),
        ),
        SizedBox(height: 12),
      ],
    ),
  );
}

formatDayNathachathiramThithi(String image, String title, String message) {
  return Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            appText(
              text: title,
              style: AppStyle.txtFieldHeader.copyWith(
                color: AppColor.colorPrimary,
              ),
            ),
            SizedBox(height: 7),
            appText(text: message.toString(), style: AppStyle.txtFieldValue),
          ],
        ),
      ),
    ],
  );
}

formatRasiPalan(RasiDailyData item) {
  return Expanded(
    child: Container(
      padding: EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image.asset(rasiImages[index], width: 25, height: 25),
          SizedBox(width: 5),
          Expanded(
            child: Text(
              item.name.toString(),
              style: AppStyle.textAppStyle.copyWith(
                fontSize: 12,
                color: AppColor.colorPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.info.toString(),
              style: AppStyle.textAppStyle.copyWith(
                color: AppColor.colorBlack,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

formatPageHeader(String title) {
  return Container(
    width: double.maxFinite,
    decoration: BoxDecoration(
      // gradient: LinearGradient(
      //   colors: [
      //     Color(0xFFF6D078),
      //     Color(0xFFFFB300),
      //   ],
      //   begin: Alignment.topLeft,
      //   end: Alignment.bottomRight,
      // ),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            title.replaceAll("\n", ""),
            style: AppStyle.txtFieldHeader.copyWith(
              color: AppColor.colorPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}

formatListHeader(String title) {
  return Container(
    width: double.maxFinite,
    // color: AppColor.c,
    child: Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.anekTamil(color: AppColor.colortextcolor),
            ),
          ],
        ),
      ),
    ),
  );
}

formatRasiTable(
  context,
  String Date,
  String year,
  String month,
  String date, {
  required bool isBannerAdReady,
  required BannerAd? bannerAd,
}) {
  var filterData = Constants.rasiDatum
      .where((item) => item.date.toString() == Date)
      .toList();

  if (filterData.isNotEmpty) {
    var screenWidth = MediaQuery.of(context).size.width - 50;
    var cellHeight = 65.0;
    var cellWidth = screenWidth / 4;
    var rasiDatum = filterData[0];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Complete Rasi chart
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: EdgeInsets.only(top: 10, bottom: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColor.colorbordercolor,
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      formatRasiCell(
                        cellHeight,
                        cellWidth,
                        rasiDatum.rasi12,
                        isradioustl: true,
                      ),
                      formatRasiCell(cellHeight, cellWidth, rasiDatum.rasi1),
                      formatRasiCell(cellHeight, cellWidth, rasiDatum.rasi2),
                      formatRasiCell(
                        cellHeight,
                        cellWidth,
                        rasiDatum.rasi3,
                        isradioustr: true,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Column(
                        children: [
                          formatRasiCell(
                            cellHeight,
                            cellWidth,
                            rasiDatum.rasi11,
                          ),
                          formatRasiCell(
                            cellHeight,
                            cellWidth,
                            rasiDatum.rasi10,
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColor.colorGrayLightHigh1,
                          border: Border.all(
                            color: AppColor.colorGray,
                            width: 0.2,
                          ),
                        ),
                        height: cellHeight * 2,
                        width: cellWidth * 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              year,
                              style: AppStyle.txtTitle.copyWith(
                                fontSize: 16,
                                color: AppColor.colortextcolor,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              date,
                              style: AppStyle.txtTitle.copyWith(
                                fontSize: 25,
                                color: AppColor.colorBlack,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              month,
                              style: AppStyle.txtTitle.copyWith(
                                fontSize: 16,
                                color: AppColor.colorPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          formatRasiCell(
                            cellHeight,
                            cellWidth,
                            rasiDatum.rasi4,
                          ),
                          formatRasiCell(
                            cellHeight,
                            cellWidth,
                            rasiDatum.rasi5,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      formatRasiCell(
                        cellHeight,
                        cellWidth,
                        rasiDatum.rasi9,
                        isradiousbl: true,
                      ),
                      formatRasiCell(cellHeight, cellWidth, rasiDatum.rasi8),
                      formatRasiCell(cellHeight, cellWidth, rasiDatum.rasi7),
                      formatRasiCell(
                        cellHeight,
                        cellWidth,
                        rasiDatum.rasi6,
                        isradiousbr: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        // 2. Banner ad BELOW the chart
        if (isBannerAdReady && bannerAd != null)
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 10),
            child: Center(
              child: SizedBox(
                width: bannerAd.size.width.toDouble(),
                height: bannerAd.size.height.toDouble(),
                child: AdWidget(ad: bannerAd),
              ),
            ),
          ),
      ],
    );
  } else {
    return Container();
  }
}

formatRasiCell(
  double cellHeight,
  double cellWidth,
  String value, {
  bool isradioustr = false,
  bool isradioustl = false,
  bool isradiousbr = false,
  bool isradiousbl = false,
}) {
  return Container(
    decoration: BoxDecoration(
      color: value == "" ? AppColor.colorboxcolor : AppColor.colorWhite,
      border: Border.all(color: AppColor.colorbordercolor, width: 1.0),
      borderRadius: BorderRadius.only(
        topRight: isradioustr ? Radius.circular(10) : Radius.zero,
        topLeft: isradioustl ? Radius.circular(10) : Radius.zero,
        bottomRight: isradiousbr ? Radius.circular(10) : Radius.zero,
        bottomLeft: isradiousbl ? Radius.circular(10) : Radius.zero,
      ),
    ),
    height: cellHeight,
    width: cellWidth,
    child: Center(
      child: appText(
        text: value.replaceAll(",", "\n"),
        style: AppStyle.txtSubTitle.copyWith(fontSize: 13),
        textAlign: TextAlign.center,
      ),
    ),
  );
}

Widget fullScreenLoader() {
  return Center(
    child: Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColor.colorGrayLightHigh,
      ),
      child: Lottie.asset(
        "assets/lottie/overallloading.json",
        width: 60,
        height: 60,
        repeat: true,
      ),
    ),
  );
}

Widget fullScreenpageLoader() {
  return Center(
    child: Container(
      height: 100,
      width: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColor.colorGrayLightHigh,
      ),
      child: Lottie.asset(
        "assets/lottie/overallloading.json",
        width: 80,
        height: 80,
        repeat: true,
      ),
    ),
  );
}

class CommonAppBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool showBackButton;

  const CommonAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeStore.isDark;

    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);

    final borderColor = isDark
        ? const Color(0XFF1E1E24)
        : const Color(0xFFEAEAEA);

    final textColor = isDark
        ? const Color(0XFFDDDDDD)
        : const Color(0xFF1B1B1B);

    return Container(
      // padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 0.7),
      ),
      child: Row(
        children: [
          if (showBackButton)
            GestureDetector(
              onTap: onBack ?? () => Navigator.pop(context),
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                child: Icon(Icons.chevron_left, color: textColor, size: 24),
              ),
            ),
          if (showBackButton) const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.dmSans(
                color: textColor,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
