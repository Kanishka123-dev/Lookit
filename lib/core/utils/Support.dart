import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import 'package:html/parser.dart' as html_parser;
import '../../core/res/AppImage.dart';
import '../../models/DeviceAndAppInfo.dart';
import '../../models/MenuList.dart';
import '../../models/RasiModel.dart';
import '../APIConfig.dart';
import '../res/AppColor.dart';
import 'AppDateUtils.dart';

class Support {
  Support._();
}

getMapAPIKey() {
  if (Platform.isAndroid) {
    return "AIzaSyAQE8CRGBvY6tKSTa9WblcPUWFlHOj6L8E";
  } else if (Platform.isIOS) {
    return "AIzaSyAQE8CRGBvY6tKSTa9WblcPUWFlHOj6L8E";
  }
}

Future<bool> isInternetAvailable() async {
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      return true;
    }
  } catch (e) {
    // Handle any exceptions, likely no internet
    print('Error checking internet: $e');
  }
  return false;
}

formatImage(String image) {
  if (image == "") {
    return "";
  } else if (image.startsWith("http")) {
    return image;
  } else {
    return APIConfig.baseImageURL + image;
  }
}

convertToDouble(String? value) {
  if (value == null || value == "") {
    return 0.0;
  } else {
    return double.parse(value);
  }
}

convertToInteger(String? value) {
  if (value == null || value == "") {
    return 0;
  } else {
    return int.parse(value);
  }
}

toast(message) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: AppColor.colorToastBackground,
      textColor: AppColor.colorToastText,
      fontSize: 16.0);
}

successtoast(message) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: AppColor.colorGreen,
      textColor: AppColor.colorwhite,
      fontSize: 16.0);
}

failedtoast(message) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: AppColor.colorRed,
      textColor: AppColor.colorwhite,
      fontSize: 16.0);
}

hideKeyboard(context) {
  FocusScope.of(context).unfocus();
}

formatResponseData(String data) {
  if (data == null || data == "null") {
    return "";
  } else {
    return data;
  }
}

formatResponseimage(String data) {
  if (data == null || data == "null") {
    return "https://${APIConfig.appURL}/storage/app/public/images/post/lookit.jpeg";
  } else {
    return data;
  }
}

Future<String> readAssetFiles(
    {required BuildContext context, required String file}) async {
  return await DefaultAssetBundle.of(context).loadString(file);
}

formatNeramTime(String? data) {
  return (data == null || data == ""
      ? '-'
      : data.replaceAll(RegExp(r'AM|PM'), '').trim());
}

getEnglishDayFromTamil(String tmDay) {
  if (tmDay == "ஞாயிற்றுக்கிழமை" || tmDay == "ஞாயிறு") {
    return "Sun";
  } else if (tmDay == "திங்கட்கிழமை" || tmDay == "திங்கள்") {
    return "Mon";
  } else if (tmDay == "செவ்வாய்") {
    return "Tue";
  } else if (tmDay == "புதன்") {
    return "Wed";
  } else if (tmDay == "வியாழன்") {
    return "Thu";
  } else if (tmDay == "வெள்ளி") {
    return "Fri";
  } else if (tmDay == "சனிக்கிழமை" || tmDay == "சனி") {
    return "Sat";
  } else {
    return "";
  }
}

getMonthNumber(String monthname) {
  if (monthname == "jan" || monthname == "Jan" || monthname == "January") {
    return "01";
  } else if (monthname == "feb" ||
      monthname == "Feb" ||
      monthname == "February") {
    return "02";
  } else if (monthname == "mar" || monthname == "Mar" || monthname == "March") {
    return "03";
  } else if (monthname == "apr" || monthname == "Apr" || monthname == "April") {
    return "04";
  } else if (monthname == "may" || monthname == "May" || monthname == "May") {
    return "05";
  } else if (monthname == "jun" || monthname == "Jun" || monthname == "June") {
    return "06";
  } else if (monthname == "jul" || monthname == "Jul" || monthname == "July") {
    return "07";
  } else if (monthname == "aug" ||
      monthname == "Aug" ||
      monthname == "August") {
    return "08";
  } else if (monthname == "sep" ||
      monthname == "Sep" ||
      monthname == "September") {
    return "09";
  } else if (monthname == "oct" ||
      monthname == "Oct" ||
      monthname == "October") {
    return "10";
  } else if (monthname == "nov" ||
      monthname == "Nov" ||
      monthname == "November") {
    return "11";
  } else if (monthname == "dec" ||
      monthname == "Dec" ||
      monthname == "December") {
    return "12";
  } else {
    return "01";
  }
}

