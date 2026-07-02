import 'package:makkalcalendar/models/profiles/ResultServiceProvider.dart';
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
import '../../core/utils/DateTimePickManager.dart';
import '../../core/utils/FileAccessManager.dart';
import '../../core/widgets/WidgetButton.dart';
import '../../core/widgets/WidgetPopup.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../core/widgets/WidgetText.dart';
import '../../core/widgets/WidgetTextFormField.dart';

class ServiceProfileCreateUpdateScreen extends StatefulWidget {
  String profileId;
  String type;

  ServiceProfileCreateUpdateScreen(
      {super.key, required this.profileId, required this.type});

  @override
  State<ServiceProfileCreateUpdateScreen> createState() =>
      _ServiceProfileCreateUpdateScreenState();
}

class _ServiceProfileCreateUpdateScreenState
    extends State<ServiceProfileCreateUpdateScreen> {
  bool isLoading = true;
  ResServiceProvider selectedProfileInfo = ResServiceProvider();

  final TextEditingController _ttfFirstName = TextEditingController();
  final TextEditingController _ttfCountryCode =
      TextEditingController(text: "+91");
  final TextEditingController _ttfPhoneNumber =
      TextEditingController(text: Constants.strMobileNumber);
  final TextEditingController _ttfDOB = TextEditingController();
  final TextEditingController _ttfAddress = TextEditingController();
  final TextEditingController _ttfAadharNumber = TextEditingController();
  final TextEditingController _ttfExperienceYear = TextEditingController();
  final TextEditingController _ttfExperienceDesc = TextEditingController();

  bool isFirstLoad = true;
  String strGender = "male";
  String strImage = "";
  String strDOB = "";
  String filePath = "";

  GlobalKey<FormState> userFormKey = GlobalKey();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.profileId != "0")
        accessAstrologyProfileById(
            buildContext: context, strId: widget.profileId);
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
                text: (widget.profileId != "0")
                    ? "Update Profile"
                    : "Create Profile",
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
                              imageURL:
                                  selectedProfileInfo!.fullImgPath.toString())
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
                const SizedBox(
                  height: 30,
                ),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the phone number";
                    }
                    return null;
                  },
                  isReadOnly: true,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfPhoneNumber,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(10),
                  ],
                  textInputType: TextInputType.number,
                  headerLabelText: "Phone Number",
                  labelText: "Enter your phone number",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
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
                  height: 30,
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
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the aadhar number";
                    } else if (value.length<12) {
                      return "Please enter the valid aadhar number";
                    } else
                      return null;
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfAadharNumber,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(12),
                  ],
                  textInputType: TextInputType.number,
                  headerLabelText: "Aadhar Number",
                  labelText: "Enter your aadhar number",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 25),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the address";
                    }
                    return null;
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfAddress,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                  textInputType: TextInputType.text,
                  headerLabelText: "Address",
                  labelText: "Enter your address",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 25),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the experience";
                    }
                    return null;
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfExperienceYear,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                  textInputType: TextInputType.number,
                  headerLabelText: "Experience (In Years)",
                  labelText: "Enter your experience",
                  hintText: "",
                  maxLine: 1,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 25),
                WidgetTextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the description";
                    }
                    return null;
                  },
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  controller: _ttfExperienceDesc,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(300),
                  ],
                  textInputType: TextInputType.multiline,
                  headerLabelText: "About Your Self",
                  labelText: "Enter about your self",
                  hintText: "",
                  maxLine: 3,
                  action: TextInputAction.done,
                ),
                const SizedBox(height: 25),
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
    APIServices().postUploadImage(imagePath, "astrologer").then((value) {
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
      }
    });
  }

  createConnectedProfile(BuildContext context) {
    showProgress(context);

    var userInfo = {
      'user_id': Constants.strUserId,
      'name': _ttfFirstName.text.toString(),
      'phonenumber': _ttfPhoneNumber.text.toString(),
      'address': _ttfAddress.text.toString(),
      'profile_img': strImage,
      'gender': strGender,
      'dob': strDOB,
      'service_type_id': widget.type,
      'aadhar_number': _ttfAadharNumber.text.toString(),
      'experience': _ttfExperienceYear.text.toString(),
      'exp_desc': _ttfExperienceDesc.text.toString(),
    };

    APIServices().createServiceProfile(userInfo).then((value) {
      hideProgress(context);
      if (value.status) {
        customAlertPopup(
            context,
            Constants.lottieSuccess,
            "Successful!",
            "Profile Created Successfully. We will update you once get verified",
            "OK", (context) {
          navigatePop(context);
        });
      } else {
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  updatedConnectedProfile(BuildContext context) {
    showProgress(context);

    var userInfo = {
      'name': _ttfFirstName.text.toString(),
      'phonenumber': _ttfPhoneNumber.text.toString(),
      'address': _ttfAddress.text.toString(),
      'profile_img': strImage,
      'gender': strGender,
      'dob': strDOB,
      'aadhar_number': _ttfAadharNumber.text.toString(),
      'experience': _ttfExperienceYear.text.toString(),
      'exp_desc': _ttfExperienceDesc.text.toString(),
    };

    APIServices()
        .updateServiceProfile(widget.profileId, userInfo)
        .then((value) {
      hideProgress(context);
      if (value.status) {
        customAlertPopup(context, Constants.lottieSuccess, "Successful!",
            "Profile Updated Successfully.", "OK", (context) {
          navigatePop(context);
        });
      } else {
        failedSnackBar(context: context, strMessage: "");
      }
    });
  }

  accessAstrologyProfileById(
      {required BuildContext buildContext, required String strId}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessServiceProfileById(strId).then((response) {
      if (response.status == true) {
        selectedProfileInfo = response.data!;
        loadOldData();
      }
    });
  }

  loadOldData() {
    setState(() {
      strDOB = selectedProfileInfo.dob.toString();
      strImage = selectedProfileInfo!.profileImg.toString();
      strGender = selectedProfileInfo!.gender.toString();

      _ttfFirstName.text = selectedProfileInfo!.name.toString();
      _ttfPhoneNumber.text = selectedProfileInfo!.phonenumber.toString();
      _ttfDOB.text =
          AppDateUtils.formatDateFromString(strDOB, AppDateUtils.DatePattern8);
      _ttfAddress.text = selectedProfileInfo!.address.toString();
      _ttfAadharNumber.text = selectedProfileInfo!.aadharNumber.toString();
      _ttfExperienceYear.text = selectedProfileInfo!.experience.toString();
      _ttfExperienceDesc.text = selectedProfileInfo!.expDesc.toString();
      isLoading = false;
    });
  }
}
