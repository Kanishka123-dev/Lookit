import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/WidgetCustomCalender.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/Rasipalanmodal.dart';
import 'package:makkalcalendar/services/notification_list_page.dart';
import 'package:makkalcalendar/views/lookit/Lookithome.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Dailyrasiviews.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Pothupalantype.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasitypelist.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/peyarchiviewscreen.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/sanipeyarchi.dart';
import 'package:path/path.dart';

class Rasipalanmain extends StatefulWidget {
  const Rasipalanmain({Key? key}) : super(key: key);

  @override
  _RasipalanmainState createState() => _RasipalanmainState();
}

class _RasipalanmainState extends State<Rasipalanmain> {
  String currentTime =
      DateFormat(AppDateUtils.DatePattern10).format(DateTime.now());
  // "2025-12-08";
  String duration = "daily";
  List<Rasiid> rasidata = [];
  Rasiid? rasidatamain;
  int intinitailindex = 0;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      getAccessvideos(duration, currentTime);
    });
  }

  getAccessvideos(
    String duration,
    String date,
  ) async {
    setState(() {
      isLoading = true;
    });
    print("function triggered $duration $date");

    await APIServices()
        .getAccessrasipalandailyapi(duration, date)
        .then(((value) {
      if (value.status == "200") {
        setState(() {
          rasidata = value.data!;
          rasidatamain = rasidata[intinitailindex];
          isLoading = false;
          print(rasidata.length);
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }));

    // final response =
    //     await APIServices().getAccessrasipalandailyapi(duration, date);
    // if (!mounted) return;
    // print(response.data!.length);

    // setState(() {
    //   rasidata = response.data!;
    //   rasidatamain = rasidata[intinitailindex];
    //   isLoading = false;
    //   print(rasidata.length);
    // });
  }

  @override
  Widget build(BuildContext context) {
    final screenwidth = MediaQuery.of(context).size.width;
    final screenheight = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF061129),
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
        centerTitle: false,
        title: Text(
          "ராசி பலன்கள்",
          style: GoogleFonts.anekTamil(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.colorWhite),
        ),
        actions: [
          InkWell(
              onTap: () {
                // Handle notification tap
                navigatePush(context, const NotificationListPage());
              },
              child: NotificationIcon()),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            loadsivacontainer(context, screenwidth),
            loadstarsection(
                context, "assets/images/rasi/rasi/starrasi.webp", "rasicommon"),
            loadgridsection(context),
            loadstarsection(context, "assets/images/rasi/rasi/sanicommon.webp",
                "sanicommon"),
            SizedBox(height: 50)
            // formatDurationCard(context)
          ],
        ),
      ),
    );
  }

  loadgridsection(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 180,
            width: double.maxFinite,
            decoration: BoxDecoration(
                image: DecorationImage(
              image: AssetImage(AppImage.lookitsanicontainer),
              fit: BoxFit.cover,
            )),
          ),
          Stack(
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              InkWell(
                                onTap: () {
                                  navigatePush(
                                      context,
                                      Peyarchiviewscreen(
                                          pagetitle: "சனி பிரவேச காலகட்டங்கள்",
                                          objectName: "sanirasi"));
                                },
                                child: formatgridtopbox(
                                    "assets/images/rasi/rasi/sanipeyarchi4.webp",
                                    "சனி பிரவேச\nகாலகட்டங்கள்",
                                    Color.fromARGB(255, 39, 40, 59),
                                    "weekly",
                                    isleft: true),
                              ),
                              // BOTTOM RIGHT EXACT POSITION
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 35,
                                  height: 35,
                                  decoration: const BoxDecoration(
                                    border: Border(
                                        left: BorderSide(
                                            width: 2,
                                            color: AppColor.colorbordercolor),
                                        top: BorderSide(
                                            width: 2,
                                            color: AppColor.colorbordercolor)),
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(120),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              InkWell(
                                onTap: () {
                                  navigatePush(
                                      context,
                                      Peyarchiviewscreen(
                                          pagetitle:
                                              "சனி பகவான் பிரவேச தேதிகள் வேறுபட்ட நட்சத்திரங்களில்",
                                          objectName: "sanistar"));
                                },
                                child: formatgridtopbox(
                                  "assets/images/rasi/rasi/sanipeyarchi3.webp",
                                  "சனி பகவான்\nபிரவேச தேதிகள்\nவேறுபட்ட\nநட்சத்திரங்களில்",
                                  Color.fromARGB(255, 39, 40, 59),
                                  "weekly",
                                ),
                              ),
                              Positioned(
                                  bottom: 0,
                                  left: 0,
                                  child: Container(
                                    width: 35,
                                    height: 35,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                          right: BorderSide(
                                              width: 2,
                                              color: AppColor.colorbordercolor),
                                          top: BorderSide(
                                              width: 2,
                                              color:
                                                  AppColor.colorbordercolor)),
                                      borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(120),
                                      ),
                                    ),
                                  ))
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Stack(
                              children: [
                                InkWell(
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        Peyarchiviewscreen(
                                            pagetitle:
                                                "2025 - 2028 ராகு/கேது பகவானின் பிரவேசம்",
                                            objectName: "saniragukedhustar"));
                                  },
                                  child: formatgridbottmbox(
                                      "assets/images/rasi/rasi/sanipeyarchi1.webp",
                                      "2025 - 2028\nராகு/கேது\nபகவானின் பிரவேசம்",
                                      Color.fromARGB(255, 39, 40, 59),
                                      "weekly",
                                      isleft: true),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 35,
                                    height: 35,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                          left: BorderSide(
                                              width: 2,
                                              color: AppColor.colorbordercolor),
                                          bottom: BorderSide(
                                              width: 2,
                                              color:
                                                  AppColor.colorbordercolor)),
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(120),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )),
                      ),
                      Expanded(
                        child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Stack(
                              children: [
                                InkWell(
                                  onTap: () {
                                    navigatePush(
                                        context,
                                        Peyarchiviewscreen(
                                            pagetitle:
                                                "2025-2028 காலகட்டத்தில் குரு பகவானின் பிரவேசம்",
                                            objectName: "sanigurustar"));
                                  },
                                  child: formatgridbottmbox(
                                    "assets/images/rasi/rasi/sanipeyarchi2.webp",
                                    "2025-2028\nகாலகட்டத்தில்\nகுரு பகவானின்\nபிரவேசம்",
                                    Color.fromARGB(255, 39, 40, 59),
                                    "weekly",
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Container(
                                    width: 35,
                                    height: 35,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                          right: BorderSide(
                                              width: 2,
                                              color: AppColor.colorbordercolor),
                                          bottom: BorderSide(
                                              width: 2,
                                              color:
                                                  AppColor.colorbordercolor)),
                                      borderRadius: BorderRadius.only(
                                        bottomRight: Radius.circular(120),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )),
                      ),
                    ],
                  ),
                ],
              ),
              // Positioned(
              //   bottom: 158,
              //   left: 143,
              //   child: Lottie.asset("assets/lottie/chakra.json",
              //       height: 75, width: 75, repeat: true, reverse: true
              //       // reverse: true,
              //       ),
              // )
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, 0), // exact center of grid
                  child: IgnorePointer(
                    child: Lottie.asset(
                      "assets/lottie/chakra.json",
                      height: 75,
                      width: 75,
                      repeat: true,
                      reverse: true,
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  loadstarsection(BuildContext context, String image, String object) {
    return GestureDetector(
      onTap: () {
        if (object == "rasicommon") {
          navigatePush(
              context,
              Pothupalantype(
                title: "பொதுப்பலன்",
                object: "rasicommon",
              ));
        } else if (object == "sanicommon") {
          navigatePush(context, Sanipeyarchi(id: 0));
          // navigatePush(
          //     context,
          //     Rasitypelist(
          //       pagetitle: "சனிப்பெயர்ச்சி பலன்",
          //       Rasitypelist3: "sani",
          //     ));
        }
      },
      child: Container(
        height: 200,
        width: double.infinity,
        padding: EdgeInsets.all(8.0),
        child: Image.asset(image),
      ),
    );
  }

  loadsivacontainer(BuildContext context, double screenwigth) {
    final rasiCount = rasidata.length;

    return Container(
      color: Color(0xFF061129),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 180,
            width: double.maxFinite,
            decoration: BoxDecoration(
                image: DecorationImage(
              image: AssetImage(AppImage.lookitrasicontainer),
              fit: BoxFit.cover,
            )),
            alignment: Alignment.centerRight,
            child: Container(
              margin: EdgeInsets.only(right: 10),
              child: Lottie.asset("assets/lottie/chakra.json",
                  height: 150, width: 150, reverse: true
                  // reverse: true,
                  ),
            ),
          ),
          isLoading
              ? Container(
                  height: 250,
                  width: 250,
                  child: Center(
                      child: Lottie.asset("assets/lottie/rasipalanloading.json",
                          width: MediaQuery.of(context).size.width * 0.50,
                          height: MediaQuery.of(context).size.width * 0.50,
                          repeat: false)))
              : rasidata.isEmpty
                  ? Container(
                      height: screenwigth * 0.60,
                      width: screenwigth * 0.80,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                                height: 150,
                                width: 150,
                                child: Center(
                                    child: Lottie.asset(
                                        "assets/lottie/Astrologyold.json",
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.50,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.50,
                                        repeat: false))),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Text(
                              "🌟 இன்றைய ராசிபலன் தகவல் இல்லை 🌟",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.anekTamil(
                                fontSize: 12,
                                height: 1.3,
                                color: AppColor.colorwhite,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                          color: Color(0xFFF6F6F6),
                          borderRadius: BorderRadius.circular(12)),
                      margin: EdgeInsets.symmetric(
                          horizontal: 25.0, vertical: 10.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 40,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(10.0),
                                  topRight: Radius.circular(10.0)),
                              color: Color(0xFF024173F),
                            ),
                            child: Center(
                              child: Text(
                                "இன்றைய ராசிபலன்",
                                style: GoogleFonts.anekTamil(
                                    fontSize: 15,
                                    color: AppColor.colorwhite,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          Container(
                            height: 40,
                            width: double.infinity,
                            color: Color(0xFFF6EED9),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  formatImage(
                                    rasidata[selectedIndex].rasiId!,
                                  ),
                                  height: 30,
                                  width: 30,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  rasidata[selectedIndex].name!,
                                  style: GoogleFonts.anekTamil(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(
                                        0xFF810302,
                                      )),
                                )
                              ],
                            ),
                          ),

                          // LEFT/RIGHT CURVE
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: 150,
                                width: double.infinity,
                                color: Color(0xFFF6F6F6),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 46,
                                      width: 25,
                                      decoration: BoxDecoration(
                                        color: AppColor.calenderprimay,
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                          right: Radius.circular(200),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        rasidata[selectedIndex].summary!,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.anekTamil(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 46,
                                      width: 25,
                                      decoration: BoxDecoration(
                                        color: AppColor.calenderprimay,
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                          left: Radius.circular(200),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                left: -19,
                                top: 54,
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedIndex =
                                          (selectedIndex - 1 + rasiCount) %
                                              rasiCount;
                                    });
                                  },
                                  child: Container(
                                    height: 42,
                                    width: 42,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFFF6F6F6),
                                        border: Border.all(
                                            color: AppColor.colorbordercolor,
                                            width: 1.0)),
                                    padding: EdgeInsets.all(8.0),
                                    // alignment: Alignment.centerRight,
                                    child:
                                        Image.asset(AppImage.lookitleftarrow),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -19,
                                top: 54,
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedIndex =
                                          (selectedIndex + 1 - rasiCount) %
                                              rasiCount;
                                    });
                                  },
                                  child: Container(
                                    height: 42,
                                    width: 42,
                                    padding: EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFFF6F6F6),
                                        border: Border.all(
                                            color: AppColor.colorbordercolor,
                                            width: 1.0)),
                                    child: Center(
                                        child: Image.asset(
                                            AppImage.lookitrightarrow)),
                                  ),
                                ),
                              )
                            ],
                          ),

                          // BOTTOM STRIP
                          Container(
                            // height: 40,
                            width: double.infinity,
                            decoration: BoxDecoration(
                                color: Color(0xFFF6F6F6),
                                borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(10.0),
                                    bottomRight: Radius.circular(10.0))),
                            child: Center(
                              child: InkWell(
                                onTap: () {
                                  navigatePush(
                                      context,
                                      Dailyrasiviews(
                                        data: rasidata[selectedIndex],
                                        date: currentTime,
                                      ));
                                },
                                child: Container(
                                  margin: EdgeInsets.only(
                                    bottom: 10.0,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.0, horizontal: 5.0),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(
                                          width: 1,
                                          color: AppColor.colorbordercolor),
                                      color: Color(0xFF810302)),
                                  child: Text(
                                    "மேலும் விவரங்கள்",
                                    style: GoogleFonts.anekTamil(
                                        fontSize: 11,
                                        color: AppColor.colorwhite,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
          formatDurationCard(context),
        ],
      ),
    );
  }
}

