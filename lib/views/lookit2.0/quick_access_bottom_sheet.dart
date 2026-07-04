import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/views/lookit/Calender/CalenderHome.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Agecalculator.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Bmicalculator.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Fuelprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Goldprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Rtodetails.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Unityconveter.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Vegetableprice.dart';

// class QuickAccessBottomSheet extends StatelessWidget {
//   const QuickAccessBottomSheet._({required this.parentContext});

//   final BuildContext parentContext;

//   // ── Public entry-point ────────────────────────────────────────────────────

//   static void show(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       barrierColor: Colors.black.withOpacity(0.35),
//       isScrollControlled: true,
//       builder: (_) => QuickAccessBottomSheet._(parentContext: context),
//     );
//   }

//   // ── Navigation helper ─────────────────────────────────────────────────────

//   void _navigate(BuildContext sheetContext, Widget screen) {
//     Navigator.pop(sheetContext);
//     Navigator.push(
//       parentContext,
//       MaterialPageRoute(builder: (_) => screen),
//     );
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         // ── Sheet body ───────────────────────────────────────────────
//         ClipRRect(
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
//             child: Container(
//               height: MediaQuery.of(context).size.height * 0.65,
//               padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.18),
//                 borderRadius:
//                     const BorderRadius.vertical(top: Radius.circular(28)),
//                 border: Border.all(color: Colors.white.withOpacity(0.35)),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.15),
//                     blurRadius: 30,
//                     offset: const Offset(0, -8),
//                   ),
//                 ],
//               ),
//               child: SafeArea(
//                 top: false,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // ── Banner ───────────────────────────────────────
//                     _BannerTile(
//                       onTap: () => _navigate(context, const CalenderHome()),
//                     ),
//                     const SizedBox(height: 10),

//                     // ── Row 1 ────────────────────────────────────────
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _QuickTile(
//                             label: 'Vegetable\nPrice',
//                             image: AppImage.vegpricebanner,
//                             onTap: () => _navigate(
//                               context,
//                               VegetablepriceScreen(),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: _QuickTile(
//                             label: 'Fuel\nPrice',
//                             image: AppImage.fuelpricebanner,
//                             onTap: () => _navigate(
//                               context,
//                               FuelPriceScreen(),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),

//                     // ── Row 2 ────────────────────────────────────────
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _QuickTile(
//                             label: 'Gold\nPrice',
//                             image: AppImage.goldpricebanner,
//                             onTap: () => _navigate(
//                               context,
//                               GolpriceScreen(),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: _QuickTile(
//                             label: 'RTO Details',
//                             image: AppImage.rtofinerbanner,
//                             onTap: () => _navigate(
//                               context,
//                               RTOListPage(),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),

//         // // ── Close button ─────────────────────────────────────────────
//         // Positioned(
//         //   top: -10,
//         //   right: 10,
//         //   child: _CloseButton(onTap: () => Navigator.pop(context)),
//         // ),
//       ],
//     );
//   }
// }

// // ── Reusable tile ─────────────────────────────────────────────────────────────

// class _QuickTile extends StatelessWidget {
//   const _QuickTile({
//     required this.label,
//     required this.image,
//     required this.onTap,
//   });

//   final String label;
//   final String image;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: box(context, label, '', image, 70),
//     );
//   }
// }

// Widget box(
//   BuildContext context,
//   String title,
//   String subtitle,
//   String image,
//   double height,
// ) {
//   return ClipRRect(
//     borderRadius: BorderRadius.circular(16),
//     child: BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
//       child: Container(
//         height: height,
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.18),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: Colors.white.withOpacity(0.35),
//             width: 1.2,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 20,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               flex: 6,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 8,
//                   horizontal: 10,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       title,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppColor.colorwhite),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w400,
//                         color: AppColor.colorBlack.withOpacity(0.45),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Padding(
//                 padding: const EdgeInsets.all(6),
//                 child: Image.asset(
//                   image,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// // ---------------------------------------------------------------------------
// // Private sub-widgets
// // ---------------------------------------------------------------------------

// class _CloseButton extends StatelessWidget {
//   const _CloseButton({required this.onTap});

//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: -25,
//       right: 0,
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           height: 38,
//           width: 38,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.9),
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.grey.shade300),
//           ),
//           child: const Icon(Icons.close, size: 20, color: Colors.black),
//         ),
//       ),
//     );
//   }
// }

// class _BannerTile extends StatelessWidget {
//   const _BannerTile({required this.onTap});

//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.6),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: Image.asset(AppImage.mkattibanner),
//         ),
//       ),
//     );
//   }
// }

// class _TileGrid extends StatelessWidget {
//   const _TileGrid({required this.tiles});

//   final List<_TileData> tiles;

//   @override
//   Widget build(BuildContext context) {
//     return GridView.count(
//       crossAxisCount: 2,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisSpacing: 10,
//       mainAxisSpacing: 10,
//       childAspectRatio: 1.6,
//       children: tiles
//           .map((t) => GestureDetector(onTap: t.onTap, child: _Tile(data: t)))
//           .toList(),
//     );
//   }
// }

