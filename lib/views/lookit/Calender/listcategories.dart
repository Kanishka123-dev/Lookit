import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/Kuduthal/KuduthalScreenDetails.dart';
import 'package:makkalcalendar/views/Kuduthal/ThirukkuralScreen.dart';
import 'package:makkalcalendar/views/Kuduthal/ThirukuralDetailsScreen.dart';
import 'package:makkalcalendar/views/MonthCalendarScreen.dart';
import 'package:makkalcalendar/views/Screen2025/VirathaDhinam.dart';
import 'package:makkalcalendar/views/SiddhasScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Aboutapp.dart';
import 'package:makkalcalendar/views/lookit/Accounts/settingscreen.dart';
import 'package:makkalcalendar/views/lookit/Calender/Virathamsection.dart';
import 'package:makkalcalendar/views/lookit/Calender/Yearlyspcldays.dart';

class ListCategories extends StatefulWidget {
  String strName;
  String strType;

  ListCategories({super.key, required this.strName, required this.strType});

  @override
  State<ListCategories> createState() => _ListCategoriesState();
}

class _ListCategoriesState extends State<ListCategories> {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  void _loadBannerAd() {
    _bannerAd = AdMobHelper.createBannerAd3(
      onLoaded: () {
        if (!mounted) return;

        setState(() {
          _isBannerAdReady = true;
        });

        debugPrint("Calendar Home Banner Ad Loaded");
      },
      onFailed: (error) {
        debugPrint("Calendar Home Banner Failed: $error");

        if (!mounted) return;

        setState(() {
          _isBannerAdReady = false;
          _bannerAd = null;
        });
      },
    );

    _bannerAd!.load();
  }

