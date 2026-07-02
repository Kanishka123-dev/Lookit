import 'dart:convert';

import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/app_loader.dart';
import '../core/widgets/WidgetSupport.dart';
import '../models/offline_common_data_model.dart';

class SiddhasScreen extends StatefulWidget {
  SiddhasScreen({super.key});

  @override
  State<SiddhasScreen> createState() => _SiddhasScreenState();
}

class _SiddhasScreenState extends State<SiddhasScreen> {
  bool isLoading = false;

  List<SitharInfoData> offlineSitharInfoList = [];

  Future<void> loadOfflineCommonInfo() async {
    isLoading = true;
    setState(() {});

    final String response = await rootBundle
        .loadString('assets/json/commonDataJson/common_data.json');
    final Map<String, dynamic> data = jsonDecode(response);

    final List<dynamic> sitharInfoJson = data['sitharInfo'];

    setState(() {
      offlineSitharInfoList =
          sitharInfoJson.map((json) => SitharInfoData.fromJson(json)).toList();
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadOfflineCommonInfo();
  }

  final DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          "மக்கள் நாட்காட்டி",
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
      body: isLoading
          ? const AppLoader()
          : Container(
              child: Column(
                children: [
                  Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(horizontal: 15),
                      padding: EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                          color: Color(0xFFEEDBFF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColor.colorPrimary.withOpacity(0.5),
                              width: 1)),
                      child: Center(
                        child: Text(
                          "சித்தர்கள் பற்றிய தகவல்கள்",
                          style: GoogleFonts.anekTamil(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: AppColor.colorPrimary),
                        ),
                      )),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: offlineSitharInfoList.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                    color: AppColor.colorbordercolor)),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const VerticalDivider(
                                    width: 0,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColor.calenderprimay,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                topLeft: Radius.circular(5),
                                                topRight: Radius.circular(5),
                                              )),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Center(
                                                  child: Text(
                                                    offlineSitharInfoList[index]
                                                        .name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.anekTamil(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 16,
                                                            color: AppColor
                                                                .colorwhite),
                                                  ),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        const Divider(
                                            height: 0,
                                            color: AppColor.colorGray),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Center(
                                                  child: Text(
                                                    offlineSitharInfoList[index]
                                                        .description
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.anekTamil(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 16,
                                                            color: AppColor
                                                                .colorBlack),
                                                  ),
                                                ),
                                              )
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