// class _Tile extends StatelessWidget {
//   const _Tile({required this.data});

//   final _TileData data;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.55),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.5)),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Image.asset(data.image, fit: BoxFit.cover),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8),
//               child: Text(
//                 data.label,
//                 style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87,
//                   height: 1.3,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Data model
// // ---------------------------------------------------------------------------

// class _TileData {
//   const _TileData({
//     required this.label,
//     required this.image,
//     required this.onTap,
//   });

//   final String label;
//   final String image;
//   final VoidCallback onTap;
// }

class QuickAccessBottomSheet extends StatelessWidget {
  QuickAccessBottomSheet._({required this.parentContext});

  final BuildContext parentContext;

  // ── Public entry-point ────────────────────────────────────────────────────

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => QuickAccessBottomSheet._(parentContext: context),
    );
  }

  // ── Navigation helper ─────────────────────────────────────────────────────

  void _navigate(BuildContext sheetContext, Widget screen) {
    Navigator.pop(sheetContext);
    Navigator.push(
      parentContext,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  final List<_TileData> items = [
    _TileData(
        label: "Petrol Price",
        image: "assets/images/lookithome/petrol.png",
        object: "petrol"),
    _TileData(
        label: 'Gold Rate',
        image: "assets/images/lookithome/Gold.png",
        object: "gold"),
    _TileData(
        label: 'RTO Details',
        image: "assets/images/lookithome/rto.png",
        object: "rto"),
    _TileData(
        label: 'College',
        image: "assets/images/lookithome/college.png",
        object: "college"),
    _TileData(
        label: 'Vegetables Price',
        image: "assets/images/lookithome/vegetables.png",
        object: "vegetables"),
    _TileData(
        label: "Age Calculator",
        image: "assets/images/lookithome/age.png",
        object: "age"),
    _TileData(
        label: 'Unit Converter',
        image: "assets/images/lookithome/unitconverter.png",
        object: "unitconverter"),
    _TileData(
        label: "BMI Calculator",
        image: "assets/images/lookithome/bmi.png",
        object: "bmi"),
  ];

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
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: borderColor),
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.black.withOpacity(0.15),
              //     blurRadius: 30,
              //     offset: const Offset(0, -8),
              //   ),
              // ],
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        height: 10,
                        width: 60,
                        decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(AppImage.lookitlogotext,
                            height: 60, width: 80),
                        GestureDetector(
                          onTap: () {
                            navigatePop(context);
                          },
                          child: Container(
                              height: 35,
                              width: 35,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Color(0xFFF6F6F6),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Color(0xFFEAEAEA),
                                ),
                              ),
                              child: Image.asset(
                                  "assets/images/lookithome/Closecircle.png")),
                        )
                      ],
                    ),
                    _buildBannerCard(() {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 700),
                          reverseTransitionDuration:
                              const Duration(milliseconds: 700),
                          pageBuilder: (_, animation, __) =>
                              const CalenderHome(),
                          transitionsBuilder: (_, animation, __, child) {
                            final rotate =
                                Tween<double>(begin: pi / 2, end: 0).animate(
                              CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              ),
                            );
                            return AnimatedBuilder(
                              animation: rotate,
                              child: child,
                              builder: (_, child) => Transform(
                                alignment: Alignment.centerRight,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateY(rotate.value),
                                child: child,
                              ),
                            );
                          },
                        ),
                      );
                    }, borderColor),
                    // const SizedBox(height: 10),
                    // Row(
                    //   children: [
                    //     _StatusEventCard(
                    //       "assets/images/lookithome/status.png",
                    //       "assets/images/lookithome/Status.svg",
                    //       Color(0xFFFFE5CC),
                    //       Color(0xFFF7D7B7),
                    //       Color(0xFFC26914),
                    //       "Status",
                    //       "வாழ்த்துகளை பகிர்ந்து\nமகிழ்ச்சியை பரப்புங்கள்",
                    //       () {},
                    //     ),
                    //     const SizedBox(width: 12),
                    //     _StatusEventCard(
                    //       "assets/images/lookithome/events.png",
                    //       "assets/images/lookithome/Events.svg",
                    //       Color(0xFFE9F9B0),
                    //       Color(0xFFD9ED93),
                    //       Color(0xFF81A110),
                    //       "Events",
                    //       "உங்கள் திறமையை\nவெளிப்படுத்துங்கள்",
                    //       () {},
                    //     ),
                    //   ],
                    // ),
                    const SizedBox(height: 20),
                    GridView.builder(
                      itemCount: items.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return GestureDetector(
                            onTap: () {
                              if (item.object == "petrol") {
                                navigatePush(context, FuelPriceScreen());
                              } else if (item.object == "bmi") {
                                navigatePush(context, BMICalculatorScreen());
                              } else if (item.object == "unitconverter") {
                                navigatePush(context, UnitConverterScreen());
                              } else if (item.object == "age") {
                                navigatePush(context, AgeCalculatorScreen());
                              } else if (item.object == "vegetables") {
                                navigatePush(context, VegetablepriceScreen());
                              } else if (item.object == "college") {
                                null;
                              } else if (item.object == "rto") {
                                navigatePush(context, RTOListPage());
                              } else if (item.object == "gold") {
                                navigatePush(context, GolpriceScreen());
                              }
                            },
                            child: Circle(
                                name: item.label,
                                image: item.image,
                                boxcolor: boxColor,
                                bordercolor: borderColor,
                                textcolor: TextColor));
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}