getImageForSpecialDay(String day) {
  if (day == "Ammavasai") {
    return AppImage.imgAmmavasai1;
  } else if (day == "Shasti") {
    return AppImage.imgShasti1;
  } else if (day == "Ekadhasi") {
    return AppImage.imgEkadhasi1;
  } else if (day == "Pradosham") {
    return AppImage.imgPradosham1;
  } else if (day == "Pournami") {
    return AppImage.imgPournami1;
  } else if (day == "Sankatahara Chathurthi") {
    return AppImage.imgSchadhurthi1;
  } else if (day == "Maadha Sivarathiri") {
    return AppImage.imgMaadhaSivarathiri1;
  } else if (day == "krithikai") {
    return AppImage.imgkarthukai;
  } else if (day == "Astami") {
    return AppImage.imgastamai;
  } else if (day == "TheipiraiAstami") {
    return AppImage.imgtheipiraiastamai;
  } else if (day == "Navami") {
    return AppImage.imgnavami;
  } else if (day == "thiruvonam") {
    return AppImage.imgthiruvonam;
  } else if (day == "Chathurthi") {
    return AppImage.imgSchadhurthi1;
  } else {
    return "";
  }
}

String formatWithLeadingZero(String number) {
  return number.padLeft(2, '0');
}

Container showSquareImage(
    {required BuildContext context,
    required double height,
    required double width,
    required bool border,
    required String placeholder,
    required String imageURL}) {
  return Container(
      height: height,
      width: width,
      padding: const EdgeInsets.all(0.5),
      decoration: border
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(width: 1, color: AppColor.colorPrimary),
              color: AppColor.colorWhite)
          : BoxDecoration(borderRadius: BorderRadius.circular(5)),
      child: imageURL == ""
          ? Image.asset(
              placeholder,
              fit: BoxFit.cover,
            )
          : FadeInImage.assetNetwork(
              placeholder: placeholder,
              image: imageURL,
              fit: BoxFit.cover,
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  placeholder,
                  fit: BoxFit.cover,
                );
              }));
}

Container showSquareImageNonFit(
    {required BuildContext context,
    required double height,
    required double width,
    required bool border,
    required String placeholder,
    required String imageURL}) {
  return Container(
      height: height,
      width: width,
      padding: const EdgeInsets.all(0.5),
      decoration: border
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(width: 1, color: AppColor.colorPrimary),
              color: AppColor.colorWhite)
          : BoxDecoration(borderRadius: BorderRadius.circular(5)),
      child: imageURL == ""
          ? Image.asset(placeholder)
          : FadeInImage.assetNetwork(
              placeholder: placeholder,
              image: imageURL,
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset(placeholder);
              }));
}

String stripHtml(String htmlText) {
  return html_parser.parse(htmlText).documentElement?.text ?? "";
}

