import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Poruthammainscreen.dart';

class Marriagenatchathiram extends StatefulWidget {
  const Marriagenatchathiram({Key? key}) : super(key: key);

  @override
  _MarriagenatchathiramState createState() => _MarriagenatchathiramState();
}

class _MarriagenatchathiramState extends State<Marriagenatchathiram> {
  final TextEditingController _ttfmenname = TextEditingController();
  final TextEditingController _ttfwomenname = TextEditingController();
  String? selectedwomenstar;
  String? selectedmenstar;
  final _loginFormKey = GlobalKey<FormState>();
  List<String> NakshatraList = [
    "அஸ்வினி",
    "பரணி",
    "கார்த்திகை-1ம்-பாதம்",
    "கார்த்திகை-2ம்-பாதம்",
    "கார்த்திகை-3ம்-பாதம்",
    "கார்த்திகை-4ம்-பாதம்",
    "ரோகிணி",
    "மிருகசீரிடம்-1ம்-பாதம்",
    "மிருகசீரிடம்-2ம்-பாதம்",
    "மிருகசீரிடம்-3ம்-பாதம்",
    "மிருகசீரிடம்-4ம்-பாதம்",
    "திருவாதிரை",
    "புனர்பூசம்-1ம்-பாதம்",
    "புனர்பூசம்-2ம்-பாதம்",
    "புனர்பூசம்-3ம்-பாதம்",
    "புனர்பூசம்-4ம்-பாதம்",
    "பூசம்",
    "ஆயிலியம்",
    "மகம்",
    "பூரம்",
    "உத்தரம்-1ம்-பாதம்",
    "உத்தரம்-2ம்-பாதம்",
    "உத்தரம்-3ம்-பாதம்",
    "உத்தரம்-4ம்-பாதம்",
    "அஸ்தம்",
    "சித்திரை-1ம்-பாதம்",
    "சித்திரை-2ம்-பாதம்",
    "சித்திரை-3ம்-பாதம்",
    "சித்திரை-4ம்-பாதம்",
    "சுவாதி",
    "விசாகம்-1ம்-பாதம்",
    "விசாகம்-2ம்-பாதம்",
    "விசாகம்-3ம்-பாதம்",
    "விசாகம்-4ம்-பாதம்",
    "அனுஷம்",
    "கேட்டை",
    "மூலம்",
    "பூராடம்",
    "உத்திராடம்-1ம்-பாதம்",
    "உத்திராடம்-2ம்-பாதம்",
    "உத்திராடம்-3ம்-பாதம்",
    "உத்திராடம்-4ம்-பாதம்",
    "திருவோணம்",
    "அவிட்டம்-1ம்-பாதம்",
    "அவிட்டம்-2ம்-பாதம்",
    "அவிட்டம்-3ம்-பாதம்",
    "அவிட்டம்-4ம்-பாதம்",
    "சதயம்",
    "பூரட்டாதி-1ம்-பாதம்",
    "பூரட்டாதி-2ம்-பாதம்",
    "பூரட்டாதி-3ம்-பாதம்",
    "பூரட்டாதி-4ம்-பாதம்",
    "உத்திரட்டாதி",
    "ரேவதி",
  ];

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
    _loadBannerAd();
    super.initState();
  }

  @override
  void dispose() {
    _ttfmenname.dispose();
    _ttfwomenname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "திருமண பொருத்தம்",
          style: GoogleFonts.anekTamil(
            color: AppColor.colorBlack,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        leading: IconButton(
          icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          onPressed: () {
            Navigator.pop(context);
            // Your cancel action
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _loginFormKey,
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: 20),
                padding: EdgeInsets.all(2),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColor.colorboxcolor,
                  border: Border.all(
                    width: 1,
                    color: AppColor.colorbordercolor,
                  ),
                ),
                child: Text(
                  "*தகவல்களை உள்ளிட்டு தமிழில் திருமணப் பொருத்தத்தை சில வினாடிகளில் கணிக்கலாம்.*",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.anekTamil(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColor.colorBlack,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Container(
                height: 210,
                width: double.maxFinite,
                margin: EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      "assets/images/calenderimage/womenstar.webp",
                    ),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    width: 1,
                    color: AppColor.colorbordercolor,
                  ),
                  color: AppColor.colorAppHint,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      "மணமகள்",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anekTamil(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorwhite,
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: TextFormField(
                        controller: _ttfwomenname,
                        decoration: const InputDecoration(
                          // label: Text("Name"),
                          fillColor: Colors.white,
                          filled: true,
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          errorStyle: TextStyle(color: AppColor.colorwhite),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorGray,
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorbordercolor,
                              width: 1,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorRed,
                              width: 1,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(),
                          hintText: 'மணமகள் பெயரை உள்ளிடவும்',
                          hintStyle: TextStyle(
                            color: AppColor.colorbordercolor,
                            fontSize: 11,
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 15,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'மணமகள் பெயரை உள்ளிடவும்';
                          }
                          if (value.length < 3) {
                            return 'Enter valid name';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: DropdownButtonFormField2<String>(
                        isExpanded: true,
                        hint: Text(
                          "மணமகள் நட்சத்திரத்தை தேர்வு செய்யவும்",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                        value: selectedwomenstar,
                        items: NakshatraList.map(
                          (m) => DropdownMenuItem<String>(
                            value: m,
                            child: Text(m),
                          ),
                        ).toList(),
                        onChanged: (value) {
                          setState(() => selectedwomenstar = value);
                        },
                        decoration: _decoration(),
                        dropdownStyleData: _dropdownStyle(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'நட்சத்திரத்தை தேர்வு செய்யவும்';
                          }

                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Container(
                height: 210,
                width: double.maxFinite,
                margin: EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      "assets/images/calenderimage/menstar.webp",
                    ),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    width: 1,
                    color: AppColor.colorbordercolor,
                  ),
                  color: AppColor.colorAppHint,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      "மணமகன்",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anekTamil(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorwhite,
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: TextFormField(
                        controller: _ttfmenname,
                        decoration: const InputDecoration(
                          // label: Text("Name"),
                          fillColor: Colors.white,
                          filled: true,
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorGray,
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorbordercolor,
                              width: 1,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColor.colorRed,
                              width: 1,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(),
                          hintText: 'மணமகன் பெயரை உள்ளிடவும்',
                          errorStyle: TextStyle(color: AppColor.colorwhite),
                          hintStyle: TextStyle(
                            color: AppColor.colorbordercolor,
                            fontSize: 11,
                          ),

                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 15,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'மணமகன் பெயரை உள்ளிடவும்';
                          }
                          if (value.length < 3) {
                            return 'Enter valid name';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: DropdownButtonFormField2<String>(
                        isExpanded: true,
                        hint: Text(
                          "மணமகன் நட்சத்திரத்தை தேர்வு செய்யவும்",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppColor.colorbordercolor,
                          ),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.colorBlack,
                        ),
                        value: selectedmenstar,
                        items: NakshatraList.map(
                          (m) => DropdownMenuItem<String>(
                            value: m,
                            child: Text(m),
                          ),
                        ).toList(),
                        onChanged: (value) {
                          setState(() => selectedmenstar = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'நட்சத்திரத்தை தேர்வு செய்யவும்';
                          }

                          return null;
                        },
                        decoration: _decoration(),
                        dropdownStyleData: _dropdownStyle(),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50),
              GestureDetector(
                onTap: () {
                  if (_loginFormKey.currentState!.validate()) {
                    navigatePushReplacement(
                      context,
                      Poruthammainscreen(
                        boyname: _ttfmenname.text,
                        girlname: _ttfwomenname.text,
                        boystar: selectedmenstar!,
                        girlstar: selectedwomenstar!,
                      ),
                    );
                  }
                },
                child: Container(
                  width: double.maxFinite,
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 1,
                      color: AppColor.colorbordercolor,
                    ),
                    color: AppColor.calenderprimay,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "பொருத்தம் பார்க்க",
                    style: GoogleFonts.anekTamil(
                      color: AppColor.colorwhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
                      top: BorderSide(
                        color: AppColor.colorbordercolor,
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  ),
                ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration() {
    return const InputDecoration(
      fillColor: Colors.white,
      filled: true,
      errorStyle: TextStyle(color: AppColor.colorwhite),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColor.colorGray, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(
          color: AppColor.colorbordercolor,
          width: 1,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColor.colorRed, width: 1),
      ),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 1),
    );
  }

  DropdownStyleData _dropdownStyle() {
    return DropdownStyleData(
      maxHeight: 250,
      elevation: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColor.colorboxcolor,
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
      ),
      offset: const Offset(-20, 0),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(40),
        thickness: MaterialStateProperty.all(6),
        thumbVisibility: MaterialStateProperty.all(true),
      ),
    );
  }
}
