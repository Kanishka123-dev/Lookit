import 'dart:convert';
import 'dart:io';
import '../../models/MonthModel.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/views/Creatersection/Profileview.dart';
import 'package:makkalcalendar/views/lookit/Calender/CalenderHome.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';

class Updateprofile extends StatefulWidget {
  const Updateprofile({Key? key}) : super(key: key);

  @override
  _UpdateprofileState createState() => _UpdateprofileState();
}

class _UpdateprofileState extends State<Updateprofile> {
  final _loginFormKey = GlobalKey<FormState>();
  late TextEditingController _ttfname = TextEditingController();
  late TextEditingController _ttfMobileNumber = TextEditingController();
  late TextEditingController _ttfemail = TextEditingController();
  late TextEditingController dobController = TextEditingController();
  late TextEditingController imgpathcontroller = TextEditingController();
  int? selectedDate;
  MonthModel? selectedMonth;
  int? selectedYear;
  String? selectedrasi;
  String? selectednatchathiram;

  final List<int> dates = List.generate(31, (index) => index + 1);
  // final List<int> months = List.generate(12, (index) => index + 1);
  List<MonthModel> months = Constants.birthMonth;
  List<int> years = [];
  final List<String> rasiList = [
    "மேஷம்",
    "ரிஷபம்",
    "மிதுனம்",
    "கடகம்",
    "சிம்மம்",
    "கன்னி",
    "துலாம்",
    "விருச்சிகம்",
    "தனுசு",
    "மகரம்",
    "கும்பம்",
    "மீனம்",
  ];

  final List<String> natchathiraList = [
    "அசுவினி",
    "பரணி",
    "கார்த்திகை",
    "ரோகிணி",
    "மிருகசீரிடம்",
    "திருவாதிரை",
    "புனர்பூசம்",
    "பூசம்",
    "ஆயில்யம்",
    "மகம்",
    "பூரம்",
    "உத்திரம்",
    "ஹஸ்தம்",
    "சித்திரை",
    "ஸ்வாதி",
    "விசாகம்",
    "அனுஷம்",
    "கேட்டை",
    "மூலம்",
    "பூராடம்",
    "உத்திராடம்",
    "திருவோணம்",
    "அவிட்டம்",
    "சதயம்",
    "பூரட்டாதி",
    "உத்திரட்டாதி",
    "ரேவதி",
  ];

  List<String> talukaList = [];

  bool isloading = false;
  String? selecteddistrict;
  String? selectedtaluka;

  Future<void> gettalukalist(String distname) async {
    setState(() {
      isloading = true;
      talukaList.clear();
      selectedtaluka = null;
    });

    try {
      // 🔹 Load JSON from assets
      final String response = await rootBundle
          .loadString('assets/json/extraJson/state_district_city.json');

      final data = jsonDecode(response);

      // 🔹 Find matching district
      final districtData = data['locationsByDistrict'];

      if (districtData != null &&
          districtData[distname] != null &&
          districtData[distname] is List) {
        talukaList = List<String>.from(districtData[distname]);
      } else {
        talukaList = [];
      }
    } catch (e) {
      debugPrint("Taluka load error: $e");
    }

    setState(() {
      isloading = false;
    });
  }

  List<String> districtList = [
    "சென்னை",
    "கோயம்புத்தூர்",
    "கடலூர்",
    "தர்மபுரி",
    "திண்டுக்கல்",
    "ஈரோடு",
    "காஞ்சிபுரம்",
    "கன்னியாகுமரி",
    "கரூர்",
    "மதுரை",
    "நாகப்பட்டினம்",
    "நாமக்கல்",
    "நீலகிரி (உதகமண்டலம்)",
    "பெரம்பலூர்",
    "புதுக்கோட்டை",
    "இராமநாதபுரம்",
    "சேலம்",
    "சிவகங்கை",
    "தஞ்சாவூர்",
    "தேனி",
    "திருவள்ளூர்",
    "திருவண்ணாமலை",
    "திருவாரூர்",
    "தூத்துக்குடி",
    "திருச்சிராப்பள்ளி",
    "திருநெல்வேலி",
    "வேலூர்",
    "விழுப்புரம்",
    "விருதுநகர்",
    "அரியலூர்",
    "கிருஷ்ணகிரி",
    "திருப்பூர்",
    "செங்கல்பட்டு",
    "கள்ளக்குறிச்சி",
    "இராணிப்பேட்டை",
    "தென்காசி",
    "திருப்பத்தூர்",
    "மயிலாடுதுறை"
  ];

