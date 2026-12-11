import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Numerlogyview.dart';
import 'package:makkalcalendar/views/lookit/Templesection/parigarangaltemple/parigaratemplelist.dart';

class Numerlogy extends StatefulWidget {
  const Numerlogy({Key? key}) : super(key: key);

  @override
  _NumerlogyState createState() => _NumerlogyState();
}

class _NumerlogyState extends State<Numerlogy> {
  String searchQuery = "";
  String? searchday;
  String? searchalphabetic;
  int? searchdate;
  String? searchmonth;
  final TextEditingController _ttfvale = TextEditingController();
  final List<Menu> menuList = [
    Menu(
      title: "எண்கணிதம் என்றால் என்ன?",
      image: "assets/images/calenderimage/numerlogy.webp",
      object: "aboutnumerlogy",
    ),
    Menu(
      title: "பெயர் எண் பலன்கள்",
      image: "assets/images/calenderimage/namenumerlogy.webp",
      object: "namenumerlogy",
    ),
    Menu(
      title: "பெயர் முதல் எழுத்து பலன்கள்",
      image: "assets/images/calenderimage/abcnumerlogy.webp",
      object: "namefirstletternumerlogy",
    ),
    Menu(
      title: "கைப்பேசி எண் பலன்கள்",
      image: "assets/images/calenderimage/mobilenumber.webp",
      object: "mobilenumbernumerlogy",
    ),
    Menu(
      title: "பிறந்த மாத பலன்கள்",
      image: "assets/images/calenderimage/birthmonth.webp",
      object: "monthnumerlogy",
    ),
    Menu(
      title: "பிறந்த கிழமை பலன்கள்",
      image: "assets/images/calenderimage/daynumerlogy.webp",
      object: "dayaspectnumerlogy",
    ),
    Menu(
      title: "பிறந்த தேதி பலன்கள்",
      image: "assets/images/calenderimage/datenumerlogy.webp",
      object: "birthnumerlogy",
    ),
    Menu(
      title: "வாகன எண் பலன்கள்",
      image: "assets/images/calenderimage/vehiclenumerlogy.webp",
      object: "vehiclenumerlogy",
    ),
  ];

  List<String> days = [
    "ஞாயிற்றுக்கிழமை",
    "திங்கட்கிழமை",
    "செவ்வாய்கிழமை",
    "புதன்கிழமை",
    "வியாழக்கிழமை",
    "வெள்ளிக்கிழமை",
    "சனிக்கிழமை",
  ];
  List<String> months = [
    "ஜனவரி",
    "பிப்ரவரி",
    "மார்ச்",
    "ஏப்ரல்",
    "மே",
    "ஜூன்",
    "ஜூலை",
    "ஆகஸ்ட்",
    "செப்டம்பர்",
    "அக்டோபர்",
    "நவம்பர்",
    "டிசம்பர்",
  ];

  List<String> alphabet = [
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
    "H",
    "I",
    "J",
    "K",
    "L",
    "M",
    "N",
    "O",
    "P",
    "Q",
    "R",
    "S",
    "T",
    "U",
    "V",
    "W",
    "X",
    "Y",
    "Z",
  ];

  // List<String> alphabet =
  //     List.generate(26, (index) => String.fromCharCode(65 + index));

  final List<int> dates = List.generate(31, (index) => index + 1);

