import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/Screen2025/ScreenDetails2025.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/Constants.dart';

class Rasicommon extends StatefulWidget {
  int id;

  Rasicommon({required this.id});

  @override
  _RasicommonState createState() => _RasicommonState();
}

class _RasicommonState extends State<Rasicommon> {
  String objectJson = '';
  String screenName = '';
  String imgpath = '';
  Map<String, dynamic>? jsonData;
  bool isloading = false;

  void _showRasiPopup() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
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
                      screenName = Constants.listRasiMenus[index].title;
                      print(objectJson);
                    });
                    // loadJsonData();
                    getAccesssrasicommonpalan();
                    navigatePop(context);
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(5),
                            child: Image.asset(
                                Constants.listRasiMenus[index].image,
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        Constants.listRasiMenus[index].title,
                        style: AppStyle.textStyleBold.copyWith(
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    objectJson = Constants.listRasiMenus[widget.id].object;
    screenName = Constants.listRasiMenus[widget.id].title;
    imgpath = Constants.listRasiMenus[widget.id].image;

    // loadJsonData();
    getAccesssrasicommonpalan();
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

  getAccesssrasicommonpalan() async {
    setState(() {
      isloading = true;
    });
    print("objectJson: $objectJson");

    APIServices().getrasicommonpalan().then((response) {
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey(objectJson.toLowerCase())) {
        setState(() {
          jsonData = decodedData[objectJson.toLowerCase()];
          isloading = false;
        });
      } else {
        setState(() {
          jsonData = null; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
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
          : SingleChildScrollView(
              child: Column(children: [
              Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 5),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                      color: Color(0xFFEEDBFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColor.colorPrimary.withOpacity(0.5),
                          width: 1)),
                  child: Center(
                    child: Text(
                      "பொதுப்பலன்",
                      style: GoogleFonts.anekTamil(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColor.colorPrimary),
                    ),
                  )),
              formattop(
                jsonData,
                screenWidth,
                screenName,
                imgpath,
                _showRasiPopup,
                _fontSize,
              )
            ])),
    );
  }
}

formattop(
  Map<String, dynamic>? jsonData,
  double screenwidth,
  String screenName,
  String imgpath,
  Function showdialog,
  double textsize,
) {
  return Column(
    children: [
      Container(
        width: screenwidth,
        margin: const EdgeInsets.only(top: 5, bottom: 5),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${screenName} பொதுப்பலன்",
                style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w500,
                    fontSize: 18,
                    color: AppColor.colorfourthPrimary),
              )
            ],
          ),
        ),
      ),
      // // SizedBox(height: 10),
      // SizedBox(
      //   width: 250,
      //   height: 60,
      //   child: Stack(
      //     clipBehavior: Clip.none,
      //     children: [
      //       Positioned(
      //         top: 13,
      //         left: 105,
      //         child: Container(
      //           width: 110,
      //           height: 35,
      //           decoration: BoxDecoration(
      //             borderRadius: BorderRadius.only(
      //                 topRight: Radius.circular(10),
      //                 bottomRight: Radius.circular(10)),
      //             color: Color(0xFFFFE5CC),
      //           ),
      //           // child:
      //         ),
      //       ),
      //       Positioned(
      //         top: 0,
      //         left: 50, // Adjusted position
      //         child: CircleAvatar(
      //           radius: 30,
      //           backgroundColor: Color(0xFFFFE5CC),
      //           child: CircleAvatar(
      //             radius: 21,
      //             child: imgpath.isNotEmpty
      //                 ? Image.asset(imgpath)
      //                 : Icon(Icons.image_not_supported, color: Colors.white),
      //           ),
      //         ),
      //       ),
      //     ],
      //   ),
      // ),

      InkWell(
        onTap: () {
          showdialog();
        },
        child: Container(
          padding: EdgeInsets.all(5.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10)),
            color: Color(0xFFFFE5CC),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 21,
                child: imgpath.isNotEmpty
                    ? Image.asset(imgpath)
                    : Icon(Icons.image_not_supported, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(screenName,
                  style: GoogleFonts.anekTamil(
                      fontWeight: FontWeight.w600,
                      fontSize: screenName == "விருச்சிகம்" ? 13 : 15,
                      color: AppColor.colorBlack)),
              SizedBox(width: 10),
              Icon(Icons.arrow_drop_down)
            ],
          ),
        ),
      ),
      SizedBox(height: 10),
      formatPagedescription(jsonData!['description'], textsize),
      formatcontainer(
          "${screenName} ராசியின் மறுபெயர்கள்",
          jsonData!['anothername'],
          AppColor.colorwhitegreen.withOpacity(0.5),
          textsize),
      SizedBox(height: 10),
      formatcontainer("நட்பு ராசிகள்", jsonData!['frdszodiac'],
          AppColor.colorPrimary.withOpacity(0.2), textsize),
      SizedBox(height: 10),
      formatcontainer2("குணங்கள்", jsonData,
          AppColor.colorwhitegreen.withOpacity(0.5), textsize),
      SizedBox(height: 10),
      formattable(jsonData, screenwidth, screenName),
      SizedBox(height: 50),
    ],
  );
}

