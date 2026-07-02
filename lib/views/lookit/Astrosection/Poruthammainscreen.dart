import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/rasipalanmodals/Poruthammodal.dart';
import 'package:makkalcalendar/views/lookit/Calender/Subanatakal.dart';

class Poruthammainscreen extends StatefulWidget {
  final String boyname;
  final String girlname;
  final String boystar;
  final String girlstar;

  const Poruthammainscreen(
      {Key? key,
      required this.boyname,
      required this.girlname,
      required this.boystar,
      required this.girlstar})
      : super(key: key);

  @override
  _PoruthammainscreenState createState() => _PoruthammainscreenState();
}

class _PoruthammainscreenState extends State<Poruthammainscreen> {
  bool isloading = false;
  bool splitAnimate = false;
  String menname = "";
  String womenname = "";
  String menstar = "";
  String womenstar = "";
  PoruthamData? poruthamLocalMap;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    menname = widget.boyname;
    womenname = widget.girlname;
    menstar = widget.boystar;
    womenstar = widget.girlstar;

    _fetchRelatedNews();
    // Future.delayed(const Duration(seconds: 1), () {
    //   setState(() {

    //   });
    // });
  }

  Future<void> _fetchRelatedNews() async {
    try {
      setState(() => isloading = true);
      print(
        "${widget.girlstar}${widget.boystar}",
      );
      final dio = Dio();

      final response = await dio.get(
        'https://lookit.mpdatahub.com/mobile/thirumanalist',
        queryParameters: {
          'rasistarwomen': "${widget.girlstar}",
          'rasistarmen': "${widget.boystar}",
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        final list = PoruthamData.fromJson(data['data']);
        print(
          "${widget.girlstar}${widget.boystar}",
        );
        setState(() {
          poruthamLocalMap = list;
          splitAnimate = true;
        });
        // ⏱️ STRICTLY WAIT 6 SECONDS (ANIMATION TIME)
        await Future.delayed(const Duration(seconds: 4));

        if (!mounted) return;
        setState(() {
          isloading = false;
          // 🔥 REMOVE LOADER AFTER 6 SEC
        });
      }
    } catch (e) {
      // setState(() => isloading = false);
      debugPrint('Dio Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      body: CustomScrollView(
        slivers: [
          // 🔹 SLIVER APP BAR
          SliverAppBar(
            // pinned: false,
            // floating: false,
            // expandedHeight: 120,
            backgroundColor: AppColor.colorwhite,
            title: Text(
              "திருமண பொருத்தம்",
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

          // 🔹 BODY
          SliverFillRemaining(
            // hasScrollBody: true,
            child: isloading
                ? Center(
                    child: Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColor.calenderprimay),
                      child: Lottie.asset("assets/lottie/preloaderwedding.json",
                          height: 220, repeat: true),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        tableformat("பெயர்", womenname, menname),
                        SizedBox(
                          height: 15,
                        ),
                        tableoneformat("மணமகளின் ராசி - நட்சத்திரம்",
                            poruthamLocalMap!.rasinamewomen, womenstar),
                        SizedBox(
                          height: 15,
                        ),
                        tableoneformat("மணமகனின் ராசி - நட்சத்திரம்",
                            poruthamLocalMap!.rasinameomen, menstar),
                        SizedBox(
                          height: 15,
                        ),
                        tableformat(
                            "ராசி அதிபதி",
                            poruthamLocalMap!.rasiathipathiwomen ?? "",
                            poruthamLocalMap!.rasiathipathimen),
                        SizedBox(
                          height: 15,
                        ),
                        tableformat(
                            "யோனி Sign",
                            poruthamLocalMap!.yonisignwomen ?? "",
                            poruthamLocalMap!.yonisignmen),
                        SizedBox(
                          height: 15,
                        ),
                        tableformat(
                            "கணப்",
                            poruthamLocalMap!.kanaastrowomen ?? "",
                            poruthamLocalMap!.kanaastromen),
                        SizedBox(
                          height: 15,
                        ),
                        tablestarformat(
                            "பொருத்தம்", poruthamLocalMap!.poruthamScore),
                        SizedBox(
                          height: 15,
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  width: 1, color: AppColor.colorbordercolor),
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  topRight: Radius.circular(10),
                                  bottomLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10))),
                          child: Column(
                            children: [
                              Container(
                                height: 40,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: AppColor.colorbordercolor)),
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(10),
                                      topRight: Radius.circular(10)),
                                  color: AppColor.calenderprimay,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "மேலும் தகவல்கள்",
                                  style: GoogleFonts.anekTamil(
                                      color: AppColor.colorWhite,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15),
                                ),
                              ),
                              ...poruthamLocalMap!.poruthams!
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                final isLast = index ==
                                    poruthamLocalMap!.poruthams!.length - 1;
                                return Column(
                                  children: [
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.name,
                                          style: GoogleFonts.anekTamil(
                                              color: const Color.fromARGB(
                                                  255, 250, 86, 74),
                                              fontWeight: FontWeight.w500,
                                              fontSize: 15),
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Image.asset(
                                          poruthamimage(item.status),
                                          height: 25,
                                          width: 25,
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(15.0),
                                      child: Text(
                                        poruthamtext(item.name),
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.anekTamil(
                                          color: AppColor.colorBlack,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    if (!isLast) dashBoardDivider()
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

Widget tableformat(
  String title,
  String womenvalue1,
  String menvalue2,
) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10))),
    child: Column(
      children: [
        Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(width: 1, color: AppColor.colorbordercolor)),
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            color: AppColor.calenderprimay,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.anekTamil(
                color: AppColor.colorWhite,
                fontWeight: FontWeight.w500,
                fontSize: 15),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                  child: Column(
                children: [
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "மணமகள்",
                    style: GoogleFonts.anekTamil(
                        color: const Color.fromARGB(255, 250, 86, 74),
                        fontWeight: FontWeight.w500,
                        fontSize: 15),
                  ),
                  Text(
                    womenvalue1,
                    style: GoogleFonts.anekTamil(
                        color: AppColor.colorBlack,
                        fontWeight: FontWeight.w400,
                        fontSize: 15),
                  ),
                  SizedBox(
                    height: 5,
                  )
                ],
              )),
              VerticalDivider(
                width: 1,
                color: AppColor.colorbordercolor,
              ),
              Expanded(
                  child: Column(
                children: [
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "மணமகன்",
                    style: GoogleFonts.anekTamil(
                        color: const Color.fromARGB(255, 250, 86, 74),
                        fontWeight: FontWeight.w500,
                        fontSize: 15),
                  ),
                  Text(
                    menvalue2,
                    style: GoogleFonts.anekTamil(
                        color: AppColor.colorBlack,
                        fontWeight: FontWeight.w500,
                        fontSize: 15),
                  ),
                  SizedBox(
                    height: 5,
                  )
                ],
              ))
            ],
          ),
        )
      ],
    ),
  );
}

