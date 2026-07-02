import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:characters/characters.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "image": "assets/images/onboard/newonboard1.webp",
      "title": "Stay Updated Every Minute",
      "tamiltitle": "ஒவ்வொரு நிமிடமும் புதிய தகவல்கள்",
      "subtitle":
          "Read Tamil news, local stories, and trending updates instantly.",
      "tamilsubtitle":
          "தமிழ் செய்திகள், உள்ளூர் கதைகள் மற்றும் டிரெண்டிங் அப்டேட்களை உடனுக்குடன் படிக்கலாம்.",
      "color": "0xFFFFC788"
    },
    {
      "image": "assets/images/onboard/newonboard2.webp",
      "title": "Stories Beyond Headlines",
      "tamiltitle": "தலைப்புகளைத் தாண்டிய கதைகள்",
      "subtitle": "Explore deep articles, opinions, and local insights.",
      "tamilsubtitle":
          "ஆழமான கட்டுரைகள், கருத்துக்கள் மற்றும் உள்ளூர் தகவல்களை அறியுங்கள்.",
      "color": "0xFFA0DBFF",
    },
    {
      "image": "assets/images/onboard/newonboard3.webp",
      "title": "Your Voice Matters",
      "tamiltitle": "உங்கள் குரலும் முக்கியம்",
      "subtitle": "Share your thoughts and connect with the community.",
      "tamilsubtitle":
          "உங்கள் கருத்துகளை பகிர்ந்து சமூகத்துடன் இணைந்திருங்கள்.",
      "color": "0xFFED55FC"
    },
  ];

  Future<void> nextPage() async {
    setState(() {
      if (currentIndex < onboardingData.length - 1) {
        currentIndex++;
      } else {
        currentIndex = 0; // or navigate to login/home
      }
    });
  }

  Future<void> prevpage() async {
    setState(() {
      if (currentIndex < onboardingData.length - 1) {
        currentIndex--;
      } else {
        currentIndex = 0; // or navigate to login/home
      }
    });
  }

  Future<void> lastPage() async {
    setState(() {
      currentIndex = 2; // or navigate to login/home
    });
  }

  Future<void> _fakeRefresh() async =>
      await Future.delayed(const Duration(milliseconds: 800));

  Future<void> _subscribeTopics() async {
    await FirebaseMessaging.instance.subscribeToTopic('MakkalCalendar');
    await FirebaseMessaging.instance.subscribeToTopic('MPeoplesNEWS');
  }

  bool isloading = false;

  naviagtefunction() async {
    setState(() {
      isloading = true;
    });

    await _subscribeTopics();
    await AppSettingsHiveService.setOnboardingCompleted(true);
    setState(() {
      isloading = false;
    });
    navigatePush(context, Lookitnewslogin());
  }

  @override
  Widget build(BuildContext context) {
    final item = onboardingData[currentIndex];
    bool isToggle = Constants.Applanguage == "English" ? false : true;

    return Scaffold(
      backgroundColor: Color(0xFF130C2F),
      body: Stack(
        children: [
          /// Animated background image
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            transitionBuilder: (child, animation) {
              final offsetAnimation = Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(animation);

              return SlideTransition(
                position: offsetAnimation,
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey(item["image"]),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(item["image"]!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          /// Dark overlay
          Container(
            color: Colors.black.withOpacity(0.25),
          ),

          Positioned(
            top: 50,
            left: 5,
            right: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                mainAxisAlignment: currentIndex != 0
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  if (currentIndex != 0)
                    backButton(onTap: () {
                      prevpage();
                    }),
                  GlassToggleButton(
                    value: isToggle,
                    onChanged: (value) {
                      setState(() {
                        isToggle = value;
                      });
                    },
                    isdark: true,
                  )
                ],
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.50,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 35),
              decoration: const BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.vertical(
                    // top: Radius.circular(32),
                    ),
              ),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      /// MAIN CARD
                      ClipPath(
                        clipper: NotchClipper(),
                        child: Container(
                            height: 200,
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 26),
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF130C2F),
                                  Color.fromARGB(175, 19, 12, 47),
                                  Color.fromARGB(82, 19, 12, 47),
                                  Color.fromARGB(0, 19, 12, 47),
                                ],
                                stops: [0.0, 0.40, 0.60, 1.0],
                              ),
                            ),
                            child: ValueListenableBuilder(
                              valueListenable: Hive.box('appBox')
                                  .listenable(keys: ['Applanguage']),
                              builder: (context, box, child) {
                                final language = box.get(
                                  "Applanguage",
                                  defaultValue: "English",
                                );

                                final bool isEnglish = language == "English";

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // SizedBox(
                                    //   height: 30,
                                    // ),
                                    Text(
                                      isEnglish
                                          ? item["title"]!
                                          : item["tamiltitle"]!,
                                      textAlign: TextAlign.center,
                                      style: isEnglish
                                          ? GoogleFonts.poppins(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            )
                                          : GoogleFonts.anekTamil(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Text(
                                      isEnglish
                                          ? item["subtitle"]!
                                          : item["tamilsubtitle"]!,
                                      textAlign: TextAlign.center,
                                      style: isEnglish
                                          ? GoogleFonts.poppins(
                                              fontSize: 11,
                                              color:
                                                  Colors.white.withOpacity(0.8),
                                              height: 1.5,
                                            )
                                          : GoogleFonts.anekTamil(
                                              fontSize: 11,
                                              color:
                                                  Colors.white.withOpacity(0.8),
                                              height: 1.5,
                                            ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    // AnimatedLetters(
                                    //   key: ValueKey(
                                    //       "${language}_${item["title"]}"),
                                    //   text: isEnglish
                                    //       ? item["title"]!
                                    //       : item["tamiltitle"]!,
                                    //   style: isEnglish
                                    //       ? GoogleFonts.poppins(
                                    //           fontSize: 18,
                                    //           fontWeight: FontWeight.w600,
                                    //           color: Colors.white,
                                    //         )
                                    //       : GoogleFonts.anekTamil(
                                    //           fontSize: 18,
                                    //           fontWeight: FontWeight.w600,
                                    //           color: Colors.white,
                                    //         ),
                                    // ),
                                    // const SizedBox(height: 16),
                                    // AnimatedLetters(
                                    //   key: ValueKey(
                                    //       "${language}_${item["subtitle"]}"),
                                    //   text: isEnglish
                                    //       ? item["subtitle"]!
                                    //       : item["tamilsubtitle"]!,
                                    //   delay: const Duration(milliseconds: 18),
                                    //   style: isEnglish
                                    //       ? GoogleFonts.poppins(
                                    //           fontSize: 11,
                                    //           color:
                                    //               Colors.white.withOpacity(0.8),
                                    //           height: 1.2,
                                    //         )
                                    //       : GoogleFonts.anekTamil(
                                    //           fontSize: 11,
                                    //           color:
                                    //               Colors.white.withOpacity(0.8),
                                    //           height: 1.2,
                                    //         ),
                                    // ),
                                  ],
                                );
                              },
                            )
                            // Column(
                            //   mainAxisSize: MainAxisSize.min,
                            //   children: [
                            //     const SizedBox(height: 30),

                            //     ValueListenableBuilder(
                            //       bui
                            //       child: AnimatedLetters(
                            //         text: Constants.Applanguage == "English"
                            //             ? item["title"]!
                            //             : item["tamiltitle"]!,
                            //         style: GoogleFonts.poppins(
                            //           fontSize: 18,
                            //           fontWeight: FontWeight.w600,
                            //           color: Colors.white,
                            //         ),
                            //       ),
                            //     ),

                            //     const SizedBox(height: 16),

                            //     /// SUBTITLE
                            //     AnimatedLetters(
                            //       text: Constants.Applanguage == "English"
                            //           ? item["subtitle"]!
                            //           : item["tamilsubtitle"]!,
                            //       delay: const Duration(milliseconds: 18),
                            //       style: GoogleFonts.poppins(
                            //         fontSize: 13,
                            //         color: Colors.white.withOpacity(0.8),
                            //         height: 1.6,
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            ),
                      ),
                      Positioned(
                        top: 5,
                        left: 5,
                        right: 5,
                        // alignment: Alignment.topCenter,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            onboardingData.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: currentIndex == index ? 25 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: currentIndex == index
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),

                      /// SWIPE BUTTON BELOW CARD
                      Positioned(
                        bottom: 0,
                        left: 5,
                        right: 5,
                        child: currentIndex == 2
                            ? GestureDetector(
                                onTap: () =>
                                    isloading ? null : naviagtefunction(),
                                child: Container(
                                  height: 45,
                                  width: double.maxFinite,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          width: 1,
                                          color: AppColor.colorbordercolor
                                              .withOpacity(0.5)),
                                      gradient: LinearGradient(
                                          colors: [
                                            Color(0xFF720A84),
                                            Color.fromARGB(255, 169, 14, 197)
                                          ],
                                          stops: [
                                            0.70,
                                            1.0
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight)),
                                  child: Center(
                                    child: isloading
                                        ? CircularProgressIndicator(
                                            strokeWidth: 0.5,
                                            color: Colors.white,
                                          )
                                        : Text(
                                            "Submit",
                                            style: GoogleFonts.poppins(
                                                fontSize: 16,
                                                color: AppColor.colorwhite,
                                                fontWeight: FontWeight.w600),
                                          ),
                                  ),
                                ),
                              )
                            : SwipeRefreshButton(
                                height: 45,
                                thumbSize: 43,
                                label: "Swipe to Next",
                                gradientColors: const [
                                  Color(0xFF720A84),
                                  Color(0XFFCA11EA)
                                ],
                                fillColors: const [
                                  Color(0xFF720A84),
                                  Color(0XFFCA11EA)
                                ],
                                successColor: const Color(0xFF00dcaa),
                                onRefresh: nextPage,
                              ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  if (currentIndex != 2)
                    Container(
                      child: Center(
                          child: GestureDetector(
                        onTap: () {
                          lastPage();
                        },
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                              decoration: TextDecoration.underline,
                              decorationThickness: 2,
                              decorationColor: Colors.white,
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w500),
                        ),
                      )),
                    )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double notchWidth = 80;
    const double notchDepth = 20;
    const double radius = 22;

    final double cx = size.width / 2;
    final double left = cx - notchWidth / 2;
    final double right = cx + notchWidth / 2;

    final path = Path();

    path.moveTo(0, 0);

    // left straight
    path.lineTo(left - 10, 0);

    // smooth down left curve
    path.cubicTo(
      left + 10,
      0,
      left - 10,
      notchDepth,
      left + 30,
      notchDepth,
    );

    // curved bottom
    path.quadraticBezierTo(
      cx,
      notchDepth,
      right - 30,
      notchDepth,
    );

    // smooth up right curve
    path.cubicTo(
      right + 10,
      notchDepth,
      right - 10,
      0,
      right + 10,
      0,
    );

    // remaining
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class AnimatedLetters extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Duration delay;

  const AnimatedLetters({
    super.key,
    required this.text,
    this.style,
    this.delay = const Duration(milliseconds: 45),
  });

  @override
  Widget build(BuildContext context) {
    final letters = text.characters.toList();
    // final letters = text.split("").toList();

    return Wrap(
      alignment: WrapAlignment.center,
      children: List.generate(letters.length, (index) {
        return FutureBuilder(
          future: Future.delayed(delay * index),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox.shrink();
            }

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Text(
                letters[index],
                style: style,
              ),
            );
          },
        );
      }),
    );
  }
}
