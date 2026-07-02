import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
// import 'package:flutter_tts/flutter_tts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Bannerslider.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/NewsIndividualsScreen.dart';
import 'package:makkalcalendar/views/NewsScreen.dart';
import 'package:makkalcalendar/views/katturaikal/KatturiaManageScreen.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Articlesview.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Jothidamcategory.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Maniyadipalan.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:makkalcalendar/views/lookit/youtube/Youtubevideos.dart';
// import 'package:makkalcalendar/views/lookit/youtubevideos.dart';
import 'package:path/path.dart';
import 'package:shimmer/shimmer.dart';

class Astromainscreen extends StatefulWidget {
  const Astromainscreen({Key? key}) : super(key: key);

  @override
  _AstromainscreenState createState() => _AstromainscreenState();
}

class _AstromainscreenState extends State<Astromainscreen> {
  bool isLoading = false;
  // List<YouTubevideos> listastrovideos = [];
  // List<YouTubevideos> listinform = [];
  // List<YouTubevideos> listedu = [];
  List<ResPost> listastrovideos = [];
  List<ResPost> listastroshorts = [];
  List<Menu> listMenus = [];
  List<Menu> listMenus2 = [];
  late CarouselController outerCarouselController;
  int outerCurrentPage = 0;

  List<String> outerStyleImages = [];

  @override
  void initState() {
    super.initState();
    outerCarouselController = CarouselController();
    formatfunctions();
    formatMenuList();
    formatMenuList2();
    getAccesssrasipalan();
    // getVoices();
  }

  @override
  void dispose() {
    super.dispose();
  }

  getAccesssrasipalan() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    print("function triggered");

