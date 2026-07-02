import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/admob/app_bar_item.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/services/Appnotifcationservice.dart';
import 'package:shimmer/shimmer.dart';

class NotificationDetailPage extends StatelessWidget {
  final int id;

  const NotificationDetailPage({required this.id});

  @override
  Widget build(BuildContext context) {
    final notification = AppNotificationService.getNotification(id);

    if (notification == null) {
      return Scaffold(
        body: Center(child: Text("Notification not found")),
      );
    }

    AppNotificationService.markAsRead(id);

    return Scaffold(
        backgroundColor: AppColor.colorwhite,
        appBar: AppBar(
          backgroundColor: AppColor.colorwhite,
          title: Text(
            "Notification",
            style: GoogleFonts.anekTamil(
                fontSize: 15,
                color: AppColor.colorBlack,
                fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 15, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10)),
                  border:
                      Border.all(width: 1, color: AppColor.colorbordercolor)),
              child: Column(
                children: [
                  Container(
                    alignment: Alignment.center,
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10)),
                        color: AppColor.calenderprimay),
                    child: Center(
                      child: Text(
                        textAlign: TextAlign.center,
                        notification.title ?? "",
                        style: GoogleFonts.anekTamil(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  // if (notification.image.isNotEmpty &&
                  //     notification.image != null &&
                  //     notification.image != "") ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: notification.image ?? "",
                        fit: BoxFit.cover, // 🔥 fills like YouTube
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade400,
                          highlightColor: Colors.white,
                          child: Container(color: Colors.grey),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/lookithome/emptywebthumbnail.webp',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),

                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(12),
                  //   child: notification.image != ""
                  //       ? Image.network(
                  //          ,
                  //           width: double.infinity,
                  //           fit: BoxFit.cover,
                  //         )
                  //       : SizedBox.shrink(),
                  // ),
                  // ],
                  SizedBox(
                    height: 10,
                  ),
                  Container(
                    child: Text(
                      notification.description ?? "",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anekTamil(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColor.colorBlack,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  // Image
                ],
              ),
            ),
          ),
        ));
  }
}
