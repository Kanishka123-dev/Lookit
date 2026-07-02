import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';

class Peyarchiviewscreen extends StatefulWidget {
  final String pagetitle;
  String objectName;

  Peyarchiviewscreen(
      {super.key, required this.pagetitle, required this.objectName});

  @override
  _PeyarchiviewscreenState createState() => _PeyarchiviewscreenState();
}

class _PeyarchiviewscreenState extends State<Peyarchiviewscreen> {
  bool isLoading = false;
  Map<String, dynamic>? jsonData;
  String objectJson = '';
  String screenName = '';

  // Future<void> loadJsonData() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   print("function triggered");
  //   String data = await rootBundle
  //       .loadString('assets/json/2025YearJson/peyarchiview.json');
  //   Map<String, dynamic> decodedData = jsonDecode(data);

  //   // Checking if the given natchathiramType exists in JSON
  //   if (decodedData.containsKey(objectJson.toLowerCase())) {
  //     setState(() {
  //       jsonData = decodedData[objectJson.toLowerCase()];
  //       isLoading = false;
  //       print(jsonData!['description']['points1']);
  //     });
  //   } else {
  //     setState(() {
  //       jsonData = null; // Handle invalid type
  //     });
  //   }
  // }

  getAccesssanipeyarchi({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    print("API URL: ${APIServices().getAccesssanipeyarchi()}");
    APIServices().getAccesssanipeyarchi().then((response) {
      setState(() {
        jsonData = response.data;
        print(jsonData!["from"]);
        isLoading = false;
      });
    });
  }

  double _fontSize1 = 14.0;
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;

  void _increaseFontSize() {
    setState(() {
      if (_fontSize1 < _maxFontSize) {
        _fontSize1 += 1.0;
        if (_fontSize1 > _maxFontSize) {
          _fontSize1 = _maxFontSize;
        }
      }
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize1 > _minFontSize) {
        _fontSize1 -= 2.0;
        if (_fontSize1 < _minFontSize) {
          _fontSize1 = _minFontSize;
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    objectJson = widget.objectName;
    screenName = widget.pagetitle;
    print(objectJson);
    print(screenName);
    getAccesssanipeyarchi(buildContext: context);
    // loadJsonData();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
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
      ),
      body: isLoading
          ? Column(
              children: [
                Expanded(child: fullScreenLoader()),
              ],
            )
          : SingleChildScrollView(
              child: Column(children: [
                formatPageHeader(screenName),
                if (objectJson == "sanirasi") ...[
                  formatcontentsani(jsonData!, _fontSize1),
                  formattable(jsonData!, screenWidth),
                ],
                if (objectJson == "sanistar") ...[
                  buildSanistarWidget(jsonData!, screenWidth, _fontSize1),
                ],
                if (objectJson == "sanigurustar") ...[
                  formatcontentguru(jsonData!, _fontSize1),
                ],
                if (objectJson == "saniragukedhustar") ...[
                  formatcontentragu(jsonData!, _fontSize1),
                ],
              ]),
            ),
    );
  }
}

formatPageHeader(String title) {
  return Container(
    width: double.maxFinite,
    // height: 110,
    margin: EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(),
    child: Column(
      mainAxisSize: MainAxisSize.min,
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
                "சனிப்பெயர்ச்சி",
                style: GoogleFonts.anekTamil(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.colorPrimary),
              ),
            )),
        SizedBox(
          height: 5,
        ),
        Container(
            margin: const EdgeInsets.only(bottom: 5),
            child: Center(
              child: Text(
                "2025- 2028",
                style: GoogleFonts.anekTamil(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColor.colorfourthPrimary),
              ),
            )),
        Container(
            // margin: const EdgeInsets.only(bottom: 5),
            child: Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.anekTamil(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColor.colorBlack),
        )),
      ],
    ),
  );
}

buildSanistarWidget(
    Map<String, dynamic> jsonData, double screenWidth, double fontsize) {
  // Extract the "sanistar" list from your JSON safely.
  List<dynamic> sanistarList = jsonData['sanistar'] as List<dynamic>? ?? [];

  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sanistarList.map<Widget>((item) {
        // Each item is a map containing a "title" and "startinfo"
        final String title = item['title'] ?? "";
        List<dynamic> startInfoList = item['startinfo'] as List<dynamic>? ?? [];

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              // Display the title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.anekTamil(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8),
              // Display each startinfo description using your bulletformat widget
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: startInfoList.map<Widget>((info) {
                  return bulletformat(info['desc'] ?? "", "", fontsize);
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}

formatcontentguru(Map<String, dynamic> jsonData, double fontsize) {
  List<dynamic> timings =
      jsonData['sanigurustar']["startinfo"] as List<dynamic>? ?? [];
  String title = jsonData['sanigurustar']["title"];

  return Container(
    margin: EdgeInsets.all(10),
    width: double.maxFinite,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              // margin: const EdgeInsets.only(bottom: 5),
              child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
                fontSize: 15, fontWeight: FontWeight.w700),
          )),
          Column(
            children: timings.map<Widget>((timing) {
              final Map<String, dynamic> t = timing as Map<String, dynamic>;
              return bulletformat(t['name'], t['desc'], fontsize);
            }).toList(),
          )
        ],
      ),
    ),
  );
}

