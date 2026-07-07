import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';

class RTOListPage extends StatefulWidget {
  @override
  State<RTOListPage> createState() => _RTOListPageState();
}

class _RTOListPageState extends State<RTOListPage> {
  bool isLoading = false;
  List<Rtomodal> rtoData = [];

  @override
  void initState() {
    super.initState();
    loadJsonData();
    AdMobHelper.loadInterstitialarticle();
  }

  Future<void> loadJsonData() async {
    setState(() {
      isLoading = true;
    });

    final String jsonString =
        await rootBundle.loadString('assets/data/rtoassets.json');

    final Map<String, dynamic> jsonData = json.decode(jsonString);

    final List<dynamic> jsonList = jsonData["data"];

    setState(() {
      rtoData = jsonList.map((e) => Rtomodal.fromJson(e)).toList();
      isLoading = false;
    });
  }

  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final filteredList = rtoData.where((rto) {
      final query = searchQuery.toLowerCase();
      return rto.rtocode!.toLowerCase().contains(query) ||
          rto.district!.toLowerCase().contains(query);
    }).toList();

    return Container(
      decoration: BoxDecoration(
          image: DecorationImage(
        image: AssetImage(
          "assets/RTO-Vehicle.webp", // <-- replace with your image
        ),
        fit: BoxFit.cover,
      )),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Container(
              height: 100,
              child: Row(
                children: [
                  IconButton(
                    icon: Image.asset(AppImage.lookitnavback,
                        height: 24, width: 24),
                    onPressed: () {
                      AdMobHelper.showInterstitialarticlesection();
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(
                    width: 25,
                  ),
                  const Text(
                    "RTO Details",
                    style: TextStyle(
                        color: AppColor.colorwhite,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.black, boxShadow: [
                  BoxShadow(
                      color: AppColor.colorBlack,
                      blurRadius: 30,
                      spreadRadius: 30,
                      offset: Offset(0, -10))
                ]),
                child: isLoading
                    ? Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          // 🔍 Search field
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: TextFormField(
                              style: TextStyle(
                                color: Colors.white, // Text color
                                fontSize: 16, // Optional: font size
                                fontWeight:
                                    FontWeight.w500, // Optional: font weight
                              ),
                              decoration: InputDecoration(
                                hintText: "Search RTO Code or District",
                                prefixIcon: const Icon(Icons.search),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.white, width: 1.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                // Border when TextField is focused
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.deepPurple, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                // Optional: border when there's an error
                                errorBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.red, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                // Optional: border when focused and error exists
                                focusedErrorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.redAccent, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value.trim();
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: filteredList.isEmpty
                                ? Center(
                                    child: Container(
                                    height: MediaQuery.of(context).size.width *
                                        0.75,
                                    width: MediaQuery.of(context).size.width *
                                        0.75,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            width: 1,
                                            color: ThemeStore.isDark
                                                ? Color(0XFF1E1E24)
                                                : const Color(0xFFEAEAEA)),
                                        color: ThemeStore.isDark
                                            ? Color(0XFF131316)
                                            : const Color(0xFFF6F6F6)),
                                    child: Column(
                                      children: [
                                        Lottie.asset(
                                            "assets/lottie/emptydata.json",
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.50,
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.50,
                                            repeat: false),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Text(
                                          "No RTO found",
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            color: ThemeStore.isDark
                                                ? AppColor.colorlighthighlight
                                                : AppColor.colorBlack,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                                : ListView.builder(
                                    itemCount: filteredList.length,
                                    itemBuilder: (context, index) {
                                      final rto = filteredList[index];
                                      return Container(
                                        padding: EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                width: 0.5,
                                                color: AppColor.colorBlack),
                                            color: const Color.fromARGB(
                                                235, 255, 255, 255)),
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        child: Theme(
                                          data: Theme.of(context).copyWith(
                                              dividerColor: Colors.transparent),
                                          child: ExpansionTile(
                                            title: Row(
                                              children: [
                                                Container(
                                                  child: Image.asset(
                                                      AppImage
                                                          .lookitrtolocation,
                                                      height: 50),
                                                ),
                                                SizedBox(
                                                  width: 20,
                                                ),
                                                Text(
                                                  rto.rtocode ?? "",
                                                  style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                            children: [
                                              formatrow(
                                                  "District :",
                                                  AppImage.lookitrtodist,
                                                  rto.district ?? ""),
                                              formatrow(
                                                  "Location :",
                                                  AppImage.lookitrtoloc,
                                                  rto.location ?? ""),
                                              formatrow(
                                                  "Type :",
                                                  AppImage.lookitrtooffice,
                                                  rto.type ?? ""),
                                              // ListTile(
                                              //   title: Text("District: ${rto.district ?? ""}"),
                                              // ),
                                              // ListTile(
                                              //   title: Text("Location: ${rto.location ?? ""}"),
                                              // ),
                                              // ListTile(
                                              //   title: Text("Type: ${rto.type ?? ""}"),
                                              // ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

formatrow(String title, String imageurl, String content) {
  return Container(
    // height: 80,
    width: double.infinity,
    child: Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                child: Image.asset(imageurl, height: 30),
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                title,
                style: AppStyle.textStyleSemiBold
                    .copyWith(fontSize: 16, color: AppColor.colorBlack),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            content,
            overflow: TextOverflow.visible,
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 16, color: AppColor.colorBlack),
          ),
        ),
      ],
    ),
  );
}

class Rtomodal {
  int? id;
  String? rtocode;
  String? location;
  String? type;
  String? district;

  Rtomodal({
    this.id,
    this.rtocode,
    this.location,
    this.type,
    this.district,
  });

  factory Rtomodal.fromJson(Map<String, dynamic> json) => Rtomodal(
        id: json["ID"],
        rtocode: json["RTOCODE"],
        location: json["location"],
        type: json["type"],
        district: json["district"],
      );

  Map<String, dynamic> toJson() => {
        "ID": id,
        "RTOCODE": rtocode,
        "location": location,
        "type": type,
        "district": district,
      };
}
