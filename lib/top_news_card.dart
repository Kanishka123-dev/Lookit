// import 'dart:io';

// import 'package:makkalcalendar/core/res/AppImage.dart';
// import 'package:makkalcalendar/core/res/AppColor.dart';
// import '../core/widgets/app_loader.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/physics.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:http/http.dart' as http;

// // import 'package:tnreadersnews/utils/dimension.dart';

// class TopNewsCard extends StatefulWidget {
//   final String topNewsHeadline;

//   final String image;
//   final String BlogURL;
//   final int id;
//   final String subtitle;
//   final String created_date;
//   final String category;

//   const TopNewsCard({
//     super.key,
//     required this.topNewsHeadline,
//     required this.image,
//     required this.created_date,
//     required this.category,
//     required this.id,
//     required this.BlogURL,
//     required this.subtitle,
//   });

//   @override
//   State<TopNewsCard> createState() => _TopNewsCardState();
// }

// bool isShareLoading = false;

// class _TopNewsCardState extends State<TopNewsCard> {
//   Future<void> _sharePost() async {
//     String url = widget.BlogURL ?? '';
//     String imageUrl = widget.image ?? '';
//     String updatedUrl = _replaceDomain(url);

//     try {
//       final response = await http.get(Uri.parse(imageUrl));
//       if (response.statusCode == 200) {
//         final directory = await getTemporaryDirectory();
//         final filePath = '${directory.path}/image.jpg';
//         final file = File(filePath);
//         await file.writeAsBytes(response.bodyBytes);
//         setState(() {
//           isShareLoading = false;
//         });

//         // Share the image and URL
//         await Share.shareFiles([filePath], text: updatedUrl);
//       } else {
//         await Share.share(updatedUrl);
//       }
//     } catch (e) {
//       await Share.share(updatedUrl);
//     }
//   }

//   String _replaceDomain(String url) {
//     Uri? uri = Uri.tryParse(url);
//     if (uri != null) {
//       String newUrl = url.replaceAll(uri.host, 'todaytalks.in');
//       return newUrl;
//     }
//     return url;
//   }

//   @override
//   Widget build(BuildContext context) {
//     double screenHeight = MediaQuery.of(context).size.width;
//     double screenWidth = MediaQuery.of(context).size.width;

//     return Stack(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: Color(0xFFF8F8F8),
//             border: Border.all(color: AppColor.silverLight),
//             borderRadius: BorderRadius.circular(8.0),
//           ),
//           child: Column(
//             children: [
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   InkWell(
//                     onTap: () {},
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(5),
//                       child: Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Image.network(
//                           widget.image,
//                           width: 110,
//                           height: 160,
//                           fit: BoxFit.fitHeight,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Image.asset(
//                               'assets/images/news.png',
//                               width: 100,
//                               height: 100,
//                               fit: BoxFit.cover,
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Padding(
//                           padding: const EdgeInsets.only(top: 5, right: 5),
//                           child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Container(
//                                   decoration: BoxDecoration(
//                                       color: AppColor.colorPrimary,
//                                       borderRadius: const BorderRadius.all(
//                                           Radius.circular(2))),
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 5.0, vertical: 4.0),
//                                   child: Text(
//                                     widget.category,
//                                     overflow: TextOverflow.ellipsis,
//                                     maxLines: 2,
//                                     style: GoogleFonts.poppins(
//                                       color: Colors.white,
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 5),
//                                 GestureDetector(
//                                   onTap: () {
//                                     setState(() {
//                                       isShareLoading = true;
//                                     });
//                                     _sharePost();
//                                   },
//                                   child: CircleAvatar(
//                                     radius: 15,
//                                     backgroundColor: AppColor.colorPrimary,
//                                     child: SvgPicture.asset(
//                                       AppImage.ic_shareNew,
//                                       height: 25,
//                                     ),
//                                   ),
//                                 ),
//                               ]),
//                         ),
//                         Text(
//                           DateFormat.yMMMd()
//                               .format(DateTime.parse(widget.created_date)),
//                           style: const TextStyle(
//                             fontSize: 10.0,
//                             color: Color(0xFF8C8C8C),
//                             // color: AppColor.colorPrimary,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Text(
//                           widget.topNewsHeadline,
//                           style: const TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         isShareLoading ? AppLoader() : SizedBox.shrink()
//       ],
//     );
//   }
// }
import 'dart:io';

import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/widgets/app_loader.dart';

// import 'package:tnreadersnews/utils/dimension.dart';

class TopNewsCard extends StatefulWidget {
  final String topNewsHeadline;
  final String username;
  final String image;
  final String BlogURL;
  final int id;
  final String subtitle;
  final String created_date;
  final String category;

  const TopNewsCard(
      {super.key,
      required this.topNewsHeadline,
      required this.image,
      required this.created_date,
      required this.category,
      required this.id,
      required this.BlogURL,
      required this.subtitle,
      required this.username});

  @override
  State<TopNewsCard> createState() => _TopNewsCardState();
}

bool isShareLoading = false;

class _TopNewsCardState extends State<TopNewsCard> {
  Future<void> _sharePost() async {
    String url = widget.BlogURL ?? '';
    String imageUrl = widget.image ?? '';
    String updatedUrl = _replaceDomain(url);

    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/image.jpg';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        setState(() {
          isShareLoading = false;
        });

        // Share the image and URL
        await Share.shareXFiles([XFile(filePath, mimeType: 'image/png')],
            text: updatedUrl);
      } else {
        await Share.share(updatedUrl);
      }
    } catch (e) {
      await Share.share(updatedUrl);
    }
  }

  String _replaceDomain(String url) {
    Uri? uri = Uri.tryParse(url);
    if (uri != null) {
      String newUrl = url.replaceAll(uri.host, 'todaytalks.in');
      return newUrl;
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.width;
    double screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            border: Border.all(color: AppColor.colorPrimary),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Image.network(
                    widget.image,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/news.png',
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5, right: 5),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                decoration: const BoxDecoration(
                                    color: AppColor.colorPrimary,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(2))),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5.0, vertical: 4.0),
                                child: Text(
                                  widget.category,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                DateFormat.yMMMd().format(
                                    DateTime.parse(widget.created_date)),
                                style: const TextStyle(
                                  fontSize: 10.0,
                                  color: Color(0xFF8C8C8C),
                                  // color: AppColor.colorPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    isShareLoading = true;
                                  });
                                  _sharePost();
                                },
                                child: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: AppColor.colorPrimary,
                                  child: SvgPicture.asset(
                                    AppImage.ic_shareNew,
                                    height: 25,
                                  ),
                                ),
                              ),
                            ]),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              // border: Border.all(color: Colors.orange),
                              border:
                                  Border.all(color: const Color(0xFF60439A)),

                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 3, vertical: 2),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SvgPicture.asset(
                                        color: const Color(0xFF60439A),
                                        AppImage.ic_author,
                                        height: 15),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.username,
                                      style: const TextStyle(
                                        fontSize: 10.0,
                                        color: Color(0xFF60439A),
                                        // color: AppColor
                                        //     .colorPrimary
                                        //     .withOpacity(
                                        //         0.8),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                  ]),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.topNewsHeadline,
                        maxLines: 4,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        isShareLoading ? const AppLoader() : const SizedBox.shrink()
      ],
    );
  }
}