Widget formattable(Map<String, dynamic> jsonData, double screenwidth) {
  List<dynamic> timings = jsonData['timings'] as List<dynamic>? ?? [];
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 15),
    width: screenwidth,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              height: 47,
              width: screenwidth / 2.2,
              decoration: BoxDecoration(
                color: AppColor.calenderprimay,
                border: Border.symmetric(
                  horizontal:
                      BorderSide(color: AppColor.colorbordercolor, width: 0.3),
                  vertical:
                      BorderSide(color: AppColor.colorbordercolor, width: 0.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Text(
                    "கட்டங்கள்",
                    style: AppStyle.textStyleSemiBold
                        .copyWith(fontSize: 15, color: AppColor.colorwhite),
                  ),
                ),
              ),
            ),
            Container(
              height: 47,
              width: screenwidth / 2.2,
              decoration: BoxDecoration(
                color: AppColor.calenderprimay,
                border: Border.symmetric(
                  horizontal:
                      BorderSide(color: AppColor.colorbordercolor, width: 0.3),
                  vertical:
                      BorderSide(color: AppColor.colorbordercolor, width: 0.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Text(
                    "தேதிகள்",
                    style: AppStyle.textStyleBold
                        .copyWith(fontSize: 15, color: AppColor.colorwhite),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 600,
          child: SingleChildScrollView(
            child: Column(
              children: timings.map<Widget>((timing) {
                final Map<String, dynamic> t = timing as Map<String, dynamic>;
                return Row(
                  children: [
                    tableformat(t['name'] ?? '', screenwidth, 2),
                    tableformat(t['desc'] ?? '', screenwidth, 2),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        SizedBox(height: 20),
      ],
    ),
  );
}

tableformat(String tablecontent, screenwidth, int len) {
  return Container(
      height: 47,
      width: screenwidth / 2.2,
      decoration: BoxDecoration(
        border: Border.symmetric(
            horizontal:
                BorderSide(color: AppColor.colorbordercolor, width: 0.3),
            vertical: BorderSide(color: AppColor.colorbordercolor, width: 0.5)),
      ),
      child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Text(tablecontent,
                style: GoogleFonts.anekTamil(
                    fontSize: 11, fontWeight: FontWeight.w500)),
          )));
}

formatcontentsani(Map<String, dynamic> jsonData, double fontsize) {
  List<dynamic> timings =
      jsonData['sanirasi']["startinfo"] as List<dynamic>? ?? [];
  String title = jsonData['sanirasi']["title"];

  return Container(
    margin: EdgeInsets.all(10),
    width: double.maxFinite,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: timings.map<Widget>((timing) {
              final Map<String, dynamic> t = timing as Map<String, dynamic>;
              return bulletformat(t['desc'], t['info'], fontsize);
            }).toList(),
          )
        ],
      ),
    ),
  );
}

formatcontentragu(Map<String, dynamic> jsonData, double fontsize) {
  List<dynamic> timings =
      jsonData['saniragukedhustar']["startinfo"] as List<dynamic>? ?? [];
  String title = jsonData['saniragukedhustar']["title"];

  return Container(
    margin: EdgeInsets.all(10),
    width: double.maxFinite,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              // margin: const EdgeInsets.only(bottom: 5),
              child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.anekTamil(
                fontSize: 15, fontWeight: FontWeight.w700),
          )),
          Column(
            children: timings.map<Widget>((timing) {
              final Map<String, dynamic> t = timing as Map<String, dynamic>;
              return bulletformat(t['name'], t['desc'], fontsize);
            }).toList(),
          )
        ],
      ),
    ),
  );
}

bulletformat(content, content2, double fontsize) {
  return Container(
    padding: const EdgeInsets.all(4.0),
    width: double.maxFinite,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          Icons.star,
          color: AppColor.Sliderbrown,
          size: 20,
        ),
        SizedBox(
          width: 5,
        ),
        Expanded(
          child: Text(
              textAlign: TextAlign.start,
              "$content$content2".replaceAll("\n", ""),
              style: GoogleFonts.anekTamil(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack)),
        ),
      ],
    ),
  );
}