Widget tableoneformat(
  String title,
  String value1,
  String value2,
) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10))),
    child: Column(
      children: [
        Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(width: 1, color: AppColor.colorbordercolor)),
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            color: AppColor.calenderprimay,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.anekTamil(
                color: AppColor.colorWhite,
                fontWeight: FontWeight.w500,
                fontSize: 15),
          ),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          value1,
          style: GoogleFonts.anekTamil(
              color: const Color.fromARGB(255, 250, 86, 74),
              fontWeight: FontWeight.w500,
              fontSize: 15),
        ),
        Text(
          value2,
          style: GoogleFonts.anekTamil(
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w400,
              fontSize: 15),
        ),
        SizedBox(
          height: 5,
        )
      ],
    ),
  );
}

Widget tablestarformat(
  String title,
  double value1,
) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
        border: Border.all(width: 1, color: AppColor.colorbordercolor),
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10))),
    child: Column(
      children: [
        Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(width: 1, color: AppColor.colorbordercolor)),
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            color: AppColor.calenderprimay,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.anekTamil(
                color: AppColor.colorWhite,
                fontWeight: FontWeight.w500,
                fontSize: 15),
          ),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          poruthamLabel(value1),
          style: GoogleFonts.anekTamil(
              color: const Color.fromARGB(255, 250, 86, 74),
              fontWeight: FontWeight.w500,
              fontSize: 15),
        ),
        dashBoardDivider(),
        SizedBox(
          height: 5,
        ),
        imageStarRating(totalStars: 10, passStars: value1),
        SizedBox(
          height: 5,
        ),
        Text(
          "$value1 / 10 பொருத்தம்",
          style: GoogleFonts.anekTamil(
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w400,
              fontSize: 15),
        ),
        SizedBox(
          height: 5,
        )
      ],
    ),
  );
}

