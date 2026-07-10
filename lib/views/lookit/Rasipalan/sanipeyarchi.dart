import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/Constants.dart';

class Sanipeyarchi extends StatefulWidget {
  final int id;

  Sanipeyarchi({super.key, required this.id});

  @override
  _SanipeyarchiState createState() => _SanipeyarchiState();
}

class _SanipeyarchiState extends State<Sanipeyarchi> {
  Map<String, dynamic>? zodiacData;
  bool isloading = false;
  String selectedCategory = "description";
  String objectJson = '';
  String screenName = '';
  String imgpath = ''; // Default category

  @override
  void initState() {
    super.initState();
    objectJson = Constants.listRasiMenus[widget.id].object;
    screenName = Constants.listRasiMenus[widget.id].title;
    imgpath = Constants.listRasiMenus[widget.id].image;
    // selectedDate = widget.mainDate;
    // loadZodiacData();
    getAccesssrasipalan();
  }

  double _fontSize = 13.0;
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;

  void _increaseFontSize() {
    setState(() {
      if (_fontSize < _maxFontSize) {
        _fontSize += 1.0;
        if (_fontSize > _maxFontSize) {
          _fontSize = _maxFontSize;
        }
      }
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize > _minFontSize) {
        _fontSize -= 2.0;
        if (_fontSize < _minFontSize) {
          _fontSize = _minFontSize;
        }
      }
    });
  }

  void _showRasiPopup() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColor.colorWhite,
          title: Text("12 ராசிகள்", textAlign: TextAlign.center),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 columns
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1, // Square shape
              ),
              itemCount: Constants.listRasiMenus.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () async {
                    setState(() {
                      objectJson = Constants.listRasiMenus[index].object;
                      imgpath = Constants.listRasiMenus[index].image;
                      print(objectJson);
                    });
                    // loadZodiacData();
                    getAccesssrasipalan();
                    navigatePop(context);
                  },
                  child: Container(
                    // decoration: BoxDecoration(
                    //   color: Colors.orangeAccent.withOpacity(0.5),
                    //   borderRadius: BorderRadius.circular(10),
                    // ),
                    child: Column(
                      children: [
                        Image.asset(
                          Constants.listRasiMenus[index].image,
                          fit: BoxFit.contain,
                          width: 50,
                          height: 50,
                        ),
                        Text(
                          Constants.listRasiMenus[index].title,
                          style: GoogleFonts.anekTamil(
                              fontSize: 10, fontWeight: FontWeight.w500),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  getAccesssrasipalan() async {
    setState(() {
      isloading = true;
    });
    print("objectJson: $objectJson");

    APIServices().getsanipeyarchirasi().then((response) {
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey(objectJson.toLowerCase())) {
        setState(() {
          zodiacData = decodedData[objectJson.toLowerCase()];
          isloading = false;
        });
      } else {
        setState(() {
          zodiacData = null; // Handle invalid type
        });
      }
    });
  }

  final categories = [
    {
      "title": "கண்ணோட்டம்",
      "key": "description",
      "icon": 'assets/images/rasi/rasi/kannottam.webp'
    },
    {
      "title": "கல்வி",
      "key": "education",
      "icon": 'assets/images/rasi/rasi/education.webp'
    },
    {
      "title": "நிதி",
      "key": "finance",
      "icon": 'assets/images/rasi/rasi/economics.webp'
    },
    {
      "title": "குடும்பம்",
      "key": "family",
      "icon": 'assets/images/rasi/rasi/family.webp'
    },
    {
      "title": "ஆரோக்கியம்",
      "key": "health",
      "icon": 'assets/images/rasi/rasi/health.webp'
    },
    {
      "title": "காதல்",
      "key": "love",
      "icon": 'assets/images/rasi/rasi/heart.webp'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w700),
        ),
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
        actions: [
          // TextButton(
          //   onPressed: _increaseFontSize,
          //   child: const Text(
          //     'A+',
          //     style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
          //   ),
          // ),
          // TextButton(
          //   onPressed: _decreaseFontSize,
          //   child: const Text(
          //     'A-',
          //     style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
          //   ),
          // ),
          // IconButton(
          //     onPressed: () async {
          //       String formatShareURL =
          //           "https://www.readersmenu.com/rasi-common?id=${widget.id}";

          //       final imgpath = "assets/images/rasipalan/rasicommon.webp";

          //       ByteData bytes = await rootBundle.load(imgpath);
          //       Uint8List list = bytes.buffer.asUint8List();
          //       final tempDir = await getTemporaryDirectory();
          //       final file = await File('${tempDir.path}/sample.png').create();
          //       await file.writeAsBytes(list);
          //       Share.shareXFiles([XFile(file.path, mimeType: 'image/png')],
          //           subject: "மக்கள் நாட்காட்டி",
          //           text: Uri.encodeFull(formatShareURL));
          //     },
          //     icon: Icon(
          //       Icons.share,
          //       color: AppColor.colorPrimary,
          //     ))
        ],
      ),
      body: isloading
          ? Column(
              children: [
                Expanded(child: fullScreenLoader()),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    formattop(zodiacData?["name"], imgpath, screenWidth,
                        _showRasiPopup),
                    Container(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final item = categories[index];
                          return categoryButton(
                            item['title']!,
                            item['key']!,
                            item['icon']!,
                          );
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.all(5),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
                          child: formatPagedstarlines(
                              zodiacData?["data"]?[selectedCategory])),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget categoryButton(String title, String categoryKey, String imgpath) {
    return GestureDetector(
      onTap: () {
        print(categoryKey);
        setState(() {
          selectedCategory = categoryKey;
        });
      },
      child: Column(
        children: [
          Container(
              height: 50,
              width: 50,
              margin: EdgeInsets.all(5.0),
              padding: EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                  color: AppColor.colorboxcolor,
                  shape: BoxShape.circle,
                  // ✅ Shadow only for selected container
                  boxShadow: selectedCategory == categoryKey
                      ? [
                          BoxShadow(
                            color: Color(0xFFffefc4),
                            blurRadius: 4,
                            spreadRadius: 2,
                            offset: const Offset(0, 0),
                          ),
                        ]
                      : [],
                  border:
                      Border.all(width: 1, color: AppColor.colorbordercolor)),
              child: Image.asset(
                imgpath,
                height: 30,
              )),
          SizedBox(height: 4),
          Text(title,
              style: GoogleFonts.anekTamil(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: selectedCategory == categoryKey
                    ? AppColor.colorBlack
                    : AppColor.colortextcolor,
              )),
        ],
      ),
    );
  }
}

formattop(
    String title, String imgpath, double screenwidth, Function showdialog) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      // color: AppColor.colorPrimary
    ),
    child: Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 5),
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
                color: Color(0xFFEEDBFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColor.colorPrimary.withOpacity(0.5), width: 1)),
            child: Center(
              child: Text(
                "சனிப்பெயர்ச்சி பலன்",
                style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.colorPrimary),
              ),
            )),
        SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
                margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                child: Center(
                  child: Text(
                    "2025- 2028",
                    style: GoogleFonts.anekTamil(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: Color(0xFF001C66)),
                  ),
                )),
            InkWell(
              onTap: () {
                showdialog();
              },
              child: Container(
                // width: 115,
                // height: 35,

                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Color(0xFFD8E5FF),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      imgpath,
                      height: 30,
                      width: 30,
                    ),
                    SizedBox(width: 10),
                    Text(
                      title,
                      style: GoogleFonts.anekTamil(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: AppColor.colorBlack),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.arrow_drop_down)
                  ],
                ),
              ),
            )
          ],
        ),
        SizedBox(
          height: 10,
        )
      ],
    ),
  );
}

formatPagedescription(String title, String content, double fontsize) {
  List<String> paragraphs = content.split('.');
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.only(),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: double.maxFinite,
            child: Center(
                child: Text(
              title,
              style: AppStyle.textStyleBold
                  .copyWith(color: AppColor.colorBlack, fontSize: 12),
            )),
          ),
          SizedBox(
            height: 10,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: paragraphs.map((para) {
              return Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  '${para.trim()}.',
                  style: AppStyle.textStyleSemiBold
                      .copyWith(fontSize: fontsize, color: AppColor.colorBlack),
                  textAlign: TextAlign.left,
                  softWrap: true,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ),
  );
}

formatPagedstarlines(String content) {
  List<String> paragraphs = content.split('.');
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.only(),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: paragraphs.map((para) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(
                  Icons.star,
                  color: AppColor.Sliderbrown,
                  size: 20,
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Text(
                    '${para.trim()}.',
                    style: GoogleFonts.anekTamil(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack),
                    textAlign: TextAlign.left,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ),
  );
}
