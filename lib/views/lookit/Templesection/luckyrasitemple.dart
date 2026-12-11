import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/function/luckyrasitemple.dart';

class Luckyrasitempleview extends StatefulWidget {
  final int zodiacsign;

  const Luckyrasitempleview({super.key, required this.zodiacsign});

  @override
  _LuckyrasitempleviewState createState() => _LuckyrasitempleviewState();
}

class _LuckyrasitempleviewState extends State<Luckyrasitempleview> {
  String searchQuery = "";
  Luckyrasitemple? godbytemple;
  bool isloading = false;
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
    super.initState();
    setState(() {
      searchQuery = Constants.listRasiMenus[widget.zodiacsign].object;
      print(searchQuery);
    });
    loadfunctions();
    _loadBannerAd();
  }

  Future<void> loadfunctions() async {
    // Load the JSON file from assets
    getAccessstemplemenulist();
    print(widget.zodiacsign);
  }

  getAccessstemplemenulist() async {
    setState(() {
      isloading = true;
    });

    APIServices().getluckyrasitemple().then((response) {
      print("Response: $response");
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey(searchQuery)) {
        Map<String, dynamic> selectedDateData = decodedData[searchQuery];
        print("selectedDateData: $selectedDateData");
        setState(() {
          godbytemple = Luckyrasitemple.fromJson(selectedDateData);

          isloading = false;
        });
        print("godbytemple: $godbytemple");
      } else {
        setState(() {
          godbytemple; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;

    return (Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          "மக்கள் நாட்காட்டி",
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
      // appBar: AppBar(
      //   backgroundColor: AppColor.colorWhite,
      //   shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
      //   surfaceTintColor: AppColor.colorWhite,
      //   elevation: 3,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
      //     onPressed: () {
      //       navigatePop(context);
      //     },
      //   ),
      //   title: Text(
      //     "மக்கள் நாட்காட்டி",
      //     style: AppStyle.txtTitle
      //         .copyWith(fontSize: 20, color: AppColor.colorPrimary),
      //   ),
      //   actions: [
      //     TextButton(
      //       onPressed: _increaseFontSize,
      //       child: const Text(
      //         'A+',
      //         style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
      //       ),
      //     ),
      //     TextButton(
      //       onPressed: _decreaseFontSize,
      //       child: const Text(
      //         'A-',
      //         style: TextStyle(color: AppColor.colorPrimary, fontSize: 18),
      //       ),
      //     ),
      //     // IconButton(
      //     //     onPressed: () async {
      //     //       String formatShareURL =
      //     //           "https://www.readersmenu.com/sani-peyarchi?id=${widget.id}";

      //     //       final imgpath = "assets/images/rasipalan/sanisharebanner.jpg";

      //     //       ByteData bytes = await rootBundle.load(imgpath);
      //     //       Uint8List list = bytes.buffer.asUint8List();
      //     //       final tempDir = await getTemporaryDirectory();
      //     //       final file = await File('${tempDir.path}/sample.png').create();
      //     //       await file.writeAsBytes(list);
      //     //       Share.shareXFiles([XFile(file.path, mimeType: 'image/png')],
      //     //           subject: "மக்கள் நாட்காட்டி",
      //     //           text: Uri.encodeFull(formatShareURL));
      //     //     },
      //     //     icon: Icon(Icons.share, color: AppColor.colorPrimary))
      //   ],
      // ),
      body: isloading
          ? Column(children: [Expanded(child: fullScreenLoader())])
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  formatdescription(context, godbytemple!, screenwidth),
                  const SizedBox(height: 50),
                ],
              ),
            ),
    ));
  }

  formatdescription(
    BuildContext context,
    Luckyrasitemple Templedetails,
    double? width,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 15),
          padding: EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: Color(0xFFEEDBFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColor.colorPrimary.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              Templedetails.rasi!,
              style: GoogleFonts.anekTamil(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: AppColor.colorPrimary,
              ),
            ),
          ),
        ),
        Container(
          height: 200,
          width: width,
          margin: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(Templedetails.imageurl!),
              fit: BoxFit.contain,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        Container(
          width: double.maxFinite,
          margin: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
            color: AppColor.calenderprimay,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(5),
            ),
            border: Border.all(color: AppColor.colorbordercolor, width: 1.0),

            // color: Constants.listColors[index].withOpacity(0.5),
          ),
          padding: const EdgeInsets.only(
            left: 16.0,
            right: 10,
            bottom: 5,
            top: 10,
          ),
          child: appText(
            textAlign: TextAlign.center,
            text: Templedetails.temples,
            style: GoogleFonts.anekTamil(
              fontWeight: FontWeight.w600,
              color: AppColor.colorwhite,
              fontSize: 18,
            ),
          ),
        ),
        Container(
          // height: MediaQuery.of(context).size.height * 0.95,
          // height: 200,
          width: double.maxFinite,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          // padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColor.colorboxcolor,
            border: Border.all(color: AppColor.colorbordercolor, width: 1.0),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(5),
              bottomRight: Radius.circular(5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: Templedetails.description.map<Widget>((timing) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.star, color: AppColor.Sliderbrown, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        timing,
                        style: GoogleFonts.anekTamil(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 15),
        if (_isBannerAdReady && _bannerAd != null)
          Container(
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColor.colorbordercolor, width: 0.5),
              ),
            ),
            child: SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          ),
      ],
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
              style: AppStyle.textStyleSemiBold.copyWith(
                color: AppColor.colorBlack,
                fontSize: _fontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
