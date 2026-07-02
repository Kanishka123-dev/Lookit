import 'dart:convert';
import 'package:google_mobile_ads/google_mobile_ads.dart';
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

class FuelPriceScreen extends StatefulWidget {
  const FuelPriceScreen({super.key});

  @override
  State<FuelPriceScreen> createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends State<FuelPriceScreen> {
  int selectedDateIndex = 1;
  DateTime selectdate = DateTime.now();
  String state = "";
  List<CityFuel> citydataprice = [];
  List<FuelRate> stateprice = [];
  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  bool isloading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This runs after build() is complete and context is safe
      print("Widget tree built!");

      _fetchRelatedNews(selectdate);
      _bannerAd = AdMobHelper.createBannerAdDailyessential(
        onLoaded: () {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onFailed: (error) {
          debugPrint("Banner Failed: $error");
        },
      )..load();
      AdMobHelper.loadInterstitialarticle();
      // Example: fetch data, show dialog, call Navigator
    });
  }

  int selectedIndex = 1;

  String formatDate(DateTime date) {
    return DateFormat("yyyy-MM-dd").format(date);
  }

  Future<void> _fetchRelatedNews(DateTime printdate) async {
    try {
      setState(() {
        isloading = true;
      });
      stateprice.clear();
      citydataprice.clear();

      final date = formatDate(printdate);
      print('Fetching related news...');
      // final test = Uri.parse(
      //     'https://attendance1-backend.onrender.com/api/fuel/getprice/?date=${date}');

      final postResponse = await http.get(
        Uri.parse('https://tnreaders.mpdatahub.com/mobile/fuel-rates'),
      );
      // log('https://tnreaders.in/api/user/postdetailbyid?id=$postId');

      if (postResponse.statusCode == 200) {
        final jsonData = postResponse.body;

        final decoded = json.decode(jsonData);

        final stateFuel = FuelPriceResponse.fromJson(decoded);

        setState(() {
          stateprice = stateFuel.fuelRate;
          citydataprice = stateFuel.cities!;
          state = stateFuel.stateName!;
          isloading = false;
        });
      } else {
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
    if (stateprice == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final dates = [
      selectdate.subtract(const Duration(days: 1)), // Yesterday
      selectdate, // Today
      selectdate.add(const Duration(days: 1)), // Tomorrow
    ];

    return Container(
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(AppImage.lookitcng), fit: BoxFit.cover)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            "Fuel Price",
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
        body: isloading
            ? Column(
                children: [fullScreenLoader()],
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    //   children: List.generate(3, (index) {
                    //     final bool isActive = selectedIndex == index;

                    //     // 🔹 Calculate date for Yesterday, Today, Tomorrow
                    //     DateTime baseDate = DateTime.now();
                    //     DateTime date = index == 0
                    //         ? baseDate
                    //             .subtract(const Duration(days: 1)) // Yesterday
                    //         : index == 1
                    //             ? baseDate // Today
                    //             : baseDate
                    //                 .add(const Duration(days: 1)); // Tomorrow

                    //     final String label = index == 0
                    //         ? "Yesterday\n${formatDate(date)}"
                    //         : index == 1
                    //             ? "Today\n${formatDate(date)}"
                    //             : "Tomorrow\n${formatDate(date)}";

                    //     return GestureDetector(
                    //       onTap: () {
                    //         setState(() {
                    //           selectedIndex = index;
                    //           selectdate = date;

                    //           if (selectdate.isAfter(DateTime.now())) {
                    //             // 🚫 Block future date (Tomorrow)
                    //             customAlertPopup(
                    //               context,
                    //               "Alert",
                    //               "Chosen date",
                    //               "Coming Soon...",
                    //               "Exit",
                    //               (cont) {
                    //                 setState(() {
                    //                   selectdate = DateTime.now();
                    //                   selectedIndex = 1; // reset back to Today
                    //                   navigatePop(context);
                    //                 });
                    //               },
                    //             );
                    //           } else {
                    //             _fetchRelatedNews(selectdate);
                    //           }

                    //           debugPrint(
                    //               "Selected Date: ${selectdate.toIso8601String()}");
                    //         });
                    //       },
                    //       child: Container(
                    //         padding: const EdgeInsets.symmetric(
                    //             horizontal: 16, vertical: 12),
                    //         decoration: BoxDecoration(
                    //           color: isActive
                    //               ? const Color.fromARGB(255, 2, 51, 50)
                    //               : AppColor.colorlightgreen,
                    //           borderRadius: BorderRadius.circular(8),
                    //         ),
                    //         child: Text(
                    //           label,
                    //           textAlign: TextAlign.center,
                    //           style: GoogleFonts.balooThambi2(
                    //             color: isActive
                    //                 ? Colors.white
                    //                 : AppColor.colorCalDate,
                    //             fontWeight: isActive
                    //                 ? FontWeight.bold
                    //                 : FontWeight.normal,
                    //           ),
                    //         ),
                    //       ),
                    //     );
                    //   }),
                    // ),
                    const SizedBox(height: 30),
                    if (stateprice.isNotEmpty) ...[
                      Stack(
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
                                          AppImage.lookitfuelback,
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
                                      SizedBox(
                                        height: 120,
                                        child: GridView.builder(
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 4,
                                            childAspectRatio:
                                                0.7, // adjust height
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10,
                                          ),
                                          itemCount: stateprice.length,
                                          itemBuilder: (context, index) {
                                            final stateupdate =
                                                stateprice[index];
                                            return _priceColumn(
                                                stateupdate.fuelName!,
                                                stateupdate.price.toString());
                                          },
                                        ),
                                      )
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
                                      const Color.fromARGB(255, 2, 129, 125),
                                      const Color.fromARGB(255, 3, 56, 69),
                                    ]),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        style: BorderStyle.solid,
                                        width: 1.0,
                                        color: AppColor.colorWhite)),
                                child: Center(
                                  child: Text(state! ?? "",
                                      style: GoogleFonts.archivoBlack(
                                          fontSize: 18,
                                          color: AppColor.colorwhite)),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    if (citydataprice.isNotEmpty) ...[
                      Text("Major Cities",
                          style: GoogleFonts.balooThambi2(
                              fontSize: 25,
                              color: Colors.white,
                              fontWeight: FontWeight.w500)),
                      // const SizedBox(height: 5),

                      Container(
                        height: 380,
                        child: PageView.builder(
                          controller: PageController(
                              viewportFraction: 0.85, initialPage: 10),
                          itemCount: citydataprice.length,
                          itemBuilder: (context, index) {
                            final city = citydataprice[index];
                            return carddetails(city);
                          },
                        ),
                      ),
                    ],
                    _isBannerAdReady && _bannerAd != null
                        ? Container(
                            alignment: Alignment.center,
                            width: _bannerAd!.size.width.toDouble(),
                            height: _bannerAd!.size.height.toDouble(),
                            child: AdWidget(ad: _bannerAd!),
                          )
                        : SizedBox(
                            height: 50,
                            child: Center(
                              child: Text(
                                "advertisement",
                                style: GoogleFonts.poppins(
                                    color: AppColor.colorbordercolor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  carddetails(CityFuel city) {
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
                    AppImage.lookitfuelback,
                  ),
                  fit: BoxFit.cover)),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 330,
                child:
                    Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  _priceTile("Petrol", city.fuel!.petrol.toString()),
                  _priceTile("Diesel", city.fuel!.diesel.toString()),
                  _priceTile("CNG", city.fuel!.cng.toString()),
                  _priceTile("LPG", city.fuel!.lpg.toString()),
                ]),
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
                          const Color.fromARGB(255, 2, 129, 125),
                          const Color.fromARGB(255, 3, 56, 69),
                        ]),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            style: BorderStyle.solid,
                            width: 1.0,
                            color: AppColor.colorWhite)),
                    child: Center(
                      child: Text(city.cityName!.capitalize(),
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
          color: AppColor.colorlightgreen),
      child: Column(
        children: [
          Text(fuel,
              style: GoogleFonts.archivoBlack(
                  fontSize: 14, color: AppColor.colorwhite)),
          Text("₹${data}",
              style: GoogleFonts.archivoBlack(
                  fontSize: 13, color: AppColor.colorwhite)),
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
            "CNG" => const Image(
                image: AssetImage(AppImage.lookitcngpumb),
                height: 40,
                width: 40,
              ),
            "LPG" => const Image(
                image: AssetImage(AppImage.lookitlpgGas),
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
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
              "LPG" => const Image(
                  image: AssetImage(AppImage.lookitlpgGas),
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

class FuelPriceResponse {
  final String? stateName;
  final String? stateId;
  final String? date;
  final List<FuelRate> fuelRate;
  final List<CityFuel> cities;

  FuelPriceResponse({
    this.stateName,
    this.stateId,
    this.date,
    required this.fuelRate,
    required this.cities,
  });

  factory FuelPriceResponse.fromJson(Map<String, dynamic> json) {
    return FuelPriceResponse(
      stateName: json['stateName'],
      stateId: json['stateId'],
      date: json['date'],
      fuelRate: (json['fuelrate'] as List? ?? [])
          .map((e) => FuelRate.fromJson(e))
          .toList(),
      cities: (json['cities'] as List? ?? [])
          .map((e) => CityFuel.fromJson(e))
          .toList(),
    );
  }
}

class FuelRate {
  final String? fuelName;
  final double? price;

  FuelRate({
    this.fuelName,
    this.price,
  });

  factory FuelRate.fromJson(Map<String, dynamic> json) {
    return FuelRate(
      fuelName: json['fuelname'],
      price: (json['price'] as num?)?.toDouble(),
    );
  }
}

class CityFuel {
  final String? cityId;
  final String? cityName;
  final String? applicableOn;
  final Fuel? fuel;

  CityFuel({
    this.cityId,
    this.cityName,
    this.applicableOn,
    this.fuel,
  });

  factory CityFuel.fromJson(Map<String, dynamic> json) {
    return CityFuel(
      cityId: json['cityId'],
      cityName: json['cityName'],
      applicableOn: json['applicableOn'],
      fuel: json['fuel'] != null ? Fuel.fromJson(json['fuel']) : null,
    );
  }
}

class Fuel {
  final double? petrol;
  final double? diesel;
  final double? cng;
  final double? lpg;

  Fuel({
    this.petrol,
    this.diesel,
    this.cng,
    this.lpg,
  });

  factory Fuel.fromJson(Map<String, dynamic> json) {
    return Fuel(
      petrol: (json['petrol'] as num?)?.toDouble(),
      diesel: (json['diesel'] as num?)?.toDouble(),
      cng: (json['cng'] as num?)?.toDouble(),
      lpg: (json['lpg'] as num?)?.toDouble(),
    );
  }
}
