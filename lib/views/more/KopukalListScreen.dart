import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigarangaltype.dart';


import '../../Core/res/AppStyle.dart';
import '../../core/utils/Constants.dart';
import '../../extra_tab_screens/ChandrastamamScreen.dart';
import '../../models/MenuList.dart';
import '../Assets/AssetsApprovedListScreen.dart';
import '../InfoNotificationListScreen.dart';
import '../Kuduthal/audio/AudioTypesScreen.dart';
import '../Kuduthal/gallery/GalleryTypesScreen.dart';
import '../Kuduthal/video/VideoTypesScreen.dart';
import '../lookit/Calender/FestivalHoliday.dart';
import '../iyyapanspl/IyyapanMainScreen.dart';
import 'AnmekaThakavalScreen.dart';
import 'MoreListScreen.dart';

class KopukalListScreen extends StatefulWidget {
  const KopukalListScreen({super.key});

  @override
  State<KopukalListScreen> createState() => _KopukalListScreenState();
}

class _KopukalListScreenState extends State<KopukalListScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: AppColor.colorWhite,
        appBar: AppBar(
          title: Text("மக்கள் நாட்காட்டி",
              style: AppStyle.textStyleBold.copyWith(
                color: AppColor.colorPrimary,
                fontSize: 18,
              )),
          backgroundColor: Colors.transparent,
          // centerTitle: true,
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
        body: formatAssetMenu());
  }

  formatAssetMenu() {
    final screenWidth = MediaQuery.of(context).size.width;

    List<Menu> listMenu1 = [
      // Menu(
      //     title: "புகைப்படம்",
      //     image: "assets/images/main_menu/img_main_menu_25.webp",
      //     object: "புகைப்படம்"),
      Menu(
          title: "ஆடியோ",
          image: "assets/images/main_menu/img_main_menu_26.webp",
          object: "ஆடியோ"),
      // Menu(
      //     title: "வீடியோ",
      //     image: "assets/images/main_menu/img_main_menu_27.webp",
      //     object: "வீடியோ"),
      // Menu(
      //     title: "விசேஷ தகவல்கள்",
      //     image: "assets/images/main_menu/img_main_menu_28.webp",
      //     object: "விசேஷ தகவல்கள்"),
      // Menu(
      //     title: "கோவில்கள்",
      //     image: "assets/images/main_menu/img_main_menu_29.webp",
      //     object: "கோவில்கள்"),
      Menu(
          title: "Whatsapp தொகுப்பு",
          image: "assets/images/main_menu/img_main_menu_30.webp",
          object: "Whatsapp தொகுப்பு")
    ];

    return Container(
        child: Wrap(
      children: List.generate(listMenu1.length, (index) {
        return InkWell(
            onTap: () {
              if (listMenu1[index].title == "புகைப்படம்") {
                navigatePush(context, GalleryTypesScreen());
              } else if (listMenu1[index].title == "ஆடியோ") {
                navigatePush(context, AudioTypesScreen());
              } else if (listMenu1[index].title == "வீடியோ") {
                navigatePush(context, VideoTypesScreen());
              } else if (listMenu1[index].title == "விசேஷ தகவல்கள்") {
                navigatePush(
                    context,
                    AssetsApprovedListScreen(
                      category: 'specialfestive',
                    ));
              } else if (listMenu1[index].title == "கோவில்கள்") {
                navigatePush(
                    context,
                    AssetsApprovedListScreen(
                      category: 'specialtemples',
                    ));
              } else if (listMenu1[index].title == "Whatsapp தொகுப்பு") {
                navigatePush(
                    context,
                    AssetsApprovedListScreen(
                      category: 'Whatsapp',
                    ));
              } else if (listMenu1[index].title == "தமிழ்நாடு கோவில்கள்") {
                // navigatePush(context, Templedistrictlist());
              } else if (listMenu1[index].title == "பரிகார கோவில்கள்") {
                navigatePush(context, Parigaramdistrictlist());
              }
            },
            child: buildGridViewLayout(listMenu1[index], screenWidth, 3));
      }),
    ));
  }

  buildGridViewLayout(Menu subMenu, double screenWidth, int len) {
    return Container(
        width: (screenWidth) / len,
        height: 115,
        decoration: BoxDecoration(
            border: Border.all(color: Color(0XF15A244D), width: 0.2)),
        child: Padding(
            padding:
                const EdgeInsets.only(left: 5, right: 5, top: 10, bottom: 10),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset(subMenu.image.toString(), height: 50),
                  const SizedBox(height: 10),
                  Text(subMenu.title,
                      textAlign: TextAlign.center,
                      style: AppStyle.txtFieldHeader.copyWith(fontSize: 11))
                ])));
  }
}