format2025Menu1() {
  Constants.listTab1.clear();
  Constants.listTab2.clear();
  Constants.listTab3.clear();
  Constants.listTab4.clear();
  Constants.listTab5.clear();
  Constants.listTab6.clear();
  Constants.listTab7.clear();
  Constants.listTab8.clear();
  Constants.listTab9.clear();
  Constants.listTab10.clear();
  Constants.listTab11.clear();
  Constants.listTab12.clear();
  Constants.listTab13.clear();
  Constants.listTab14.clear();
  Constants.listTab15.clear();
  Constants.listTab16.clear();
  Constants.listTab17.clear();
  Constants.listTab18.clear();

  Constants.listTab1.add(Menu(
    title: 'அமாவாசை',
    image: AppImage.moonblue,
    object: 'Ammavasai',
  ));
  Constants.listTab1.add(
      Menu(title: 'பெளர்ணமி', image: AppImage.magicmoon, object: 'Pournami'));
  Constants.listTab1
      .add(Menu(title: 'பிரதோஷம்', image: AppImage.cow, object: 'Pradosham'));
  Constants.listTab1.add(Menu(
      title: 'கார்த்திகை', image: AppImage.staryYellow, object: 'Kiruthigai'));
  Constants.listTab1.add(Menu(
      title: 'மாத சிவராத்திரி', image: AppImage.god, object: 'Sivarathri'));
  Constants.listTab1
      .add(Menu(title: 'ஏகாதசி', image: AppImage.jewelry, object: 'Ekadhasi'));
  Constants.listTab1.add(
      Menu(title: 'சதுர்த்தி', image: AppImage.godtwo, object: 'Chathurthi'));
  Constants.listTab1
      .add(Menu(title: 'சஷ்டி', image: AppImage.swami, object: 'Sashti'));
  Constants.listTab1
      .add(Menu(title: 'அஷ்டமி', image: AppImage.moonone, object: 'Astami'));
  Constants.listTab1
      .add(Menu(title: 'நவமி', image: AppImage.moonthree, object: 'Navami'));
  Constants.listTab1
      .add(Menu(title: 'தசமீ', image: AppImage.moontwo, object: 'Dhasami'));

  Constants.listTab2.add(Menu(
      title: 'இந்து பண்டிகைகள்',
      image: AppImage.imgHindu,
      object: 'HinduFestivals'));
  Constants.listTab2.add(Menu(
      title: 'கிறிஸ்தவர் பண்டிகைகள்',
      image: AppImage.imgSing,
      object: 'Christian'));
  Constants.listTab2.add(Menu(
      title: 'முஸ்லீம் பண்டிகைகள்',
      image: AppImage.imgMosque,
      object: 'Muslim'));

  Constants.listTab3.add(Menu(
      title: 'வங்கி விடுமுறை', image: AppImage.bank, object: 'BankHolidays'));
  Constants.listTab3.add(Menu(
      title: 'இந்தியன் விடுமுறை',
      image: AppImage.flasg,
      object: 'NationalHoliday'));
  Constants.listTab3.add(Menu(
      title: 'தமிழ்நாடு விடுமுறை',
      image: AppImage.temples,
      object: 'GovtHolidays'));

  Constants.listTab4.add(Menu(
      title: 'முகூர்த்தம்',
      image: 'assets/images/png/img_button_list4.webp',
      object: 'Muhuratham'));
  Constants.listTab4.add(Menu(
      title: 'தமிழர் திருவிழா',
      image: 'assets/images/png/img_schadhurthi.webp',
      object: 'TamilFestivals'));

  Constants.listTab5.add(Menu(
      title: 'திருக்குறள்',
      image: 'assets/images/png/swami_one.webp',
      object: ''));
  Constants.listTab5.add(
      Menu(title: '1330', image: 'assets/images/png/1330.webp', object: ''));

  Constants.listTab6.add(Menu(
      title: 'எட்டுத்தொகை',
      image: 'assets/images/png/writeOne.webp',
      object: 'eightbook'));
  Constants.listTab6.add(Menu(
      title: 'ஐஞ்சிறு காப்பியங்கள்',
      image: 'assets/images/png/writeTwo.webp',
      object: 'fivesmallbook'));
  Constants.listTab6.add(Menu(
      title: 'ஐம்பெரும் காப்பியம்',
      image: 'assets/images/png/writeThree.webp',
      object: 'fivebigbook'));
  Constants.listTab6.add(Menu(
      title: 'பத்துப்பாட்டு',
      image: 'assets/images/png/writeFour.webp',
      object: 'tensong'));

  Constants.listTab7.add(
      Menu(title: 'ராசி', image: AppImage.img_button_list1, object: 'ராசி'));
  Constants.listTab7.add(Menu(
      title: 'பஞ்சாங்கம்',
      image: AppImage.img_button_list5,
      object: 'பஞ்சாங்கம்'));
  Constants.listTab7
      .add(Menu(title: 'ஓரை', image: AppImage.img_button_list3, object: 'ஓரை'));

  Constants.listTab16.add(Menu(
      title: 'காலண்டர்', image: AppImage.img_calendar, object: 'மாதக்காட்டி'));
  Constants.listTab16.add(Menu(
      title: 'விரதம்', image: AppImage.img_button_list2, object: 'விரதம்'));
  Constants.listTab16.add(Menu(
      title: 'முகூர்த்தம்',
      image: AppImage.img_button_list4,
      object: 'முகூர்த்தம்'));

  Constants.listTab8.add(Menu(
      title: 'பிறந்த நாட்கள்', image: AppImage.img_star, object: 'birthdays'));
  Constants.listTab8.add(Menu(
      title: 'சிறப்பு நாட்கள்',
      image: AppImage.ic_big_temple,
      object: 'specialDays'));

  Constants.listTab9.add(Menu(
      title: 'ஜோதிடம்',
      image: 'assets/images/png/Rectangle1.webp',
      object: ''));
  Constants.listTab9.add(Menu(
      title: 'ஹோரை',
      image: 'assets/images/png/Rectangle2.webp',
      object: 'ஹோரை'));
  Constants.listTab9.add(Menu(
      title: 'திருமணம்',
      image: 'assets/images/png/Rectangle3.webp',
      object: 'திருமண பொருத்தங்கள்'));
  Constants.listTab9.add(Menu(
      title: 'கிரக தேவதைகள்',
      image: 'assets/images/png/Rectangle4.webp',
      object: 'starandgod'));
  Constants.listTab9.add(Menu(
      title: 'கிரக நட்சத்திரம்',
      image: 'assets/images/png/Rectangle5.webp',
      object: 'planetandstar'));
  Constants.listTab9.add(Menu(
      title: 'ராசி கட்டங்கள் ',
      image: 'assets/images/png/Rectangle6.webp',
      object: 'kattam'));
  Constants.listTab9.add(Menu(
      title: 'திதி',
      image: 'assets/images/png/Rectangle7.webp',
      object: 'moonday'));
  Constants.listTab9.add(Menu(
      title: 'ராசி',
      image: 'assets/images/png/Rectangle8.webp',
      object: 'rasi'));
  Constants.listTab9.add(Menu(
      title: 'மந்திரம்',
      image: 'assets/images/png/Rectangle9.webp',
      object: 'mantra'));
  Constants.listTab9.add(Menu(
      title: 'ஹோமங்கள்',
      image: 'assets/images/png/Rectangle10.webp',
      object: 'Homangal'));

  Constants.listTab10.add(Menu(
      title: 'திவ்ய தேசங்கள்',
      image: 'assets/images/png/aura.webp',
      object: ''));
  Constants.listTab10.add(Menu(
      title: 'சக்தி பீடங்கள்',
      image: 'assets/images/png/god17.webp',
      object: 'sakthipeedangal'));
  Constants.listTab10.add(Menu(
      title: 'நவதிருப்பதி',
      image: 'assets/images/png/god21.webp',
      object: 'Thirupathi'));
  Constants.listTab10.add(Menu(
      title: 'நவகைலாயம்',
      image: 'assets/images/png/god4.webp',
      object: 'ninekailayam'));
  Constants.listTab10.add(Menu(
      title: 'பஞ்சபூத தலங்கள்',
      image: 'assets/images/png/god20.webp',
      object: 'FiveSpirtualLocations'));
  Constants.listTab10.add(Menu(
      title: 'பஞ்சரங்க தலங்கள்',
      image: 'assets/images/png/god19.webp',
      object: 'fivedivine'));
  Constants.listTab10.add(Menu(
      title: 'திருப்புகழ் தலங்கள்',
      image: 'assets/images/png/god18.webp',
      object: 'thirupugallocations'));
  Constants.listTab10.add(Menu(
      title: 'சிவாலயம்',
      image: 'assets/images/png/god16.webp',
      object: 'sivalyam'));
  Constants.listTab10.add(Menu(
      title: 'காஞ்சி மடம்',
      image: 'assets/images/png/god12.webp',
      object: 'Kanjimadam'));

  Constants.listTab11.add(Menu(
      title: 'உத்தர காமிக ஆகமம்',
      image: 'assets/images/png/god5.webp',
      object: 'uthrakamigaagamam'));

  Constants.listTab11.add(Menu(
      title: 'சிவ வடிவங்கள்',
      image: 'assets/images/png/god7.webp',
      object: 'sivashapes'));

  Constants.listTab11.add(Menu(
      title: 'திருவிளையாடல்',
      image: 'assets/images/png/god6.webp',
      object: 'tiruvilaiyadal'));

  Constants.listTab12.add(Menu(
      title: 'சித்தர்கள்',
      image: 'assets/images/png/swami_2.webp',
      object: ''));

  Constants.listTab12.add(Menu(
      title: 'நாயன்மார்கள்',
      image: 'assets/images/png/god14.webp',
      object: 'Nayanmargal'));
  Constants.listTab12.add(Menu(
      title: 'ரிஷிகள்',
      image: 'assets/images/png/god9.webp',
      object: 'rishigal'));
  Constants.listTab12.add(Menu(
      title: 'மகான்கள்',
      image: 'assets/images/png/god10.webp',
      object: 'magangal'));
  Constants.listTab12.add(Menu(
      title: 'சப்தகன்னியர்',
      image: 'assets/images/png/god11.webp',
      object: 'sabthakanniyar'));
  Constants.listTab12.add(Menu(
      title: 'ஆதிசங்கரர்',
      image: 'assets/images/png/god13.webp',
      object: 'Adhisankarar'));

  Constants.listTab14.add(Menu(
      title: '18 படி',
      image: 'assets/images/png/iyyapan.webp',
      object: 'steps'));
  Constants.listTab14.add(Menu(
      title: 'சரணம்',
      image: 'assets/images/png/iyyapan.webp',
      object: 'saranamlist'));
  Constants.listTab14.add(Menu(
      title: 'ஹரிவராசனம்',
      image: 'assets/images/png/iyyapan.webp',
      object: 'harivarsanam'));
  Constants.listTab14.add(Menu(
      title: 'அறுபடை வீடு',
      image: 'assets/images/png/iyyapan.webp',
      object: 'sixhomes'));
  Constants.listTab14.add(Menu(
      title: 'சிறப்பு நாட்கள்',
      image: 'assets/images/png/iyyapan.webp',
      object: 'specialDays'));
  Constants.listTab14.add(Menu(
      title: 'நிகழ்வுகள்',
      image: 'assets/images/png/iyyapan.webp',
      object: 'schedule'));
  Constants.listTab18.add(Menu(
      title: 'About Lookit',
      image: AppImage.lookitlogo,
      object: 'aboutlookit'));
  Constants.listTab18.add(Menu(
      title: 'About Makkal Naatkaatti',
      image: AppImage.lookitmklogo,
      object: 'aboutmakkalnaatkaatti'));
  Constants.listTab18.add(Menu(
      title: 'Notification',
      image: AppImage.lookitnotification,
      object: 'notification'));
  Constants.listTab18
      .add(Menu(title: 'FAQ', image: AppImage.lookitfaq, object: 'faq'));
  Constants.listTab18.add(Menu(
      title: 'Temporarily Disable Account',
      image: AppImage.lookitfaq,
      object: 'disableaccount'));
  Constants.listTab18.add(Menu(
      title: 'Permanently Delete Account',
      image: AppImage.lookitfaq,
      object: 'deleteaccount'));
}

