import 'dart:ui';

import 'package:makkalcalendar/models/BannerListModel.dart';
import 'package:makkalcalendar/models/ResultSettings.dart';
import 'package:makkalcalendar/models/ResultUserInfo.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';

import '../../models/MenuList.dart';
import '../../models/ModelCalendar.dart';
import '../../models/MonthModel.dart';
import '../../models/RasiTableModel.dart';

class Constants {
  Constants._();  

  static String versionCode = "1.5.0";
  static int versionId = 50;
  static int initiaindex = 0;
  static bool isProfileCalled = false;
  static bool isLoggedIn = false;
  static bool ismuted = true;
  static bool isonboarding = false;
  static String Applanguage = "";
  static bool isswiping = false;
  static bool isDarkmode = false;
  static bool isfcmRegister = false;
  static bool isapifetch = false;
  static bool showSplash = false;
  static bool isProgressShowing = false;
  static bool ismainLoading = false;
  static bool ismaincarosoulLoading = false;

  static String galleryCategory = "266";
  static String templeCategory = "266";
  static String specialInfoCategory = "268";
  static String whatsappCategory = "269";
  static String anmekaPathivuCategory = "269";

  static String lottieSuccess = "Success";
  static String lottieAlert = "Alert";
  static String lottieMaintenance = "Maintenance";
  static String lottieError = "Error";
  static String lottieNoInternet = "NoInternet";

  static String strUserToken = "";
  static String strUserId = "";
  static String strUserName = "";
  static String strUserImage = "";
  static String strMobileNumber = "";
  static String strEmailAddress = "";
  static String strDOB = "";
  static String strgender = "";
  static String strmarriage = "";
  static String strdist = "";
  static String strcity = "";
  static String strrasi = "";
  static String strnatchthira = "";
  static String strReferralCode = "";
  static String strCouponExist = "";
  static String strIsDeleted = "";
  static String strUserRights = "";
  static String strContentRequest = "";
  static String strRoleId = "";
  static String strprofileicon = "";
  static String striscreator = "";
  static String notificationType = "";
  static String notificationId = "";
  static String notificationImage = "";
  static String notificationContent = "";
  static String fcmToken = "";

  static String appopen = "";
  static List<ResPost> listrespost = [];

  static ResUserInfo userInfo = ResUserInfo(
      id: "",
      name: "",
      email: "",
      appName: "",
      referalCode: "",
      referalUserid: "",
      createdAt: "",
      updatedAt: "",
      referal: "",
      mobile: "",
      dob: "",
      sentSms: "",
      onBoarding: "",
      smsSentTime: "",
      otpVerified: "",
      isDeleted: "",
      couponExist: "",
      stopGetcoupon: "",
      gender: "",
      relation: "",
      aboutYourself: "",
      relationDescription: "",
      addedBy: "",
      userRights: "",
      userRole: "",
      profileImage: "",
      contentRequest: "",
      requestedDate: "",
      requestFrom: "",
      requestApprovedDate: "",
      requestApprovedBy: "",
      state: "",
      district: "",
      city: "",
      marriagestatus: "",
      rasi: "",
      natchathiram: "",
      isCreater: "");

  static String serviceTypeJosiyar = "1";
  static String serviceTypeManaiyadiSasthiram = "2";
  static String serviceTypeIyer = "3";
  static String serviceTypeKurukal = "4";

  static ResSettings settingInfo = ResSettings();

  static var faceBoolURL =
      "https://www.facebook.com/people/%E0%AE%AE%E0%AE%95%E0%AF%8D%E0%AE%95%E0%AE%B3%E0%AF%8D-%E0%AE%A8%E0%AE%BE%E0%AE%9F%E0%AF%8D%E0%AE%95%E0%AE%BE%E0%AE%9F%E0%AF%8D%E0%AE%9F%E0%AE%BF/61563438916723/";
  static var instagramURL =
      "https://www.instagram.com/makkal_calendar/?igsh=bzRsZ2dvMndqenUw";
  static var playStoreURL =
      "http://play.google.com/store/apps/details?id=com.makkal.calendar";
  static var youtubeUrl = "https://youtube.com/@makkalnaatkaati?feature=shared";