formatPagedescription(String content, double textsize) {
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.only(),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            textAlign: TextAlign.left,
            content.replaceAll("\n", ""),
            style: GoogleFonts.anekTamil(
                fontWeight: FontWeight.w400,
                fontSize: 15,
                color: AppColor.colorBlack),
          ),
        ],
      ),
    ),
  );
}

formatcontainer(String title, String desc, Color color, double textsize) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: double.maxFinite,
        height: 40,
        margin: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xFF9D4B24)),
          borderRadius: BorderRadius.circular(10),
          color: Color(0xFFFFB9A1),
        ),
        child: Center(
          child: Text(title,
              style: GoogleFonts.anekTamil(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColor.colorBlack)),
        ),
      ),
      Container(
        width: double.maxFinite,
        padding: EdgeInsets.all(5),
        margin: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          // color: color,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(5),
            bottomRight: Radius.circular(5),
          ),
        ),
        child: Center(
          child: Text(
            textAlign: TextAlign.start,
            desc.replaceAll("\n", ""),
            style: GoogleFonts.anekTamil(
                fontWeight: FontWeight.w400,
                fontSize: 15,
                color: AppColor.colorBlack),
          ),
        ),
      )
    ],
  );
}

formatcontainer2(
    String title, Map<String, dynamic> jsondata, Color color, double textsize) {
  List<String> qualities = List<String>.from(jsondata['qualities'] ?? []);

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: double.maxFinite,
        height: 40,
        margin: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xFF9D4B24)),
          borderRadius: BorderRadius.circular(10),
          color: Color(0xFFFFB9A1),
        ),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.anekTamil(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppColor.colorBlack),
          ),
        ),
      ),
      Container(
        width: double.maxFinite,
        padding: EdgeInsets.all(5),
        margin: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          // color: color,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(5),
            bottomRight: Radius.circular(5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: qualities.map((quality) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                quality,
                textAlign: TextAlign.start,
                style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: AppColor.colorBlack),
              ),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget formattable(
    Map<String, dynamic> jsonData, double screenwidth, String zodiac) {
  List<dynamic> timings = jsonData['luckythings'] as List<dynamic>? ?? [];
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
          topLeft: Radius.circular(10.0),
          topRight: Radius.circular(10.0)),
      border: Border.all(width: 1, color: AppColor.colorfourthPrimary),
    ),
    width: screenwidth,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 47,
          width: screenwidth,
          // margin: EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
                topLeft: Radius.circular(10.0),
                topRight: Radius.circular(10.0)),
            color: Color(0xFFFFB9A1),
            border: Border(
              bottom: BorderSide(color: AppColor.colorfourthPrimary, width: 1),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                "${zodiac} ராசிக்கு அதிர்ஷ்டம் தரக்கூடியவை",
                style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColor.colorBlack),
              ),
            ),
          ),
        ),
        Container(
          width: screenwidth,
          // margin: EdgeInsets.all(5),
          // height: 600,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            border: Border.symmetric(
                // horizontal:
                //     BorderSide(color: AppColor.colorfourthPrimary, width: 0.3),
                // vertical:
                //     BorderSide(color: AppColor.colorfourthPrimary, width: 0.5),
                ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: timings.map<Widget>((timing) {
                final Map<String, dynamic> t = timing as Map<String, dynamic>;
                return Row(
                  children: [
                    Expanded(
                        child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          // border: Border.symmetric(
                          //   horizontal: BorderSide(
                          //       color: AppColor.colorBlack, width: 0.3),
                          //   vertical: BorderSide(
                          //       color: AppColor.colorBlack, width: 0.5),
                          // ),
                          ),
                      child: Center(
                          child: Text(t['name'] ?? '',
                              style: AppStyle.textStyleSemiBold.copyWith(
                                  color: AppColor.colorfourthPrimary))),
                    )),
                    Expanded(
                        child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          // border: Border.symmetric(
                          //   horizontal: BorderSide(
                          //       color: AppColor.colorBlack, width: 0.3),
                          //   vertical: BorderSide(
                          //       color: AppColor.colorBlack, width: 0.5),
                          // ),
                          ),
                      child: Center(
                          child: Text(t['desc'] ?? '',
                              style: AppStyle.textStyleNormal
                                  .copyWith(color: AppColor.colorBlack))),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    ),
  );
}