    try {
      final response = await APIServices().getAccessmaincategory();
      if (!mounted) return;

      final decodedData = response.data as Map<String, dynamic>;

      if (decodedData.containsKey("astrobanners")) {
        final List<dynamic> rawList = decodedData["astrobanners"];
        final List<String> selectedDateData =
            rawList.map((e) => e.toString()).toList();

        print("lll${selectedDateData.length}");

        if (mounted) {
          setState(() {
            outerStyleImages = selectedDateData;
          });
        }
      }
    } catch (e) {
      print('❌ Error in getAccesssrasipalan: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  formatfunctions() {
    setState(() {
      isLoading = true;
    });

    getAccessvideos();
    getAccesssshorts();
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  formatMenuList() {
    listMenus.add(Menu(
        title: "ஆன்மீக\nதளம்",
        image: "assets/images/lookithome/anmekem1.png",
        object: "ஆன்மீகம்"));
    listMenus.add(Menu(
        title: "ஆன்மீக\nகுறிப்புகள்",
        image: "assets/images/lookithome/anmekem2.png",
        object: "ஆன்மீகக் குறிப்புகள்"));
    listMenus.add(Menu(
        title: "ஆன்மீக\nதகவல்கள்",
        image: "assets/images/lookithome/anmekem3.png",
        object: "ஆன்மீகத் தளங்கள்"));
  }

  formatMenuList2() {
    listMenus2.add(Menu(
        title: "ஜோதிட\nதகவல்கள்",
        image: "assets/images/lookithome/kuru.png",
        object: "ஜோதிடதகவல்கள்"));
    listMenus2.add(Menu(
        title: "பரிகாரங்கள்",
        image: "assets/images/lookithome/parigaram.png",
        object: "பரிகாரங்கள் "));
    listMenus2.add(Menu(
        title: "பலன்கள்",
        image: "assets/images/lookithome/palangal.png",
        object: "பலன்கள்"));
    listMenus2.add(Menu(
        title: "வழிபாட்டு\nதலங்கள்",
        image: "assets/images/lookithome/praytemple.png",
        object: "வழிபாட்டு தலங்கள்"));
    listMenus2.add(Menu(
        title: "ஆன்மிக\nகுருக்கள்",
        image: "assets/images/lookithome/anmekakurukkal.png",
        object: "ஆன்மிக குருக்கள்"));
    listMenus2.add(Menu(
        title: "சேவைகள்",
        image: "assets/images/lookithome/sevaikal.png",
        object: "சேவைகள்"));
    listMenus2.add(Menu(
        title: "சேவைகள்",
        image: "assets/images/lookithome/sevaikal.png",
        object: "சேவைகள்"));
  }

  getAccessvideos() async {
    print("function triggered");

    final response =
        await APIServices().getAccesscategorybyvideos("ஆன்மீக உலகம்");
    if (!mounted) return;
    setState(() {
      listastrovideos = response.data;
    });

    print("listastrovideos length: ${listastrovideos.length}");
  }

  getAccesssshorts() async {
    print("function triggered");

    final response =
        await APIServices().getAccesscategorybyshorts("ஆன்மீக உலகம்");
    if (!mounted) return;
    setState(() {
      listastroshorts = response.data;
    });
    print("listastroshorts length: ${listastroshorts[0].youtubeUrl}");
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Astrology",
          style: AppStyle.textStyleSemiBold
              .copyWith(fontSize: 16, color: AppColor.colorBlack),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            formatCategorySection(context, listMenus, "Articles"),
            SizedBox(
              height: 8,
            ),
            // outerStyleImages.isEmpty
            //     ? SizedBox()
            //     : OuterBannerSlider(
            //         outerStyleImages: outerStyleImages,
            //         outerCarouselController: outerCarouselController,
            //         radio: 4,
            //         okCallBack: (Context) => null,
            //       ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  // Row 1: Item 1 & 2
                  Row(
                    children: [
                      Expanded(
                          child: buildBox(
                              text: "",
                              imgpath:
                                  "assets/images/lookithome/astrology/jothidainfo.png",
                              callback: () {
                                navigatePush(context, Jothidamcategory());
                              })),
                      Expanded(
                          child: buildBox(
                              text: "Item 2",
                              imgpath:
                                  "assets/images/lookithome/astrology/parigarangal.png",
                              callback: () {
                                navigatePush(
                                    context,
                                    Notificationlistscreen(
                                        type: "பரிகாரங்கள்"));
                              })),
                    ],
                  ),
                  // Row 2: Item 3 & 4
                  Row(
                    children: [
                      Expanded(
                          child: buildBox(
                              text: "Item 3",
                              imgpath:
                                  "assets/images/lookithome/astrology/palangal.png",
                              callback: () {
                                navigatePush(context,
                                    Notificationlistscreen(type: "பலன்கள்"));
                              })),
                      Expanded(
                          child: buildBox(
                              text: "Item 4",
                              imgpath:
                                  "assets/images/lookithome/astrology/rasijothidam.png",
                              callback: () {
                                navigatePush(
                                    context,
                                    Maniyadipalan(
                                        // strName: 'மணியடி பலன்',
                                        // strType: 'மணியடி பலன்'
                                        ));
                              })),
                    ],
                  ),
                  // Row 3 & 4 combined: Item 5+6 (left), Item 7 (right, tall)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            buildBox(
                                text: "Item 5",
                                imgpath:
                                    "assets/images/lookithome/astrology/templelist.png",
                                callback: () {
                                  // navigatePush(context, Topgodlist());
                                }),
                            buildBox(
                                text: "Item 6",
                                imgpath:
                                    "assets/images/lookithome/astrology/aamegakurukkal.png",
                                callback: () {}),
                          ],
                        ),
                      ),
                      Expanded(
                        child: buildBox(
                            text: "Item 7",
                            imgpath:
                                "assets/images/lookithome/astrology/mksevaikal.png",
                            callback: () {},
                            height: 210), // double height
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (listastrovideos != null &&
                listastrovideos.length >= 3 &&
                listastrovideos.isNotEmpty) ...[
              formattopvideos1(
                context,
                screenWidth,
                listastrovideos,
                "Astrology Videos",
              ),
            ],
            if (listastroshorts != null &&
                listastroshorts.isNotEmpty &&
                listastroshorts.length >= 3) ...[
              formattopvideos1(
                context,
                screenWidth,
                listastroshorts,
                "Astrology Shorts",
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget buildBox({
  String text = "",
  String imgpath = "",
  double height = 100,
  required VoidCallback callback,
}) {
  return GestureDetector(
    onTap: callback,
    child: Container(
      height: height,
      alignment: Alignment.center,
      margin: EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.blueGrey,
        image: imgpath.isNotEmpty
            ? DecorationImage(
                image: AssetImage(imgpath),
                fit: BoxFit.cover,
              )
            : null,
      ),
    ),
  );
}

buildGridViewLayout(
  BuildContext context,
  Menu subMenu,
  double screenWidth,
) {
  return formatcategorybuttontype(
      context, screenWidth, subMenu.image, subMenu.title, 4, 10);
}

formatcategorytop(BuildContext context, String title, String object) {
  return Container(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppStyle.textStyleSemiBold.copyWith(fontSize: 15),
        ),
        GestureDetector(
          onTap: () {},
          child: Text(
            "View all",
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 12, color: AppColor.colorGray),
          ),
        )
      ],
    ),
  );
}

