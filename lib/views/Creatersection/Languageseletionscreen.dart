import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<Offset> _logoAnimation;
  late Animation<Offset> _contentAnimation;
  late Animation<Offset> _buttonAnimation;

  late Animation<double> _fadeAnimation;

  String selectedLanguage = Constants.Applanguage;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _logoAnimation = Tween<Offset>(
      begin: const Offset(0, -0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _contentAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
      ),
    );

    _buttonAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
            body: Container(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(color: bgColor),
              child: Column(
                children: [
                  SizedBox(
                    height: 40,
                  ),
                  _TopBar(
                    onBack: () {
                      navigatePop(context);
                    },
                  ),
                  const SizedBox(height: 35),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                        position: _logoAnimation,
                        child: SizedBox(
                          height: 130,
                          width: 180,
                          child: Stack(
                            alignment: Alignment.center,
                            children: selectedLanguage == "English"
                                ? [
                                    _tamilCard(),
                                    _englishCard(),
                                  ]
                                : [
                                    _englishCard(),
                                    _tamilCard(),
                                  ],
                          ),
                        )
                        //  SizedBox(
                        //   height: 130,
                        //   child: Stack(
                        //     alignment: Alignment.center,
                        //     children: [
                        //       Container(
                        //         width: 95,
                        //         height: 90,
                        //         margin: const EdgeInsets.only(left: 80),
                        //         decoration: BoxDecoration(
                        //           color: Colors.grey.shade200,
                        //           borderRadius: BorderRadius.circular(8),
                        //         ),
                        //         child: Center(
                        //           child: Text(
                        //             "த",
                        //             style: GoogleFonts.anekTamil(
                        //               fontSize: 52,
                        //               color: Colors.grey,
                        //               fontWeight: FontWeight.w600,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       Container(
                        //         width: 95,
                        //         height: 110,
                        //         margin: const EdgeInsets.only(right: 60),
                        //         decoration: BoxDecoration(
                        //           gradient: LinearGradient(
                        //               begin: Alignment.topLeft,
                        //               end: Alignment.bottomLeft,
                        //               colors: [
                        //                 Color(0xFF720A84),
                        //                 Color(0XFFCA11EA)
                        //               ]),
                        //           borderRadius: BorderRadius.circular(8),
                        //         ),
                        //         child: Center(
                        //           child: Text(
                        //             "E",
                        //             style: GoogleFonts.dancingScript(
                        //               fontSize: 52,
                        //               color: Colors.white,
                        //               fontWeight: FontWeight.w700,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "Select Language",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: TextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Choose your preferred language for the app; you can\nadjust it later in the More Menu.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: highlihtColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedContainer(
                    duration: Duration(seconds: 2),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: boxColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor, width: 1)),
                    child: Column(
                      children: [
                        languageTile(
                          bordercolor: borderColor,
                          boxcolor: boxColor,
                          textcolor: TextColor,
                          subtextcolor: highlihtColor,
                          iconText: "A",
                          title: "English",
                          subtitle: "English",
                          value: "English",
                        ),
                        languageTile(
                          bordercolor: borderColor,
                          boxcolor: boxColor,
                          textcolor: TextColor,
                          subtextcolor: highlihtColor,
                          iconText: "த",
                          title: "தமிழ்",
                          subtitle: "Tamil",
                          value: "Tamil",
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // RichText(
                  //   textAlign: TextAlign.center,
                  //   text: TextSpan(
                  //     style: GoogleFonts.poppins(
                  //       fontSize: 11,
                  //       color: Colors.grey,
                  //     ),
                  //     children: const [
                  //       TextSpan(text: "Our "),
                  //       TextSpan(
                  //         text: "Terms of Use",
                  //         style: TextStyle(
                  //           color: Color(0xff6B6FEA),
                  //           fontWeight: FontWeight.w600,
                  //           decoration: TextDecoration.underline,
                  //         ),
                  //       ),
                  //       TextSpan(text: " and "),
                  //       TextSpan(
                  //         text: "Privacy Policy",
                  //         style: TextStyle(
                  //           color: Color(0xff6B6FEA),
                  //           fontWeight: FontWeight.w600,
                  //           decoration: TextDecoration.underline,
                  //         ),
                  //       ),
                  //       TextSpan(text: " allow you to choose\nyour language."),
                  //     ],
                  //   ),
                  // ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () async {
                      debugPrint(selectedLanguage);
                      final box = Hive.box('appBox');
                      await box.put("Applanguage", selectedLanguage);
                      setState(() {
                        Constants.Applanguage = box.get("Applanguage");
                      });
                      print(Constants.Applanguage);
                      navigatePushAndRemoveUntil(context, Mainpage());
                    },
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFF720A84),
                              Color(0xFFCA11EA),
                            ],
                          ),
                          border: Border.all(color: borderColor, width: 1),
                          borderRadius: BorderRadius.circular(10)),
                      child: Center(
                        child: Text(
                          "Submit",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          );
        });
  }

  Widget _SectionLabel(String text) => Text(
        text,
        style: TextStyle(
          color: Colors.white.withOpacity(0.35),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          fontFamily: 'monospace',
        ),
      );

  Future<void> _fakeRefresh() async =>
      await Future.delayed(const Duration(milliseconds: 800));

  // Widget languageTile({
  //   required Color boxcolor,
  //   required Color bordercolor,
  //   required Color textcolor,
  //   required Color subtextcolor,
  //   required String iconText,
  //   required String title,
  //   required String subtitle,
  //   required String value,
  // }) {
  //   final bool isSelected = selectedLanguage == value;

  //   return InkWell(
  //     onTap: () {
  //       setState(() {
  //         selectedLanguage = value;
  //       });
  //     },
  //     child: Container(
  //       margin: const EdgeInsets.symmetric(vertical: 10),
  //       padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
  //       decoration: BoxDecoration(
  //           color: boxcolor,
  //           borderRadius: BorderRadius.circular(15),
  //           border: Border.all(
  //             width: isSelected ? 3 : 1,
  //             color: isSelected ? textcolor : bordercolor,
  //           )),
  //       child: Row(
  //         children: [
  //           Container(
  //             height: 50,
  //             width: 50,
  //             decoration: BoxDecoration(
  //                 shape: BoxShape.circle,
  //                 color: boxcolor,
  //                 border: Border.all(
  //                   width: isSelected ? 3 : 1,
  //                   color: isSelected ? textcolor : bordercolor,
  //                 )),
  //             child: Center(
  //               child: Text(iconText,
  //                   style: subtitle == "English"
  //                       ? GoogleFonts.poppins(
  //                           fontSize: 18,
  //                           fontWeight: FontWeight.w600,
  //                           color: AppColor.appbartitlecolor)
  //                       : GoogleFonts.anekTamil(
  //                           fontSize: 18,
  //                           fontWeight: FontWeight.w600,
  //                           color: AppColor.appbartitlecolor)),
  //             ),
  //           ),
  //           const SizedBox(width: 15),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(title,
  //                     style: GoogleFonts.poppins(
  //                         fontSize: 15,
  //                         fontWeight: FontWeight.w600,
  //                         color: textcolor)),
  //                 Text(subtitle,
  //                     style: GoogleFonts.poppins(
  //                       fontSize: 12,
  //                       color: subtextcolor,
  //                     )),
  //               ],
  //             ),
  //           ),
  //           Container(
  //             width: 18,
  //             height: 18,
  //             decoration: BoxDecoration(
  //               shape: BoxShape.circle,
  //               border: Border.all(
  //                 color: const Color(0xffF2994A),
  //                 width: 1.4,
  //               ),
  //             ),
  //             child: isSelected
  //                 ? Center(
  //                     child: Container(
  //                       width: 9,
  //                       height: 9,
  //                       decoration: const BoxDecoration(
  //                         color: Color(0xffF2994A),
  //                         shape: BoxShape.circle,
  //                       ),
  //                     ),
  //                   )
  //                 : null,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget languageTile({
    required Color boxcolor,
    required Color bordercolor,
    required Color textcolor,
    required Color subtextcolor,
    required String iconText,
    required String title,
    required String subtitle,
    required String value,
  }) {
    final bool isSelected = selectedLanguage == value;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        setState(() {
          selectedLanguage = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color:
              isSelected ? const Color(0xFF720A84).withOpacity(0.06) : boxcolor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            width: isSelected ? 3 : 1,
            color: isSelected ? textcolor : bordercolor,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFF720A84).withOpacity(.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: boxcolor,
                border: Border.all(
                  width: isSelected ? 3 : 1,
                  color: isSelected ? textcolor : bordercolor,
                ),
              ),
              child: Center(
                child: Text(
                  iconText,
                  style: subtitle == "English"
                      ? GoogleFonts.merriweather(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColor.appbartitlecolor,
                        )
                      : GoogleFonts.anekTamil(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColor.appbartitlecolor,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textcolor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: subtextcolor,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xffF2994A),
                  width: 1.4,
                ),
              ),
              child: Center(
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  scale: isSelected ? 1 : 0,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xffF2994A),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _englishCard() {
  return AnimatedPositioned(
    duration: const Duration(milliseconds: 400),
    left: 20,
    top: 10,
    child: Container(
      width: 95,
      height: 110,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF720A84),
            Color(0xFFCA11EA),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          "E",
          style: GoogleFonts.merriweather(
            fontSize: 52,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

Widget _tamilCard() {
  return AnimatedPositioned(
    duration: const Duration(milliseconds: 400),
    left: 60,
    top: 20,
    child: Container(
      width: 95,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          "த",
          style: GoogleFonts.anekTamil(
            fontSize: 52,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeStore.isDark;
    final primaryText = isDark ? Colors.white : Colors.black;
    final secondaryText = isDark ? Colors.white70 : Colors.black54;
    final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
    final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor = isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final bannerborderColor =
        isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
    final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
    final highlihtColor = isDark ? Color(0XFF555555) : const Color(0xFF555555);
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: boxColor,
          border: Border.all(width: 0.7, color: borderColor)),
      // margin: EdgeInsets.symmetric(horizontal: 15),
      // padding: EdgeInsets.all(3),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                    border: Border.all(
                      width: 0.8,
                      color: borderColor,
                    ),
                    color: boxColor,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.chevron_left, color: TextColor, size: 24),
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              "Language settings",
              style: GoogleFonts.dmSans(
                  color: TextColor, fontSize: 17, fontWeight: FontWeight.w700),
            )
          ]),
    );
  }
}