String formatImage(String rasi) {
  switch (rasi.toLowerCase()) {
    case "1": // Aries
      return "assets/images/rasi/rasi/mesam.webp";
    case "2": // Taurus
      return "assets/images/rasi/rasi/risabam.webp";
    case "3": // Gemini
      return "assets/images/rasi/rasi/mithunam.webp";
    case "4": // Cancer
      return "assets/images/rasi/rasi/kadakam.webp";
    case "5": // Leo
      return "assets/images/rasi/rasi/simmam.webp";
    case "6": // Virgo
      return "assets/images/rasi/rasi/kanni.webp";
    case "7": // Libra
      return "assets/images/rasi/rasi/thulam.webp";
    case "8": // Scorpio
      return "assets/images/rasi/rasi/virichikam.webp";
    case "9": // Sagittarius
      return "assets/images/rasi/rasi/dhanushu.webp";
    case "10": // Capricorn
      return "assets/images/rasi/rasi/magaram.webp";
    case "11": // Aquarius
      return "assets/images/rasi/rasi/kumbam.webp";
    case "12": // Pisces
      return "assets/images/rasi/rasi/meenam.webp";

    default:
      return "assets/images/rasi/rasi/default.webp"; // fallback
  }
}

Widget formatDurationCard(BuildContext context) {
  return Container(
      color: Color(0xFF061129),
      // margin: EdgeInsets.symmetric(),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                navigatePush(
                  context,
                  Rasitypelist(
                    pagetitle: "வார ராசிபலன்",
                    Rasitypelist3: "weekly",
                  ),
                );
              },
              child: formatCard(
                "assets/images/rasi/rasi/weeklybanner.webp",
                "வார\nராசிபலன்",
                const Color(0xFF4C1A5B),
                "weekly",
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: () {
                navigatePush(
                  context,
                  Rasitypelist(
                    pagetitle: "மாத ராசிபலன்",
                    Rasitypelist3: "monthly",
                  ),
                );
              },
              child: formatCard(
                "assets/images/rasi/rasi/monthlybanner.webp",
                "மாத\nராசிபலன்",
                const Color(0xFF5C2C2C),
                "monthly",
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: () {
                navigatePush(
                  context,
                  Rasitypelist(
                    pagetitle: "வருட ராசிபலன்",
                    Rasitypelist3: "yearly",
                  ),
                );
              },
              child: formatCard(
                "assets/images/rasi/rasi/yearlybanner.webp",
                "வருட\nராசிபலன்",
                const Color(0xFF1C498F),
                "yearly",
              ),
            ),
          ),
        ],
      ));
}