getFormatRasiList() {
  List<RasiModel> listRasi = [];
  listRasi.add(RasiModel(
      name: "மேஷம்",
      activeImage: "assets/images/rasi/active/aries.webp",
      inActiveImage: "assets/images/rasi/inactive/aries.png"));
  listRasi.add(RasiModel(
      name: "ரிஷபம்",
      activeImage: "assets/images/rasi/active/taurus.webp",
      inActiveImage: "assets/images/rasi/inactive/taurus.png"));
  listRasi.add(RasiModel(
      name: "மிதுனம்",
      activeImage: "assets/images/rasi/active/gemini.webp",
      inActiveImage: "assets/images/rasi/inactive/gemini.png"));
  listRasi.add(RasiModel(
      name: "கடகம்",
      activeImage: "assets/images/rasi/active/cancer.webp",
      inActiveImage: "assets/images/rasi/inactive/cancer.png"));
  listRasi.add(RasiModel(
      name: "சிம்மம்",
      activeImage: "assets/images/rasi/active/leo.webp",
      inActiveImage: "assets/images/rasi/inactive/leo.png"));
  listRasi.add(RasiModel(
      name: "கன்னி",
      activeImage: "assets/images/rasi/active/virgo.webp",
      inActiveImage: "assets/images/rasi/inactive/virgo.png"));
  listRasi.add(RasiModel(
      name: "துலாம்",
      activeImage: "assets/images/rasi/active/libra.webp",
      inActiveImage: "assets/images/rasi/inactive/libra.png"));
  listRasi.add(RasiModel(
      name: "விருச்சிகம்",
      activeImage: "assets/images/rasi/active/scorpio.webp",
      inActiveImage: "assets/images/rasi/inactive/scorpio.png"));
  listRasi.add(RasiModel(
      name: "தனுசு",
      activeImage: "assets/images/rasi/active/sagittarius.webp",
      inActiveImage: "assets/images/rasi/inactive/sagittarius.png"));
  listRasi.add(RasiModel(
      name: "மகரம்",
      activeImage: "assets/images/rasi/active/capricorn.webp",
      inActiveImage: "assets/images/rasi/inactive/capricorn.png"));
  listRasi.add(RasiModel(
      name: "கும்பம்",
      activeImage: "assets/images/rasi/active/aquarius.webp",
      inActiveImage: "assets/images/rasi/inactive/aquarius.png"));
  listRasi.add(RasiModel(
      name: "மீனம்",
      activeImage: "assets/images/rasi/active/pisces.webp",
      inActiveImage: "assets/images/rasi/inactive/pisces.png"));
  return listRasi;
}

