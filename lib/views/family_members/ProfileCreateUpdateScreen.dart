import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/views/family_members/ProfileViewScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import '../../../api_services/APIServices.dart';
import '../../../core/res/AppColor.dart';
import '../../../core/res/AppStyle.dart';
import '../../../core/utils/AppDateUtils.dart';
import '../../../core/utils/AppNavigator.dart';
import '../../../core/utils/Constants.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/AddressFetchManager.dart';
import '../../core/utils/DateTimePickManager.dart';
import '../../core/utils/FileAccessManager.dart';
import '../../core/widgets/WidgetButton.dart';
import '../../core/widgets/WidgetPopup.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../core/widgets/WidgetTextFormField.dart';
import '../../models/profiles/ResultAstroProfile.dart';

class ProfileCreateUpdateScreen extends StatefulWidget {
  String profileId;

  ProfileCreateUpdateScreen({super.key, required this.profileId});

  @override
  State<ProfileCreateUpdateScreen> createState() => _ProfileCreateUpdateScreenState();
}

class _ProfileCreateUpdateScreenState extends State<ProfileCreateUpdateScreen> {
  bool isLoading = true;
  ResConnectedProfile selectedProfileInfo = ResConnectedProfile();

  final TextEditingController _ttfFirstName = TextEditingController();
  final TextEditingController _ttfCountryCode =
      TextEditingController(text: "+91");
  final TextEditingController _ttfPhoneNumber = TextEditingController();
  final TextEditingController _ttfDOB = TextEditingController();
  final TextEditingController _ttfAddress = TextEditingController();

  List<String> listRelations = [
    'My Self',
    "Son",
    "Daughter",
    "Wife",
    "Husband",
    "Brother",
    "Sister",
    "Guardian"
  ];
  bool isFirstLoad = true;

  String strRelation = "My Self";
  String strGender = "male";
  String strImage = "";
  String strDOB = "";
  String strTime = "";
  String filePath = "";
  String strLat = "0.0";
  String strLng = "0.0";

