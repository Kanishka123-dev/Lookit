import 'dart:convert';

import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'Core/res/AppColor.dart';
import 'Core/res/AppStyle.dart';
import 'onboard/LoginScreen.dart';

class Invitebonus extends StatefulWidget {
  const Invitebonus({super.key});

  @override
  _InvitebonusState createState() => _InvitebonusState();
}

class _InvitebonusState extends State<Invitebonus> {
  List<Map<String, dynamic>> coupons = [];

  @override
  void initState() {
    super.initState();
  }

  void _sharewhatsappReferralCode(String referralCode) async {
    final encodedReferralCode = Uri.encodeComponent(referralCode);
    final whatsbaseURL = 'https://api.whatsapp.com/send?text='
        'https://play.google.com/store/apps/details?id=com.makkal.calendar%0A'
        'நான் சமீபத்தில் இந்த செயலியைப் பயன்படுத்தி மிகவும் நல்ல அனுபவத்தைப் பெற்றேன். '
        'எனக்கு மிகவும் பயனுள்ளதாகவும் எளிமையாகவும் இருந்தது.அதில் உள்ள அம்சங்கள் எளிய நடைமுறையில் அமைகின்றன. '
        'உங்கள் அனுபவத்தை மேம்படுத்த, தயவுசெய்து என் பரிந்துரை குறியீட்டைப் பயன்படுத்துங்கள்: '
        '$encodedReferralCode';
    void launchURL(String url) async {
      if (await canLaunch(url)) {
        await launch(url);
      } else {
        throw 'Could not launch $url';
      }
    }

    launchURL(whatsbaseURL);
  }

  void _sharefbReferralCode(String referralCode) async {
    final encodedReferralCode = Uri.encodeComponent(referralCode);

    final facebookUrl =
        'https://www.facebook.com/sharer/sharer.php?u=https://play.google.com/store/apps/details?id=com.makkal.calendar&pcampaignid=web_share&quote=நான் சமீபத்தில் இந்த செயலியைப் பயன்படுத்தி மிகவும் நல்ல அனுபவத்தைப் பெற்றேன். எனக்கு மிகவும் பயனுள்ளதாகவும் எளிமையாகவும் இருந்தது.அதில் உள்ள அம்சங்கள் எளிய நடைமுறையில் அமைகின்றன. உங்கள் அனுபவத்தை மேம்படுத்த, தயவுசெய்து என் பரிந்துரை குறியீட்டைப் பயன்படுத்துங்கள்:  $encodedReferralCode';
    void launchURL(String url) async {
      if (await canLaunch(url)) {
        await launch(url);
      } else {
        throw 'Could not launch $url';
      }
    }

    launchURL(facebookUrl);
  }

  void _shareteleReferralCode(String referralCode) async {
    final encodedReferralCode = Uri.encodeComponent(referralCode);

    final telegramUrl =
        'https://t.me/share/url?url=https://play.google.com/store/apps/details?id=com.makkal.calendar&pcampaignid=web_share&text=நான் சமீபத்தில் இந்த செயலியைப் பயன்படுத்தி மிகவும் நல்ல அனுபவத்தைப் பெற்றேன். எனக்கு மிகவும் பயனுள்ளதாகவும் எளிமையாகவும் இருந்தது.அதில் உள்ள அம்சங்கள் எளிய நடைமுறையில் அமைகின்றன. உங்கள் அனுபவத்தை மேம்படுத்த, தயவுசெய்து என் பரிந்துரை குறியீட்டைப் பயன்படுத்துங்கள்:  $encodedReferralCode';

    void launchURL(String url) async {
      if (await canLaunch(url)) {
        await launch(url);
      } else {
        throw 'Could not launch $url';
      }
    }

    launchURL(telegramUrl);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: Container(
        decoration: BoxDecoration(
          color: AppColor.colorWhite,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
        ),
        padding: const EdgeInsets.only(left: 20, right: 20),
        alignment: Alignment.center,
        child: Column(
          children: [
            SizedBox(height: 16),
            Text(
              'தங்கள் நண்பர்களை எங்கள் செயலியை பயன்படுத்த அழைக்க, கீழே உள்ள படிகளைப் பின்பற்றுங்கள்',
              style: TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child:
               DottedBorder(
                
                options: RoundedRectDottedBorderOptions(
                  radius: Radius.circular(5),
                  color: AppColor.colorBlack, // Border color
                  strokeWidth: 1, // Border thickness
                  dashPattern: [8, 3], // 8px dash, 4px gap = dashed effect
                ),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'உங்கள் பரிந்துரை குறியீடு',
                            style: TextStyle(
                              fontFamily: 'Bamini, Sans-serif',
                              color: AppColor.colorPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 9.0,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            Constants.strReferralCode,
                            style: const TextStyle(
                              fontFamily: 'Bamini, Sans-serif',
                              color: AppColor.colorPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy,
                            color: AppColor.colorPrimary),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text:  Constants.strReferralCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Referral code copied to clipboard!'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'செயலியின் சிறப்பம்சங்கள் பகிர்வு:',
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: AppColor.colorBlack,
                decorationThickness: 2.0,
                fontFamily: 'Bamini,Sans-serif',
                color: Colors.white,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'உங்கள் நண்பர்களிடம் செயலியின் முக்கிய அம்சங்களை பகிர்ந்து, எதனால் இது அவர்களுக்கு பயன்படும் என்பதை விளக்குங்கள்.',
              style: TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'அழைப்பை அனுப்பவும்:',
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: AppColor.colorPrimary,
                decorationThickness: 2.0,
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorPrimary,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'நண்பர்களின் போன் எண் அல்லது மின்னஞ்சல் முகவரியை உள்ளிடுங்கள், அல்லது சேவைகளைப் பகிரும் லிங்கைப் பயன்படுத்துங்கள்.',
              style: TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              'நன்மைகள் பெறுங்கள்:',
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: AppColor.colorPrimary,
                decorationThickness: 2.0,
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorPrimary,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'உங்கள் நண்பர்கள் செயலியை பயன்படுத்த தொடங்கினால், நீங்கள் பின்சலுகைகளை பெறலாம்.',
              style: TextStyle(
                fontFamily: 'Bamini,Sans-serif',
                color: AppColor.colorBlack,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: AppColor.colorWhite,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    _sharewhatsappReferralCode(Constants.strReferralCode);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Image.asset(
                            'assets/whatsapp.png',
                            width: 24,
                            height: 30,
                          ),
                          onPressed: () {
                            _sharewhatsappReferralCode(Constants.strReferralCode);
                          },
                        ),
                        const Text(
                          'WhatsApp',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    _sharefbReferralCode(Constants.strReferralCode);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Image.asset(
                            'assets/facebook.jpg',
                            width: 24,
                            height: 30,
                          ),
                          onPressed: () {
                            _sharefbReferralCode(Constants.strReferralCode);
                          },
                        ),
                        const Text(
                          'Facebook',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