  bool isloading = false;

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
    _ttfvale.dispose(); // important
    super.dispose();
  }

  String calculateNameNumerology(String name) {
    Map<String, int> numerologyMap = {
      'A': 1,
      'J': 1,
      'S': 1,
      'B': 2,
      'K': 2,
      'T': 2,
      'C': 3,
      'L': 3,
      'U': 3,
      'D': 4,
      'M': 4,
      'V': 4,
      'E': 5,
      'N': 5,
      'W': 5,
      'F': 6,
      'O': 6,
      'X': 6,
      'G': 7,
      'P': 7,
      'Y': 7,
      'H': 8,
      'Q': 8,
      'Z': 8,
      'I': 9,
      'R': 9,
    };

    int total = 0;

    name = name.toUpperCase().replaceAll(" ", "");

    for (int i = 0; i < name.length; i++) {
      total += numerologyMap[name[i]] ?? 0;
    }

    // Keep result between 1–99
    while (total > 99) {
      total = total.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }

    _ttfvale.clear();

    return total.toString();
  }

  int calculateAlphaNumericNumber(dynamic input) {
    Map<String, int> numerologyMap = {
      'A': 1,
      'J': 1,
      'S': 1,
      'B': 2,
      'K': 2,
      'T': 2,
      'C': 3,
      'L': 3,
      'U': 3,
      'D': 4,
      'M': 4,
      'V': 4,
      'E': 5,
      'N': 5,
      'W': 5,
      'F': 6,
      'O': 6,
      'X': 6,
      'G': 7,
      'P': 7,
      'Y': 7,
      'H': 8,
      'Q': 8,
      'Z': 8,
      'I': 9,
      'R': 9,
    };

    input = input.toUpperCase();
    int total = 0;

    for (int i = 0; i < input.length; i++) {
      String char = input[i];

      if (numerologyMap.containsKey(char)) {
        total += numerologyMap[char]!;
      } else if (RegExp(r'[0-9]').hasMatch(char)) {
        total += int.parse(char);
      }
    }

    while (total > 9) {
      total = total.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }

    return total;
  }

  calculatephonenumner(dynamic input) {
    int total = 0;

    for (int i = 0; i < input.length; i++) {
      String char = input[i];
      total += int.parse(char);
    }
    print(total);

    while (total > 9) {
      total = total.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }
    print(total);

    return total;
  }

  navigationfunction(String data, String type, String title) {
    print(data);
    print(title);
    print(type);
    setState(() {
      searchalphabetic = null;
      searchday = null;
      searchday = null;
      searchmonth = null;
    });

    navigatePush(
      context,
      Numerlogyview(category: type, type: data, pagetitle: title),
    );
  }

  showBottomPopupdialog(
    BuildContext context,
    String type,
    String title,
    String imgurl,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // if you want full height control
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // 🔥 keyboard fix
          ),
          child: Container(
            height: MediaQuery.of(context).size.height / 2,
            // width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(
                  title,
                  style: GoogleFonts.anekTamil(
                    fontSize: 18,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Image.asset(
                  imgurl,
                  // "assets/images/calenderimage/numerlogy.png",
                  height: 100,
                  width: 100,
                ),
                if (type == "namenumerlogy") ...[
                  TextFormField(
                    controller: _ttfvale,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      // label: Text("Mobile Number"),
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

                      hintText: 'Please enter your value',

                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: AppColor.colorbordercolor,
                      ),
                      isDense: true,
                      counterText: "", // 🔥 hide 0/10
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 2,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Name is required';
                      }
                      if (value.length != 10) {
                        return 'Enter a valid Name';
                      }
                      return null;
                    },
                  ),
                ],
                if (type == "vehiclenumerlogy") ...[
                  TextFormField(
                    controller: _ttfvale,

                    // keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      // label: Text("Mobile Number"),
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

                      hintText: 'Please enter your value',

                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: AppColor.colorbordercolor,
                      ),
                      isDense: true,
                      counterText: "", // 🔥 hide 0/10
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 2,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Name is required';
                      }
                      if (value.length != 10) {
                        return 'Enter a valid Name';
                      }
                      return null;
                    },
                  ),
                ],
                if (type == "dayaspectnumerlogy") ...[
                  DropdownButtonFormField2<String>(
                    isExpanded: true,
                    hint: Text(
                      "பிறந்த கிழமை",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                    value: searchday,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                    items: days
                        .map(
                          (y) => DropdownMenuItem<String>(
                            value: y,
                            child: Text(y.toString()),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => searchday = value);
                    },
                    decoration: _decoration(),
                    dropdownStyleData: _dropdownStyle(),
                  ),
                ],
                if (type == "monthnumerlogy") ...[
                  DropdownButtonFormField2<String>(
                    isExpanded: true,
                    hint: Text(
                      "பிறந்த மாதம்",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                    value: searchmonth,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                    items: months
                        .map(
                          (y) => DropdownMenuItem<String>(
                            value: y,
                            child: Text(y.toString()),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => searchmonth = value);
                    },
                    decoration: _decoration(),
                    dropdownStyleData: _dropdownStyle(),
                  ),
                ],
                if (type == "birthnumerlogy") ...[
                  DropdownButtonFormField2<int>(
                    isExpanded: true,
                    hint: Text(
                      "பிறந்த தேதி",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                    value: searchdate,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                    items: dates
                        .map(
                          (y) => DropdownMenuItem<int>(
                            value: y,
                            child: Text(y.toString()),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => searchdate = value);
                    },
                    decoration: _decoration(),
                    dropdownStyleData: _dropdownStyle(),
                  ),
                ],
                if (type == "namefirstletternumerlogy") ...[
                  DropdownButtonFormField2<String>(
                    isExpanded: true,
                    hint: Text(
                      "பெயர் முதல் எழுத்து",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                    value: searchalphabetic,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.colorBlack,
                    ),
                    items: alphabet
                        .map(
                          (y) => DropdownMenuItem<String>(
                            value: y,
                            child: Text(y),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => searchalphabetic = value);
                    },
                    decoration: _decoration(),
                    dropdownStyleData: _dropdownStyle(),
                  ),
                ],
                if (type == "mobilenumbernumerlogy") ...[
                  TextFormField(
                    controller: _ttfvale,
                    maxLength: 10,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      // label: Text("Mobile Number"),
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

                      hintText: 'Please enter your value',

                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: AppColor.colorbordercolor,
                      ),
                      isDense: true,
                      counterText: "", // 🔥 hide 0/10
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 2,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mobile Number required';
                      }
                      if (value.length != 10) {
                        return 'Enter valid 10 digit mobile number';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  hintlabel(type),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.anekTamil(
                    fontSize: 14,
                    color: AppColor.colorBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  // onTap: () {
                  //   if (type == "namenumerlogy") {
                  //     String namedata = calculateNameNumerology(_ttfvale.text);
                  //     navigationfunction(namedata, type, title);
                  //   } else if (type == "namefirstletternumerlogy") {
                  //     navigationfunction(searchalphabetic!, type, title);
                  //   } else if (type == "mobilenumbernumerlogy") {
                  //     int totalvalue = calculatephonenumner(_ttfvale.text);
                  //     navigationfunction(totalvalue.toString(), type, title);
                  //   } else if (type == "monthnumerlogy") {
                  //     navigationfunction(searchmonth!, type, title);
                  //   } else if (type == "dayaspectnumerlogy") {
                  //     navigationfunction(searchday!, type, title);
                  //   } else if (type == "birthnumerlogy") {
                  //     navigationfunction(searchdate.toString(), type, title);
                  //   } else if (type == "vehiclenumerlogy") {
                  //     int result = calculateAlphaNumericNumber(_ttfvale.text);
                  //     navigationfunction(result.toString(), type, title);
                  //   }
                  // },
                  onTap: () {
                    String? result;

                    if (type == "namenumerlogy") {
                      result = calculateNameNumerology(_ttfvale.text);
                    } else if (type == "namefirstletternumerlogy") {
                      result = searchalphabetic;
                    } else if (type == "mobilenumbernumerlogy") {
                      result = calculatephonenumner(_ttfvale.text).toString();
                    } else if (type == "monthnumerlogy") {
                      result = searchmonth;
                    } else if (type == "dayaspectnumerlogy") {
                      result = searchday;
                    } else if (type == "birthnumerlogy") {
                      result = searchdate?.toString();
                    } else if (type == "vehiclenumerlogy") {
                      result = calculateAlphaNumericNumber(
                        _ttfvale.text,
                      ).toString();
                    }

                    /// 🔥 CLEAR ALL VALUES
                    setState(() {
                      searchalphabetic = null;
                      searchday = null;
                      searchmonth = null;
                      searchdate = null;
                      _ttfvale.clear();
                    });

                    /// 🔥 CLOSE BOTTOMSHEET
                    Navigator.pop(context);

                    /// 🔥 NAVIGATE
                    navigationfunction(result!, type, title);
                  },

                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColor.calenderprimay,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: 1,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                    child: Text(
                      "சரி",
                      style: GoogleFonts.anekTamil(
                        fontSize: 15,
                        color: AppColor.colorWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "எண்கணிதம்",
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
      body: isloading
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [fullScreenLoader()],
            )
          : Column(
              children: [
                menuList == 0
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: appText(
                            text: "No Data Found",
                            style: AppStyle.textAppStyle.copyWith(
                              color: AppColor.colorTextMedium,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 15,
                                childAspectRatio: 1.3,
                              ),
                          itemCount: menuList.length,
                          itemBuilder: (context, index) {
                            final item = menuList[index];

                            return InkWell(
                              onTap: () {
                                if (item.object == "aboutnumerlogy") {
                                  navigatePush(
                                    context,
                                    Numerlogyview(
                                      category: item.object,
                                      pagetitle: item.title,
                                      type: "",
                                    ),
                                  );
                                } else {
                                  showBottomPopupdialog(
                                    context,
                                    item.object,
                                    item.title,
                                    item.image,
                                  );
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.0,
                                  vertical: 8.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.colorboxcolor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    width: 1,
                                    color: AppColor.colorbordercolor,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Image.asset(
                                      item.image,
                                      height: 60,
                                      width: 60,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      item.title,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.anekTamil(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                        color: AppColor.colorBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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
    );
  }
}

String hintlabel(String type) {
  switch (type) {
    case "namenumerlogy":
      return "உங்கள் பெயரை ஆங்கிலத்தில் உள்ளீடு செய்யவும்";
    case "namefirstletternumerlogy":
      return "உங்களது பெயர் முதல் எழுத்தை ஆங்கிலத்தில் உள்ளீடு செய்யவும்";
    case "birthnumerlogy":
      return "உங்களது பிறந்த தேதியை உள்ளீடு செய்யவும்";
    case "dayaspectnumerlogy":
      return "உங்களது பிறந்த கிழமையை தேர்வு செய்யவும்";
    case "monthnumerlogy":
      return "உங்களது பிறந்த மாதத்தை தேர்வு செய்யவும்";
    case "mobilenumbernumerlogy":
      return "உங்களது கைபேசி எண்ணை உள்ளீடு செய்யவும்";
    case "vehiclenumerlogy":
      return "உங்களது வாகனத்தின் எண்ணை உள்ளீடு செய்யவும்";
    default:
      return "தகவல் இல்லை";
  }
}

InputDecoration _decoration() {
  return const InputDecoration(
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorGray, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorbordercolor, width: 1),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorRed, width: 1),
    ),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 1),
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