Widget formatCard(String image, String text, Color color, String duration) {
  return Container(
    height: 140, // adjust as needed
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
      border: Border.all(width: 1, color: AppColor.colorbordercolor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // IMAGE HEADER
        Container(
          height: 80,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            image: DecorationImage(
              image: AssetImage(image),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // TEXT OR DATA AREA
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10))),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 14,
                color: AppColor.colorwhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget formatgridbottmbox(
    String image, String text, Color color, String duration,
    {bool isleft = false, bool isright = false}) {
  return Container(
    height: 180, // adjust as needed
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: Colors.white,
      border: Border.all(width: 2, color: AppColor.colorbordercolor),
      // boxShadow: [
      //   BoxShadow(
      //     color: Colors.black.withOpacity(0.1),
      //     blurRadius: 6,
      //     offset: const Offset(0, 3),
      //   ),
      // ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // IMAGE HEADER

        // TEXT OR DATA AREA
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
            alignment: isleft ? Alignment.center : Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 11,
                color: AppColor.colorwhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(13),
                bottomRight: Radius.circular(13)),
            image: DecorationImage(
              image: AssetImage(image),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget formatgridtopbox(String image, String text, Color color, String duration,
    {bool isleft = false, bool isright = false}) {
  return Container(
    height: 180,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      border: Border.all(width: 2, color: AppColor.colorbordercolor),
      color: Colors.white,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            image: DecorationImage(
              image: AssetImage(image),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // TEXT OR DATA AREA
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
            alignment: isleft ? Alignment.center : Alignment.center,
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10))),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.anekTamil(
                fontSize: 11,
                color: AppColor.colorwhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
