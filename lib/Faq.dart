import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';

class Faq extends StatefulWidget {
  const Faq({super.key});

  @override
  _FaqState createState() => _FaqState();
}

class _FaqState extends State<Faq> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'அடிக்கடி கேட்கப்படும் கேள்விகள்',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  'assets/login.png',
                  height: 190,
                  width: 200,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20),
                child: Text(
                  "அடிக்கடி கேட்கப்படும் கேள்விகள்",
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: AppColor.loginBordercolor,
                      )),
                  child: const ExpansionTile(
                    iconColor: AppColor.colorPrimary,
                    collapsedIconColor: AppColor.colorPrimary,
                    title: Text(
                        'தமிழ் காலண்டர் பயன்பாட்டில் என்ன என்ன அம்சங்கள் உள்ளன?',
                        style: TextStyle(
                            fontSize: 14, fontFamily: 'Bamini,Sans-serif')),
                    children: <Widget>[
                      ListTile(
                        title: Text(
                            'பயன்பாட்டில் தினசரி பஞ்சாங்கம், தமிழ் விழாக்கள், திதிகள் (சந்திர நாட்கள்), ரஹு காலம், யம கண்டம், சிறப்பு நாட்கள் மற்றும் மாதவாரியாக காலண்டர் காட்சிகள் ஆகியவை அடிக்கடி அம்சமாக உள்ளன.',
                            style: TextStyle(
                                color: AppColor.expandedTitleLight,
                                fontSize: 13,
                                fontFamily: 'Bamini,Sans-serif')),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: AppColor.loginBordercolor)),
                  child: const ExpansionTile(
                    iconColor: AppColor.colorPrimary,
                    collapsedIconColor: AppColor.colorPrimary,
                    title: Text(
                        'தமிழ் விழாக்கள் மற்றும் சிறப்பு நாட்களை எவ்வாறு பார்க்கலாம்?',
                        style: TextStyle(
                            fontSize: 14, fontFamily: 'Bamini,Sans-serif')),
                    children: <Widget>[
                      ListTile(
                        title: Text(
                            'காலண்டரில் சம்பந்தப்பட்ட தேதியைத் தேர்ந்தெடுத்து அல்லது விழாக்கள் பிரிவுக்கு சென்று தமிழ் விழாக்கள் மற்றும் சிறப்பு நாட்களைப் பார்க்கலாம்.',
                            style: TextStyle(
                                color: AppColor.expandedTitleLight,
                                fontSize: 13,
                                fontFamily: 'Bamini,Sans-serif')),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: AppColor.loginBordercolor)),
                  child: const ExpansionTile(
                    collapsedIconColor: AppColor.colorPrimary,
                    title: Text(
                        'தமிழ் காலண்டர் பயன்பாட்டை புதிய பதிப்பில் எவ்வாறு புதுப்பிக்கலாம்?',
                        style: TextStyle(
                            fontSize: 14, fontFamily: 'Bamini,Sans-serif')),
                    children: <Widget>[
                      ListTile(
                        title: Text(
                            'பயன்பாட்டை புதுப்பிக்க, அப்ப்ளிக்கேஷன் ஸ்டோரில் சென்று புதுப்பிப்புகளைச் சரிபார்க்கவும்.',
                            style: TextStyle(
                                color: AppColor.expandedTitleLight,
                                fontSize: 13,
                                fontFamily: 'Bamini,Sans-serif')),
                      ),
                    ],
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