String poruthamimage(String status) {
  switch (status) {
    case "pass":
      return "assets/images/calenderimage/pass.png";
    case "fail":
      return "assets/images/calenderimage/fail.png";
    case "equal":
      return "assets/images/calenderimage/equal.png";
    default:
      return "தகவல் இல்லை";
  }
}

String poruthamLabel(double score) {
  return switch (score) {
    <= 2 => "மிகக் குறைவு",
    <= 4 => "சராசரி",
    <= 6 => "நல்லது",
    <= 8 => "மிக நல்லது",
    <= 10 => "உன்னதம்",
    _ => "தவறான மதிப்பு",
  };
}

String poruthamtext(String poruthamname) {
  switch (poruthamname) {
    case "தினப் பொருத்தம்":
      return "ஓர் பெண்ணின் ஜன்ம நட்சத்திரத்தில் இருந்து ஆணின் ஜன்ம நட்சத்திரம் வரை எண்ணி வரும்போது, 2, 4, 6, 8, 9, 11, 13, 15, 18, 20, 24 ஆக அதன் எண்ணிக்கை இருந்தால், தினப்பொருத்தம் இருக்கிறது என்று பொருள். அசுவினி நட்சத்திரத்துக்கு  2-வது நட்சத்திரம் பரணி, 4-வது நட்சத்திரம் ரோகிணி ஆகியவை பொருத்தமானவை. தினப்பொருத்தம் இருந்தால்தான் தம்பதிகள் மன ஒற்றுமையுடன் வாழ்வார்கள்.";
    case "கணப் பொருத்தம்":
      return "27 நட்சத்திரங்களையும் தேவ கணம், மனித கணம், ராக்ஷஸ கணம் என மூன்றாகப் பிரிக்கலாம். மணமகன், மணமகள் இருவரின் நட்சத்திரங்களும் தேவ கணத்தில் இருந்தால், கணப்பொருத்தம் கன கச்சிதம். இருவரின் நட்சத்திரங்களும் மனித கணத்தில் இருந்தாலும், கணப்பொருத்தம் உண்டு. தேவகணம், மனித கணம் ஆகிய பிரிவில் உள்ள நட்சத்திரங்கள் கொண்ட ஆண், பெண் ஜாதகங்களுக்கும் கணப்பொருத்தம் உண்டு எனலாம்.\n ஆண், பெண் இருவரின் நட்சத்திரங்களும் அசுர கணத்தில் இருந்தால் கணப்பொருத்தம் கிடையாது. தேவ கணம் மனித கண நட்சத்திரங்களுக்கு ராக்ஷஸ கண நட்சத்திரங்கள் பொருத்தமாக இருக்காது.";
    case "மகேந்திரப் பொருத்தம்":
      return "புத்திரப் பாக்கியத்தைக் குறிக்கக்கூடிய பொருத்தம் மகேந்திரப் பொருத்தமாகும். பெண் நட்சத்திரத்திலிருந்து ஆண் நட்சத்திரம் வரை எண்ணி வரும்போது 4, 7, 10, 13, 16, 19, 22, 25 ஆக  அந்த எண்ணிக்கை இருந்தால் மகேந்திரப் பொருத்தம் இருக்கிறதென்று நாம் எடுத்துக்கொள்ள வேண்டும்.";
    case "ஸ்திரி தீர்க்க பொருத்தம்":
      return "பெண்ணின்  ஜன்ம நட்சத்திரத்திலிருந்து ஆணின் ஜன்ம நட்சத்திரம் வரை எண்ணினால், 13-க்கு மேல் இருந்தால் ஸ்திரீ தீர்க்கம் பொருத்தம் இருக்கிறது எனக் கொள்ள வேண்டும்.";
    case "யோனிப் பொருத்தம்":
      return "திருமண வாழ்வில் இணைந்தபின் தம்பதியிடையே நிலவும்  இல்லறம் பற்றி கூறும் பொருத்தம் யோனிப் பொருத்தம். ஒவ்வொருவரின்  நட்சத்திரத்துக்கும் ஒரு விலங்கினம் குறிக்கப்படுகிறது. ஒன்றுக்கு ஒன்று பகை இல்லாத விலங்கினங்களைச் சேர்க்க வேண்டும். இல்லாவிட்டால் அவர்களின் எதிர்கால வாழ்க்கையே கேள்விக்குறியாகிவிடும்.";
    case "வேதப் பொருத்தம்":
      return "வேதப் என்றால் ஒன்றுக்கொன்று எதிரானவை என்று பொருள். பரஸ்பரம் ஒன்றை ஒன்று தாக்கிக்கொள்ளும் தன்மை உள்ளவை.  இதுவும் மிக முக்கியமாகப் பார்க்க வேண்டிய பொருத்தமாகும். எந்த நட்சத்திரத்துக்கு எந்த நட்சத்திரம் வேதை என்பதைத் தெரிந்துகொண்டு அதற்கேற்ப மணமுடிக்க வேண்டும்.";
    case "ரஜ்ஜு பொருத்தம்":
      return "ஒவ்வொரு நட்சத்திரத்துக்கும் ஒரு ரஜ்ஜு உண்டு. இதை கயிறு பொருத்தம் என்றும் கூறுவார்கள். சிரசு ரஜ்ஜு, கண்ட ரஜ்ஜு,  நாபி ரஜ்ஜு, தொடை ரஜ்ஜு,பாத ரஜ்ஜு  என ஐந்து வகை ரஜ்ஜு உண்டு. ஆண், பெண் நட்சத்திரங்கள் ஒரே ரஜ்ஜுவில் இருக்கக்கூடாது.  எனவே,  முக்கியப் பொருத்தமாக ரஜ்ஜு பொருத்தம் பார்க்கப்படுகிறது.";
    case "ராசிப் பொருத்தம்":
      return "பெரும்பாலும் ராசிப் பொருத்தம் மட்டுமே பார்த்து திருமணம் செய்யும் நடைமுறை இன்றளவும் பல குடும்பங்களில் உள்ளது. மணப்பெண்ணின்  ராசியிலிருந்து மணமகனின் ராசி எண்ணிக்கை 2 முதல் 6 வரை இருந்தால் திருமணத்தைத் தவிர்ப்பார்கள். பெண்ணின்  ராசி மேஷம் என்றால், துலாம், விருச்சிகம், தனுசு, மகரம், கும்பம், மீனம் ஆகிய 6 ராசிகளில் அமையும் சித்திரை முதல் ரேவதி வரையிலான நட்சத்திரங்களுக்கு ராசிப் பொருத்தம் உண்டு.";
    case "ராசி அதிபதி பொருத்தம்":
      return "ஒவ்வொரு ராசிக்கும் ஒவ்வொரு கிரகம் அதிபதியாகத் திகழ்கின்றார். நவகிரகங்களில் ராகு, கேது தவிர்த்து மீதமுள்ள 7 கிரகங்களும், 12 ராசிகளுக்கும் அதிபதிகளாகத் திகழ்கின்றனர். இந்த கிரகங்கள்  ஒருவருக்கொருவர் நட்பு, சமநிலை, பகை என்னும் மூன்று நிலைகளில் இருப்பார்கள்.\n ஆணின் ராசி அதிபதியும் பெண்ணின் ராசி அதிபதியும்  நட்பு  அல்லது சம நிலை என்னும் அளவில் அவர்களின் உறவு இருக்க வேண்டும். இப்படி இருந்தால் திருமணப் பொருத்தம் உண்டு.\n ஆணின் ராசி அதிபதியும் பெண்ணின் ராசி அதிபதியும் பகை, நட்பு என்ற நிலையும் சம நிலை பகை என்றாலும் ராசி அதிபதி பொருத்தம் கிடையாது.";
    case "வசியப் பொருத்தம்":
      return "திருமணப் பொருத்தம் பார்க்கும்போது வசியப் பொருத்தம் பார்ப்பது ஒரு குறிப்பிடத்தக்க அம்சமாகும். ஆண், பெண் இருவரும் ஒருவரை மற்றவர் அனுசரித்துச் செல்லும் மனோபாவத்துக்குக் காரணமாக அமையும். மேஷத்துக்கு சிம்மம், விருச்சிகமும் ரிஷபத்துக்கு கடகம், துலாமும் மிதுனத்துக்கு கன்னியும் கடகத்துக்கு விருச்சிகம், தனுசும் சிம்மத்துக்கு மகரமும் கன்னிக்கு ரிஷபமும், மீனமும் துலாமுக்கு மகரமும் விருச்சிகத்துக்கு கடகம், கன்னியும் தனுசு -  மீனம் \n மகரத்துக்கு கும்பமும் கும்பத்துக்கு மீனமும் மீனத்துக்கு மகரமும் வசியப் பொருத்தம் உள்ளவை.";
    case "நாடி பொறுத்தம்":
      return "இந்த பொருத்தம் இருந்தால் தான் நம் வம்சம் விருத்தியாகி, வாழையடி வாழையாக குடும்பம் தழைக்கும் என நம்பப்படுகின்றது.";
    case "வர்ணப் பொறுத்தம்":
      return "திருமணத்திற்கு பின் தம்பதியினரின் வம்ச விருத்தி நிறைவு பெறுமா என்று கணிப்பது தான் இந்த பொருத்தம். \n விருட்சம் என்பது மரத்தை குறிக்கிறது. ஒரு வம்சம் என்பது ஆல மரத்தை போல வளருமா என்பதை கண்டறியும் பொருத்தமே இந்த விருட்ச பொருத்தம். ஒவ்வொரு நட்சத்திரத்திற்கும் ஒவ்வொரு மரமானது குறிப்பிடப்பட்டிருக்கிறது. மணமக்களின் நட்சத்திரத்தை வைத்து கணிக்கும் பொழுது கிடைக்கும் மரமானது பால் மரமாக இருந்தால் விருட்சப் பொருத்தம் பொருந்தி உள்ளது என்று அர்த்தம். இதனை மரப்பொருத்தம் என்றும் குறிப்பிடலாம்.";
    default:
      return "தகவல் இல்லை";
  }
}

Widget imageStarRating({
  required int totalStars,
  required double passStars,
  double size = 26,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(totalStars, (index) {
      final isPass = index < passStars;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Image.asset(
          isPass
              ? "assets/images/calenderimage/star-filled.png"
              : "assets/images/calenderimage/star-empty.png",
          width: size,
          height: size,
        ),
      );
    }),
  );
}