  GlobalKey<FormState> userFormKey = GlobalKey();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.profileId != "0") {
        accessProfileById(buildContext: context, profileId: widget.profileId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
              border: Border(
            bottom: BorderSide(
              color: Color(0XFFD9D9D9),
              width: 1,
            ),
          )),
          child: AppBar(
            backgroundColor: AppColor.colorWhite,
            centerTitle: true,
            title: appText(
                text: (widget.profileId != "0")?"Update Profile":"Create Profile",
                style: AppStyle.txtHeader.copyWith(fontSize: 18)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: userFormKey,
          child: Container(
            width: screen.width,
            margin: EdgeInsets.all(16),
            child: Column(
              children: [
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      (filePath == "")
                          ? showCircularImage(
                              context: context,
                              height: 100,
                              width: 100,
                              border: true,
                              placeholder: AppImage.imgUserPlaceHolder,
                              imageURL: selectedProfileInfo!.fullImgPath.toString())
                          : showCircularImageFromFile(
                              context: context,
                              height: 100,
                              width: 100,
                              border: true,
                              placeholder: AppImage.imgUserPlaceHolder,
                              imageURL: filePath),
                      Positioned(
                        left: 65,
                        top: 65,
                        child: uploadCamera(
                            context: context,
                            callback: () {
                              fetchProfilePic(context);
                            }),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 20),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the name";
                    }
                    return null;
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfFirstName,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(50),
                    FilteringTextInputFormatter(RegExp("[a-z A-Z]"),
                        allow: true),
                  ],
                  textInputType: TextInputType.text,
                  headerLabelText: "Name",
                  labelText: "Enter your name",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
                //Text Fields
                const SizedBox(height: 30),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please choose dob";
                    }
                    return null;
                  },
                  isReadOnly: true,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfDOB,
                  inputFormatters: const [],
                  textInputType: TextInputType.datetime,
                  labelText: "DD/MM/YYYY",
                  headerLabelText: "Date Of Birth",
                  onTap: () {
                    openDatePicker(context);
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                Align(
                    alignment: Alignment.bottomLeft, child: ttfLabel("Gender")),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: RadioListTile(
                        activeColor: AppColor.colorPrimary,
                        contentPadding: EdgeInsets.zero,
                        visualDensity: zeroVisualDensity(),
                        title: appText(
                          text: "Male",
                          style: AppStyle.textAppStyle.copyWith(fontSize: 14),
                        ),
                        value: "male",
                        groupValue: strGender,
                        onChanged: (value) {
                          setState(() {
                            strGender = value.toString();
                          });
                        },
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColor.colorPrimary,
                        visualDensity: zeroVisualDensity(),
                        title: appText(
                          text: "Female",
                          style: AppStyle.textAppStyle.copyWith(
                              fontSize: 14, color: AppColor.colorTextDark),
                        ),
                        value: "female",
                        groupValue: strGender,
                        onChanged: (value) {
                          setState(() {
                            strGender = value.toString();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                WidgetTextFormField(
                  isReadOnly: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the birth place";
                    }
                    return null;
                  },
                  onTap: () {
                    navigatePushCallBack(
                        context,
                        AddressFetchManager(
                          lat: '0.0',
                          lng: '0.0',
                        )).then((value) {
                      strLat = value["lat"];
                      strLng = value["lng"];
                      _ttfAddress.text = value["full_address"].toString();
                    });
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfAddress,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                  textInputType: TextInputType.text,
                  headerLabelText: "Birth Place",
                  labelText: "Enter your birth place",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 25),
                Align(
                    alignment: Alignment.bottomLeft,
                    child: ttfLabel("Relationship")),
                DropdownButtonFormField(
                    validator: (value) {
                      if (value == null) {
                        return "please choose relationship";
                      } else if (value == "0" || value == "") {
                        return "please choose relationship";
                      } else {
                        return null;
                      }
                    },
                    decoration: AppStyle.dropdownDecoration
                        .copyWith(hintText: "Relationship", labelText: ""),
                    items: listRelations
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: appText(
                            text: value == "" ? "Select Relationship" : value,
                            style: AppStyle.textAppStyle),
                      );
                    }).toList(),
                    value: strRelation,
                    onChanged: (newValue) {
                      setState(() {
                        strRelation = newValue!;
                      });
                    }),
                SizedBox(height: 20),
                primaryButton(
                    context: context,
                    strButtonName: "Submit",
                    callback: () {
                      if (userFormKey.currentState!.validate()) {
                        FocusScope.of(context).unfocus();
                        if (widget.profileId == "0") {
                          createConnectedProfile(context);
                        } else {
                          updatedConnectedProfile(context);
                        }
                      } else {
                        Vibration.vibrate();
                      }
                      return null;
                    }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  fetchProfilePic(BuildContext context) {
    accessImagePicker(context: context).then((originalImage) {
      if (originalImage != null && originalImage != "") {
        cropImage(context: context, imageFile: originalImage, quality: 50)
            .then((croppedImage) {
          setState(() {
            filePath = croppedImage!.path.toString();
          });
          postUploadImage(context, croppedImage!.path.toString());
        });
      } else {
        failedSnackBar(
            context: context,
            strMessage: "Sorry! We could not fetch the image.");
      }
    });
  }

  postUploadImage(BuildContext context, String imagePath) async {
    showProgress(context);
    APIServices().postUploadImage(imagePath, "user").then((value) {
      hideProgress(context);
      if (value.status) {
        strImage = value.data!.image_name;
      } else {
        Vibration.vibrate();
        failedSnackBar(context: context, strMessage: value.message);
      }
    });
  }

  openDatePicker(BuildContext context) {
    callDOBDatePicker(context).then((value) {
      if (value.toString() != "") {
        strDOB = value.toString();
        _ttfDOB.text = AppDateUtils.formatDateFromString(
            strDOB, AppDateUtils.DatePattern8);
        callTimePicker(context).then((value) {
          if (value.toString() != "") {
            if(value.toString().endsWith("AM") || value.toString().endsWith("PM")){
              strTime =  AppDateUtils.convertTo24HourFormat(value.toString());
            } else {
              strTime = value.toString();
            }
            _ttfDOB.text = AppDateUtils.formatDateFromString(
                    strDOB, AppDateUtils.DatePattern8) +
                " " +
                AppDateUtils.formatTimeFromString(
                    strTime, AppDateUtils.DatePattern11);
          }
        });
      }
    });
  }

  createConnectedProfile(BuildContext context) {
    showProgress(context);

    var userInfo = {
      'user_id': Constants.strUserId,
      'parent_guidance': Constants.strUserId,
      'child_name': _ttfFirstName.text.toString(),
      'child_phone': _ttfPhoneNumber.text.toString(),
      'child_relation': strRelation,
      'birth_location': _ttfAddress.text.toString(),
      'talent_profile_img': strImage,
      'gender': strGender,
      'dob': strDOB,
      'time': strTime,
      'lat': strLat,
      'lng': strLng
    };

    APIServices().createConnectedProfile(userInfo).then((value) {
      hideProgress(context);
      if (value.status) {
        customAlertPopup(context, Constants.lottieSuccess, "Successful!",
            "Profile Created Successfully.", "OK", (context) {
          navigatePushReplacement(
              context, ProfileViewScreen(profileId: value.data!.id.toString()));
        });
      } else {
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  updatedConnectedProfile(BuildContext context) {
    showProgress(context);

    var userInfo = {
      'child_name': _ttfFirstName.text.toString(),
      'child_phone': _ttfPhoneNumber.text.toString(),
      'child_relation': strRelation,
      'birth_location': _ttfAddress.text.toString(),
      'talent_profile_img': strImage,
      'gender': strGender,
      'dob': strDOB,
      'time': strTime,
      'lat': strLat,
      'lng': strLng
    };

    APIServices()
        .updatedConnectedProfile(widget.profileId, userInfo)
        .then((value) {
      hideProgress(context);
      if (value.status) {
        customAlertPopup(context, Constants.lottieSuccess, "Successful!",
            "Profile Updated Successfully.", "OK", (context) {
          navigatePushReplacement(
              context, ProfileViewScreen(profileId: widget.profileId));
        });
      } else {
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  accessProfileById(
      {required BuildContext buildContext, required String profileId}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessProfileById(profileId).then((response) {
      selectedProfileInfo = response.data!;
      loadOldData();
    });
  }

  loadOldData() {
    setState(() {
      strDOB = selectedProfileInfo.dob.toString();
      strTime = selectedProfileInfo!.time.toString();
      strImage = selectedProfileInfo!.talentProfileImg.toString();
      strGender = selectedProfileInfo!.gender.toString();
      strLat = selectedProfileInfo!.lat.toString();
      strLng = selectedProfileInfo!.lng.toString();
      strRelation = selectedProfileInfo!.childRelation.toString();

      _ttfFirstName.text = selectedProfileInfo!.childName.toString();
      _ttfPhoneNumber.text = selectedProfileInfo!.childPhone.toString();
      _ttfDOB.text =
          AppDateUtils.formatDateFromString(strDOB, AppDateUtils.DatePattern8) +
              " " +
              AppDateUtils.formatTimeFromString(
                  strTime, AppDateUtils.DatePattern11);
      _ttfAddress.text = selectedProfileInfo!.birthLocation.toString();
      isLoading = false;
    });
    // final TextEditingController _ttfFirstName = TextEditingController();
    // final TextEditingController _ttfCountryCode =
    // TextEditingController(text: "+91");
    // final TextEditingController _ttfPhoneNumber = TextEditingController();
    // final TextEditingController _ttfDOB = TextEditingController();
    // final TextEditingController _ttfAddress = TextEditingController();
  }
}
