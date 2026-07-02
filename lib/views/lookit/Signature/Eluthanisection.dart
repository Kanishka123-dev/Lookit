import 'package:flutter/material.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/ResultCategories.dart';
import 'package:makkalcalendar/views/more/MoreListScreen.dart';
import 'package:shimmer/shimmer.dart';

class Siganaturehome extends StatefulWidget {
  final String? object;

  const Siganaturehome({Key? key, this.object}) : super(key: key);

  @override
  _SiganaturehomeState createState() => _SiganaturehomeState();
}

class _SiganaturehomeState extends State<Siganaturehome> {
  bool isAPILoading = false;
  List<Menu> listMenus = [];
  List<ResContentSubCategory> listCategories = [];

  @override
  void initState() {
    super.initState();
    formatMenuList();
  }

  formatMenuList() {
    listMenus.add(Menu(
        title: "இலக்கியங்கள்",
        image: "assets/images/lookithome/tamililakkiyam.png",
        object: "tamililakkiyam"));
    listMenus.add(Menu(
        title: "திருக்குறள்",
        image: "assets/images/lookithome/thiruvalluvar.png",
        object: "thirukkural"));
    listMenus.add(Menu(
        title: "சிவ குறிப்புகள்",
        image: "assets/images/lookithome/sivakurippu.png",
        object: "sivakurippugal"));
    listMenus.add(Menu(
        title: "ஆன்மீக பெரியோர்கள்",
        image: "assets/images/lookithome/astroperiyor.png",
        object: "aanmeegaperiyrokal"));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text("Eluthani"),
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
        body: Column(
          children: [
            // formattitle("Signature Home"),
            // const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      child: Wrap(
                          children: List.generate(listMenus.length, (index) {
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 300 + index * 100),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.scale(
                                scale: value,
                                child: InkWell(
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        MoreListScreen(
                                          strName: listMenus[index].title,
                                          strType: listMenus[index].title,
                                        ));
                                  },
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: buildGridViewLayout2(
                              context, listMenus[index], screenWidth),
                        );
                      })),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ));
  }
}

buildGridViewLayout2(BuildContext context, Menu subMenu, double screenWidth) {
  return formatcategoryroundstaticbuttontype(
      context, screenWidth, subMenu.image, subMenu.title, 4, 7);
}

formattitle(String title) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 5),
    child: Center(
      child: Text(
        title,
        style: AppStyle.textStyleBold
            .copyWith(fontSize: 18, color: AppColor.colorPrimary),
      ),
    ),
  );
}

Widget formatbookcategory(
  BuildContext context,
  double screenWidth,
  List<ResContentSubCategory> listyoutube,
  String title,
) {
  return Container(
      child: Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Wrap(
        children: List.generate(
          listyoutube.length.clamp(0, 6),
          (index) {
            final item = listyoutube[index];
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + index * 100),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: value,
                    child: InkWell(
                      onTap: () {},
                      child: child,
                    ),
                  ),
                );
              },
              child: buildGridViewLayout(item, screenWidth),
            );
          },
        ),
      ),
    ],
  ));
}

buildGridViewLayout(ResContentSubCategory subMenu, double screenWidth) {
  return formatvideocategory(
      screenWidth, subMenu.fullImgPath!, subMenu.name!, 2);
}

Widget formatvideocategory(
    double screenWidth, String imgpath, String title, double len) {
  return Container(
    width: screenWidth / len,
    margin: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
              // borderRadius: BorderRadius.circular(10),
              ),
          clipBehavior: Clip.hardEdge,
          child: Image.network(
            imgpath,
            fit: BoxFit.contain,
            loadingBuilder: (BuildContext context, Widget child,
                ImageChunkEvent? loadingProgress) {
              if (loadingProgress == null) {
                return child;
              } else {
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    color: Colors.white,
                    width: double.infinity,
                    height: 140,
                  ),
                );
              }
            },
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/default_image.png',
                fit: BoxFit.contain,
                width: double.infinity,
                height: 140,
              );
            },
          ),
        ),
        const SizedBox(height: 5),
        Container(
          // width: ,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppStyle.textStyleMedium
                .copyWith(fontSize: 13, color: AppColor.colorBlack),
          ),
        ),
      ],
    ),
  );
}
