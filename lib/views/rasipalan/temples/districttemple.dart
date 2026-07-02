import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/views/rasipalan/temples/templeview.dart';

class Districttemple extends StatefulWidget {
  final String disteng;

  const Districttemple({super.key, required this.disteng});

  @override
  State<Districttemple> createState() => _DistricttempleState();
}

class _DistricttempleState extends State<Districttemple> {
  String distenglish = '';
  bool isLoading = false;
  Map<String, dynamic>? jsonData;

  @override
  void initState() {
    super.initState();
    setState(() {
      distenglish = widget.disteng;
    });
    loadJsonData();
  }

  Future<void> loadJsonData() async {
    setState(() {
      isLoading = true;
    });
    print("function triggerd");
    String data =
        await rootBundle.loadString('assets/json/extraJson/templelist.json');
    Map<String, dynamic> decodedData = jsonDecode(data);
    print(decodedData);
    if (decodedData.containsKey("districts")) {
      List<dynamic> districts = decodedData["districts"];

      print(districts.length);
      jsonData = districts.firstWhere(
        (entry) => entry["disnameng"] == distenglish,
        orElse: () => null,
      );

      setState(() {
        isLoading = false;
      });
    } else {
      setState(() {
        jsonData = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColor.colorGrayLightHigh,
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            navigatePop(context);
          },
        ),
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
      ),
      body: SingleChildScrollView(
          child: jsonData == null
              ? Column(
                  children: [
                    Center(child: fullScreenLoader()),
                  ],
                )
              : Column(children: [
                  formatPageHeadertitle2(
                    "${jsonData!['disnametam']}மாவட்டத்தில் உள்ள கோயில்கள்",
                  ),
                  formatkovillist(context, jsonData!, screenWidth)
                ])),
    );
  }
}

formatkovillist(
    BuildContext context, Map<String, dynamic> jsonData, double? width) {
  List<dynamic> templeList = jsonData['temples'] as List<dynamic>? ?? [];

  return Container(
    margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min, // ✅ Prevents infinite height
      children: templeList.map<Widget>((timing) {
        return GestureDetector(
          onTap: () {
            navigatePush(context, Templeview(jsondata: timing));
          },
          child: Container(
            decoration: AppStyle.cardDecoration.copyWith(
              border: Border.all(width: 1, color: AppColor.colorPrimary),
            ),
            margin: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start, // ✅ Aligns content properly
              children: [
                Container(
                  margin: EdgeInsets.all(5),
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: NetworkImage(
                        timing['imageurl'] ??
                            "https://via.placeholder.com/150", // ✅ Prevents null error
                      ),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Container(
                  width: MediaQuery.of(context).size.width / 2.5,
                  height: 160,
                  child: Column(
                    // crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment:
                        CrossAxisAlignment.start, // ✅ Aligns text properly
                    mainAxisSize: MainAxisSize.min, // ✅ Prevents layout issues
                    children: [
                      Text(
                        timing['name'] ?? "பெயர் இல்லை",
                        style: AppStyle.textStyleBold.copyWith(
                          fontSize: 13,
                          color: AppColor.colorBlack,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2, // ✅ Limits lines to avoid overflow
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        timing['location'] ?? "பெயர் இல்லை",
                        style: AppStyle.textStyleBold.copyWith(
                          fontSize: 12,
                          color: AppColor.colorBlack,
                        ),
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2, // ✅ Limits lines to avoid overflow
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    ),
  );
}

formatcontainer(
  BuildContext context,
  String imgurl,
  String kovilname,
  String location,
) {
  return Container(
    decoration: AppStyle.cardDecoration
        .copyWith(border: Border.all(width: 1, color: AppColor.colorPrimary)),
    margin: const EdgeInsets.only(top: 10),
    child: Row(children: [
      Container(
          margin: EdgeInsets.all(5),
          height: 150,
          width: 150,
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: NetworkImage(imgurl), fit: BoxFit.fill))),
      SizedBox(
        width: 10,
      ),
      Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          child: Flexible(
            child: Text(
              kovilname,
              style: AppStyle.textStyleNormal
                  .copyWith(fontSize: 12, color: AppColor.colorBlack),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        // Expanded(location),
      ]),
    ]),
  );
}
