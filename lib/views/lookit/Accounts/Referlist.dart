import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/RewardProvider.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReferAndEarnPage extends StatefulWidget {
  @override
  State<ReferAndEarnPage> createState() => _ReferAndEarnPageState();
}

class _ReferAndEarnPageState extends State<ReferAndEarnPage> {
  final String referralCode = "LOOKITLINK163485";
  final double totalRewards = 1000.00;
  final int totalReferrals = 50;
  bool status = true;

  List<ReferralModel> referral = [];

  // formatReferral() {
  //   referral.add(ReferralModel(
  //     name: "Ram Kumar",
  //     status: "Successful",
  //     stepsCompleted: [true, true, true],
  //     coins: 10,
  //   ));

  //   referral.add(ReferralModel(
  //     name: "Tejes",
  //     status: "Pending",
  //     stepsCompleted: [true, false, false],
  //     coins: 0,
  //   ));

  //   referral.add(ReferralModel(
  //     name: "Ram Kumar",
  //     status: "Successful",
  //     stepsCompleted: [true, true, false],
  //     coins: 10,
  //   ));
  // }

  @override
  void initState() {
    super.initState();
    // formatReferral();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      fetchreferrals();
    });
  }

  bool _isLoading = true;
  String usertoken = '';
  int weekcounts = 0;
  int totalcounts = 0;
  List<Map<String, dynamic>> referrals = [];
  List<Map<String, dynamic>> todayreferrals = [];

  Future<void> fetchreferrals() async {
    setState(() {
      _isLoading = true;
    });
    showProgress(context);
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      usertoken = prefs.getString('token') ?? '';
    });
    print('User token: ${APIConfig.authToken}');

    try {
      final uri = Uri.parse('https://${APIConfig.appURL}/api/referrals');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': APIConfig.authToken,
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print(responseData);
        hideProgress(context);
        final List<dynamic> referralsData = responseData['data'] ?? [];
        final List<dynamic> todayreferralsData =
            responseData['todayreferrals'] ?? [];
        final total = responseData['totalcounts'] ?? 0;
        final week = responseData['todaycounts'] ?? 0;

        setState(() {
          referrals = List<Map<String, dynamic>>.from(referralsData);
          todayreferrals = List<Map<String, dynamic>>.from(todayreferralsData);
          weekcounts = week;
          totalcounts = total;

          print(referrals);
          _isLoading = false;
        });
      } else {
        hideProgress(context);
        print('Failed to load data. Status code: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      hideProgress(context);
      print('Exception during API call: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Successful":
        return Colors.green.shade300;
      case "Pending":
        return Colors.amber.shade400;
      default:
        return Colors.grey;
    }
  }

  Widget getCoinOrWaitingButton(bool status, int coins) {
    // if (status == "Successful") {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: status ? AppColor.colorPrimary : Colors.purple.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.colorPrimary),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/lookithome/coinslot.png",
                width: 20, height: 20),
            Text(
              status ? "You’ve got 10 coins" : "Waiting For Successful",
              style: TextStyle(
                  color: status ? AppColor.colorWhite : AppColor.colorBlack,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
  //   else {
  //     return Container(
  //       padding: const EdgeInsets.symmetric(vertical: 10),
  //       margin: const EdgeInsets.only(top: 10),
  //       decoration: BoxDecoration(
  //         color: Colors.purple,
  //         borderRadius: BorderRadius.circular(8),
  //       ),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Image.asset("assets/images/lookithome/coins.png",
  //               width: 30, height: 30),
  //           Text(
  //             "Waiting For Successful",
  //             style:
  //                 TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }

  Widget buildStep(String title, bool completed) {
    return Column(
      children: [
        Icon(
          Icons.check_circle,
          color: completed ? Colors.deepPurple : Colors.grey.shade300,
        ),
        const SizedBox(height: 4),
        Text(title,
            style: AppStyle.textStyleBold.copyWith(
              fontSize: 12,
              color: completed ? Colors.deepPurple : Colors.grey,
            )),
      ],
    );
  }

  void copyCode(BuildContext context) {
    Fluttertoast.showToast(msg: "Referral code copied!");
  }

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
          'https://www.readersmenu.com/refer-detail/refer-code/$referralCode';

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

  // void shareReferral() {
  //   Share.share(
  //       "Use my referral code ${Constants.strReferralCode} and get exciting rewards!");
  // }

  @override
  Widget build(BuildContext context) {
    // final reward = Provider.of<RewardProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Refer & Earn",
            style: GoogleFonts.anekTamil(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            )),
        backgroundColor: AppColor.colorPrimary,
        centerTitle: true,
        leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 24,
              width: 24,
            )),
      ),
      body: Column(
        children: [
          // Fixed Violet Header
          Container(
            color: AppColor.colorPrimary,
            // padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                      "Refer your friends and earn amazing rewards on their purchases!",
                      style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontSize: 11,
                      )),
                ),
                const SizedBox(height: 20),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 70,
                      color: Colors.transparent,
                    ),
                    Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: _statCard(
                            "TOTAL REFERRALS", "${referrals.length} nos")),
                    Positioned(
                      right: -5,
                      // left: 10,
                      top: -50,
                      child: Image.asset(
                        "assets/images/lookithome/referavatar.png",
                        width: 120,
                        height: 120,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Fixed Tab Bar (Invite / Status)
          Container(
            padding: const EdgeInsets.all(3),
            color: AppColor.colorGraydarkscale,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = true;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: status
                            ? AppColor.colorPrimary
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: Text("Invite",
                            style: GoogleFonts.anekTamil(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: status
                                    ? AppColor.colorwhite
                                    : AppColor.colorBlack)),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        status = false;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: !status
                            ? AppColor.colorPrimary
                            : AppColor.colorGraydarkscale,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: Text(
                          "Status",
                          style: GoogleFonts.anekTamil(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: !status
                                  ? AppColor.colorwhite
                                  : AppColor.colorBlack),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Content Section
          Expanded(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0), // From right
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
                child: status ? _buildInviteSection() : _buildStatusSection(),
              ),
            ),
          )
        ],
      ),
    );
  }

  formatPageHeadertitle2(String title, String imgpath) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 50,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.amber,
          ),
        ),
        Text(title,
            style: AppStyle.textStyleSemiBold.copyWith(
              fontSize: 18,
            )),
        Positioned(
          left: 10,
          top: -15,
          child: Image.asset(
            imgpath,
            width: 60,
            height: 70,
          ),
        ),
        Positioned(
          right: 10,
          top: -15,
          child: Image.asset(
            imgpath,
            width: 60,
            height: 70,
          ),
        ),
      ],
    );
  }

  Widget _buildInviteSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  radius: Radius.circular(5),
                  color: AppColor.colorBlack, // Border color
                  strokeWidth: 1, // Border thickness
                  dashPattern: [8, 3], // 8px dash, 4px gap = dashed effect
                ),

                //   borderType: BorderType.RRect,
                //   radius: Radius.circular(5),
                child: Container(
                  decoration: BoxDecoration(
                      // border: Border.all(
                      //     color: Colors.grey.shade400, style: BorderStyle.solid),
                      // borderRadius: BorderRadius.circular(6),
                      ),
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Constants.strReferralCode,
                          style: AppStyle.textStyleSemiBold.copyWith(
                            fontSize: 16,
                            color: AppColor.colorBlack,
                          )),
                      GestureDetector(
                        onTap: () => copyCode(context),
                        child: const Icon(Icons.copy, size: 20),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _sharePost,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColor.colorPrimary, width: 1),
                    color: Colors.deepPurple.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/images/lookithome/bottomsvg/whatsapp.png",
                        width: 24,
                        height: 24,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Invite Via WhatsApp",
                        style: GoogleFonts.anekTamil(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColor.colorBlack),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColor.colorGraylightscale,
            border: Border.all(
              color: AppColor.colorGraydarkscale,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "How It Works?",
                style: GoogleFonts.anekTamil(
                    fontSize: 15,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStep(
                    icon: "assets/images/lookithome/referral.png",
                    text: "Share the referral link with your friend.",
                  ),
                  SizedBox(
                    height: 15,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 5),
                      child: CustomPaint(
                        size: Size(1, double.infinity),
                        painter: DashedLinePainter(),
                      ),
                    ),
                  ),
                  _buildStep(
                    icon: "assets/images/lookithome/coins.png",
                    text:
                        "After your friend install their first time, you'll get 100 coins🪙",
                  ),
                  SizedBox(
                    height: 15,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15),
                      child: CustomPaint(
                        size: Size(0.5, double.infinity),
                        painter: DashedLinePainter(),
                      ),
                    ),
                  ),
                  _buildStep(
                    icon: "assets/images/lookithome/money.png",
                    text: "Upon 10 successful referrals, you earn 1000 coins🪙",
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("FAQs",
                  style: AppStyle.textStyleSemiBold.copyWith(
                    fontSize: 13,
                    color: AppColor.colorBlack,
                  )),
              Text("See all",
                  style: AppStyle.textStyleSemiBold.copyWith(
                    fontSize: 13,
                    color: AppColor.colorBlack,
                  )),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              _faqTile(context,
                  "You can share your referral code or the invite link with your friends."),
              _faqTile(
                context,
                "When will I receive my rewards?",
              ),
              _faqTile(
                  context, "Yes, you can refer up to 10 friends per month."),
              _faqTile(context,
                  "Referral benefits are only applicable if your friend signs up using your link or code."),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildStep({required String icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(icon, width: 30, height: 30),
        const SizedBox(width: 10),
        Expanded(
            child: Text(
          text,
          style: GoogleFonts.anekTamil(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColor.colorBlack),
        )),
      ],
    );
  }

  Widget _buildStatusSection() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemCount: referrals.length,
      itemBuilder: (context, index) {
        final ref = referrals[index];
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColor.colorGraylightscale,
            border: Border.all(
              color: AppColor.colorGraydarkscale,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ref['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    // ref.stepsCompleted[2]
                    //     ? Image.asset(
                    //         "assets/images/lookithome/giftopen.png",
                    //         width: 24,
                    //         height: 24,
                    //       )
                    //     : Image.asset(
                    //         "assets/images/lookithome/giftclose.png",
                    //         width: 24,
                    //         height: 24,
                    //       ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text("Referral Status: "),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: getStatusColor("Successful"),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Success",
                        style: GoogleFonts.anekTamil(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColor.colorBlack),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Step Progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // buildStep("Install", ref.stepsCompleted[0]),
                    // buildStep("Signed up", ref.stepsCompleted[1]),
                    // buildStep("Referral", ref.stepsCompleted[2]),
                  ],
                ),

                // Coin/Waiting
                // getCoinOrWaitingButton(ref.stepsCompleted[2], ref.coins),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.anekTamil(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.colorwhite),
        ),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.anekTamil(
                color: AppColor.colortextyellow,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

_faqTile(BuildContext context, String question) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 5),
    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    decoration: BoxDecoration(
      color: AppColor.colorGraylightscale,
      border: Border.all(
        color: AppColor.colorGraydarkscale,
        width: 1,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 0),
      title: Text(
        question,
        style: GoogleFonts.anekTamil(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColor.colorBlack),
      ),
      children: [
        Padding(
          padding: EdgeInsets.only(left: 16, right: 16, bottom: 10),
          child: Text(
            "This is a sample answer for the FAQ.",
            style: GoogleFonts.anekTamil(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColor.colorBlack),
          ),
        ),
      ],
    ),
  );
}