  static var deleteaccountUrl = "https://mpeoples.in/delete-account";

  static List<MonthElement> calendarData = [];
  static List<ResiDatum> rasiDatum = [];
  static List<MonthModel> MonthPickerData = [
    MonthModel(id: 0, tmMonth: 'ஜனவரி', enMonth: 'Jan'),
    MonthModel(id: 1, tmMonth: 'பிப்ரவரி', enMonth: 'Feb'),
    MonthModel(id: 2, tmMonth: 'மார்ச்', enMonth: 'Mar'),
    MonthModel(id: 3, tmMonth: 'ஏப்ரல்', enMonth: 'Apr'),
    MonthModel(id: 4, tmMonth: 'மே', enMonth: 'May'),
    MonthModel(id: 5, tmMonth: 'ஜூன்', enMonth: 'Jun'),
    MonthModel(id: 6, tmMonth: 'ஜூலை', enMonth: 'Jul'),
    MonthModel(id: 7, tmMonth: 'ஆகஸ்ட்', enMonth: 'Aug'),
    MonthModel(id: 8, tmMonth: 'செப்டம்பர்', enMonth: 'Sep'),
    MonthModel(id: 9, tmMonth: 'அக்டோபர்', enMonth: 'Oct'),
    MonthModel(id: 10, tmMonth: 'நவம்பர்', enMonth: 'Nov'),
    MonthModel(id: 11, tmMonth: 'டிசம்பர்', enMonth: 'Dec')
  ];
  static var currentMonthIndex = 0;

  static List<MonthModel> birthMonth = [
    MonthModel(id: 1, tmMonth: 'ஜனவரி', enMonth: 'Jan'),
    MonthModel(id: 2, tmMonth: 'பிப்ரவரி', enMonth: 'Feb'),
    MonthModel(id: 4, tmMonth: 'மார்ச்', enMonth: 'Mar'),
    MonthModel(id: 4, tmMonth: 'ஏப்ரல்', enMonth: 'Apr'),
    MonthModel(id: 5, tmMonth: 'மே', enMonth: 'May'),
    MonthModel(id: 6, tmMonth: 'ஜூன்', enMonth: 'Jun'),
    MonthModel(id: 7, tmMonth: 'ஜூலை', enMonth: 'Jul'),
    MonthModel(id: 8, tmMonth: 'ஆகஸ்ட்', enMonth: 'Aug'),
    MonthModel(id: 9, tmMonth: 'செப்டம்பர்', enMonth: 'Sep'),
    MonthModel(id: 10, tmMonth: 'அக்டோபர்', enMonth: 'Oct'),
    MonthModel(id: 11, tmMonth: 'நவம்பர்', enMonth: 'Nov'),
    MonthModel(id: 12, tmMonth: 'டிசம்பர்', enMonth: 'Dec')
  ];

  // static List splashImages = [
  //   'assets/images/splash_images/god1.jpg',
  //   'assets/images/splash_images/god2.jpg',
  //   'assets/images/splash_images/god3.jpg',
  //   'assets/images/splash_images/god4.jpg',
  //   'assets/images/splash_images/god5.jpg',
  //   'assets/images/splash_images/god6.jpg',
  //   'assets/images/splash_images/god7.jpg',
  //   'assets/images/splash_images/god8.jpg',
  //   'assets/images/splash_images/god9.jpg',
  //   'assets/images/splash_images/god10.jpg',
  // ];

  static List profileiamge = [
    'https://media.mpdatahub.com/notifyphotos/person-1.png',
    'https://media.mpdatahub.com/notifyphotos/person-2.png',
    'https://media.mpdatahub.com/notifyphotos/person-3.png',
    'https://media.mpdatahub.com/notifyphotos/person-4.png',
  ];

  static List bottommenus = [
    'assets/images/onboard/Thumbnail1.webp',
    'assets/images/onboard/Thumbnail2.webp',
  ];