  @override
  void initState() {
    _loadBannerAd();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.strName == "Settings" ? "Settings" : "மக்கள் நாட்காட்டி",
          style: GoogleFonts.anekTamil(
            fontSize: 15,
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // formatListHeader(widget.strType),
            //             Expanded(.
            //               child: SingleChildScrollView(
            //                 child: Column(
            //                   children: [
            //                     if (widget.strType == "மாதக்காட்டி") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(
            //                                 Constants.listTab16.length, (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 if (index == 0) {
            //                                   navigatePush(
            //                                       context, MonthCalendarScreen());
            //                                 } else if (index == 1) {
            //                                   navigatePush(
            //                                       context, ViradhamFestivalsScreen());
            //                                 } else if (index == 2) {
            //                                   navigatePush(
            //                                       context,
            //                                       Panjangamscreen(
            //                                           title: '', selectedTabIndex: 2));
            //                                 }
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab16[index],
            //                                   2,
            //                                   screenWidth));
            //                         })),
            //                       ),
            //                     ],
            //                     if (widget.strType == "நாட்காட்டி") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab7.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 if (index == 0) {
            //                                   navigatePush(
            //                                       context,
            //                                       Panjangamscreen(
            //                                           showBottom: false,
            //                                           title: '',
            //                                           selectedTabIndex: 1));
            //                                 } else if (index == 1) {
            //                                   navigatePush(
            //                                     context,
            //                                     Panjangamscreen(
            //                                         title: '', selectedTabIndex: 0),
            //                                   );
            //                                 } else if (index == 2) {
            //                                   navigatePush(
            //                                       context,
            //                                       Panjangamscreen(
            //                                           title: '', selectedTabIndex: 4));
            //                                 }
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab7[index], 2, screenWidth));
            //                         })),
            //                       ),
            //                     ],
            if (widget.strType == "வருட சிறப்பு நாட்கள்") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab1.length, (index) {
                    return InkWell(
                      onTap: () {
                        navigatePush(
                          context,
                          Virathamtable(
                            object: Constants.listTab1[index].object.toString(),
                            name: Constants.listTab1[index].title.toString(),
                          ),
                        );
                      },
                      child: buildGridViewLayout(
                        Constants.listTab1[index],
                        0,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            if (widget.strType == "settings") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab18.length, (index) {
                    return GestureDetector(
                      onTap: () {
                        if (Constants.listTab18[index].object ==
                            "notification") {
                          navigatePush(context, Tutorialscreen());
                        } else if (Constants.listTab18[index].object ==
                            "disableaccount") {
                          Uri strURL = Uri.parse(
                            "https://mpeoples.in/delete-account",
                          );
                          launchURL(strURL);
                        } else if (Constants.listTab18[index].object ==
                            "deleteaccount") {
                          Uri strURL = Uri.parse(
                            "https://mpeoples.in/delete-account",
                          );
                          launchURL(strURL);
                        } else {
                          navigatePush(
                            context,
                            Aboutapp(
                              strName: Constants.listTab18[index].title
                                  .toString(),
                              strType: Constants.listTab18[index].object
                                  .toString(),
                            ),
                          );
                        }
                      },
                      child: buildGridViewLayout(
                        Constants.listTab18[index],
                        0,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            if (widget.strType == "திருக்குறள்") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab5.length, (index) {
                    return InkWell(
                      onTap: () {
                        if (index == 0) {
                          navigatePush(context, ThirukkuralScreen());
                        } else if (index == 1) {
                          navigatePush(context, ThirukuralDetailsScreen());
                        }
                      },
                      child: buildGridViewLayout(
                        Constants.listTab5[index],
                        0,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            if (widget.strType == "சிவ குறிப்புகள்") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab11.length, (index) {
                    return InkWell(
                      onTap: () {
                        navigatePush(
                          context,
                          KuduthalScreenDetails(
                            screenName: Constants.listTab11[index].title
                                .toString(),
                            objectName: Constants.listTab11[index].object
                                .toString(),
                          ),
                        );
                      },
                      child: buildGridViewLayout(
                        Constants.listTab11[index],
                        0,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            if (widget.strType == "ஆன்மீக பெரியோர்கள்") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab12.length, (index) {
                    return InkWell(
                      onTap: () {
                        if (index == 0) {
                          navigatePush(context, SiddhasScreen());
                        } else {
                          navigatePush(
                            context,
                            KuduthalScreenDetails(
                              screenName: Constants.listTab12[index].title
                                  .toString(),
                              objectName: Constants.listTab12[index].object
                                  .toString(),
                            ),
                          );
                        }
                      },
                      child: buildGridViewLayout(
                        Constants.listTab12[index],
                        0,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            if (widget.strType == "இலக்கியங்கள்") ...[
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Wrap(
                  children: List.generate(Constants.listTab6.length, (index) {
                    return InkWell(
                      onTap: () {
                        navigatePush(
                          context,
                          KuduthalScreenDetails(
                            screenName: Constants.listTab6[index].title
                                .toString(),
                            objectName: Constants.listTab6[index].object
                                .toString(),
                          ),
                        );
                      },
                      child: buildGridViewLayout(
                        Constants.listTab6[index],
                        1,
                        screenWidth,
                      ),
                    );
                  }),
                ),
              ),
            ],
            //                     if (widget.strType == "முகூர்த்தம் & திருவிழாக்கள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab4.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 navigatePush(
            //                                     context,
            //                                     FestivalHoliday(
            //                                         object: Constants
            //                                             .listTab4[index].object
            //                                             .toString(),
            //                                         name: Constants.listTab4[index].title
            //                                             .toString()));
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab4[index], 3, screenWidth));
            //                         })),
            //                       ),
            //                     ],
            //                     if (widget.strType == "பண்டிகைகள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab2.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 navigatePush(
            //                                     context,
            //                                     FestivalHoliday(
            //                                         object: Constants
            //                                             .listTab2[index].object
            //                                             .toString(),
            //                                         name: Constants.listTab2[index].title
            //                                             .toString()));
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab2[index], 0, screenWidth));
            //                         })),
            //                       ),
            //                     ],
            //                     if (widget.strType == "விடுமுறைகள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab3.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 navigatePush(
            //                                     context,
            //                                     FestivalHoliday(
            //                                         object: Constants
            //                                             .listTab3[index].object
            //                                             .toString(),
            //                                         name: Constants.listTab3[index].title
            //                                             .toString()));
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab3[index], 1, screenWidth));
            //                         })),
            //                       )
            //                     ],
            //                     if (widget.strType ==
            //                         "பிறந்த நாட்கள் & சிறப்பு நாட்கள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab8.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 navigatePush(
            //                                     context,
            //                                     SpecialDaysScreen(
            //                                         object: Constants
            //                                             .listTab8[index].object
            //                                             .toString(),
            //                                         name: Constants.listTab8[index].title
            //                                             .toString()));
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab8[index], 0, screenWidth));
            //                         })),
            //                       )
            //                     ],
            //                     if (widget.strType == "திருக்குறள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab5.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 if (index == 0) {
            //                                   navigatePush(context, ThirukkuralScreen());
            //                                 } else if (index == 1) {
            //                                   navigatePush(
            //                                       context, ThirukuralDetailsScreen());
            //                                 }
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab5[index], 0, screenWidth));
            //                         })),
            //                       )
            //                     ],
            //                     if (widget.strType == "ஆன்மீக தகவல்") ...[
            //                       // Container(
            //                       //   padding: EdgeInsets.only(top: 10, bottom: 10),
            //                       //   child: Wrap(
            //                       //       children:
            //                       //           List.generate(Constants.listTab15.length, (index) {
            //                       //     return InkWell(
            //                       //         onTap: () {
            //                       //           if (index == 0) {
            //                       //             navigatePush(context, SpiritualTypesScreen());
            //                       //           } else if (index == 1) {
            //                       //             navigatePush(context, ScheduleTypesScreen());
            //                       //           }
            //                       //         },
            //                       //         child: buildGridViewLayout(
            //                       //             Constants.listTab15[index], 8, screenWidth));
            //                       //   })),
            //                       // )
            //                     ],
            //                     if (widget.strType == "ஜோதிட தகவல்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(Constants.listTab9.length,
            //                                 (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 if (index == 0) {
            //                                   navigatePush(context, AstrologyScreen());
            //                                 } else if (index == 1 || index == 2) {
            //                                   navigatePush(
            //                                       context,
            //                                       JothidamDetailScreen(
            //                                           screenName: Constants
            //                                               .listTab9[index].title
            //                                               .toString(),
            //                                           objectName: Constants
            //                                               .listTab9[index].object
            //                                               .toString()));
            //                                 } else if (index == 3 ||
            //                                     index == 4 ||
            //                                     index == 5 ||
            //                                     index == 6 ||
            //                                     index == 7) {
            //                                   navigatePush(
            //                                       context,
            //                                       AstroDetailScreen(
            //                                           screenName: Constants
            //                                               .listTab9[index].title
            //                                               .toString(),
            //                                           objectName: Constants
            //                                               .listTab9[index].object
            //                                               .toString()));
            //                                 } else if (index == 8) {
            //                                   navigatePush(
            //                                       context,
            //                                       MathraDetailScreen(
            //                                           screenName: Constants
            //                                               .listTab9[index].title
            //                                               .toString(),
            //                                           objectName: Constants
            //                                               .listTab9[index].object
            //                                               .toString()));
            //                                 } else if (index == 9) {
            //                                   navigatePush(
            //                                       context,
            //                                       KuduthalScreenDetails(
            //                                           screenName: Constants
            //                                               .listTab9[index].title
            //                                               .toString(),
            //                                           objectName: Constants
            //                                               .listTab9[index].object
            //                                               .toString()));
            //                                 }
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab9[index], 1, screenWidth));
            //                         })),
            //                       )
            //                     ],
            //                     if (widget.strType == "சிறப்பு வழிபாட்டுத் தலங்கள்") ...[
            //                       Container(
            //                         padding: EdgeInsets.only(top: 10, bottom: 10),
            //                         child: Wrap(
            //                             children: List.generate(
            //                                 Constants.listTab10.length, (index) {
            //                           return InkWell(
            //                               onTap: () {
            //                                 if (index == 0) {
            //                                   navigatePush(context, DivyaDesamScreen());
            //                                 } else {
            //                                   navigatePush(
            //                                       context,
            //                                       KuduthalScreenDetails(
            //                                           screenName: Constants
            //                                               .listTab10[index].title
            //                                               .toString(),
            //                                           objectName: Constants
            //                                               .listTab10[index].object
            //                                               .toString()));
            //                                 }
            //                               },
            //                               child: buildGridViewLayout(
            //                                   Constants.listTab10[index],
            //                                   1,
            //                                   screenWidth));
            //                         })),
            //                       )
            //                     ],
            //
            //                   ],
            //                 ),
            //               ),
            //             ),
            SizedBox(height: 15),
            if (_isBannerAdReady && _bannerAd != null)
              Container(
                width: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: AppColor.colorbordercolor,
                      width: 0.5,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
              ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  buildGridViewLayout(Menu subMenu, int index, double screenWidth) {
    return Container(
      width: (screenWidth - 50),
      margin: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColor.colorboxcolor,
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
        // gradient: LinearGradient(
        //   colors: [Constants.listColors[index], Colors.white],
        //   begin: Alignment.topLeft,
        //   end: Alignment.bottomRight,
        // ),
        // boxShadow: const [
        //   BoxShadow(
        //     color: Colors.grey,
        //     offset: Offset(
        //       1.0,
        //       1.0,
        //     ),
        //     blurRadius: 0.5,
        //     spreadRadius: 0.0,
        //   )
        // ]
        // color: Constants.listColors[index].withOpacity(0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          top: 10,
          bottom: 10,
          left: 16,
          right: 16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Image.asset(subMenu.image.toString(), height: 30),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subMenu.title,
                textAlign: TextAlign.start,
                style: GoogleFonts.anekTamil(
                  color: AppColor.colorBlack,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.colorwhite,
                border: Border.all(width: 1, color: AppColor.colorbordercolor),
              ),
              padding: EdgeInsets.all(5),
              child: Icon(Icons.keyboard_arrow_right),
            ),
          ],
        ),
      ),
    );
  }
}
