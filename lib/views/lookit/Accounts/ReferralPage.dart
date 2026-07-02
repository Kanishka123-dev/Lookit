import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReferralPage extends StatefulWidget {
  const ReferralPage({Key? key}) : super(key: key);

  @override
  _ReferralPageState createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  void _sharePost() async {
    try {
      // Load asset as bytes
      final byteData = await rootBundle.load(AppImage.lookitlogo);

      // Create temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/shared_image.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      // Safe referral code
      final String referralCode = Constants.strReferralCode ?? '';

      const String playStoreLink =
          'https://play.google.com/store/apps/details?id=com.makkal.calendar&pcampaignid=web_share';

      final String referralLink =
          'https://lookitapp.in/refer-detail/refer-code/$referralCode';

      final String shareText = '''
🚀 Exclusive Invite Just for You!

I’m using a powerful app that’s making things easier & smarter every day.  
Unlock special benefits using **my referral code** 👇

🎁 Referral Code: $referralCode

📲 Download now:
$playStoreLink

🔗 Referral Link:
$referralLink

⚡ Limited access – don’t miss out!
Join now and experience the difference.
''';

      await Share.shareXFiles(
        [XFile(file.path)],
        text: shareText,
      );
    } catch (e) {
      debugPrint('Error sharing post: $e');
    }
  }

  void copyCode(BuildContext context) {
    Fluttertoast.showToast(msg: "Referral code copied!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Referral",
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 50,
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0XFFDEC4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    height: 200,
                    width: double.maxFinite,
                    child: Column(
                      children: [
                        SizedBox(
                          height: 50,
                        ),
                        Row(
                          children: [
                            Expanded(
                                child: Image.asset(AppImage.lookitreferral)),
                            SizedBox(
                              width: 20,
                            ),
                            Expanded(
                                child: Column(
                              children: [
                                Text(
                                  "EARN  UNLIMITED",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.anekTamil(
                                      fontSize: 18,
                                      color: AppColor.colorBlack,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text("Get instant on\neach referral",
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.anekTamil(
                                        fontSize: 13,
                                        color: AppColor.colorBlack,
                                        fontWeight: FontWeight.w400)),
                                SizedBox(
                                  height: 10,
                                ),
                                GestureDetector(
                                  onTap: () => _sharePost(),
                                  child: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: Color(0XFF40C057)),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10.0, vertical: 5.0),
                                        child: Text(
                                          "Invite Now",
                                          style: GoogleFonts.anekTamil(
                                              fontSize: 15,
                                              color: AppColor.colorwhite,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Image.asset(
                                        AppImage.lookitwtappicon,
                                        height: 30,
                                        width: 30,
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ))
                          ],
                        )
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment(0, -1.5),
                      child: Container(
                        height: 65,
                        width: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("Total Earned",
                                style: GoogleFonts.anekTamil(
                                    fontSize: 15,
                                    color: AppColor.colorBlack,
                                    fontWeight: FontWeight.w700)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Coins",
                                    style: GoogleFonts.anekTamil(
                                        fontSize: 15,
                                        color: AppColor.colorBlack,
                                        fontWeight: FontWeight.w700)),
                                Text("100",
                                    style: GoogleFonts.anekTamil(
                                        fontSize: 15,
                                        color: AppColor.colorBlack,
                                        fontWeight: FontWeight.w700)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  "How its work?",
                  // textAlign: TextAlign.start,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                width: double.infinity,
                // padding: const EdgeInsets.all(16),
                color: Colors.white,
                // alignment: Alignment.center,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // LEFT TIMELINE
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 10.0),
                      height: 210,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _line(),
                          Positioned(top: -4, left: -2, child: _dot()),
                          Positioned(bottom: -4, left: -2, child: _dot()),
                          Positioned(top: 80, left: -2, child: _dot()),
                          // Positioned.fill(
                          //     child: Align(
                          //         alignment: Alignment(0, 0), child: _dot())),
                          // Positioned.fill(
                          //     child: Align(
                          //         alignment: Alignment(0, 1.15), child: _dot())),
                          // Positioned.fill(
                          //     child: Align(
                          //         alignment: Alignment(0, -1.15), child: _dot())),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // RIGHT TEXT
                    Column(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Share referral link.",
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 50),
                        Text(
                          "After your friend install their first time,\nyou'll get 100 coin",
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 50),
                        Text(
                          "After your friend install their first time,\nyou'll get 100 coin",
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColor.calenderprimay,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text("Your Code :",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: AppColor.colorwhite,
                            )),
                        SizedBox(
                          width: 10,
                        ),
                        Text(Constants.strReferralCode,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: AppColor.colorwhite,
                            )),
                      ],
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    GestureDetector(
                      onTap: () => copyCode(context),
                      child: const Icon(
                        Icons.copy,
                        size: 20,
                        color: AppColor.colorwhite,
                      ),
                    )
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

Widget _dot() {
  return Container(
    width: 20,
    height: 20,
    decoration: const BoxDecoration(
      color: Color(0xFF0C1B3A),
      shape: BoxShape.circle,
    ),
  );
}

Widget _line() {
  return Container(
    width: 15,
    height: 200,
    decoration: BoxDecoration(
      color: AppColor.colorwhite,
      border: Border.all(
        width: 1,
        color: const Color(0xFF0C1B3A),
      ),
    ),
  );
}
