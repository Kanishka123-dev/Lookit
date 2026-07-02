import 'dart:convert';
import 'dart:io';

import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/ResultCategories.dart';
import 'package:makkalcalendar/models/news/ResultCommon.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetButton.dart';
import '../../core/widgets/WidgetPopup.dart';
import '../../core/widgets/WidgetText.dart';
import '../../models/StateCityModelList.dart';
import '../MainHomeScreen.dart';

class KatturaiEditScreen extends StatefulWidget {
  final int postid;

  const KatturaiEditScreen({super.key, required this.postid});

  @override
  _KatturaiEditScreenState createState() => _KatturaiEditScreenState();
}

class _KatturaiEditScreenState extends State<KatturaiEditScreen> {
  bool isAPILoading = false;
  List<ResContentCategory> listCategories = [];
  ResPost post = ResPost(
      submasteruser: Submasteruser(), category: ResContentSubCategory());
  String? selectedState;
  String? selectedCategory;
  String? selectedDistrict;
  String? selectedCity;

  final _titleController = TextEditingController();
  final _ttfOtherController = TextEditingController();
  final _ttfAreaController = TextEditingController();

  final _messageController = TextEditingController();
  final _imgController = TextEditingController();
  String? networkImage;

  final _articleFormKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  String htmlContent = '';

  TextEditingController _controller = TextEditingController();

  Future<void> _pickImage() async {
    final pickedImage = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _image = pickedImage;
        _imgController.text = _image!.path;
      });
    }
  }

  StateCityModelList jsonResponse = StateCityModelList(data: []);
  List<StateCityModel> listStateCity = [];
  List<String> listDistrict = [];
  List<String> listCity = [];

  Future<void> loadStateCityList() async {
    final String jsonString = await rootBundle
        .loadString('assets/json/state_district_city_info.json');

    jsonResponse = StateCityModelList.fromJson(json.decode(jsonString));
    listStateCity = jsonResponse.data;
    getDistrictList("தமிழ்நாடு");
  }

  getDistrictList(String strState) {
    var listLocalDistrict = listStateCity
        .where((item) => (item.stateTamil.toString() == strState))
        .toList();
    listDistrict.clear();
    for (int i = 0; i < listLocalDistrict.length; i++) {
      if (!listDistrict.contains(listLocalDistrict[i].districtTam)) {
        listDistrict.add(listLocalDistrict[i].districtTam);
      }
    }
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessCalendarCategoryList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  apiAccessCalendarCategoryList() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessCalendarCategory().then((response) {
      listCategories = response;
      loadStateCityList();
      apiAccessPost(widget.postid.toString());
    });
  }

  apiUpdateArticle({required BuildContext buildContext}) async {
    final strTitle = _titleController.text;
    final strMessage = _messageController.text;
    final imgPath = _imgController.text;
    final category_id = int.tryParse(selectedCategory ?? '0');

    String fileName = imgPath.split('/').last;
    FormData formData = FormData.fromMap({
      "image": (imgPath.isNotEmpty)
          ? await MultipartFile.fromFile(imgPath, filename: fileName)
          : "",
      "post_id": widget.postid.toString(),
      "user_id": Constants.strUserId,
      "title": strTitle,
      "message": strMessage,
      "category_id": category_id.toString(),
      "state": "தமிழ்நாடு",
      "district": selectedDistrict.toString(),
      "city": selectedCity.toString(),
      "other_city": _ttfOtherController.text.toString(),
      "area": _ttfAreaController.text.toString(),
    });

    showProgress(buildContext);
    APIServices().postAddArticle(formData).then((response) {
      hideProgress(buildContext);

      String strTitle = "வெற்றி";
      String strMessage = "கட்டுரை வெற்றிகரமாக வெளியிடப்பட்டது";
      customAlertPopup(
          context, Constants.lottieSuccess, strTitle, strMessage, "Ok", (cont) {
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainHomeScreen()),
          );
        });
      });
    });
  }

  apiAccessPost(String strPostId) async {
    APIServices().getPostById(strPostId).then((response) {
      post = response;
      setState(() {
        _titleController.text = post.title.toString();
        _messageController.text = post.description.toString();
        selectedCategory = post.categoryId.toString();
        selectedState = post.state.toString();
        selectedDistrict = post.district.toString();
        getCityList(selectedDistrict.toString());

        selectedCity = post.city.toString();
        _ttfOtherController.text = post.otherCity.toString();
        _ttfAreaController.text = post.area.toString();

        networkImage = post.fullImgPath.toString();
        isAPILoading = false;
      });
    });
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
            "கட்டுரையைச் சேர்க்கவும்",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          )),
      body: isAPILoading
          ? fullScreenLoader()
          : SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _articleFormKey,
                  child: Column(
                    children: [
                      DropdownButtonFormField(
                          validator: (value) {
                            if (value == null) {
                              return "Please select the category";
                            } else if (value == "0" || value == "") {
                              return "Please select the category";
                            } else {
                              return null;
                            }
                          },
                          isExpanded: true,
                          decoration: AppStyle.dropdownDecoration
                              .copyWith(hintText: "வகை", labelText: "வகை"),
                          items: listCategories.map<DropdownMenuItem<String>>(
                              (ResContentCategory value) {
                            return DropdownMenuItem<String>(
                              value: value.id,
                              child: appText(
                                  text: value.id == "0"
                                      ? "Select Category"
                                      : value.name,
                                  style: AppStyle.txtFieldValue),
                            );
                          }).toList(),
                          value: selectedCategory,
                          onChanged: (newValue) {
                            setState(() {
                              setState(() {
                                selectedCategory = newValue!;
                                toast(selectedCategory);
                              });
                            });
                          }),
                      const SizedBox(height: 20),
                      if (selectedCategory == "15") ...[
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
                            decoration: AppStyle.dropdownDecoration.copyWith(
                                hintText: "மாவட்டம்", labelText: "மாவட்டம்"),
                            items: listDistrict
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: appText(
                                    text: value == "0"
                                        ? "Select District"
                                        : value,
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
                            decoration: AppStyle.dropdownDecoration.copyWith(
                                hintText: "நகரம்", labelText: "நகரம்"),
                            items: listCity
                                .map<DropdownMenuItem<String>>((String value) {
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
                      ],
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
                        controller: _titleController,
                        decoration: AppStyle.textFieldDecoration.copyWith(
                            labelText: 'தலைப்பு', hintText: 'தலைப்பு'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter the title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _messageController,
                        decoration: AppStyle.textFieldDecoration.copyWith(
                            labelText: 'விளக்கம்', hintText: 'விளக்கம்'),
                        maxLines: 5,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "விளக்கத்தை உள்ளிடவும்";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                                color: AppColor.colorGrayLight,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.black38)),
                            width: 150,
                            height: 150,
                            child: (_image == null && networkImage != null)
                                ? Image.network(
                                    networkImage!,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(AppImage.login);
                                    },
                                  )
                                : (_image != null)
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
                                  border:
                                      Border.all(color: AppColor.colorWhite)),
                              child: Row(
                                children: [
                                  Icon(Icons.add_photo_alternate,
                                      color: AppColor.colorWhite, size: 24),
                                  SizedBox(height: 10),
                                  appText(
                                      text: "Choose Image",
                                      style: AppStyle.txtSubTitle.copyWith(
                                          fontSize: 14,
                                          color: AppColor.colorWhite)),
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
              if (!_articleFormKey.currentState!.validate()) {
                vibrate();
              } else {
                apiUpdateArticle(buildContext: context);
              }
            }),
      ),
    );
  }
}
