import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Support.dart';

import '../../Core/res/AppStyle.dart';
import '../Kuduthal/AstroDetailScreen.dart';
import '../Kuduthal/DivyaDesamScreen.dart';
import '../Kuduthal/JothidamDetailScreen.dart';
import '../Kuduthal/KuduthalScreenDetails.dart';
import '../Kuduthal/MathraDetailScreen.dart';
import '../Screen2025/ViradhamFestivalsScreen.dart';
import '../../MyHomePage.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../extra_tab_screens/AstrologyScreen.dart';
import '../../models/MenuList.dart';
import '../Kuduthal/ThirukkuralScreen.dart';
import '../Kuduthal/ThirukuralDetailsScreen.dart';
import '../MonthCalendarScreen.dart';
import '../lookit/Calender/FestivalHoliday.dart';
import '../lookit/Calender/SpecialDaysScreen.dart';
import '../Screen2025/VirathaDhinam.dart';
import '../SiddhasScreen.dart';

class MoreListScreen extends StatefulWidget {
  String strName;
  String strType;

  MoreListScreen({super.key, required this.strName, required this.strType});

  @override
  State<MoreListScreen> createState() => _MoreListScreenState();
}

class _MoreListScreenState extends State<MoreListScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          leading: IconButton(
            icon: Image.asset(
              AppImage.lookitnavback,
              height: 25,
              width: 25,
            ),
            onPressed: () {
              navigatePop(context);
            },
          ),
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        ),
        body: Column(
          children: [
            formatListHeader(widget.strType),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (widget.strType == "மாதக்காட்டி") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab16.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(context, MonthCalendarScreen());
                                } else if (index == 1) {
                                  navigatePush(
                                      context, ViradhamFestivalsScreen());
                                } else if (index == 2) {
                                  navigatePush(
                                      context,
                                      Panjangamscreen(
                                          title: '', selectedTabIndex: 2));
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab16[index], 2, screenWidth));
                        })),
                      ),
                    ],
                    if (widget.strType == "நாட்காட்டி") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab7.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(
                                      context,
                                      Panjangamscreen(
                                          showBottom: false,
                                          title: '',
                                          selectedTabIndex: 1));
                                } else if (index == 1) {
                                  navigatePush(
                                    context,
                                    Panjangamscreen(
                                        title: '', selectedTabIndex: 0),
                                  );
                                } else if (index == 2) {
                                  navigatePush(
                                      context,
                                      Panjangamscreen(
                                          title: '', selectedTabIndex: 4));
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab7[index], 2, screenWidth));
                        })),
                      ),
                    ],
                    if (widget.strType == "வருட சிறப்பு நாட்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab1.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    VirathaDhinam(
                                        object: Constants.listTab1[index].object
                                            .toString(),
                                        name: Constants.listTab1[index].title
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab1[index], 0, screenWidth));
                        })),
                      ),
                    ],
                    if (widget.strType == "முகூர்த்தம் & திருவிழாக்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab4.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    FestivalHoliday(
                                        object: Constants.listTab4[index].object
                                            .toString(),
                                        name: Constants.listTab4[index].title
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab4[index], 3, screenWidth));
                        })),
                      ),
                    ],
                    if (widget.strType == "பண்டிகைகள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab2.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    FestivalHoliday(
                                        object: Constants.listTab2[index].object
                                            .toString(),
                                        name: Constants.listTab2[index].title
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab2[index], 0, screenWidth));
                        })),
                      ),
                    ],
                    if (widget.strType == "விடுமுறைகள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab3.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    FestivalHoliday(
                                        object: Constants.listTab3[index].object
                                            .toString(),
                                        name: Constants.listTab3[index].title
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab3[index], 1, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType ==
                        "பிறந்த நாட்கள் & சிறப்பு நாட்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab8.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    SpecialDaysScreen(
                                        object: Constants.listTab8[index].object
                                            .toString(),
                                        name: Constants.listTab8[index].title
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab8[index], 0, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "திருக்குறள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab5.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(context, ThirukkuralScreen());
                                } else if (index == 1) {
                                  navigatePush(
                                      context, ThirukuralDetailsScreen());
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab5[index], 0, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "ஆன்மீக தகவல்") ...[
                      // Container(
                      //   padding: EdgeInsets.only(top: 10, bottom: 10),
                      //   child: Wrap(
                      //       children:
                      //           List.generate(Constants.listTab15.length, (index) {
                      //     return InkWell(
                      //         onTap: () {
                      //           if (index == 0) {
                      //             navigatePush(context, SpiritualTypesScreen());
                      //           } else if (index == 1) {
                      //             navigatePush(context, ScheduleTypesScreen());
                      //           }
                      //         },
                      //         child: buildGridViewLayout(
                      //             Constants.listTab15[index], 8, screenWidth));
                      //   })),
                      // )
                    ],
                    if (widget.strType == "ஜோதிட தகவல்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab9.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(context, AstrologyScreen());
                                } else if (index == 1 || index == 2) {
                                  navigatePush(
                                      context,
                                      JothidamDetailScreen(
                                          screenName: Constants
                                              .listTab9[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab9[index].object
                                              .toString()));
                                } else if (index == 3 ||
                                    index == 4 ||
                                    index == 5 ||
                                    index == 6 ||
                                    index == 7) {
                                  navigatePush(
                                      context,
                                      AstroDetailScreen(
                                          screenName: Constants
                                              .listTab9[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab9[index].object
                                              .toString()));
                                } else if (index == 8) {
                                  navigatePush(
                                      context,
                                      MathraDetailScreen(
                                          screenName: Constants
                                              .listTab9[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab9[index].object
                                              .toString()));
                                } else if (index == 9) {
                                  navigatePush(
                                      context,
                                      KuduthalScreenDetails(
                                          screenName: Constants
                                              .listTab9[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab9[index].object
                                              .toString()));
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab9[index], 1, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "சிறப்பு வழிபாட்டுத் தலங்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab10.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(context, DivyaDesamScreen());
                                } else {
                                  navigatePush(
                                      context,
                                      KuduthalScreenDetails(
                                          screenName: Constants
                                              .listTab10[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab10[index].object
                                              .toString()));
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab10[index], 1, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "சிவ குறிப்புகள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab11.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    KuduthalScreenDetails(
                                        screenName: Constants
                                            .listTab11[index].title
                                            .toString(),
                                        objectName: Constants
                                            .listTab11[index].object
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab11[index], 0, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "ஆன்மீக பெரியோர்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab12.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                if (index == 0) {
                                  navigatePush(context, SiddhasScreen());
                                } else {
                                  navigatePush(
                                      context,
                                      KuduthalScreenDetails(
                                          screenName: Constants
                                              .listTab12[index].title
                                              .toString(),
                                          objectName: Constants
                                              .listTab12[index].object
                                              .toString()));
                                }
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab12[index], 0, screenWidth));
                        })),
                      )
                    ],
                    if (widget.strType == "இலக்கியங்கள்") ...[
                      Container(
                        padding: EdgeInsets.only(top: 10, bottom: 10),
                        child: Wrap(
                            children: List.generate(Constants.listTab6.length,
                                (index) {
                          return InkWell(
                              onTap: () {
                                navigatePush(
                                    context,
                                    KuduthalScreenDetails(
                                        screenName: Constants
                                            .listTab6[index].title
                                            .toString(),
                                        objectName: Constants
                                            .listTab6[index].object
                                            .toString()));
                              },
                              child: buildGridViewLayout(
                                  Constants.listTab6[index], 1, screenWidth));
                        })),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ));
  }

  buildGridViewLayout(Menu subMenu, int index, double screenWidth) {
    return Container(
        width: (screenWidth - 50),
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: Constants.listColor2[index],
            border: Border.all(
                width: 1, color: AppColor.colorsecondPrimary.withOpacity(0.2))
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
            padding:
                const EdgeInsets.only(top: 10, bottom: 10, left: 16, right: 16),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                      radius: 20,
                      backgroundColor: Constants.listColors[index],
                      child: Image.asset(subMenu.image.toString(), height: 40)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(subMenu.title,
                        textAlign: TextAlign.start,
                        style:
                            AppStyle.textStyleSemiBold.copyWith(fontSize: 14)),
                  ),
                  Icon(Icons.keyboard_arrow_right)
                ])));
  }
}