getFormatNakList() {
  List<RasiModel> listRasi = [];
  List<String> listNak = [
    'அசுவினி',
    'பரணி',
    'கார்த்திகை',
    'ரோகிணி',
    'மிருகசிரீஷம்',
    'திருவாதிரை',
    'புனர்பூசம்',
    'பூசம்',
    'ஆயிலியம்',
    'மகம்',
    'பூரம்',
    'உத்திரம்',
    'ஹஸ்தம்',
    'சித்திரை',
    'சுவாதி',
    'விசாகம்',
    'அனுஷம்',
    'கேட்டை',
    'மூலம்',
    'பூராடம்',
    'உத்திராடம்',
    'திருவோணம்',
    'அவிட்டம்',
    'சதயம்',
    'பூரட்டாதி',
    'உத்திரட்டாதி',
    'ரேவதி'
  ];

  for (int i = 0; i < listNak.length; i++) {
    listRasi
        .add(RasiModel(name: listNak[i], activeImage: "", inActiveImage: ""));
  }
  return listRasi;
}

getEventOutlineDecoration(String type) {
  if (type == "Past") {
    return BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: BorderRadius.circular(10),
        color: AppColor.colorboxcolor);
  } else if (type == "Future") {
    return BoxDecoration(
        border: Border.all(color: AppColor.colorbordercolor, width: 1),
        borderRadius: BorderRadius.circular(10),
        color: AppColor.colorboxcolor);
  } else if (type == "Today") {
    return BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0XFFD7AFFD), width: 1),
        color: Color(0XFFF8F2FE));
  }
}

