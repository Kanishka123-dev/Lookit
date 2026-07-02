import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:shimmer/shimmer.dart';

class Widgetcustomlayout extends StatelessWidget {
  const Widgetcustomlayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Placeholder();
  }
}

Widget formatcategoryroundbuttontype(BuildContext context, double screenWidth,
    String imgpath, String title, int legnth, double fontsize) {
  return Container(
    width: (screenWidth) / legnth,
    child: Column(
      children: [
        Container(
          height: 60,
          width: 60,
          padding: EdgeInsets.all(10),
          margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(width: 0.2, color: AppColor.colorGray),
            shape: BoxShape.circle,
            // borderRadius: BorderRadius.circular(10),
            gradient: RadialGradient(
              colors: [
                // AppColor.colorViolet,
                AppColor.colormain,
                AppColor.colormain.withOpacity(0.5),
                AppColor.colorwhite.withOpacity(0.2),
              ],
              stops: [0.0, 0.6, 1.0],
              center: Alignment.center,
              radius: 0.4,
            ),
          ),
          child: Center(
            child: Image.network(
              imgpath,
              height: 60,
              loadingBuilder: (BuildContext context, Widget child,
                  ImageChunkEvent? loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                } else {
                  return CircularProgressIndicator(
                    strokeWidth: 0.3,
                    // color: AppColor.colorBlack,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            (loadingProgress.expectedTotalBytes ?? 1)
                        : null,
                  );
                  // Shimmer.fromColors(
                  //   baseColor: Colors.grey.shade300,
                  //   highlightColor: Colors.grey.shade100,
                  //   child: Container(
                  //     color: Colors.white,
                  //     width: 50,
                  //     height: 50,
                  //   ),
                  // );
                }
              },
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/lookithome/logo.png',
                  fit: BoxFit.cover,
                  width: 70,
                  height: 70,
                );
              },
            ),
          ),
        ),
        SizedBox(height: 5),
        Container(
          width: 90,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppStyle.textStyleSemiBold.copyWith(
              fontSize: 12,
            ),
          ),
        ), // example field
      ],
    ),
  );
}

Widget formatcategoryroundstaticbuttontype(
    BuildContext context,
    double screenWidth,
    String imgpath,
    String title,
    int legnth,
    double fontsize) {
  return Container(
    width: (screenWidth) / legnth,
    padding: EdgeInsets.all(3),
    child: Container(
      height: 115,
      decoration: BoxDecoration(
        color: AppColor.colorwhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 0.2, color: AppColor.colorGray),
        boxShadow: [
          BoxShadow(
              blurRadius: 2,
              spreadRadius: 0,
              offset: const Offset(0, 2),
              color: AppColor.colorGray)
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 50,
            width: 50,
            padding: EdgeInsets.all(5),
            margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            // decoration: BoxDecoration(
            //   border: Border.all(width: 0.2, color: AppColor.colorGray),
            //   shape: BoxShape.circle,
            //   // borderRadius: BorderRadius.circular(10),
            //   gradient: RadialGradient(
            //     colors: [
            //       // AppColor.colorViolet,
            //       AppColor.colormain,
            //       AppColor.colormain.withOpacity(0.5),
            //       AppColor.colorwhite.withOpacity(0.2),
            //     ],
            //     stops: [0.0, 0.6, 1.0],
            //     center: Alignment.center,
            //     radius: 0.4,
            //   ),
            // ),
            child: Center(
              child: Image.asset(
                imgpath,
                height: 50,
                // loadingBuilder: (BuildContext context, Widget child,
                //     ImageChunkEvent? loadingProgress) {
                //   if (loadingProgress == null) {
                //     return child;
                //   } else {
                //     return Shimmer.fromColors(
                //       baseColor: Colors.grey.shade300,
                //       highlightColor: Colors.grey.shade100,
                //       child: Container(
                //         color: Colors.white,
                //         width: 50,
                //         height: 50,
                //       ),
                //     );
                //   }
                // },
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/lookithome/logo.png',
                    fit: BoxFit.cover,
                    width: 40,
                    height: 40,
                  );
                },
              ),
            ),
          ),
          // SizedBox(height: 5),
          Container(
            // width: 90,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 11,
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

// Widget backButton({
//   required VoidCallback onTap,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       width: 38,
//       height: 38,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,

//         /// PURPLE GRADIENT
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFFB83CCF),
//             Color(0xFF8B009C),
//           ],
//         ),

//         border: Border.all(
//           color: Colors.white.withOpacity(0.85),
//           width: 0.8,
//         ),

//         boxShadow: [
//           BoxShadow(
//             color: Colors.purple.withOpacity(0.35),
//             blurRadius: 18,
//             spreadRadius: 2,
//           ),
//         ],
//       ),
//       child: Center(
//         child: Icon(
//           Icons.chevron_left_rounded,
//           color: Colors.white,
//           size: 30,
//         ),
//       ),
//     ),
//   );
// }

Widget backButton({
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,

            /// GLASS EFFECT
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.20),
                Colors.white.withOpacity(0.35),
              ],
            ),

            border: Border.all(
              color: Colors.white.withOpacity(0.55),
              width: 1,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.18),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.chevron_left_rounded,
              color: Colors.white.withOpacity(0.95),
              size: 28,
            ),
          ),
        ),
      ),
    ),
  );
}

