import 'dart:convert';
import 'dart:io';

import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/Constants.dart';
import '../../core/utils/Support.dart';
import '../../core/widgets/WidgetButton.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/StateCityModelList.dart';
import 'AssetsManageScreen.dart';

class AddAssetsScreen extends StatefulWidget {
  String categoryId;
  String title;

  AddAssetsScreen({Key? key, required this.categoryId, required this.title})
      : super(key: key);

  @override
  _AddAssetsScreenState createState() => _AddAssetsScreenState();
}

class _AddAssetsScreenState extends State<AddAssetsScreen>
    with TickerProviderStateMixin {
  String? selectedDistrict;
  String? selectedCity;

  String? selecteappname = 'makkalcalendar';

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imgController = TextEditingController();
  final _ttfOtherController = TextEditingController();
  final _ttfAreaController = TextEditingController();

  late String userType;
  final _newsFormKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  late int isDeleted;

  Future<void> _pickImage() async {
    final pickedImage = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _image = pickedImage;
        _imgController.text = _image!.path;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      loadStateCityList();
    });
  }

  StateCityModelList jsonResponse = StateCityModelList(data: []);
  List<StateCityModel> listStateCity = [];
  List<String> listDistrict = [];
  List<String> listCity = [];

  Future<void> loadStateCityList() async {
    final String jsonString =
        await rootBundle.loadString('assets/json/state_district_city.json');

    jsonResponse = StateCityModelList.fromJson(json.decode(jsonString));
    listStateCity = jsonResponse.data;
    getDistrictList("தமிழ்நாடு");
  }

  getDistrictList(String strState) {
    var listLocalDistrict = listStateCity
        .where((item) => (item.stateTamil.toString() == strState))
        .toList();
    listDistrict.clear();
    setState(() {
      for (int i = 0; i < listLocalDistrict.length; i++) {
        if (!listDistrict.contains(listLocalDistrict[i].districtTam)) {
          listDistrict.add(listLocalDistrict[i].districtTam);
        }
      }
    });
  }

  getCityList(String strDistrict) {
    var listLocalCity = listStateCity
        .where((item) => (item.districtTam.toString() == strDistrict))
        .toList();
    listCity.clear();
    setState(() {
      for (int i = 0; i < listLocalCity.length; i++) {
        if (!listCity.contains(listLocalCity[i].cityTam)) {
          listCity.add(listLocalCity[i].cityTam);
        }
      }
      listCity.add("Others");
    });
  }

  apiPostGallery({required BuildContext buildContext}) async {
    final strTitle = _titleController.text;
    final strMessage = _descriptionController.text;
    final imgPath = _imgController.text;

    final type = 'image';
    final contenttype = 'images';
    final isVideo = 'no';
    final isAudio = 'no';

    String fileName = imgPath.split('/').last;
    FormData formData = FormData.fromMap({
      "media": (imgPath.isNotEmpty)
          ? await MultipartFile.fromFile(imgPath, filename: fileName)
          : "",
      "user_id": Constants.strUserId,
      "title": strTitle,
      "description": strMessage,
      "category_id": widget.categoryId.toString(),
      "state": "தமிழ்நாடு",
      "district": selectedDistrict.toString(),
      "city": selectedCity.toString(),
      "other_city": _ttfOtherController.text.toString(),
      "area": _ttfAreaController.text.toString(),
      "status": 'disable',
      "type": type,
      "contenttype": contenttype,
      "isVideo": isVideo,
      "isAudio": isAudio
    });

    showProgress(buildContext);
    APIServices().postAddAssets(formData).then((response) {
      hideProgress(buildContext);

      String strTitle = "வெற்றி";
      String strMessage = "புகைப்படம் வெற்றிகரமாக வெளியிடப்பட்டது";
      if (widget.categoryId.toString() == Constants.whatsappCategory) {
        strMessage = "Whataspp தொகுப்பு வெளியிடப்பட்டது";
      }
      if (widget.categoryId.toString() == Constants.specialInfoCategory) {
        strMessage = "விசேஷ தகவல்கள் வெளியிடப்பட்டது";
      }
      if (widget.categoryId.toString() == Constants.galleryCategory) {
        strMessage = "விசேஷ தகவல்கள் வெளியிடப்பட்டது";
      }

      customAlertPopup(
          context, Constants.lottieSuccess, strTitle, strMessage, "Ok", (cont) {
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => AssetsManageScreen(
                      category: widget.categoryId.toString(),
                    )),
          );
        });
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            widget.title,
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: 
      SingleChildScrollView(
        child: Form(
          key: _newsFormKey,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: AppStyle.textFieldDecoration
                      .copyWith(labelText: 'சுருக்கம்', hintText: 'சுருக்கம்'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField(
                    validator: (value) {
                      if (value == null) {
                        return "Please select the district";
                      } else if (value == "0" || value == "") {
                        return "Please select the district";
                      } else {
                        return null;
                      }
                    },
                    isExpanded: true,
                    decoration: AppStyle.dropdownDecoration
                        .copyWith(hintText: "மாவட்டம்", labelText: "மாவட்டம்"),
                    items: listDistrict
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: appText(
                            text: value == "0" ? "Select District" : value,
                            style: AppStyle.txtFieldValue),
                      );
                    }).toList(),
                    value: selectedDistrict,
                    onChanged: (newValue) {
                      setState(() {
                        selectedDistrict = newValue;
                        selectedCity = null;
                        getCityList(selectedDistrict.toString());
                      });
                    }),
                const SizedBox(height: 20),
                DropdownButtonFormField(
                    validator: (value) {
                      if (value == null) {
                        return "Please select the city";
                      } else if (value == "0" || value == "") {
                        return "Please select the city";
                      } else {
                        return null;
                      }
                    },
                    isExpanded: true,
                    decoration: AppStyle.dropdownDecoration
                        .copyWith(hintText: "நகரம்", labelText: "நகரம்"),
                    items:
                        listCity.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: appText(
                            text: value == "0" ? "Select City" : value,
                            style: AppStyle.txtFieldValue),
                      );
                    }).toList(),
                    value: selectedCity,
                    onChanged: (newValue) {
                      setState(() {
                        selectedCity = newValue!;
                      });
                    }),
                const SizedBox(height: 20),
                if (selectedCity == "Others") ...[
                  TextFormField(
                    controller: _ttfOtherController,
                    decoration: AppStyle.textFieldDecoration.copyWith(
                        labelText: 'மற்ற நகரம்', hintText: 'மற்ற நகரம்'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the city name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: _ttfAreaController,
                  decoration: AppStyle.textFieldDecoration
                      .copyWith(labelText: 'இடம்', hintText: 'இடம்'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the area name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: AppStyle.textFieldDecoration.copyWith(
                      labelText: 'Description', hintText: 'Description'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          color: AppColor.colorGrayLight,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: Colors.black38)),
                      width: 150,
                      height: 150,
                      child: (_image != null)
                          ? Image.file(File(_image!.path))
                          : Image.asset(AppImage.login),
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: AppColor.colorChoosePhoto,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AppColor.colorWhite)),
                        child: Row(
                          children: [
                            Icon(Icons.add_photo_alternate,
                                color: AppColor.colorWhite, size: 24),
                            SizedBox(height: 10),
                            appText(
                                text: "Choose Image",
                                style: AppStyle.txtSubTitle.copyWith(
                                    fontSize: 14, color: AppColor.colorWhite)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(10),
        child: greenSubmitButton(
            context: context,
            strButtonName: "சமர்ப்பிக்கவும்",
            callback: () {
              if (!_newsFormKey.currentState!.validate()) {
                vibrate();
              } else {
                if (_image != null) {
                  apiPostGallery(buildContext: context);
                } else {
                  toast("Please upload image");
                  vibrate();
                }
              }
            }),
      ),
    );
  }
}