  // static List<String> offlineBannerList = [
  //   AppImage.imgBanner1,
  //   AppImage.imgBanner2,q
  //   AppImage.imgBanner3,
  //   AppImage.imgBanner4,
  // ];

  static List listColor2 = [Color(0xFFE8F3C1), Color(0xFFF5DBF5)];

  static List<String> daysName = [
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat"
  ];
  static List<String> enMonthName = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ];

  static List<String> tmMonthName = [
    'ஜனவரி',
    'பிப்ரவரி',
    'மார்ச்',
    'ஏப்ரல்',
    'மே',
    'ஜூன்',
    'ஜூலை',
    'ஆகஸ்ட்',
    'செப்டம்பர்',
    'அக்டோபர்',
    'நவம்பர்',
    'டிசம்பர்'
  ];

  static Map<String, String> monthNameMapping = {
    "Jan": "ஜனவரி",
    "Feb": "பிப்ரவரி",
    "Mar": "மார்ச்",
    "Apr": "ஏப்ரல்",
    "May": "மே",
    "Jun": "ஜூன்",
    "Jul": "ஜூலை",
    "Aug": "ஆகஸ்ட்",
    "Sep": "செப்டம்பர்",
    "Oct": "அக்டோபர்",
    "Nov": "நவம்பர்",
    "Dec": "டிசம்பர்",
  };

  static Map<String, String> monthNameMapNumber = {
    "Jan": "01",
    "Feb": "02",
    "Mar": "03",
    "Apr": "04",
    "May": "05",
    "Jun": "06",
    "Jul": "07",
    "Aug": "08",
    "Sep": "09",
    "Oct": "10",
    "Nov": "11",
    "Dec": "12",
  };

  static List listColors = [
    const Color(0xFFFACC7F),
    const Color(0xFFA5D6A7),
    const Color(0xFFEE9A9A),
    const Color(0xFFB0BEC5),
    const Color(0xFFCF93D9),
    const Color(0xFFFFD8B1),
    const Color(0xFFFCF59D),
    const Color(0xFFA8EFFD),
    const Color(0xFFFC9DA5),
    const Color(0xFFE0D986),
    const Color(0xFFB4F8C7),
    const Color(0xFFFACC7F),
    const Color(0xFFA5D6A7),
    const Color(0xFFEE9A9A),
    const Color(0xFFB0BEC5),
    const Color(0xFFCF93D9),
    const Color(0xFFFFD8B1),
    const Color(0xFFFCF59D),
    const Color(0xFFA8EFFD),
    const Color(0xFFFC9DA5),
    const Color(0xFFE0D986),
    const Color(0xFFB4F8C7),
    const Color(0xFFFACC7F),
    const Color(0xFFA5D6A7),
    const Color(0xFFEE9A9A),
    const Color(0xFFB0BEC5),
    const Color(0xFFCF93D9),
    const Color(0xFFFFD8B1),
    const Color(0xFFFCF59D),
    const Color(0xFFA8EFFD),
    const Color(0xFFFC9DA5),
    const Color(0xFFE0D986),
    const Color(0xFFB4F8C7),
    const Color(0xFF80B5FF),
  ];

  static List<Menu> listRasiMenus = [
    Menu(
        title: "மேஷம்",
        image: "assets/images/rasi/rasi/mesam.webp",
        object: "1"),
    Menu(
        title: "ரிஷபம்",
        image: "assets/images/rasi/rasi/risabam.webp",
        object: "2"),
    Menu(
        title: "மிதுனம்",
        image: "assets/images/rasi/rasi/mithunam.webp",
        object: "3"),
    Menu(
        title: "கடகம்",
        image: "assets/images/rasi/rasi/kadakam.webp",
        object: "4"),
    Menu(
        title: "சிம்மம்",
        image: "assets/images/rasi/rasi/simmam.webp",
        object: "5"),
    Menu(
        title: "கன்னி",
        image: "assets/images/rasi/rasi/kanni.webp",
        object: "6"),
    Menu(
        title: "துலாம்",
        image: "assets/images/rasi/rasi/thulam.webp",
        object: "7"),
    Menu(
        title: "விருச்சிகம்",
        image: "assets/images/rasi/rasi/virichikam.webp",
        object: "8"),
    Menu(
        title: "தனுசு",
        image: "assets/images/rasi/rasi/dhanushu.webp",
        object: "9"),
    Menu(
        title: "மகரம்",
        image: "assets/images/rasi/rasi/magaram.webp",
        object: "10"),
    Menu(
        title: "கும்பம்",
        image: "assets/images/rasi/rasi/kumbam.webp",
        object: "11"),
    Menu(
        title: "மீனம்",
        image: "assets/images/rasi/rasi/meenam.webp",
        object: "12")
  ];

  
  static List<Menu> listNatchathiramMenus = [
    Menu(
      title: "அஸ்வினி",
      image: "https://media.mpdatahub.com/notifyphotos/1aswini.png",
      object: "aswhini",
    ),
    Menu(
      title: "பரணி",
      image: "https://media.mpdatahub.com/notifyphotos/2bharani.png",
      object: "bharani",
    ),
    Menu(
      title: "கார்த்திகை",
      image: "https://media.mpdatahub.com/notifyphotos/3krithikai.png",
      object: "karthigai",
    ),
    Menu(
      title: "ரோகிணி",
      image: "https://media.mpdatahub.com/notifyphotos/4rohini.png",
      object: "rohini",
    ),
    Menu(
      title: "மிருகசீரிடம்",
      image: "https://media.mpdatahub.com/notifyphotos/5mirugasirudam.png",
      object: "mirugasirisham",
    ),
    Menu(
      title: "திருவாதிரை",
      image: "https://media.mpdatahub.com/notifyphotos/6thiruvathirai.png",
      object: "tiruvadhirai",
    ),
    Menu(
      title: "புனர்பூசம்",
      image: "https://media.mpdatahub.com/notifyphotos/7punarpusam.png",
      object: "punarpoosam",
    ),
    Menu(
      title: "பூசம்",
      image: "https://media.mpdatahub.com/notifyphotos/8poosam.png",
      object: "poosam",
    ),
    Menu(
      title: "ஆயில்யம்",
      image: "https://media.mpdatahub.com/notifyphotos/9aayilyam.png",
      object: "ayilyam",
    ),
    Menu(
      title: "பூரம்",
      image: "https://media.mpdatahub.com/notifyphotos/10pooram.png",
      object: "puram",
    ),
    Menu(
      title: "உத்திரம்",
      image: "https://media.mpdatahub.com/notifyphotos/11uthiram.png",
      object: "uthiram",
    ),
    Menu(
      title: "ஹஸ்தம்",
      image: "https://media.mpdatahub.com/notifyphotos/12hastham.png",
      object: "hastam",
    ),
    Menu(
      title: "சித்திரை",
      image: "https://media.mpdatahub.com/notifyphotos/13chithrai.png",
      object: "chithirai",
    ),
    Menu(
      title: "சுவாதி",
      image: "https://media.mpdatahub.com/notifyphotos/14swathi.png",
      object: "swaathi",
    ),
    Menu(
      title: "விசாகம்",
      image: "https://media.mpdatahub.com/notifyphotos/15visagam.png",
      object: "visaakam",
    ),
    Menu(
      title: "அனுஷம்",
      image: "https://media.mpdatahub.com/notifyphotos/16anusham.png",
      object: "anusham",
    ),
    Menu(
      title: "கேட்டை",
      image: "https://media.mpdatahub.com/notifyphotos/17kettai.png",
      object: "kettai",
    ),
    Menu(
      title: "மூலம்",
      image: "https://media.mpdatahub.com/notifyphotos/18moolam.png",
      object: "moolam",
    ),
    Menu(
      title: "பூராடம்",
      image: "https://media.mpdatahub.com/notifyphotos/19pooradam.png",
      object: "pooraadam",
    ),
    Menu(
      title: "உத்திராடம்",
      image: "https://media.mpdatahub.com/notifyphotos/20uthiradam.png",
      object: "uthiraadam",
    ),
    Menu(
      title: "திருவோணம்",
      image: "https://media.mpdatahub.com/notifyphotos/21thiruvonam.png",
      object: "thiruvonam",
    ),
    Menu(
      title: "அவிட்டம்",
      image: "https://media.mpdatahub.com/notifyphotos/22avittam.png",
      object: "avittam",
    ),
    Menu(
      title: "சதயம்",
      image: "https://media.mpdatahub.com/notifyphotos/23sathayam.png",
      object: "sadayam",
    ),
    Menu(
      title: "பூரட்டாதி",
      image: "https://media.mpdatahub.com/notifyphotos/24poorattathi.png",
      object: "poorattathi",
    ),
    Menu(
      title: "ரேவதி",
      image: "https://media.mpdatahub.com/notifyphotos/25revathi.png",
      object: "revathi",
    ),
    Menu(
      title: "உத்திரட்டாதி",
      image: "https://media.mpdatahub.com/notifyphotos/26uthrattathi.png",
      object: "uthirattathi",
    ),
    Menu(
      title: "மகம்",
      image: "https://media.mpdatahub.com/notifyphotos/27magam.png",
      object: "magam",
    ),
  ];

  static List<Menu> listCityMenus = [
    Menu(
        title: "சேலம்",
        image: "assets/images/cities/salem.png",
        object: "salem"),
    Menu(
        title: "கோயம்புத்தூர்",
        image: "assets/images/cities/coimbatore.png",
        object: "coimbatore"),
    Menu(
        title: "சென்னை",
        image: "assets/images/cities/chennai.png",
        object: "chennai"),
    Menu(
        title: "நாமக்கல்",
        image: "assets/images/cities/namakkal.png",
        object: "namakkal"),
    Menu(
        title: "திருப்பூர்",
        image: "assets/images/cities/tiruppur.png",
        object: "tiruppur"),
    Menu(
        title: "கிருஷ்ணகிரி",
        image: "assets/images/cities/krishnagiri.png",
        object: "krishnagiri"),
    Menu(
        title: "திருநெல்வேலி",
        image: "assets/images/cities/tirunelveli.png",
        object: "tirunelveli"),
    Menu(
        title: "தென்காசி",
        image: "assets/images/cities/tenkasi.png",
        object: "tenkasi"),
    Menu(
        title: "கன்னியாகுமரி",
        image: "assets/images/cities/kanyakumari.png",
        object: "kanyakumari"),
    Menu(
        title: "மதுரை",
        image: "assets/images/cities/madurai.png",
        object: "madurai"),
    Menu(
        title: "விருதுநகர்",
        image: "assets/images/cities/virudhunagar.png",
        object: "virudhunagar"),
    Menu(
        title: "தர்மபுரி",
        image: "assets/images/cities/dharmapuri.png",
        object: "dharmapuri"),
    Menu(
        title: "புதுக்கோட்டை",
        image: "assets/images/cities/pudukkottai.png",
        object: "pudukkottai"),
    Menu(
        title: "காஞ்சிபுரம்",
        image: "assets/images/cities/kanchipuram.png",
        object: "kanchipuram"),
    Menu(
        title: "செங்கல்பட்டு",
        image: "assets/images/cities/chengalpattu.png",
        object: "chengalpattu"),
    Menu(
        title: "திருவள்ளூர்",
        image: "assets/images/cities/thiruvallur.png",
        object: "thiruvallur"),
    Menu(
        title: "திருவண்ணாமலை",
        image: "assets/images/cities/thiruvannamalai.png",
        object: "thiruvannamalai"),
    Menu(
        title: "வேலூர்",
        image: "assets/images/cities/vellore.png",
        object: "vellore"),
    Menu(
        title: "விழுப்புரம்",
        image: "assets/images/cities/viluppuram.png",
        object: "viluppuram"),
    Menu(
        title: "திருப்பத்தூர்",
        image: "assets/images/cities/tirupattur.png",
        object: "tirupattur"),
    Menu(
        title: "அரியலூர்",
        image: "assets/images/cities/ariyalur.png",
        object: "ariyalur"),
    Menu(
        title: "கடலூர்",
        image: "assets/images/cities/cuddalore.png",
        object: "cuddalore"),
    Menu(
        title: "மயிலாடுதுறை",
        image: "assets/images/cities/mayiladuthurai.png",
        object: "mayiladuthurai"),
    Menu(
        title: "பெரம்பலூர்",
        image: "assets/images/cities/perambalur.png",
        object: "perambalur"),
    Menu(
        title: "தஞ்சாவூர்",
        image: "assets/images/cities/thanjavur.png",
        object: "thanjavur"),
    Menu(
        title: "திருவாரூர்",
        image: "assets/images/cities/thiruvarur.png",
        object: "thiruvarur"),
    Menu(
        title: "திண்டுக்கல்",
        image: "assets/images/cities/dindigul.png",
        object: "dindigul"),
    Menu(
        title: "திருச்சி",
        image: "assets/images/cities/trichy.png",
        object: "trichy"),
    Menu(
        title: "சிவகங்கை",
        image: "assets/images/cities/sivaganga.png",
        object: "sivaganga"),
    Menu(
        title: "தேனி",
        image: "assets/images/cities/theni.png",
        object: "theni"),
    Menu(
        title: "கரூர்",
        image: "assets/images/cities/karur.png",
        object: "karur"),
    Menu(
        title: "நாகப்பட்டினம்",
        image: "assets/images/cities/nagapattinam.png",
        object: "nagapattinam"),
    Menu(
        title: "ராமநாதபுரம்",
        image: "assets/images/cities/ramanathapuram.png",
        object: "ramanathapuram"),
    Menu(
        title: "நீலகிரி",
        image: "assets/images/cities/nilgiris.png",
        object: "nilgiris"),
    Menu(
        title: "ஈரோடு",
        image: "assets/images/cities/erode.png",
        object: "erode"),
    Menu(
        title: "தூத்துக்குடி",
        image: "assets/images/cities/thoothukudi.png",
        object: "thoothukudi"),
    Menu(
        title: "இராணிப்பேட்டை",
        image: "assets/images/cities/ranipet.png",
        object: "ranipet"),
    Menu(
        title: "கள்ளக்குறிச்சி",
        image: "assets/images/cities/kallakurichi.png",
        object: "kallakurichi"),
  ];

  static List<Menu> listTab1 = [];
  static List<Menu> listTab2 = [];
  static List<Menu> listTab3 = [];
  static List<Menu> listTab4 = [];
  static List<Menu> listTab5 = [];
  static List<Menu> listTab6 = [];
  static List<Menu> listTab7 = [];
  static List<Menu> listTab8 = [];
  static List<Menu> listTab9 = [];
  static List<Menu> listTab10 = [];
  static List<Menu> listTab11 = [];
  static List<Menu> listTab12 = [];
  static List<Menu> listTab13 = [];
  static List<Menu> listTab14 = [];
  static List<Menu> listTab15 = [];
  static List<Menu> listTab16 = [];
  static List<Menu> listTab17 = [];
  static List<Menu> listTab18 = [];

  String appbackground = "";

  static List<Homepagepost> homePosts = [];
  static List<ResPost> youtubePosts = [];
  static List<ResPost> listinformation = [];
  static List<ResPost> listhealthtips = [];
  static List<ResPost> listwomens = [];
  static List<ResPost> listsports = [];
  static List<ResPost> listchatgpt = [];
  static List<ResPost> listeducation = [];
  static List<ResPost> listtechtips = [];
  static List<ResPost> listlaws = [];
  static List<ResPost> liststoryspot = [];
  static List<ResPost> listhowtoapply = [];
  static List<ResPost> listsuccesstory = [];
  static List<ResPost> listmotivation = [];
  static List<ResPost> listyoutubelist = [];
  static List<BannerItem> outerimages = [];
  static List<ResPost> deeplinkposts = [];
  static List<ResPost> searchPosts = [];
  static List<ResPost> trendingallPosts = [];
}