formatcategorybuttontype(BuildContext context, double screenWidth,
    String imgpath, String title, int legnth, double fontsize) {
  return Container(
    width: (screenWidth) / legnth,
    height: 120,
    child: Container(
      padding: EdgeInsets.all(5),
      margin: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 0.2, color: AppColor.colorGray),
        color: AppColor.colorwhite,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Image.network(
                imgpath,
                height: 50,
                loadingBuilder: (BuildContext context, Widget child,
                    ImageChunkEvent? loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  } else {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        color: Colors.white,
                        width: 50,
                        height: 50,
                      ),
                    );
                  }
                },
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/lookithome/logo.png',
                    fit: BoxFit.cover,
                    width: 70,
                    height: 70,
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 5),
          Container(
            // color: AppColor.appbartitlecolor,
            // width: 90,
            child: Center(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: AppStyle.textStyleSemiBold.copyWith(
                  fontSize: 12,
                ),
              ),
            ),
          ), // example field
        ],
      ),
    ),
  );
}

formatcategorystaticbuttontype(BuildContext context, double screenWidth,
    String imgpath, String title, int legnth, double fontsize) {
  return Container(
    width: (screenWidth) / legnth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
              color: Color(0xFFF6F6F6),
              border: Border.all(
                  width: 1, color: AppColor.colorBlack.withOpacity(0.1)),
              shape: BoxShape.circle),
          padding: EdgeInsets.all(10),
          child: Center(
            child: Image.asset(
              imgpath,
              height: 30,
              width: 30,
            ),
          ),
        ),
        SizedBox(height: 10),
        Container(
          // color: AppColor.appbartitlecolor,
          // width: 90,
          child: Center(
            child: Text(
              textAlign: TextAlign.center,
              title,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColor.colorBlack.withOpacity(0.6),
              ),
            ),
          ),
        ), // example field
      ],
    ),
  );
}

formatcategoryGREDIENTbuttontype(BuildContext context, double screenWidth,
    String imgpath, String title, int legnth, double fontsize) {
  return Container(
    width: (screenWidth) / legnth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(2),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0077B6),
                  Color(0xFF0077B6),
                  Color(0xFF9F63CE),
                  Color(0xFF9F63CE),
                ],
              ),
              shape: BoxShape.circle),
          child: Container(
            decoration: BoxDecoration(
                color: Color(0xFFF6F6F6),
                // border: Border.all(
                //     width: 1, color: AppColor.colorBlack.withOpacity(0.1)),
                shape: BoxShape.circle),
            padding: EdgeInsets.all(10),
            child: Center(
              child: Image.asset(
                imgpath,
                height: 30,
                width: 30,
              ),
            ),
          ),
        ),
        SizedBox(height: 10),
        Container(
          // color: AppColor.appbartitlecolor,
          // width: 90,
          child: Center(
            child: Text(
              textAlign: TextAlign.center,
              title,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColor.colorBlack.withOpacity(0.6),
              ),
            ),
          ),
        ), // example field
      ],
    ),
  );
}

formatoptitle(
    {required BuildContext context,
    required String title,
    required String subtitle,
    required VoidCallback? Function() callback}) {
  return InkWell(
    onTap: callback,
    child: Container(
      // margin: EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          GestureDetector(
            onTap: () {
              callback();
            },
            child: Text(
              subtitle,
              style:
                  GoogleFonts.poppins(fontSize: 12, color: AppColor.colorGray),
            ),
          )
        ],
      ),
    ),
  );
}

// formatvideocategory(
//     double screenWidth, String imgpath, String title, double len) {
//   return Container(
//     width: screenWidth / len,
//     height: 140,
//     margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(10),
//     ),
//     clipBehavior: Clip.hardEdge,
//     child: Image.network(
//       imgpath,
//       fit: BoxFit.cover,
//       loadingBuilder: (BuildContext context, Widget child,
//           ImageChunkEvent? loadingProgress) {
//         if (loadingProgress == null) {
//           return child;
//         } else {
//           return Shimmer.fromColors(
//             baseColor: Colors.grey.shade300,
//             highlightColor: Colors.grey.shade100,
//             child: Container(
//               color: Colors.white,
//               width: double.infinity,
//               height: 140,
//             ),
//           );
//         }
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/default_image.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: 140,
//         );
//       },
//     ),
//   );
// }
