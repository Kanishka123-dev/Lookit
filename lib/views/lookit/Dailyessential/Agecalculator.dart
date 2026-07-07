import 'dart:io';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Loginpage.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';

class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({Key? key}) : super(key: key);

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime? _dob;
  final TextEditingController dobController = TextEditingController();
  int yearsget = 0;
  int monthsget = 0;
  int daysget = 0;
  int totalDaysget = 0;
  int totalMonthsget = 0;
  int totalWeeksget = 0;
  int totalHoursget = 0;
  int totalMinutesget = 0;
  int totalSecondsget = 0;
  String nextBirthday = "";
  Map<String, String> details = {};
  Map<String, String> details2 = {};
  Map<String, String> details3 = {};
  Map<String, String> details4 = {};

  String _ageResult = "";

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _dob = pickedDate;
      });
    }
  }

  void _calculateAge() {
    if (_dob == null) {
      setState(() {
        _ageResult = "Please select your Date of Birth!";
      });
      return;
    }

    DateTime today = DateTime.now();
    int years = today.year - _dob!.year;
    int months = today.month - _dob!.month;
    int days = today.day - _dob!.day;

    if (days < 0) {
      months--;
      days += DateTime(today.year, today.month, 0).day;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    Duration diff = today.difference(_dob!);
    int totalDays = diff.inDays;
    int totalWeeks = (totalDays / 7).floor();
    int totalMonths = (totalDays / 30).floor(); // rough average
    int totalHours = diff.inHours;
    int totalMinutes = diff.inMinutes;
    int totalSeconds = diff.inSeconds;

    // Next birthday
    DateTime nextBday = DateTime(today.year, _dob!.month, _dob!.day);
    if (nextBday.isBefore(today)) {
      nextBday = DateTime(today.year + 1, _dob!.month, _dob!.day);
    }
    Duration untilNextBday = nextBday.difference(today);

//     setState(() {
//       result = "$years Years, $months Months, $days Days";
//       details = {
//         "Months old": "${years * 12 + months}",
//         "Weeks old": "$totalWeeks",
//         "Days old": "$totalDays",
//         "Hours old": "$totalHours",
//         "Minutes old": "$totalMinutes",
//         "Seconds old": "$totalSeconds",
//       };
//
//     });

    setState(() {
      yearsget = years;
      monthsget = months;
      daysget = days;
      totalMonthsget = totalMonths;
      totalDaysget = totalDays;
      totalWeeksget = totalWeeks;
      totalHoursget = totalHours;
      totalMinutesget = totalMinutes;
      totalSecondsget = totalSeconds;

      _ageResult = "You are $years years, $months months, and $days days old.";
      nextBirthday =
          "${untilNextBday.inDays} days left (${DateFormat('EEEE, dd MMMM yyyy').format(nextBday)})";
    });
  }

  String username = "";
  String Mobile = "";
  String referralcode = "";
  int randomIndex = 0;

  @override
  void initState() {
    super.initState();
    randomIndex = Random().nextInt(Constants.profileiamge.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchaccountdetails();
      AdMobHelper.loadInterstitialarticle();
    });
  }

  fetchaccountdetails() async {
    APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
    if (!Constants.isLoggedIn || APIConfig.authToken == "") {
      print("return");

      if (APIConfig.authToken == "") {
        navigatePush(context, LoginLookit());
        return;
      }

      print("isloggedin");
    }

    _loadProfileData();
  }

  _loadProfileData() async {
    await PreferenceManager.getUserInfo();

    setState(() {
      username = Constants.strUserName;

      Mobile = Constants.strMobileNumber;

      referralcode = Constants.strReferralCode;
    });
  }

  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final primaryText = isDark ? Colors.white : Colors.black;
          final secondaryText = isDark ? Colors.white70 : Colors.black54;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return Scaffold(
            backgroundColor: bgColor,
            // appBar: AppBar(
            //     backgroundColor: bgColor,
            //     title: Text(
            //       "Age Calculator",
            //       style: AppStyle.textStyleSemiBold
            //           .copyWith(fontSize: 16, color: AppColor.colorBlack),
            //     ),
            //     leading: IconButton(
            //       onPressed: () {
            //         AdMobHelper.showInterstitialarticlesection();
            //         navigatePop(context);
            //       },
            //       icon: Image.asset(AppImage.lookitnavback,
            //           height: 24, width: 24),
            //     )),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 30,
                    ),
                    CommonAppBar(
                      title: "Age Calculator",
                      onBack: () {
                        navigatePop(context);
                      },
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text(
                      "Select your Date of Birth",
                      style: GoogleFonts.dmSans(
                          color: TextColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: dobController,
                      style: TextStyle(color: TextColor),

                      readOnly: true, // important (prevents keyboard)
                      decoration: InputDecoration(
                          hintText: 'Please enter your date of birth',
                          hintStyle: TextStyle(fontSize: 12, color: TextColor),
                          // suffixIcon: Icon(Icons.calendar_today),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: highlihtColor),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 184, 0, 0),
                              width: 1.5, // full visible border
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 184, 0, 0),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFF9700B8),
                            ),
                          ),
                          contentPadding: EdgeInsets.all(0)),
                      onTap: () async {
                        DateTime? pickedDate =
                            await DatePicker.showSimpleDatePicker(
                          context,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                          initialDate: DateTime(2000),
                          dateFormat: "dd-MM-yyyy",
                          itemTextStyle: const TextStyle(fontSize: 20),
                        );

                        if (pickedDate != null) {
                          _dob = pickedDate;

                          dobController.text =
                              "${pickedDate.day.toString().padLeft(2, '0')}-"
                              "${pickedDate.month.toString().padLeft(2, '0')}-"
                              "${pickedDate.year}";
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    commonButton(
                        context: context,
                        text: "Calculate Age",
                        onTap: () {
                          if (_dob == null) {
                            customAlertPopupcolorful(
                                context,
                                "Alert",
                                "DOB",
                                "Please select the DOB",
                                "OK",
                                (context) => null);
                          } else {
                            _calculateAge();
                          }
                        }),
                    const SizedBox(height: 30),
                    if (_ageResult.isNotEmpty)
                      Screenshot(
                        controller: _screenshotController,
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: double.infinity,
                                  // height: 500,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Color(0xFF820093),
                                      width: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF820093),
                                              Color(0xFFD414F5),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(18),
                                            topRight: Radius.circular(18),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF820093),
                                              Color(0xFFD414F5),
                                            ],
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 20),
                                            Container(
                                              height: 60,
                                              width: 60,
                                              padding: const EdgeInsets.all(3),
                                              decoration: const BoxDecoration(
                                                gradient:
                                                    LinearGradient(colors: [
                                                  Color(0xFFFFE0B2),
                                                  Color(0xFFFFCC80),
                                                  Color(0xFFFFB74D),
                                                ]),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Container(
                                                child: ClipOval(
                                                  child: Image.network(
                                                    Constants.strprofileicon,
                                                    // "https://tnreaders.in/media/mpeoplesmedia/profile.png",
                                                    height: 50,
                                                    width: 50,
                                                    fit: BoxFit.cover,
                                                    loadingBuilder: (context,
                                                        child, progress) {
                                                      if (progress == null)
                                                        return child;
                                                      return Shimmer.fromColors(
                                                        highlightColor:
                                                            Colors.white,
                                                        baseColor: Colors.grey,
                                                        child: Container(
                                                          color: Colors.grey,
                                                          height: 180,
                                                          width:
                                                              double.infinity,
                                                        ),
                                                      );
                                                    },
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Container(
                                                        color: Colors.grey[300],
                                                        child: const Center(
                                                          child: Icon(
                                                              Icons.person,
                                                              size: 40,
                                                              color: Colors
                                                                  .black45),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 20),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.person,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                    Text(
                                                      username,
                                                      style: AppStyle
                                                          .textStyleSemiBold
                                                          .copyWith(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 10,
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.cake,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                    Text(
                                                      _dob == null
                                                          ? "Choose Date"
                                                          : DateFormat(
                                                                  "dd MMM yyyy")
                                                              .format(_dob!),
                                                      style: AppStyle
                                                          .textStyleSemiBold
                                                          .copyWith(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 10,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      appText(
                                        text: "Your Age Right Now",
                                        style: AppStyle.textStyleMedium
                                            .copyWith(
                                                color: Color(0xFF820093),
                                                fontSize: 14),
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: formatbox(
                                              "Years",
                                              yearsget.toString(),
                                              const Color.fromARGB(
                                                  255, 211, 34, 175),
                                              AppColor.colorwhite,
                                              // MediaQuery.of(context).size.width / 3
                                            ),
                                          ),
                                          Expanded(
                                            child: formatbox(
                                              "Months",
                                              monthsget.toString(),
                                              const Color.fromARGB(
                                                  255, 0, 117, 4),
                                              AppColor.colorwhite,
                                            ),
                                          ),
                                          Expanded(
                                            child: formatbox(
                                              "Days",
                                              daysget.toString(),
                                              const Color.fromARGB(
                                                  248, 7, 102, 255),
                                              AppColor.colorwhite,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Months",
                                            totalMonthsget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Weeks",
                                            totalWeeksget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Days",
                                            totalDaysget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Hours",
                                            totalHoursget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Minutes",
                                            totalMinutesget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          formatbox1(
                                            Color(0xFF820093),
                                            "Total Seconds",
                                            totalSecondsget.toString(),
                                            Colors.white,
                                            Colors.white,
                                            AppColor.colorBlack,
                                          ),
                                          const SizedBox(height: 10),
                                        ],
                                      ),
                                      // Suppose DOB is 1990-10-05 (no specific time)
                                      Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.all(10),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.deepPurple
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          children: [
                                            appText(
                                              text: "Next Birthday Countdown",
                                              style: AppStyle.textStyleMedium
                                                  .copyWith(
                                                      color:
                                                          AppColor.colorPrimary,
                                                      fontSize: 14),
                                            ),
                                            NextBirthdayCountdown(
                                              dateOfBirth: DateTime(_dob!.year,
                                                  _dob!.month, _dob!.day),
                                              showTotalSeconds: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          gradient: const LinearGradient(
                                            colors: [Colors.white, Colors.grey],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  top: -15,
                                  left: 13,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(13, (index) {
                                      return Container(
                                        width: 7,
                                        height: 30,
                                        margin:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 4,
                                              offset: const Offset(2, 2),
                                            )
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            // GestureDetector(

                            //   child: Container(
                            //     height: 50,
                            //     width: double.infinity,
                            //     margin: const EdgeInsets.symmetric(
                            //         horizontal: 20, vertical: 20),
                            //     padding:
                            //         const EdgeInsets.symmetric(horizontal: 10),
                            //     decoration: BoxDecoration(
                            //       color: AppColor.colorTFFFocus,
                            //       borderRadius: BorderRadius.circular(12),
                            //     ),
                            //     child: Row(
                            //       mainAxisAlignment: MainAxisAlignment.center,
                            //       children: [
                            //         const Icon(
                            //           Icons.share,
                            //           color: AppColor.colorwhite,
                            //         ),
                            //         Text(
                            //           "பகிரவும்",
                            //           textAlign: TextAlign.center,
                            //           style: const TextStyle(
                            //             fontSize: 20,
                            //             fontWeight: FontWeight.bold,
                            //             color: Colors.white,
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            SizedBox(
                              height: 10,
                            ),
                            commonButton(
                              context: context,
                              text: "பகிரவும்",
                              onTap: () async {
                                // Capture screenshot
                                final image =
                                    await _screenshotController.capture();

                                if (image != null) {
                                  final directory =
                                      await getApplicationDocumentsDirectory();
                                  final imagePath =
                                      await File('${directory.path}/result.png')
                                          .create();
                                  await imagePath.writeAsBytes(image);

                                  // Share with Tamil text + app link
                                  await Share.shareXFiles(
                                    [XFile(imagePath.path)],
                                    text: "📱 உங்கள் வயது கணிப்பு 🕒\n\n"
                                        "👉 மேலும் கணக்கிட MyApp ஐ பதிவிறக்கவும்:\n"
                                        "${Constants.playStoreURL}\n\n",
                                  );
                                }
                              },
                            )
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}

Widget formatbox(String title, String value, Color color, Color textcolor) {
  return Container(
    padding: const EdgeInsets.all(5),
    margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Container(
          // height: 100,
          // width: 100,
          child: Center(
            child: Text(
              value,
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textcolor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: AppStyle.textStyleSemiBold.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: textcolor,
          ),
        ),
      ],
    ),
  );
}

Widget formatbox1(Color cntncolor, String title, String value, Color color,
    Color titilecolor, Color textcolor) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    // margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: cntncolor,
              border: Border.all(color: cntncolor, width: 2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5),
                bottomLeft: Radius.circular(5),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              title,
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: titilecolor,
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            // padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(color: cntncolor, width: 2),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(5),
                bottomRight: Radius.circular(5),
              ),
            ),
            // height: 100,
            // width: 100,
            child: Center(
              child: Text(
                value,
                style: AppStyle.textStyleSemiBold.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textcolor,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Returns seconds until the next occurrence of the birthday (uses dob.month & dob.day).
int secondsUntilNextBirthday(DateTime dob) {
  final now = DateTime.now();
  // Next birthday this year (preserve time if provided on dob)
  DateTime next =
      DateTime(now.year, dob.month, dob.day, dob.hour, dob.minute, dob.second);

  if (!next.isAfter(now)) {
    // Already passed this year -> next year
    next = DateTime(
        now.year + 1, dob.month, dob.day, dob.hour, dob.minute, dob.second);
  }

  return next.difference(now).inSeconds;
}

/// Stream that emits remaining seconds every second.
Stream<int> secondsUntilNextBirthdayStream(DateTime dob) {
  return Stream.periodic(
          const Duration(seconds: 1), (_) => secondsUntilNextBirthday(dob))
      .asBroadcastStream();
}

/// Pretty formatting: D:HH:MM:SS
String formatDurationFromSeconds(int seconds) {
  if (seconds < 0) seconds = 0;
  final days = seconds ~/ (24 * 3600);
  final hours = (seconds % (24 * 3600)) ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  final two = (int v) => v.toString().padLeft(2, '0');
  return '$days Days:${two(hours)} Hours:${two(minutes)} Minutes:${two(secs)} Seconds';
}

/// Example widget that shows streaming countdown
class NextBirthdayCountdown extends StatelessWidget {
  final DateTime dateOfBirth;
  final TextStyle? style;
  final bool showTotalSeconds;

  const NextBirthdayCountdown({
    Key? key,
    required this.dateOfBirth,
    this.style,
    this.showTotalSeconds = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stream = secondsUntilNextBirthdayStream(dateOfBirth);

    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final seconds = snapshot.data ?? secondsUntilNextBirthday(dateOfBirth);
        final formatted = formatDurationFromSeconds(seconds);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatted, // e.g. "12:04:23:05" => 12 days, 04:23:05
              style: AppStyle.textStyleSemiBold.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColor.colorBlack,
              ),
            ),
            if (showTotalSeconds)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  '$seconds seconds',
                  style: AppStyle.textStyleSemiBold.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColor.colorBlack,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

Widget calculatebutton(String title, Color color, Icon icon) {
  return Container(
    height: 50,
    width: double.infinity,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon,
        const SizedBox(width: 8),
        Text(
          title,
          style: AppStyle.textStyleSemiBold
              .copyWith(fontSize: 16, color: AppColor.colorwhite),
        ),
      ],
    ),
  );
}

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// class AgeCalculatorScreen extends StatefulWidget {
//   @override
//   _AgeCalculatorScreenState createState() => _AgeCalculatorScreenState();
// }

// class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
//   DateTime? dob;
//   DateTime today = DateTime.now();
//   String result = "";
//   Map<String, String> details = {};
//   String nextBirthday = "";

//   Future<void> _pickDate(BuildContext context, bool isDob) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: isDob ? DateTime(2000) : DateTime.now(),
//       firstDate: DateTime(1900),
//       lastDate: DateTime(2100),
//     );

//     if (picked != null) {
//       setState(() {
//         if (isDob) {
//           dob = picked;
//         } else {
//           today = picked;
//         }
//       });
//     }
//   }

//   void _calculateAge() {
//     if (dob == null) return;

//     int years = today.year - dob!.year;
//     int months = today.month - dob!.month;
//     int days = today.day - dob!.day;

//     if (days < 0) {
//       months--;
//       days += DateTime(today.year, today.month, 0).day;
//     }
//     if (months < 0) {
//       years--;
//       months += 12;
//     }

//     Duration diff = today.difference(dob!);
//     int totalDays = diff.inDays;
//     int totalWeeks = (totalDays / 7).floor();
//     int totalHours = diff.inHours;
//     int totalMinutes = diff.inMinutes;
//     int totalSeconds = diff.inSeconds;

//     // Next birthday
//     DateTime nextBday = DateTime(today.year, dob!.month, dob!.day);
//     if (nextBday.isBefore(today)) {
//       nextBday = DateTime(today.year + 1, dob!.month, dob!.day);
//     }
//     Duration untilNextBday = nextBday.difference(today);

//     setState(() {
//       result = "$years Years, $months Months, $days Days";
//       details = {
//         "Months old": "${years * 12 + months}",
//         "Weeks old": "$totalWeeks",
//         "Days old": "$totalDays",
//         "Hours old": "$totalHours",
//         "Minutes old": "$totalMinutes",
//         "Seconds old": "$totalSeconds",
//       };
//       nextBirthday =
//           "${untilNextBday.inDays} days left (${DateFormat('EEEE, dd MMMM yyyy').format(nextBday)})";
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Age Calculator"),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             ElevatedButton(
//               onPressed: () => _pickDate(context, true),
//               child: Text(dob == null
//                   ? "Select Date of Birth"
//                   : "DOB: ${DateFormat('dd-MM-yyyy').format(dob!)}"),
//             ),
//             SizedBox(height: 10),
//             ElevatedButton(
//               onPressed: () => _pickDate(context, false),
//               child: Text("Today: ${DateFormat('dd-MM-yyyy').format(today)}"),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _calculateAge,
//               child: Text("Calculate My Age"),
//             ),
//             SizedBox(height: 20),
//             if (result.isNotEmpty) ...[
//               Text("You are:",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               SizedBox(height: 10),
//               Text(result, style: TextStyle(fontSize: 22, color: Colors.blue)),
//               Divider(),
//               ...details.entries.map((e) => Text("${e.key}: ${e.value}")),
//               Divider(),
//               Text("Next Birthday:",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               Text(nextBirthday, style: TextStyle(color: Colors.green)),
//             ]
//           ],
//         ),
//       ),
//     );
//   }
// }