getEventDateDecoration(String type) {
  if (type == "Past") {
    return BoxDecoration(
      color: AppColor.colorboxcolor,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: AppColor.colorbordercolor, width: 1),
    );
  } else if (type == "Future") {
    return BoxDecoration(
      color: AppColor.colorboxcolor,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: AppColor.colorbordercolor, width: 1.2),
    );
  } else if (type == "Today") {
    return BoxDecoration(
      color: Color.fromARGB(255, 222, 203, 241),
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: Color.fromARGB(255, 201, 143, 255), width: 1.2),
    );
  }
}

getgredientDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      colors: [
        AppColor.colorwhite,
        AppColor.colorwhite,
        AppColor.colorwhite,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
  );
}

Color getEventDatetextcolor(String type) {
  if (type == "Past") {
    return Colors.black;
  } else if (type == "Future") {
    return Colors.black;
  } else if (type == "Today") {
    return Colors.white;
  } else {
    return Colors.grey; // Default fallback if needed
  }
}

String getEventthithiimage(String type) {
  if (type == "சஷ்டி") {
    return AppImage.imgShasti1;
  } else if (type == "தேய்பிறை அஷ்டமி") {
    return AppImage.imgtheiastamai;
  } else if (type == "நவமி") {
    return AppImage.imgnavami;
  } else if (type == "ஏகாதசி") {
    return AppImage.imgEkadhasi1;
  } else if (type == "பிரதோஷம்") {
    return AppImage.imgPradosham1;
  } else if (type == "மாத சிவராத்திரி") {
    return AppImage.imgMaadhaSivarathiri;
  } else if (type == "அமாவாசை") {
    return AppImage.imgAmmavasai1;
  } else if (type == "சதுர்த்தி") {
    return AppImage.imgSchadhurthi1;
  } else if (type == "சஷ்டி") {
    return AppImage.imgShasti1;
  } else if (type == "அஷ்டமி") {
    return AppImage.imgastamai;
  } else if (type == "திருவோணம்") {
    return AppImage.imgthiruvonam;
  } else if (type == "கிருத்திகை") {
    return AppImage.imgkarthukai;
  } else if (type == "பௌர்ணமி") {
    return AppImage.imgPournami1;
  } else if (type == "சங்கடஹர சதுர்த்தி") {
    return AppImage.imgSchadhurthi1;
  } else {
    return AppImage.imgPournami;
  }
}