class ReferralModel {
  final String name; // Name of the referred person
  final String status; // Status: "Successful", "Pending", etc.
  final List<bool>
      stepsCompleted; // Whether each step (install, signup, referral) is done
  final int coins; // Coins earned from this referral

  ReferralModel({
    required this.name,
    required this.status,
    required this.stepsCompleted,
    required this.coins,
  });

  // Factory constructor to create from JSON
  factory ReferralModel.fromJson(Map<String, dynamic> json) {
    return ReferralModel(
      name: json['name'] ?? '',
      status: json['status'] ?? 'Pending',
      stepsCompleted:
          List<bool>.from(json['stepsCompleted'] ?? [false, false, false]),
      coins: json['coins'] ?? 0,
    );
  }

  // Convert model to JSON (useful for storage, API post, etc.)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'status': status,
      'stepsCompleted': stepsCompleted,
      'coins': coins,
    };
  }
}

class DashedLinePainter extends CustomPainter {
  final double dashHeight;
  final double dashSpacing;
  final Color color;

  DashedLinePainter({
    this.dashHeight = 3,
    this.dashSpacing = 2,
    this.color = Colors.grey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(size.width / 2, y),
          Offset(size.width / 2, y + dashHeight), paint);
      y += dashHeight + dashSpacing;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