// formatvideocategory(double screenWidth, String imgpath, String title) {
//   return Container(
//     width: screenWidth / 3.5,
//     height: 130,
//     margin: EdgeInsets.only(left: 6, right: 4, top: 4, bottom: 4),
//     decoration: BoxDecoration(
//         color: AppColor.brownyellow,
//         image:
//             DecorationImage(image: NetworkImage(imgpath!), fit: BoxFit.cover),
//         borderRadius: BorderRadius.circular(10)),
//   );
// }

Widget formatCategorySection(
    BuildContext context, List<Menu> categoryList, String title) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 15.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        formatoptitle(
            context: context, title: title, subtitle: "", callback: () {}),
        // formatcategorytop(context, title, "maincategory", ),
        SizedBox(height: 10),
        SizedBox(
          height: 100, // or whatever fits your UI
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categoryList.length, // assuming `items` is a list
            itemBuilder: (context, index) {
              final item = categoryList[index];
              return GestureDetector(
                onTap: () {
                  // if (item.object == "makkalnatkatti") {
                  //   // navigatePush(context, a());
                  // } else if (item.object == "videos") {
                  //   navigatePush(context, Youtubevideos());
                  // } else if (item.object == "astrology") {
                  //   navigatePush(context, Astromainscreen());
                  // }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    children: [
                      Container(
                        height: 60,
                        width: 54,
                        padding: EdgeInsets.all(10),
                        margin: EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          border:
                              Border.all(width: 0.2, color: AppColor.colorGray),
                          borderRadius: BorderRadius.circular(10),
                          gradient: RadialGradient(
                            colors: [
                              // AppColor.colorViolet,
                              AppColor.colormain,
                              AppColor.colormain.withOpacity(0.5),
                              AppColor.colorwhite.withOpacity(0.2),
                            ],
                            stops: [0.0, 0.6, 1.0],
                            center: Alignment.center,
                            radius: 0.4,
                          ),
                        ),
                        child: Center(
                          child: Image.asset(item.image),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        style:
                            AppStyle.textStyleSemiBold.copyWith(fontSize: 12),
                      ), // example field
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Widget formattopvideos1(BuildContext context, double screenWidth,
    List<ResPost> listyoutube, String title) {
  // final isTablet = MediaQuery.of(context).size.width > 600;
  // final crossAxisCount = isTablet ? 3 : 2; // tablet shows 3 per row, mobile 2

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 5.0),
    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: formatoptitle(
            context: context,
            title: title,
            subtitle: "View all",
            callback: () {
              navigatePush(context, Youtubevideos());
            },
          ),
        ),
        const SizedBox(height: 10),

        // ✅ GridView for videos
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: listyoutube.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.7,
          ),
          itemBuilder: (context, index) {
            final item = listyoutube[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ArticleSwipePage(
                      articles: listyoutube,
                      initialIndex: index,
                      categoryname: item.category.name!,
                    ),
                  ),
                );
              },
              child: formatvideocategory(
                item.appThumbnail!,
                item.title!,
              ),
            );
          },
        ),
      ],
    ),
  );
}

formatvideocategory(String imgpath, String title) {
  return Container(
    padding: EdgeInsets.all(3.0),
    // width: screenWidth / len,
    child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: imgpath,
          fit: BoxFit.cover,
          width: double.infinity,
          // height: 140,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              color: Colors.white,
              width: double.infinity,
              height: 140,
            ),
          ),
          errorWidget: (context, url, error) => Image.asset(
            'assets/default_image.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            // height: 140,
          ),
        )),
  );
}