Color getEventDatetext(String type) {
  if (type == "Past") {
    return AppColor.colorBlack;
  } else if (type == "Future") {
    return AppColor.colorsecondPrimary;
  } else if (type == "Today") {
    return AppColor.colorsecondPrimary;
  } else {
    return Colors.grey; // Default fallback if needed
  }
}

getEventTimeColor(String type) {
  if (type == "Past") {
    return AppColor.colorGray;
  } else if (type == "Future") {
    return AppColor.pinkColors;
  } else if (type == "Today") {
    return AppColor.colorsecondPrimary;
  }
}

Future<bool> assetExists(String assetPath) async {
  try {
    await rootBundle.load(assetPath);
    return true;
  } catch (e) {
    return false;
  }
}

Future<void> launchURL(Uri url) async {
  if (!await launchUrl(
    url,
    mode: LaunchMode.externalApplication,
  )) {
    throw Exception('Could not launch $url');
  }
}

Future<void> launchInBrowser(Uri url) async {
  try {
    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  } catch (error) {
    print("Error");
  }
}

vibrate() {
  Vibration.vibrate();
}

getHeaderBorderColor(String month, String year) {
  String currentMonth = AppDateUtils.getCurrentTime("MMM");
  String currentYear = AppDateUtils.getCurrentTime("yyyy");

  if (month.toLowerCase() == currentMonth.toLowerCase() &&
      year == currentYear) {
    return AppColor.headerBar;
  } else {
    return AppColor.colorfourthPrimary;
  }
}

