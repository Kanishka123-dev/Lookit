import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/function/top18templemodal.dart';

class Topgodkovilview extends StatefulWidget {
  final KovilInfo godname;
  final String title;

  const Topgodkovilview(
      {super.key, required this.godname, required this.title});

  @override
  State<Topgodkovilview> createState() => _TopgodkovilviewState();
}

class _TopgodkovilviewState extends State<Topgodkovilview> {
  double _fontSize = 13.0;

  final double _maxFontSize = 24.0;

  final double _minFontSize = 12.0;

  bool isExpanded = false;
  static const int maxLinesCollapsed = 3;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColor.colorwhite,
        appBar: AppBar(
          backgroundColor: AppColor.colorWhite,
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
            TextButton(
              onPressed: _increaseFontSize,
              child: const Text(
                'A+',
                style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
              ),
            ),
            TextButton(
              onPressed: _decreaseFontSize,
              child: const Text(
                'A-',
                style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
              ),
            ),
            // IconButton(
            //     onPressed: () async {
            //       String formatShareURL =
            //           "https://www.readersmenu.com/sani-peyarchi?id=${widget.id}";

            //       final imgpath = "assets/images/rasipalan/sanisharebanner.jpg";

            //       ByteData bytes = await rootBundle.load(imgpath);
            //       Uint8List list = bytes.buffer.asUint8List();
            //       final tempDir = await getTemporaryDirectory();
            //       final file = await File('${tempDir.path}/sample.png').create();
            //       await file.writeAsBytes(list);
            //       Share.shareXFiles([XFile(file.path, mimeType: 'image/png')],
            //           subject: "மக்கள் நாட்காட்டி",
            //           text: Uri.encodeFull(formatShareURL));
            //     },
            //     icon: Icon(Icons.share, color: AppColor.colorPrimary))
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  padding: EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                      color: Color(0xFFEEDBFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColor.colorPrimary.withOpacity(0.5),
                          width: 1)),
                  child: Center(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.anekTamil(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColor.colorPrimary),
                    ),
                  )),
              const SizedBox(height: 10),
              formatdescription(context, widget.godname.kovilName,
                  widget.godname.kovilDescription),
              const SizedBox(height: 50),
            ],
          ),
        ));
  }

  formatdescription(BuildContext context, String title, List content) {
    return Container(
      color: AppColor.colorboxcolor,
      child: Column(
        children: [
          Container(
            width: double.maxFinite,
            margin: const EdgeInsets.only(left: 10, right: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(5),
                  topRight: Radius.circular(5),
                ),
                border:
                    Border.all(color: AppColor.colorbordercolor, width: 1.0),
                color: AppColor.calenderprimay
                // gradient: LinearGradient(
                //   colors: [
                //     Constants.listColors[7],
                //     Constants.listColors[7],
                //     Colors.white
                //   ],
                //   begin: Alignment.topLeft,
                //   end: Alignment.bottomRight,
                // ),
                // color: Constants.listColors[index].withOpacity(0.5),
                ),
            padding: const EdgeInsets.only(
                left: 16.0, right: 10, bottom: 5, top: 10),
            child: appText(
              textAlign: TextAlign.center,
              text: title,
              style: GoogleFonts.anekTamil(
                  color: AppColor.colorWhite,
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
          ),
          Container(
              // height: MediaQuery.of(context).size.height * 0.95,
              // height: 200,
              width: double.maxFinite,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              // padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                border:
                    Border.all(color: AppColor.colorbordercolor, width: 1.0),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(5),
                  bottomRight: Radius.circular(5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: content.map<Widget>((timing) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.star,
                          color: AppColor.Sliderbrown,
                          size: 20,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            timing,
                            style: GoogleFonts.anekTamil(
                                color: AppColor.colorBlack,
                                fontWeight: FontWeight.w500,
                                fontSize: _fontSize),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }

  formatbulletpoint(String points) {
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.only(left: 10, right: 10),
      decoration: BoxDecoration(
          // color: AppColor.brownyellow
          ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(
              textAlign: TextAlign.start,
              points,
              style: AppStyle.textStyleSemiBold
                  .copyWith(color: AppColor.colorBlack, fontSize: _fontSize),
            ),
          ],
        ),
      ),
    );
  }
}
