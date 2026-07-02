import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Updateprofile.dart';

class Profileview extends StatefulWidget {
  const Profileview({Key? key}) : super(key: key);

  @override
  _ProfileviewState createState() => _ProfileviewState();
}

class _ProfileviewState extends State<Profileview> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Profile",
          style: GoogleFonts.anekTamil(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.colorBlack),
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
                        fadeInDuration: const Duration(milliseconds: 500),

                        // 🌊 Shimmer loading
                        placeholder: (context, url) => Container(
                          width: 100,
                          height: 100,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),

                        // ❌ Error fallback
                        errorWidget: (context, url, error) => Image.asset(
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
                              border: Border.all(
                                width: 1,
                                color: AppColor.colorbordercolor,
                              )),
                          child: Image.asset(
                              height: 20,
                              width: 20,
                              "assets/images/categoryicon/editicon.png"),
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
                color: AppColor.colorwhite,
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 1,
                    spreadRadius: 1,
                    offset: const Offset(-1, 1),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  formatdatabox("Name", Constants.strUserName),
                  formatdatabox("Phone Number", Constants.strMobileNumber),
                  formatdatabox("Email ID", Constants.strEmailAddress),
                  formatdatabox("Date Of Birth", Constants.strDOB),
                  formatdatabox("Gender", Constants.strgender),
                  formatdoublebox(
                      "District", Constants.strdist, "City", Constants.strcity),
                  formatdoublebox("Rasi", Constants.strrasi, "Natchatiram",
                      Constants.strnatchthira),
                  formatdatabox("Marriage Status", Constants.strmarriage),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

formatdoublebox(String tilte1, String value1, String tilte2, String value2) {
  return Row(
    children: [
      Expanded(flex: 5, child: formatdatabox(tilte1, value1)),
      Expanded(flex: 5, child: formatdatabox(tilte2, value2))
    ],
  );
}

formatdatabox(String tilte, String value) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 5),
    width: double.maxFinite,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tilte,
          style: GoogleFonts.poppins(
              color: AppColor.colorbordercolor,
              fontSize: 13,
              fontWeight: FontWeight.w400),
        ),
        Text(
          value == "" ? "-" : value,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              color: AppColor.colorBlack,
              fontSize: 15,
              fontWeight: FontWeight.w500),
        )
      ],
    ),
  );
}