// Widget box(
//   BuildContext context,
//   String title,
//   String subtitle,
//   String image,
//   double height,
// ) {
//   return ClipRRect(
//     borderRadius: BorderRadius.circular(16),
//     child: BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
//       child: Container(
//         height: height,
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.18),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: Colors.white.withOpacity(0.35),
//             width: 1.2,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 20,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               flex: 6,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 8,
//                   horizontal: 10,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       title,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppColor.colorwhite),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w400,
//                         color: AppColor.colorBlack.withOpacity(0.45),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Padding(
//                 padding: const EdgeInsets.all(6),
//                 child: Image.asset(
//                   image,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

Widget _StatusEventCard(
  String bgImage,
  String svgIcon,
  Color bgcolor,
  Color bordercolor,
  Color svgcolor,
  String title,
  String description,
  VoidCallback? onTap,
) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        padding: EdgeInsets.only(left: 5, top: 5),
        decoration: BoxDecoration(
          color: bgcolor,
          border: Border.all(width: 1, color: bordercolor),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(
                    svgIcon,
                    height: 25,
                    width: 25,
                  ),
                  const SizedBox(height: 5),
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Color(0xFFCA11EA),
                          Color(0xFF720A84),
                        ],
                      ).createShader(bounds);
                    },
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: GoogleFonts.notoSans(
                      color: Colors.black,
                      fontSize: 6,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Image.asset(bgImage),
            )
          ],
        ),
      ),
    ),
  );
}

Widget Circle({
  required String name,
  required String image,
  required Color boxcolor,
  required Color bordercolor,
  required Color textcolor,
}) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        height: 65,
        width: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: boxcolor,
          border: Border.all(
            color: bordercolor,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Image.asset(
            image,
            height: 35,
            width: 35,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          fontSize: 10,
          color: textcolor,
        ),
      ),
    ],
  );
}
// ---------------------------------------------------------------------------
// Private sub-widgets
// ---------------------------------------------------------------------------

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -25,
      right: 0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const Icon(Icons.close, size: 20, color: Colors.black),
        ),
      ),
    );
  }
}

class _BannerTile extends StatelessWidget {
  const _BannerTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 150,
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                  image: AssetImage(AppImage.mkattibanner), fit: BoxFit.fill)),
          // child: ClipRRect(
          //   borderRadius: BorderRadius.circular(10),
          //   child: Image.asset(AppImage.mkattibanner),
          // ),
          // child: ClipRRect(
          //     borderRadius: BorderRadius.circular(12),
          //     child: Stack(children: [
          //       Positioned.fill(
          //         child: Image.asset(
          //           AppImage.mkattibanner,
          //           fit: BoxFit.cover,
          //         ),
          //       ),
          //     ]))),
        ));
  }
}

Widget _buildBannerCard(VoidCallback onTap, Color bordercolor) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 140,
      padding: EdgeInsets.only(left: 10, top: 10),
      width: double.infinity,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient:
              LinearGradient(colors: [Color(0xFFF40752), Color(0xFFF9AB8F)]),
          border: Border.all(width: 1, color: bordercolor)),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(5),
                          ),
                        ),
                        child: Image.asset(AppImage.lookitmklogo)),
                    SizedBox(width: 10),
                    Container(
                        height: 30,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Color(0xFFEF8133),
                        ),
                        child: Center(
                          child: Text(
                            "மக்கள் நாட்காட்டி-யின்",
                            style: GoogleFonts.anekTamil(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        )),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  "இன்றைய நாளை அறிந்திடுங்கள்",
                  style: GoogleFonts.anekTamil(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "தினசரி ராசிபலன், நட்சத்திர பலன் மற்றும் சுப நேரங்கள்.",
                  style: GoogleFonts.notoSans(
                    fontSize: 7,
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  height: 30,
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    color: Color(0xFFF8B344),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "ஆராயுங்கள்",
                        style: GoogleFonts.notoSans(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(width: 5),
                      Container(
                        height: 20,
                        width: 20,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFf7c779),
                            border:
                                Border.all(width: 1, color: Color(0xFFf4ce90))),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          size: 10,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: ClipRRect(
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(15)),
              child: Image.asset(
                height: 120,
                "assets/images/lookithome/kopuram.png",
                fit: BoxFit.cover,
              ),
            ),
          )
        ],
      ),
    ),
  );
}

class _TileData {
  final String label;
  final String object;
  final String image;

  const _TileData({
    required this.label,
    required this.object,
    required this.image,
  });
}
