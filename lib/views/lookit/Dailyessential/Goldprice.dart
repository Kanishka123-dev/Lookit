import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';

class GolpriceScreen extends StatefulWidget {
  const GolpriceScreen({super.key});

  @override
  State<GolpriceScreen> createState() => _GolpriceScreenState();
}

class _GolpriceScreenState extends State<GolpriceScreen> {
  Fuelprice? data;
  int selectedDateIndex = 1;
  DateTime selectdate = DateTime.now();
  String state = "";
  Statepricemodal? stateprice;
  List<City> getcities = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This runs after build() is complete and context is safe
      print("Widget tree built!");

      _fetchRelatedNews(selectdate);
      AdMobHelper.loadInterstitialarticle();
      // Example: fetch data, show dialog, call Navigator
    });
  }

  int selectedIndex = 1; // 0 = Yesterday, 1 = Today, 2 = Tomorrow

  String formatDate(DateTime date) {
    return DateFormat("yyyy-MM-dd").format(date); // Example: 10 Sep 2025
  }

  // Future<void> loadJson() async {
  //   final String jsonString =
  //       await rootBundle.loadString('assets/fuel_prices.json');
  //   final jsonData = json.decode(jsonString);
  //   setState(() {
  //     data = jsonData;
  //     getcities = data!.cities;
  //   });
  // }

  Future<void> _fetchRelatedNews(DateTime printdate) async {
    try {
      showProgress(context);
      // print(postId);
      selectdate = DateTime.now();
      print('Fetching related news...');
      final date = formatDate(printdate);
      final postResponse = await http.get(
        Uri.parse('https://api.todaytalks.in/api/fuel-prices/stored'),
      );
      // log('https://tnreaders.in/api/user/postdetailbyid?id=$postId');
      print('Response received===. ${postResponse.statusCode}');

      if (postResponse.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(postResponse.body);

        setState(() {
          getcities =
              List<City>.from(data["cities"].map((x) => City.fromJson(x)));
          stateprice = data["statePrice"] != null
              ? Statepricemodal.fromJson(data["statePrice"])
              : null;
        });

        print('Data fetched successfully.');
        print('Cities: ${getcities[0].petrol}');
        hideProgress(context);
        // setState(() {});

        // print('Related News: $relatedNews');
        // print('Audio Files: $audioFiles');
        // print('Video Files: $videoFiles');
      } else {
        hideProgress(context);
        print('Failed to fetch data. Status code: ${postResponse.statusCode}');
        print('Response body: ${postResponse.body}');
        throw Exception('Failed to fetch data');
      }
    } catch (e) {
      print('Error fetching related news: $e');
    }
  }

  Icon getTrendIcon(String trend) {
    if (trend == "up") {
      return const Icon(Icons.arrow_upward, color: Colors.red, size: 18);
    } else {
      return const Icon(Icons.arrow_downward, color: Colors.green, size: 18);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (getcities == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // final state = data!.state;
    // final cities = data!.cities as List;
    // final dates = data!.date != null
    //     ? {
    //         "yesterday": data!.date!
    //             .subtract(const Duration(days: 1))
    //             .toString()
    //             .split(' ')[0],
    //         "today": data!.date!.toString().split(' ')[0],
    //         "tomorrow": data!.date!
    //             .add(const Duration(days: 1))
    //             .toString()
    //             .split(' ')[0],
    //       }
    //     : {};
    // final dateKeys = ["yesterday", "today", "tomorrow"];

    final dates = [
      selectdate.subtract(const Duration(days: 1)), // Yesterday
      selectdate, // Today
      selectdate.add(const Duration(days: 1)), // Tomorrow
    ];

    return Container(
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(AppImage.lookitgold), fit: BoxFit.cover)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            "Gold & Silver",
            style: GoogleFonts.balooThambi2(
                fontWeight: FontWeight.w600,
                fontSize: 25,
                color: AppColor.colorwhite),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: Image.asset(AppImage.lookitnavcancel, height: 24, width: 24),
            onPressed: () {
              AdMobHelper.showInterstitialarticlesection();
              Navigator.pop(context);
            },
          ),
        ),
        body: getcities.isEmpty
            ? fullScreenLoader()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(3, (index) {
                        final bool isActive = selectedIndex == index;

                        // 🔹 Calculate date for Yesterday, Today, Tomorrow
                        DateTime baseDate = DateTime.now();
                        DateTime date = index == 0
                            ? baseDate
                                .subtract(const Duration(days: 1)) // Yesterday
                            : index == 1
                                ? baseDate // Today
                                : baseDate
                                    .add(const Duration(days: 1)); // Tomorrow

                        final String label = index == 0
                            ? "Yesterday\n${formatDate(date)}"
                            : index == 1
                                ? "Today\n${formatDate(date)}"
                                : "Tomorrow\n${formatDate(date)}";

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                              selectdate = date;

                              if (selectdate.isAfter(DateTime.now())) {
                                // 🚫 Block future date (Tomorrow)
                                customAlertPopup(
                                  context,
                                  "Alert",
                                  "Chosen date",
                                  "Coming Soon...",
                                  "Exit",
                                  (cont) {
                                    setState(() {
                                      selectdate = DateTime.now();
                                      selectedIndex = 1; // reset back to Today
                                      navigatePop(context);
                                    });
                                  },
                                );
                              } else {
                                _fetchRelatedNews(selectdate!);
                              }

                              debugPrint(
                                  "Selected Date: ${selectdate.toIso8601String()}");
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color.fromARGB(255, 2, 51, 50)
                                  : AppColor.colorlightgreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.balooThambi2(
                                color: isActive
                                    ? Colors.white
                                    : AppColor.colorCalDate,
                                fontWeight: isActive
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 30),

                    /// State Prices
                    stateprice == null
                        ? SizedBox()
                        : Stack(
                            clipBehavior: Clip.none,
                            children: [
                              SizedBox(
                                height: 50,
                              ),
                              Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        image: DecorationImage(
                                            image: AssetImage(
                                              AppImage.lookitgoldslideback,
                                            ),
                                            fit: BoxFit.cover)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 50,
                                          ),
                                          // const Divider(),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              _priceColumn(
                                                  "Petrol",
                                                  stateprice!.petrol
                                                      .toString()),
                                              _priceColumn(
                                                  "Diesel",
                                                  stateprice!.diesel
                                                      .toString()),
                                              _priceColumn("Gas",
                                                  stateprice!.cng.toString()),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                top: -20,
                                left: 65,
                                child: Container(
                                  padding: const EdgeInsets.all(
                                      2), // outer border thickness
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColor.colorWhite, width: 0.5),
                                  ),
                                  child: Container(
                                    height: 50,
                                    width: 200,
                                    decoration: BoxDecoration(
                                        gradient: RadialGradient(colors: [
                                          const Color.fromARGB(255, 129, 2, 2),
                                          const Color.fromARGB(255, 92, 0, 0),
                                        ]),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            style: BorderStyle.solid,
                                            width: 1.0,
                                            color: AppColor.colorWhite)),
                                    child: Center(
                                      child: Text(stateprice!.state! ?? "",
                                          style: GoogleFonts.archivoBlack(
                                              fontSize: 18,
                                              color: AppColor.colorwhite)),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                    const SizedBox(height: 20),

                    /// Major Cities
                    Text("Major Cities",
                        style: GoogleFonts.balooThambi2(
                            fontSize: 25,
                            color: Colors.white,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 5),

                    Container(
                      height: 400,
                      child: PageView.builder(
                        controller: PageController(
                            viewportFraction: 0.85, initialPage: 2),
                        itemCount: getcities.length,
                        itemBuilder: (context, index) {
                          final city = getcities[index];
                          return carddetails(city);
                        },
                      ),
                    )
                  ],
                ),
              ),
      ),
    );
  }

  carddetails(City city) {
    return Column(
      children: [
        SizedBox(
          height: 50,
        ),
        Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                  image: AssetImage(
                    AppImage.lookitgoldslideback,
                  ),
                  fit: BoxFit.cover)),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 300,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _priceTile("Petrol", city.petrol.toString()),
                    _priceTile("Diesel", city.diesel.toString()),
                    _priceTile("CNG", city.cng.toString()),
                  ],
                ),
              ),
              Positioned(
                top: -20,
                left: 30,
                child: Container(
                  padding: const EdgeInsets.all(2), // outer border thickness
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColor.colorWhite, width: 0.5),
                  ),
                  child: Container(
                    height: 50,
                    width: 200,
                    decoration: BoxDecoration(
                        gradient: RadialGradient(colors: [
                          const Color.fromARGB(255, 129, 2, 2),
                          const Color.fromARGB(255, 92, 0, 0),
                        ]),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            style: BorderStyle.solid,
                            width: 1.0,
                            color: AppColor.colorWhite)),
                    child: Center(
                      child: Text(city.city!.capitalize(),
                          style: GoogleFonts.archivoBlack(
                              fontSize: 16, color: AppColor.colorwhite)),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _dateCard(String label, String date, {bool isSelected = false}) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.deepPurple : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.deepPurple),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
              color: isSelected ? Colors.white : Colors.black, fontSize: 14),
        ),
      ),
    );
  }

  Widget _priceColumn(String fuel, String data) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: const Color.fromARGB(255, 92, 0, 0),
      ),
      child: Column(
        children: [
          Text(fuel,
              style: GoogleFonts.archivoBlack(
                  fontSize: 18, color: AppColor.colorwhite)),
          Text("₹${data}",
              style: GoogleFonts.archivoBlack(
                  fontSize: 18, color: AppColor.colorwhite)),
          const SizedBox(width: 4),
          switch (fuel) {
            "Petrol" => Image(
                image: AssetImage(
                  AppImage.lookitpetolbumb,
                ),
                height: 40,
                width: 40,
              ),
            "Diesel" => const Image(
                image: AssetImage(AppImage.lookitdieselpumb),
                height: 40,
                width: 40,
              ),
            "Gas" => const Image(
                image: AssetImage(AppImage.lookitcngpumb),
                height: 40,
                width: 40,
              ),
            _ => const Icon(Icons.error, size: 50, color: Colors.red),
          }
        ],
      ),
    );
  }

  Widget _priceTile(String fuel, String dataprice) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10), color: AppColor.colorWhite),
      child: Row(
        children: [
          Expanded(
            child: Text(fuel,
                style: GoogleFonts.balooThambi2(
                    fontSize: 20, color: AppColor.colorBlack)),
          ),
          Expanded(
            child: Text("₹${dataprice}",
                style: GoogleFonts.balooThambi2(
                    fontSize: 20, color: AppColor.colorBlack)),
          ),
          Expanded(
            child: switch (fuel) {
              "Petrol" => Image(
                  image: AssetImage(
                    AppImage.lookitpetolbumb,
                  ),
                  height: 40,
                  width: 40,
                ),
              "Diesel" => const Image(
                  image: AssetImage(AppImage.lookitdieselpumb),
                  height: 40,
                  width: 40,
                ),
              "CNG" => const Image(
                  image: AssetImage(AppImage.lookitcngpumb),
                  height: 40,
                  width: 40,
                ),
              _ => const Icon(Icons.error, size: 50, color: Colors.red),
            },
          )
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}

class Fuelprice {
  DateTime? date;
  Statepricemodal? state;
  List<City> cities;

  Fuelprice({
    this.date,
    this.state,
    required this.cities,
  });

  factory Fuelprice.fromJson(Map<String, dynamic> json) => Fuelprice(
        date: DateTime.parse(json["date"]),
        state: json["statePrice"] != null
            ? Statepricemodal.fromJson(json["statePrice"])
            : null,
        cities: List<City>.from(json["cities"].map((x) => City.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "statePrice": state,
        "cities": List<dynamic>.from(cities.map((x) => x.toJson())),
      };
}

class Statepricemodal {
  String? state;
  double? petrol;
  double? diesel;
  double? cng;
  DateTime? lastUpdated;
  String? id;

  Statepricemodal({
    this.state,
    this.petrol,
    this.diesel,
    this.cng,
    this.lastUpdated,
    this.id,
  });

  factory Statepricemodal.fromJson(Map<String, dynamic> json) =>
      Statepricemodal(
        state: json["state"],
        petrol: json["petrol"].toDouble(),
        diesel: json["diesel"].toDouble(),
        cng: json["cng"].toDouble(),
        lastUpdated: DateTime.parse(json["lastUpdated"]),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "state": state,
        "petrol": petrol,
        "diesel": diesel,
        "cng": cng,
        "lastUpdated": lastUpdated,
        "_id": id,
      };
}

class City {
  String? city;
  double? petrol;
  double? diesel;
  double? cng;
  DateTime? lastUpdated;
  String? id;

  City({
    this.city,
    this.petrol,
    this.diesel,
    this.cng,
    this.lastUpdated,
    this.id,
  });

  factory City.fromJson(Map<String, dynamic> json) => City(
        city: json["city"],
        petrol: json["petrol"].toDouble(),
        diesel: json["diesel"].toDouble(),
        cng: json["cng"].toDouble(),
        lastUpdated: DateTime.parse(json["lastUpdated"]),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "city": city,
        "petrol": petrol,
        "diesel": diesel,
        "cng": cng,
        "lastUpdated": lastUpdated,
        "_id": id,
      };
}