  final ImagePicker _picker = ImagePicker();
  XFile? pickedImage;
  File? croppedImage;

  Future<void> pickAndCropImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image == null) return;

    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Cropper',
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
          aspectRatioPresets: [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
          ],
        ),
      ],
    );

    if (cropped == null) return;

    setState(() {
      croppedImage = File(cropped.path);
      imgpathcontroller.text = croppedImage!.path;
    });

    print("Updated image: ${croppedImage!.path}");
  }

  @override
  void initState() {
    super.initState();

    _loadProfileData();
  }

  _loadProfileData() async {
    setState(() {
      isloading = true;
    });
    years = List.generate(
      DateTime.now().year - 1950 + 1,
      (index) => 1950 + index,
    ).reversed.toList();
    await PreferenceManager.getUserInfo();
    if (Constants.strDOB != "") {
      // dobupdate();
      dobController.text = Constants.strDOB;
    }

    print(selecteddistrict);
    print(Constants.strgender);
    print(Constants.strmarriage);

    if (Constants.strdist != null && Constants.strdist!.isNotEmpty) {
      selecteddistrict = Constants.strdist;
      print(selecteddistrict);
      await gettalukalist(selecteddistrict!);
    }

    if (Constants.strcity != null && Constants.strcity!.isNotEmpty) {
      selectedtaluka = Constants.strcity;
    }

    if (Constants.strrasi != null && Constants.strrasi!.isNotEmpty) {
      selectedrasi = Constants.strrasi;
    }

    if (Constants.strnatchthira != null &&
        Constants.strnatchthira!.isNotEmpty) {
      selectednatchathiram = Constants.strnatchthira;
    }

    if (Constants.strgender != null && Constants.strgender!.isNotEmpty) {
      selectedgender = Constants.strgender!;
      if (selectedgender == "") selected = 0;
      if (selectedgender == "male") selected = 1;
      if (selectedgender == "female") selected = 2;
      if (selectedgender == "others") selected = 3;
    }

    if (Constants.strmarriage != null && Constants.strmarriage!.isNotEmpty) {
      selectedmrg = Constants.strmarriage!;
      if (selectedmrg == "") selectemrg = 0;
      if (selectedmrg == "single") selectemrg = 1;
      if (selectedmrg == "married") selectemrg = 2;
    }

    setState(() {
      _ttfname.text = Constants.strUserName;
      _ttfMobileNumber.text = Constants.strMobileNumber;
      _ttfemail.text = Constants.strEmailAddress;
      isloading = false;
    });
  }

  dobupdate() {
    final dob = Constants.strDOB.split("-");

    selectedDate = int.tryParse(dob[0]);
    selectedYear = int.tryParse(dob[2]);

    if (dob[1] != null) {
      selectedMonth = Constants.birthMonth.firstWhere(
        (element) => element.id == int.tryParse(dob[1]),
      );
    }
    debugPrint(selectedDate.toString());
  }

  updateprofile({required BuildContext buildContext}) async {
    setState(() {
      isloading = true;
    });
    final strname = _ttfname.text;
    final strmobile = _ttfMobileNumber.text;
    final imgPath = imgpathcontroller.text;
    final gender = selectedgender;
    final mrgstatus = selectedmrg ?? "";
    final email = _ttfemail.text;
    final dateofbirth = dobController.text;
    // String? dob;

    // if (selectedDate != null && selectedMonth != null && selectedYear != null) {
    //   dob = "${selectedDate}-${selectedMonth!.id}-${selectedYear}";
    //   print(dob);
    // }

    String fileName = imgPath.split('/').last;
    FormData formData = FormData.fromMap({
      "profile_image": (imgPath.isNotEmpty)
          ? await MultipartFile.fromFile(imgPath, filename: fileName)
          : "",
      "id": Constants.strUserId,
      "name": strname,
      "dob": dateofbirth,
      "mobile": strmobile,
      "email": email,
      "gender": gender,
      "marriage_status": mrgstatus,
      "nachithiram": selectednatchathiram,
      "rasi": selectedrasi,
      "district": selecteddistrict,
      "city": selectedtaluka,
      "state": "Tamilnadu"
    });

    print(dateofbirth);
    print(mrgstatus);
    print(gender);
    print(selecteddistrict);
    print(selectedtaluka);
    print(selectedrasi);
    print(selectednatchathiram);
    print(Constants.strUserId);
    await APIServices().updateProfile(formData).then((response) async {
      await fetchProfile();
      // _apiAccessUserInfo();
      setState(() {
        isloading = false;
      });
      successtoast("Your profile updated successfully");
      // successSnackBar(
      //     context: context, strMessage: "Your profile updated successfully");
      navigatePop(context);
    });
  }

  Future<void> fetchProfile() async {
    print("profile fetcjhing");

    try {
      final response = await APIServices().getAccessUserInfo();

      if (response.code != 200) {
        Vibration.vibrate();
        return;
      }

      Constants.userInfo = response.data[0];
      final u = Constants.userInfo;

      await PreferenceManager.updateUserInfo(
        formatResponseData(u.id.toString()),
        formatResponseData(u.name.toString()),
        formatResponseData(u.mobile.toString()),
        formatResponseData(u.email.toString()),
        formatResponseData(u.dob.toString()),
        formatResponseData(u.referalCode.toString()),
        formatResponseData(u.couponExist.toString()),
        formatResponseData(u.userRights.toString()),
        formatResponseData(u.contentRequest.toString()),
        formatResponseData(u.userRole.toString()),
        formatResponseData(u.profileImage.toString()),
        formatResponseData(u.gender.toString()),
        formatResponseData(u.marriagestatus.toString()),
        formatResponseData(u.district.toString()),
        formatResponseData(u.city.toString()),
        formatResponseData(u.rasi.toString()),
        formatResponseData(u.natchathiram.toString()),
        formatResponseData(u.isCreater.toString()),
      );

      final userModel = UserProfileModel.fromApi(u);
      await UserHiveService.saveUser(userModel);
      await AppSettingsHiveService.setLoggedIn(true);
      await PreferenceManager.getUserInfo();
      await UserHiveService.getUser();
      Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  _apiAccessUserInfo() {
    APIServices().getAccessUserInfo().then((value) async {
      ;
      if (value.code == 200) {
        Constants.userInfo = value.data[0];

        await PreferenceManager.updateUserInfo(
          formatResponseData(Constants.userInfo.id.toString()),
          formatResponseData(Constants.userInfo.name.toString()),
          formatResponseData(Constants.userInfo.mobile.toString()),
          formatResponseData(Constants.userInfo.email.toString()),
          formatResponseData(Constants.userInfo.dob.toString()),
          formatResponseData(Constants.userInfo.referalCode.toString()),
          formatResponseData(Constants.userInfo.couponExist.toString()),
          formatResponseData(Constants.userInfo.userRights.toString()),
          formatResponseData(Constants.userInfo.contentRequest.toString()),
          formatResponseData(Constants.userInfo.userRole.toString()),
          formatResponseData(Constants.userInfo.profileImage.toString()),
          formatResponseData(Constants.userInfo.gender.toString()),
          formatResponseData(Constants.userInfo.marriagestatus.toString()),
          formatResponseData(Constants.userInfo.district.toString()),
          formatResponseData(Constants.userInfo.city.toString()),
          formatResponseData(Constants.userInfo.rasi.toString()),
          formatResponseData(
            Constants.userInfo.natchathiram.toString(),
          ),
          formatResponseData(
            Constants.userInfo.isCreater.toString(),
          ),
        );

        await PreferenceManager.getUserInfo();
        setState(() {
          isloading = false;
        });
        navigatePushAndRemoveUntil(context, MainHomeScreen());
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: "error" ?? '');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, isDark, _) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);
          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              backgroundColor: bgColor,
              title: Text(
                "Profile",
                style: GoogleFonts.anekTamil(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: TextColor),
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
            body: isloading
                ? fullScreenLoader()
                : SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          Container(
                            height: 150,
                            decoration: BoxDecoration(
                              // color: AppColor.colorAppHint,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Stack(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: croppedImage != null
                                      ? ClipOval(
                                          child: Image.file(
                                            File(croppedImage!.path),
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : ClipOval(
                                          child: CachedNetworkImage(
                                            imageUrl: Constants.strprofileicon,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,

                                            // ✨ Fade-in effect
                                            fadeInDuration: const Duration(
                                                milliseconds: 500),

                                            // 🌊 Shimmer loading
                                            placeholder: (context, url) =>
                                                Container(
                                              width: 100,
                                              height: 100,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.grey,
                                              ),
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),

                                            // ❌ Error fallback
                                            errorWidget:
                                                (context, url, error) =>
                                                    Image.asset(
                                              AppImage.lookitprofile,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                ),
                                Positioned.fill(
                                  child: Align(
                                      alignment: Alignment(0.2, 0.7),
                                      child: GestureDetector(
                                        onTap: () {
                                          pickAndCropImage(ImageSource.gallery);
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                              // border: Border.all(
                                              //     width: 0.4, color: AppColor.colorbordercolor),
                                              color: Color(0XFFF6F6F6),
                                              shape: BoxShape.circle),
                                          child: Image.asset(
                                              height: 15,
                                              width: 15,
                                              "assets/images/categoryicon/editicon.png"),
                                        ),
                                      )
                                      // Image.asset( AppImage.lookitexcesmarkicon),
                                      ),
                                )
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 15),
                            child: Form(
                              key: _loginFormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  labeltext("Name", TextColor),
                                  TextFormField(
                                    controller: _ttfname,
                                    style: TextStyle(color: TextColor),
                                    decoration: InputDecoration(
                                      // label: Text("Name"),

                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.auto,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide:
                                            BorderSide(color: highlihtColor),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color.fromARGB(255, 184, 0, 0),
                                          width: 1.5, // full visible border
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color.fromARGB(255, 184, 0, 0),
                                          width: 1.5,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF9700B8),
                                        ),
                                      ),
                                      hintText: 'Please enter your Name',
                                      hintStyle:
                                          TextStyle(color: highlihtColor),
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 5,
                                        horizontal: 2,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your name';
                                      }

                                      if (value.length < 3) {
                                        return "Name should be at least 3 characters long.";
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  labeltext("Date of Birth", TextColor),
                                  // Row(
                                  //   children: [
                                  //     /// DATE
                                  //     Expanded(
                                  //       child: DropdownButtonFormField2<int>(
                                  //         isExpanded: true,
                                  //         style: GoogleFonts.poppins(
                                  //             fontSize: 14,
                                  //             fontWeight: FontWeight.w500,
                                  //             color: AppColor.colorBlack),
                                  //         hint: Text(
                                  //           "Date",
                                  //           style: GoogleFonts.poppins(
                                  //               fontSize: 10,
                                  //               fontWeight: FontWeight.w500,
                                  //               color: TextColor),
                                  //         ),
                                  //         value: dates.contains(selectedDate)
                                  //             ? selectedDate
                                  //             : null,
                                  //         items: dates
                                  //             .map((d) => DropdownMenuItem<int>(
                                  //                   value: d,
                                  //                   child: Text(
                                  //                     d.toString(),
                                  //                     style:
                                  //                         GoogleFonts.poppins(
                                  //                             fontSize: 13,
                                  //                             fontWeight:
                                  //                                 FontWeight
                                  //                                     .w500,
                                  //                             color: TextColor),
                                  //                   ),
                                  //                 ))
                                  //             .toList(),
                                  //         onChanged: (value) {
                                  //           setState(
                                  //               () => selectedDate = value);
                                  //         },
                                  //         decoration: _decoration(),
                                  //         dropdownStyleData:
                                  //             _dropdownStyle(boxColor),
                                  //       ),
                                  //     ),

                                  //     const SizedBox(width: 8),

                                  //     /// MONTH
                                  //     Expanded(
                                  //       child: DropdownButtonFormField2<
                                  //           MonthModel>(
                                  //         isExpanded: true,
                                  //         hint: Text(
                                  //           "Month",
                                  //           style: GoogleFonts.poppins(
                                  //               fontSize: 10,
                                  //               fontWeight: FontWeight.w500,
                                  //               color: TextColor),
                                  //         ),
                                  //         style: GoogleFonts.poppins(
                                  //             fontSize: 14,
                                  //             fontWeight: FontWeight.w500,
                                  //             color: AppColor.colorBlack),
                                  //         value: months.contains(selectedMonth)
                                  //             ? selectedMonth
                                  //             : null,
                                  //         items: months
                                  //             .map((m) =>
                                  //                 DropdownMenuItem<MonthModel>(
                                  //                   value: m,
                                  //                   child: Text(
                                  //                     m.enMonth.toString(),
                                  //                     style:
                                  //                         GoogleFonts.poppins(
                                  //                             fontSize: 13,
                                  //                             fontWeight:
                                  //                                 FontWeight
                                  //                                     .w500,
                                  //                             color: TextColor),
                                  //                   ),
                                  //                 ))
                                  //             .toList(),
                                  //         onChanged: (value) {
                                  //           print(value!.id);
                                  //           setState(
                                  //               () => selectedMonth = value);
                                  //         },
                                  //         decoration: _decoration(),
                                  //         dropdownStyleData:
                                  //             _dropdownStyle(boxColor),
                                  //       ),
                                  //     ),

                                  //     const SizedBox(width: 8),

                                  //     /// YEAR
                                  //     Expanded(
                                  //       child: DropdownButtonFormField2<int>(
                                  //         isExpanded: true,
                                  //         hint: Text("Year",
                                  //             style: GoogleFonts.poppins(
                                  //                 fontSize: 10,
                                  //                 fontWeight: FontWeight.w500,
                                  //                 color: TextColor)),
                                  //         value: years.contains(selectedYear)
                                  //             ? selectedYear
                                  //             : null,
                                  //         style: GoogleFonts.poppins(
                                  //             fontSize: 12,
                                  //             fontWeight: FontWeight.w500,
                                  //             color: AppColor.colorBlack),
                                  //         items: years
                                  //             .map((y) => DropdownMenuItem<int>(
                                  //                   value: y,
                                  //                   child: Text(
                                  //                     y.toString(),
                                  //                     style:
                                  //                         GoogleFonts.poppins(
                                  //                             fontSize: 13,
                                  //                             fontWeight:
                                  //                                 FontWeight
                                  //                                     .w500,
                                  //                             color: TextColor),
                                  //                   ),
                                  //                 ))
                                  //             .toList(),
                                  //         onChanged: (value) {
                                  //           setState(
                                  //               () => selectedYear = value);
                                  //         },
                                  //         decoration: _decoration(),
                                  //         dropdownStyleData:
                                  //             _dropdownStyle(boxColor),
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  TextFormField(
                                    controller: dobController,
                                    style: TextStyle(color: TextColor),

                                    readOnly:
                                        true, // important (prevents keyboard)
                                    decoration: InputDecoration(
                                        hintText:
                                            'Please enter your date of birth',
                                        hintStyle: TextStyle(
                                            fontSize: 12, color: TextColor),
                                        // suffixIcon: Icon(Icons.calendar_today),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide:
                                              BorderSide(color: highlihtColor),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                            color:
                                                Color.fromARGB(255, 184, 0, 0),
                                            width: 1.5, // full visible border
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                            color:
                                                Color.fromARGB(255, 184, 0, 0),
                                            width: 1.5,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF9700B8),
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.all(0)),
                                    onTap: () async {
                                      DateTime? pickedDate =
                                          await DatePicker.showSimpleDatePicker(
                                        context,
                                        firstDate: DateTime(1900),
                                        lastDate: DateTime.now(),
                                        initialDate: DateTime(2000),
                                        dateFormat: "dd-MM-yyyy",
                                        itemTextStyle:
                                            const TextStyle(fontSize: 20),
                                      );

                                      if (pickedDate != null) {
                                        dobController.text =
                                            "${pickedDate.day.toString().padLeft(2, '0')}-"
                                            "${pickedDate.month.toString().padLeft(2, '0')}-"
                                            "${pickedDate.year}";
                                      }
                                    },
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  labeltext("Mobile", TextColor),
                                  TextFormField(
                                    controller: _ttfMobileNumber,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    readOnly: true,
                                    style: TextStyle(color: TextColor),
                                    textInputAction: TextInputAction.none,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: InputDecoration(
                                      // label: Text("Mobile Number"),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                            color: AppColor.colorGray,
                                            width: 1),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                            color: AppColor.colorbordercolor,
                                            width: 1),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                            color: AppColor.colorRed, width: 1),
                                      ),
                                      hoverColor: AppColor.colorPrimary,
                                      focusColor: AppColor.colorPrimary,
                                      hintText:
                                          'Please enter your Mobile Number',
                                      hintStyle: TextStyle(
                                          fontSize: 12, color: TextColor),
                                      isDense: true,
                                      counterText: "", // 🔥 hide 0/10
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 5,
                                        horizontal: 2,
                                      ),
                                    ),
                                    // validator: (value) {
                                    //   if (value == null || value.isEmpty) {
                                    //     return 'Mobile Number required';
                                    //   }
                                    //   if (value.length != 10) {
                                    //     return 'Enter valid 10 digit mobile number';
                                    //   }
                                    //   return null;
                                    // },
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  labeltext("Email", TextColor),
                                  TextFormField(
                                    controller: _ttfemail,
                                    // readOnly: false,
                                    style: TextStyle(color: TextColor),
                                    decoration: InputDecoration(
                                      // label: Text("Mobile Number"),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide:
                                            BorderSide(color: highlihtColor),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color.fromARGB(255, 184, 0, 0),
                                          width: 1.5, // full visible border
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color.fromARGB(255, 184, 0, 0),
                                          width: 1.5,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF9700B8),
                                        ),
                                      ),

                                      hintText: 'Please enter your Email',

                                      hintStyle: TextStyle(
                                          fontSize: 12, color: TextColor),
                                      isDense: true,
                                      counterText: "", // 🔥 hide 0/10
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 5,
                                        horizontal: 2,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return null; // Optional field
                                      }
                                      final emailRegex = RegExp(
                                          r'^[\w.-]+@([\w-]+\.)+[A-Za-z]{2,}$');
                                      if (!emailRegex.hasMatch(value.trim())) {
                                        return "Please enter a valid email address";
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  labeltext("Gender", TextColor),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      customRadio(
                                          1, "Male", TextColor, highlihtColor),
                                      customRadio(2, "Female", TextColor,
                                          highlihtColor),
                                      customRadio(3, "Others", TextColor,
                                          highlihtColor),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Row(
                                    children: [
                                      /// DATE
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          labeltext("Rasi", TextColor),
                                          DropdownButtonFormField2<String>(
                                            isExpanded: true,
                                            style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack),
                                            hint: Text(
                                              "Rasi",
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColor
                                                      .colorbordercolor),
                                            ),
                                            value: selectedrasi,
                                            items: rasiList
                                                .map((d) =>
                                                    DropdownMenuItem<String>(
                                                      value: d,
                                                      child: Text(
                                                        d,
                                                        style: TextStyle(
                                                            color: TextColor),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              setState(
                                                  () => selectedrasi = value);
                                            },
                                            decoration: _decoration(),
                                            dropdownStyleData:
                                                _dropdownStyle(boxColor),
                                          ),
                                        ],
                                      )),

                                      const SizedBox(width: 8),

                                      /// MONTH
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          labeltext("Natchatiram", TextColor),
                                          DropdownButtonFormField2<String>(
                                            isExpanded: true,
                                            hint: Text(
                                              "Natchatiram",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: TextColor),
                                            ),
                                            style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack),
                                            value: selectednatchathiram,
                                            items: natchathiraList
                                                .map((m) =>
                                                    DropdownMenuItem<String>(
                                                      value: m,
                                                      child: Text(
                                                        m,
                                                        style: TextStyle(
                                                            color: TextColor),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              setState(() =>
                                                  selectednatchathiram = value);
                                            },
                                            decoration: _decoration(),
                                            dropdownStyleData:
                                                _dropdownStyle(boxColor),
                                          )
                                        ],
                                      )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Row(
                                    children: [
                                      /// DATE
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          labeltext("District", TextColor),
                                          DropdownButtonFormField2<String>(
                                            isExpanded: true,
                                            style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack),
                                            hint: Text(
                                              "District",
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColor
                                                      .colorbordercolor),
                                            ),
                                            value: districtList
                                                    .contains(selecteddistrict)
                                                ? selecteddistrict
                                                : null,
                                            items: districtList
                                                .map((d) =>
                                                    DropdownMenuItem<String>(
                                                      value: d,
                                                      child: Text(
                                                        d,
                                                        style: TextStyle(
                                                            color: TextColor),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              setState(() =>
                                                  selecteddistrict = value);

                                              gettalukalist(selecteddistrict!);
                                            },
                                            decoration: _decoration(),
                                            dropdownStyleData:
                                                _dropdownStyle(boxColor),
                                          ),
                                        ],
                                      )),

                                      const SizedBox(width: 8),

                                      /// MONTH
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          labeltext("City", TextColor),
                                          DropdownButtonFormField2<String>(
                                            isExpanded: true,
                                            hint: Text(
                                              "City",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColor
                                                      .colorbordercolor),
                                            ),
                                            style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColor.colorBlack),
                                            value: talukaList
                                                    .contains(selectedtaluka)
                                                ? selectedtaluka
                                                : null,
                                            items: talukaList
                                                .map((m) =>
                                                    DropdownMenuItem<String>(
                                                      value: m,
                                                      child: Text(
                                                        m,
                                                        style: TextStyle(
                                                            color: TextColor),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              setState(
                                                  () => selectedtaluka = value);
                                            },
                                            decoration: _decoration(),
                                            dropdownStyleData:
                                                _dropdownStyle(boxColor),
                                          )
                                        ],
                                      )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  labeltext("Marital Status", TextColor),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      custommrgRadio(1, "Single", TextColor,
                                          highlihtColor),
                                      SizedBox(
                                        width: 15,
                                      ),
                                      custommrgRadio(2, "Married", TextColor,
                                          highlihtColor),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    children: [
                                      /// DATE
                                      Expanded(
                                          child: GestureDetector(
                                        onTap: () {
                                          navigatePop(context);
                                          // showDoubleButtonPopup(
                                          //   context,
                                          //   title: "Discard Changes",
                                          //   subtitle:
                                          //       "You have unsaved changes.\nDo you want to discard them?",
                                          //   button1: "Cancel",
                                          //   button2: "Continue",
                                          //   onButton1: () {
                                          //     Navigator.pop(context); // close dialog
                                          //   },
                                          //   onButton2: () {
                                          //     Future.delayed(
                                          //         const Duration(milliseconds: 10),
                                          //         () {
                                          //       navigatePushAndRemoveUntil(
                                          //         context,

                                          //          (),
                                          //       );
                                          //     });
                                          //   },
                                          // );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: AppColor
                                                  .colorExpandHeaderStart,
                                              border: Border.all(
                                                  width: 1,
                                                  color: AppColor
                                                      .colorbordercolor)),
                                          child: Text(
                                            // "Delete",
                                            "Cancel",
                                            style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                color: AppColor.colorwhite,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      )),

                                      const SizedBox(width: 8),

                                      /// MONTH
                                      Expanded(
                                          child: GestureDetector(
                                        onTap: () {
                                          if (_loginFormKey.currentState!
                                              .validate()) {
                                            print(
                                                "Login / Send OTP Button Clicked");
                                            showDoubleButtonPopup(
                                              context,
                                              title: "Submit Changes",
                                              subtitle:
                                                  "You're almost done 😄\nSave your changes to continue.",
                                              button1: "Cancel",
                                              button2: "Continue",
                                              onButton1: () {
                                                Navigator.pop(
                                                    context); // close dialog
                                              },
                                              onButton2: () async {
                                                navigatePop(context);
                                                await updateprofile(
                                                    buildContext: context);
                                                // Navigator.pop(
                                                //     context); // close dialog first

                                                // Future.delayed(
                                                //     const Duration(milliseconds: 150),
                                                //     () {
                                                //   Navigator.push(
                                                //     context,
                                                //     MaterialPageRoute(
                                                //         builder: (_) => Profileview()),
                                                //   );
                                                // }
                                                // );
                                              },
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: AppColor.calenderprimay,
                                              border: Border.all(
                                                  width: 1,
                                                  color: AppColor
                                                      .colorbordercolor)),
                                          child: Text(
                                            "Save",
                                            style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                color: AppColor.colorwhite,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ))
                                    ],
                                  ),
                                  SizedBox(
                                    height: 50,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        });
  }

  showDoubleButtonPopup(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String button1,
    required String button2,
    required VoidCallback onButton1,
    required VoidCallback onButton2,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "double_btn",
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// ICON
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: AppColor.colorwhite,
                      border: Border.all(
                          width: 1, color: AppColor.colorbordercolor),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(AppImage.lookitexcesmarkicon),
                  ),

                  const SizedBox(height: 12),

                  /// TITLE
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppColor.colorBlack,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// SUBTITLE
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: AppColor.colorBlack,
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onButton1,
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColor.colorboxcolor,
                              border:
                                  Border.all(color: AppColor.colorbordercolor),
                            ),
                            child: Text(
                              button1,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: AppColor.colorBlack,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: onButton2,
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0XFF540C97),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              button2,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _decoration() {
    return const InputDecoration(
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColor.colorGray, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide:
            const BorderSide(color: AppColor.colorbordercolor, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColor.colorRed, width: 1),
      ),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 1),
    );
  }

  DropdownStyleData _dropdownStyle(Color boxcolor) {
    return DropdownStyleData(
      maxHeight: 250,
      elevation: 4,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: boxcolor,
          border: Border.all(width: 1, color: AppColor.colorbordercolor)),
      offset: const Offset(-20, 0),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(40),
        thickness: MaterialStateProperty.all(6),
        thumbVisibility: MaterialStateProperty.all(true),
      ),
    );
  }

  int selected = 0;
  String selectedgender = "";
  int selectemrg = 0;
  String selectedmrg = "";

  labeltext(String value, Color textcolor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Text(
        value,
        textAlign: TextAlign.left,
        style: GoogleFonts.poppins(
            color: textcolor, fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }

  Future<void> selectDOB(BuildContext context) async {
    DateTime today = DateTime.now();

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year - 18), // default 18 yrs
      firstDate: DateTime(1900),
      lastDate: today,
    );

    if (picked != null) {
      dobController.text = "${picked.day.toString().padLeft(2, '0')}-"
          "${picked.month.toString().padLeft(2, '0')}-"
          "${picked.year}";
    }
  }

  Widget customRadio(
      int value, String title, Color activeradiocolor, Color unactivecolor) {
    final isSelected = selected == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selected = value;
          selectedgender = title;
          print(selected);
          print(selectedgender);
        });
      },
      child: Row(
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: isSelected ? activeradiocolor : unactivecolor,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
                color: activeradiocolor,
                fontSize: 14,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget custommrgRadio(
      int value, String title, Color activeradiocolor, Color unactivecolor) {
    final isSelected = selectemrg == value;

    return InkWell(
      onTap: () {
        setState(() {
          selectemrg = value;
          selectedmrg = title;
          print(selected);
          print(selectedmrg);
        });
      },
      child: Row(
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: isSelected ? activeradiocolor : unactivecolor,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
                color: activeradiocolor,
                fontSize: 14,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
