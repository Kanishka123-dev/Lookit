import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/views/Creatersection/Updateprofile.dart';

class Profileview extends StatefulWidget {
  const Profileview({Key? key}) : super(key: key);

  @override
  _ProfileviewState createState() => _ProfileviewState();
}

class _ProfileviewState extends State<Profileview> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);
          return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                title: Text(
                  "Profile",
                  style: GoogleFonts.anekTamil(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: TextColor),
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
              body: Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 15),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        height: 150,
                        decoration: BoxDecoration(
                          // color: AppColor.colorAppHint,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: Constants.strprofileicon,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,

                                  // ✨ Fade-in effect
                                  fadeInDuration:
                                      const Duration(milliseconds: 500),

                                  // 🌊 Shimmer loading
                                  placeholder: (context, url) => Container(
                                    width: 100,
                                    height: 100,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.grey,
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                  ),

                                  // ❌ Error fallback
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    AppImage.lookitprofile,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                navigatePush(context, Updateprofile());
                              },
                              child: Align(
                                  alignment: Alignment.topRight,
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        // color: TextColor,
                                        border: Border.all(
                                          width: 1,
                                          color: TextColor,
                                        )),
                                    child: Icon(
                                      Icons.edit_note,
                                      size: 20,
                                      color: TextColor,
                                    ),
                                    // Image.asset(
                                    //     height: 20,
                                    //     width: 20,
                                    //     "assets/images/categoryicon/editicon.png"),
                                  )),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: boxColor,
                          border: Border.all(color: borderColor, width: 1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            formatdatabox("Name", Constants.strUserName,
                                TextColor, highlihtColor),
                            formatdatabox(
                                "Phone Number",
                                formatMobileNumber(Constants.strMobileNumber),
                                TextColor,
                                highlihtColor),
                            formatdatabox("Email ID", Constants.strEmailAddress,
                                TextColor, highlihtColor),
                            formatdatabox("Date Of Birth", Constants.strDOB,
                                TextColor, highlihtColor),
                            formatdatabox(
                              "Gender",
                              Constants.strgender.isNotEmpty
                                  ? "${Constants.strgender[0].toUpperCase()}${Constants.strgender.substring(1).toLowerCase()}"
                                  : "",
                              TextColor,
                              highlihtColor,
                            ),
                            formatdoublebox(
                                "District",
                                Constants.strdist,
                                "City",
                                Constants.strcity,
                                TextColor,
                                highlihtColor),
                            formatdoublebox(
                                "Rasi",
                                Constants.strrasi,
                                "Natchatiram",
                                Constants.strnatchthira,
                                TextColor,
                                highlihtColor),
                            formatdatabox(
                                "Marital Status",
                                Constants.strmarriage.isNotEmpty
                                    ? "${Constants.strmarriage[0].toUpperCase()}${Constants.strmarriage.substring(1).toLowerCase()}"
                                    : "",
                                TextColor,
                                highlihtColor),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ));
        });
  }
}

formatdoublebox(String tilte1, String value1, String tilte2, String value2,
    Color TextColor, Color titlecolor) {
  return Row(
    children: [
      Expanded(
          flex: 5, child: formatdatabox(tilte1, value1, TextColor, titlecolor)),
      Expanded(
          flex: 5, child: formatdatabox(tilte2, value2, TextColor, titlecolor))
    ],
  );
}

formatdatabox(String tilte, String value, Color textcolor, Color titlecolor) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 7),
    width: double.maxFinite,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tilte,
          style: GoogleFonts.poppins(
              color: titlecolor, fontSize: 13, fontWeight: FontWeight.w400),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          value == "" ? "-" : value,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              color: textcolor, fontSize: 15, fontWeight: FontWeight.w500),
        )
      ],
    ),
  );
}
