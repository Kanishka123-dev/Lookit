import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../Core/res/AppStyle.dart';
import '../../core/utils/Constants.dart';
import '../../extra_tab_screens/ChandrastamamScreen.dart';
import '../Assets/AssetsApprovedListScreen.dart';
import '../InfoNotificationListScreen.dart';
import '../Kuduthal/audio/AudioTypesScreen.dart';
import '../Kuduthal/gallery/GalleryTypesScreen.dart';
import '../Kuduthal/video/VideoTypesScreen.dart';
import '../lookit/Calender/FestivalHoliday.dart';
import '../iyyapanspl/IyyapanMainScreen.dart';
import 'AnmekaThakavalScreen.dart';
import 'MoreListScreen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: AppColor.colorGrayLightHigh1,
        body: DefaultTabController(
            length: 4, // Number of tabs
            child: Column(
              children: [
                TabBar(
                  labelPadding: EdgeInsets.all(0),
                  labelColor: AppColor.colorPrimary,
                  unselectedLabelColor: AppColor.colorGray,
                  indicatorColor: AppColor.colorPrimary,
                  tabs: [
                    Tab(text: 'தினங்கள்'),
                    Tab(text: 'ஜோதிடம்'),
                    Tab(text: 'கூடுதல்'),
                    Tab(text: 'கோப்புகள்'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      formatDhinaingalMenu(),
                      formatJothidamMenu(),
                      formatKuduthalMenu(),
                      formatAssetMenu(),
                    ],
                  ),
                ),
              ],
            )));
  }

  buildGridViewLayout(menus subMenu) {
    int minusValue = subMenu.len == 1 ? 50 : 60;
    return Container(
        height: 75,
        width: (MediaQuery.of(context).size.width - minusValue) / subMenu.len,
        margin: EdgeInsets.only(top: 10, left: 5, bottom: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Constants.listColors[subMenu.color],
                Constants.listColors[subMenu.color],
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                offset: Offset(
                  1.0,
                  1.0,
                ),
                blurRadius: 0.5,
                spreadRadius: 0.0,
              )
            ]),
        child: Stack(
          children: [
            if (subMenu.len == 1) ...[
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                    padding: const EdgeInsets.only(
                        top: 10, bottom: 10, left: 16, right: 16),
                    child: Center(
                      child: Text(subMenu.name,
                          textAlign: TextAlign.center,
                          style:
                              AppStyle.txtFieldHeader.copyWith(fontSize: 15)),
                    )),
              ),
            ],
            if (subMenu.len != 1) ...[
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                    padding: const EdgeInsets.only(
                        top: 10, bottom: 10, left: 16, right: 16),
                    child: Center(
                      child: Text(subMenu.name,
                          textAlign: TextAlign.center,
                          style:
                              AppStyle.txtFieldHeader.copyWith(fontSize: 14)),
                    )),
              ),
            ],
            Positioned(
              right: 0,
              top: 0,
              child: Stack(
                children: [
                  SvgPicture.asset("assets/images/more/polygon.svg",
                      height: subMenu.len == 1 ? 60 : 50,
                      width: subMenu.len == 1 ? 60 : 50),
                  Container(
                      margin: EdgeInsets.only(left: 15, top: 10),
                      child: Row(
                        children: [
                          Image.asset(
                            subMenu.icon,
                            height: subMenu.len == 1 ? 30 : 25,
                            width: subMenu.len == 1 ? 30 : 25,
                          ),
                          SizedBox(width: 5),
                        ],
                      ))
                ],
              ),
            )
          ],
        ));
  }

  buildGridViewLayout1(menus subMenu) {
    List listStartColors = [
      const Color(0xFFE0FF87),
      const Color(0xFF89F7FE),
      const Color(0xFFA18CD1),
      const Color(0xFFFF5959),
      const Color(0xFF85FFBD),
      const Color(0xFFECAF1B),
    ];
    List listEndColors = [
      const Color(0xFF8FB85B),
      const Color(0xFF66A6FF),
      const Color(0xFFFBC2EB),
      const Color(0xFFFFD175),
      const Color(0xFFFFFB7D),
      const Color(0xFFF7D88D),
    ];

    List listInnerColors = [
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
      const Color(0x80FFFFFF),
    ];
    return Container(
        width: (MediaQuery.of(context).size.width - 70) / subMenu.len,
        margin: EdgeInsets.only(top: 10, left: 5, right: 5, bottom: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [
                listStartColors[subMenu.color],
                listEndColors[subMenu.color]
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                offset: Offset(
                  1.0,
                  1.0,
                ),
                blurRadius: 0.5,
                spreadRadius: 0.0,
              )
            ]),
        child: Row(
          spacing: 10,
          children: [
            Container(
              margin: EdgeInsets.all(5),
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: listInnerColors[subMenu.color]),
              child: Container(
                  padding: EdgeInsets.all(10),
                  child: Image.asset(subMenu.icon)),
            ),
            Text(subMenu.name,
                textAlign: TextAlign.center,
                style: AppStyle.txtFieldHeader.copyWith(fontSize: 14)),
          ],
        ));
  }

  formatDhinaingalMenu() {
    List<menus> listMenu = [
      menus(
          id: "0",
          icon: "assets/images/more/img_menu1.webp",
          name: "மாதக்காட்டி",
          color: 1,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu2.webp",
          name: "நாட்காட்டி",
          color: 2,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu3.webp",
          name: "முகூர்த்தம்",
          color: 5,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu4.webp",
          name: "வருட சிறப்பு நாட்கள்",
          color: 4,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu5.webp",
          name: "சந்திராஷ்டமம்",
          color: 3,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu6.webp",
          name: "திருவிழாக்கள்",
          color: 6,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu7.webp",
          name: "பண்டிகைகள்",
          color: 7,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu8.webp",
          name: "விடுமுறைகள்",
          color: 8,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu9.webp",
          name: "பிறந்த நாட்கள் & சிறப்பு நாட்கள்",
          color: 9,
          len: 1),
    ];

    return Container(
        height: double.minPositive,
        margin: const EdgeInsets.all(10),
        color: AppColor.colorGrayLightHigh,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                children: List.generate(listMenu.length, (index) {
                  return InkWell(
                      onTap: () {
                        if (listMenu[index].name == "மாதக்காட்டி") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'மாதக்காட்டி',
                                  strType: 'மாதக்காட்டி'));
                        } else if (listMenu[index].name == "நாட்காட்டி") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'நாட்காட்டி',
                                  strType: 'நாட்காட்டி'));
                        } else if (listMenu[index].name == "சந்திராஷ்டமம்") {
                          navigatePush(context, ChandrastamamScreen());
                        } else if (listMenu[index].name ==
                            "வருட சிறப்பு நாட்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'வருட சிறப்பு நாட்கள்',
                                  strType: 'வருட சிறப்பு நாட்கள்'));
                        } else if (listMenu[index].name == "முகூர்த்தம்") {
                          navigatePush(
                              context,
                              FestivalHoliday(
                                  object:
                                      Constants.listTab4[0].object.toString(),
                                  name: Constants.listTab4[0].title));
                        } else if (listMenu[index].name == "திருவிழாக்கள்") {
                          navigatePush(
                              context,
                              FestivalHoliday(
                                  object:
                                      Constants.listTab4[1].object.toString(),
                                  name: Constants.listTab4[1].title));
                        } else if (listMenu[index].name == "பண்டிகைகள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'பண்டிகைகள்',
                                  strType: 'பண்டிகைகள்'));
                        } else if (listMenu[index].name == "விடுமுறைகள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'விடுமுறைகள்',
                                  strType: 'விடுமுறைகள்'));
                        } else if (listMenu[index].name ==
                            "பிறந்த நாட்கள் & சிறப்பு நாட்கள்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'பிறந்த நாட்கள் & சிறப்பு நாட்கள்',
                                  strType: 'பிறந்த நாட்கள் & சிறப்பு நாட்கள்'));
                        }
                      },
                      child: buildGridViewLayout(listMenu[index]));
                }),
              ),
            ),
          )
        ]));
  }

  formatKuduthalMenu() {
    List<menus> listMenu = [
      menus(
          id: "0",
          icon: "assets/images/more/img_menu14.webp",
          name: "அறிந்து கொள்வோம்",
          color: 2,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu12.webp",
          name: "ஜோதிட தகவல்",
          color: 3,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu13.png",
          name: "வழிபாட்டுத் தலங்கள்",
          color: 4,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu10.webp",
          name: "திருக்குறள்",
          color: 1,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu11.webp",
          name: "இலக்கியங்கள்",
          color: 7,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu15.webp",
          name: "சிவ குறிப்புகள்",
          color: 5,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu16.webp",
          name: "ஆன்மீக பெரியோர்கள்",
          color: 6,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/iyyapan.png",
          name: "ஐயப்ப வழிபாடு",
          color: 10,
          len: 1),
    ];

    return Container(
        height: double.minPositive,
        margin: const EdgeInsets.all(10),
        color: AppColor.colorGrayLightHigh,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Wrap(
                    children: List.generate(listMenu.length, (index) {
                      return InkWell(
                          onTap: () {
                            if (listMenu[index].name == "திருக்குறள்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'திருக்குறள்',
                                      strType: 'திருக்குறள்'));
                            } else if (listMenu[index].name ==
                                "அறிந்து கொள்வோம்") {
                              navigatePush(context, AnmekaThakavalScreen());
                            } else if (listMenu[index].name == "ஜோதிட தகவல்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'ஜோதிட தகவல்',
                                      strType: 'ஜோதிட தகவல்'));
                            } else if (listMenu[index].name ==
                                "வழிபாட்டுத் தலங்கள்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'சிறப்பு வழிபாட்டுத் தலங்கள்',
                                      strType: 'சிறப்பு வழிபாட்டுத் தலங்கள்'));
                            } else if (listMenu[index].name ==
                                "சிவ குறிப்புகள்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'சிவ குறிப்புகள்',
                                      strType: 'சிவ குறிப்புகள்'));
                            } else if (listMenu[index].name ==
                                "ஆன்மீக பெரியோர்கள்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'ஆன்மீக பெரியோர்கள்',
                                      strType: 'ஆன்மீக பெரியோர்கள்'));
                            } else if (listMenu[index].name == "இலக்கியங்கள்") {
                              navigatePush(
                                  context,
                                  MoreListScreen(
                                      strName: 'இலக்கியங்கள்',
                                      strType: 'இலக்கியங்கள்'));
                            } else if (listMenu[index].name ==
                                "ஐயப்ப வழிபாடு") {
                              navigatePush(context, IyyapanMainScreen());
                            }
                          },
                          child: buildGridViewLayout(listMenu[index]));
                    }),
                  ),
                ],
              ),
            ),
          ),
        ]));
  }

  formatAssetMenu() {
    List<menus> listMenu1 = [
      menus(
          id: "0",
          icon: "assets/images/more/img_kopu_1.webp",
          name: "புகைப்படம்",
          color: 0,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_kopu_2.webp",
          name: "ஆடியோ",
          color: 1,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_kopu_3.webp",
          name: "வீடியோ",
          color: 2,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_kopu_6.webp",
          name: "விசேஷ தகவல்கள்",
          color: 3,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_menu6.webp",
          name: "கோவில்கள்",
          color: 4,
          len: 1),
      menus(
          id: "0",
          icon: "assets/images/more/img_kopu_5.webp",
          name: "Whatsapp தொகுப்பு",
          color: 5,
          len: 1),
    ];

    return Container(
        height: double.minPositive,
        margin: const EdgeInsets.all(10),
        color: AppColor.colorGrayLightHigh,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Wrap(
                    children: List.generate(listMenu1.length, (index) {
                      return InkWell(
                          onTap: () {
                            if (listMenu1[index].name == "புகைப்படம்") {
                              navigatePush(context, GalleryTypesScreen());
                            } else if (listMenu1[index].name == "ஆடியோ") {
                              navigatePush(context, AudioTypesScreen());
                            } else if (listMenu1[index].name == "வீடியோ") {
                              navigatePush(context, VideoTypesScreen());
                            } else if (listMenu1[index].name ==
                                "விசேஷ தகவல்கள்") {
                              navigatePush(
                                  context,
                                  AssetsApprovedListScreen(
                                    category: 'specialfestive',
                                  ));
                            } else if (listMenu1[index].name == "கோவில்கள்") {
                              navigatePush(
                                  context,
                                  AssetsApprovedListScreen(
                                    category: 'specialtemples',
                                  ));
                            } else if (listMenu1[index].name ==
                                "Whatsapp தொகுப்பு") {
                              navigatePush(
                                  context,
                                  AssetsApprovedListScreen(
                                    category: 'Whatsapp',
                                  ));
                            }
                          },
                          child: buildGridViewLayout1(listMenu1[index]));
                    }),
                  ),
                ],
              ),
            ),
          ),
        ]));
  }

  // buildGridViewLayout(menus(
  // id: 'இன்றைய ராசி பலன்',
  // icon: 'assets/images/bottom_nat/img_rasi_palan.png',
  // name: 'இன்றைய ராசி பலன்',
  // color: 4,
  // len: 1)),
  // buildGridViewLayout(menus(
  // id: 'இன்றைய சிறப்பு',
  // icon: 'assets/images/bottom_nat/img_today_spl.png',
  // name: 'இன்றைய சிறப்பு',
  // color: 4,
  // len: 1)),
  // buildGridViewLayout(menus(
  // id: 'பரிகாரங்கள்',
  // icon: 'assets/images/bottom_nat/img_parikaram.png',
  // name: 'பரிகாரங்கள்',
  // color: 4,
  // len: 1)),
  // buildGridViewLayout(menus(
  // id: 'பலன்கள்',
  // icon: 'assets/images/bottom_nat/img_palankal.png',
  // name: 'பலன்கள்',
  // color: 4,
  // len: 1)),

  formatJothidamMenu() {
    List<menus> listMenu = [
      menus(
          id: "இன்றைய ராசி பலன்",
          icon: "assets/images/bottom_nat/img_rasi_palan.webp",
          name: "இன்றைய ராசி பலன்",
          color: 1,
          len: 1),
      menus(
          id: "பரிகாரங்கள்",
          icon: "assets/images/bottom_nat/img_parikaram.webp",
          name: "பரிகாரங்கள்",
          color: 3,
          len: 1),
      menus(
          id: "பலன்கள்",
          icon: "assets/images/bottom_nat/img_palankal.webp",
          name: "பலன்கள்",
          color: 4,
          len: 1),
      // menus(
      //     id: "0",
      //     icon: "assets/images/more/img_menu20.webp",
      //     name: "ராசி பலன்",
      //     color: 1,
      //     len: 1),
      // menus(
      //     id: "0",
      //     icon: "assets/images/more/img_menu21.png",
      //     name: "ஜாதகம்",
      //     color: 2,
      //     len: 1),
      // menus(
      //     id: "0",
      //     icon: "assets/images/more/img_menu22.png",
      //     name: "பிறப்பு விளக்கப்படம்",
      //     color: 5,
      //     len: 1),
    ];

    return Container(
        height: double.minPositive,
        margin: const EdgeInsets.all(10),
        color: AppColor.colorGrayLightHigh,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                children: List.generate(listMenu.length, (index) {
                  return InkWell(
                      onTap: () {
                        if (listMenu[index].name == "ராசி பலன்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'மாதக்காட்டி',
                                  strType: 'மாதக்காட்டி'));
                        } else if (listMenu[index].name == "ஜாதகம்") {
                          navigatePush(
                              context,
                              MoreListScreen(
                                  strName: 'நாட்காட்டி',
                                  strType: 'நாட்காட்டி'));
                        } else if (listMenu[index].name ==
                            "பிறப்பு விளக்கப்படம்") {
                          navigatePush(context, ChandrastamamScreen());
                        } else if (listMenu[index].name == "இன்றைய ராசி பலன்" ||
                            listMenu[index].name == "இன்றைய சிறப்பு" ||
                            listMenu[index].name == "பரிகாரங்கள்" ||
                            listMenu[index].name == "பலன்கள்") {
                          navigatePush(
                              context,
                              InfoNotificationListScreen(
                                  type: listMenu[index].id));
                        }
                      },
                      child: buildGridViewLayout(listMenu[index]));
                }),
              ),
            ),
          )
        ]));
  }

  formatMenu(String imgIcon, String strMenu, int colorIndex) {
    return Container(
        color: Constants.listColors[colorIndex].withOpacity(0.5),
        padding: const EdgeInsets.only(top: 16, bottom: 16, left: 5, right: 5),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (imgIcon != "") ...[
                CircleAvatar(
                    radius: 20, child: Image.asset(imgIcon, height: 40)),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(strMenu,
                        textAlign: TextAlign.start,
                        style: AppStyle.txtFieldHeader.copyWith(fontSize: 15))),
              ),
              Icon(Icons.keyboard_arrow_right)
            ]));
  }
}

class menus {
  String id;
  String icon;
  String name;
  int color;
  int len;

  menus({
    required this.id,
    required this.icon,
    required this.name,
    required this.color,
    required this.len,
  });

  factory menus.fromJson(Map<String, dynamic> json) => menus(
        id: json["id"],
        icon: json["icon"],
        name: json["name"],
        color: json["color"],
        len: json["len"],
      );

  Map<String, dynamic> toJson() =>
      {"id": id, "icon": icon, "name": name, "color": color, "len": len};
}