getHeaderLabelColor(String month, String year) {
  String currentMonth = AppDateUtils.getCurrentTime("MMM");
  String currentYear = AppDateUtils.getCurrentTime("yyyy");

  if (month.toLowerCase() == currentMonth.toLowerCase() &&
      year == currentYear) {
    return AppColor.colorBlack;
  } else {
    return AppColor.colorWhite;
  }
}

getServicePlaceHolderImage(String type) {
  if (type == Constants.serviceTypeJosiyar) {
    return AppImage.imgService2;
  } else if (type == Constants.serviceTypeManaiyadiSasthiram) {
    return AppImage.imgService5;
  } else if (type == Constants.serviceTypeIyer) {
    return AppImage.imgService2;
  } else if (type == Constants.serviceTypeKurukal) {
    return AppImage.imgService2;
  }
}

Future<String> getDeviceId() async {
  final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  String? deviceId = "";

  if (kIsWeb) {
    final webBrowserInfo = await deviceInfo.webBrowserInfo;
    deviceId =
        '${webBrowserInfo.vendor ?? '-'} + ${webBrowserInfo.userAgent ?? '-'} + ${webBrowserInfo.hardwareConcurrency.toString()}';
  } else if (Platform.isAndroid) {
    const androidId = AndroidId();
    deviceId = await androidId.getId();
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    deviceId = iosInfo.identifierForVendor!;
  } else if (Platform.isLinux) {
    final linuxInfo = await deviceInfo.linuxInfo;
    deviceId = linuxInfo.machineId!;
  } else if (Platform.isWindows) {
    final windowsInfo = await deviceInfo.windowsInfo;
    deviceId = windowsInfo.deviceId;
  } else if (Platform.isMacOS) {
    final macOsInfo = await deviceInfo.macOsInfo;
    deviceId = macOsInfo.systemGUID!;
  }

  return deviceId ?? "";
}

Future<String> getDeviceInfo() async {
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final android = await deviceInfo.androidInfo;

    return "${android.manufacturer} ${android.model} "
        "(Android ${android.version.release}, SDK ${android.version.sdkInt})";
  }

  if (Platform.isIOS) {
    final ios = await deviceInfo.iosInfo;

    return "${ios.name} ${ios.model} "
        "(iOS ${ios.systemVersion})";
  }

  return "Unknown Device";
}

//  String formatNumber(int number) {
//     if (number >= 1000000000) {
//       // 1B+
//       return "${(number / 1000000000).toStringAsFixed(1)}B";
//     } else if (number >= 1000000) {
//       // 1M+
//       return "${(number / 1000000).toStringAsFixed(1)}M";
//     } else if (number >= 1000) {
//       // 1K+
//       return "${(number / 1000).toStringAsFixed(1)}K";
//     } else {
//       return number.toString();
//     }
//   }

String formatCount(int value) {
  if (value < 1000) {
    return value.toString();
  } else if (value < 1000000) {
    double result = value / 1000;
    return "${result % 1 == 0 ? result.toInt() : result.toStringAsFixed(1)}K";
  } else if (value < 1000000000) {
    double result = value / 1000000;
    return "${result % 1 == 0 ? result.toInt() : result.toStringAsFixed(1)}M";
  } else {
    double result = value / 1000000000;
    return "${result % 1 == 0 ? result.toInt() : result.toStringAsFixed(1)}B";
  }
}

String formatMobileNumber(String mobile) {
  if (mobile.startsWith("+91")) {
    return "+91 ${mobile.substring(3)}";
  }
  return mobile;
}
