import 'dart:convert';
import 'package:flutter_svg/svg.dart';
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
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';

class VegetablepriceScreen extends StatefulWidget {
  const VegetablepriceScreen({super.key});

  @override
  State<VegetablepriceScreen> createState() => _VegetablepriceScreenState();
}

class _VegetablepriceScreenState extends State<VegetablepriceScreen> {
  DateTime selectdate = DateTime.now();
  String state = "";
  List<VegetablePrice> Vegdataprice = [];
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
      print('Fetching related news...');
      final postResponse = await http.get(
        Uri.parse('https://tnreaders.mpdatahub.com/mobile/vegetable/list'),
      );
      // log('https://tnreaders.in/api/user/postdetailbyid?id=$postId');

      if (postResponse.statusCode == 200) {
        final jsonData = postResponse.body;

        final decoded = json.decode(jsonData);

        List<VegetablePrice> stateFuel = (decoded['data'] as List)
            .map((e) => VegetablePrice.fromJson(e))
            .toList();
        print('Fetched ${stateFuel.length} items.');
        setState(() {
          Vegdataprice = stateFuel;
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
    final dates = [
      selectdate.subtract(const Duration(days: 1)), // Yesterday
      selectdate, // Today
      selectdate.add(const Duration(days: 1)), // Tomorrow
    ];

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final primaryText = isDark ? Colors.white : Colors.black;
          final secondaryText = isDark ? Colors.white70 : Colors.black54;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final ValueColor =
              isDark ? Color(0xFFD414F5) : const Color(0xFF820093);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);
          return Scaffold(
            backgroundColor: bgColor,
            body: isloading
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [fullScreenLoader()],
                  )
                : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 40,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                          child: CommonAppBar(title: "Vegetable price"),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 10,
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(8),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4, // 👈 4 items in one row
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.6,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            childCount: Vegdataprice.length,
                            (context, index) {
                              final item = Vegdataprice[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: boxColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: borderColor, width: 1),
                                        color: boxColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.symmetric(
                                                    horizontal: 4, vertical: 2),
                                                padding:
                                                    const EdgeInsets.all(2),
                                                decoration: BoxDecoration(
                                                    color: boxColor,
                                                    border: Border.all(
                                                        color: borderColor,
                                                        width: 0.4),
                                                    shape: BoxShape.circle),
                                                child: SvgPicture.asset(
                                                  'assets/images/vegetable/pricehike.svg',
                                                  color: item.variance < 0
                                                      ? Colors.red
                                                      : Colors.green,
                                                  height: 12,
                                                  width: 12,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              SizedBox(width: 2),
                                              Text(
                                                item.variance == 0
                                                    ? "0.00"
                                                    : item.variance > 0
                                                        ? "${item.variance.toStringAsFixed(2)} ↑"
                                                        : "${item.variance.abs().toStringAsFixed(2)} ↓",
                                                style: GoogleFonts.poppins(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                  color: item.variance == 0
                                                      ? ValueColor
                                                      : item.variance > 0
                                                          ? Colors.green
                                                          : Colors.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Image.asset(
                                            'assets/images/vegetable/${item.vegetableEn}.webp',
                                            height: 50,
                                            width: 50,
                                            fit: BoxFit.contain,
                                          )
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      height: 28,
                                      child: Text(
                                        item.vegetableTa,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: GoogleFonts.anekTamil(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                          color: TextColor,
                                        ),
                                      ),
                                    ),
                                    // const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "₹${item.avgPrice}",
                                          style: GoogleFonts.anekTamil(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: ValueColor,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          item.unit,
                                          style: GoogleFonts.anekTamil(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: highlihtColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        });
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}

class VegetablePrice {
  final int id;
  final String market;
  final String vegetableEn;
  final String vegetableTa;
  final double minPrice;
  final double maxPrice;
  final double avgPrice;
  final double variance;
  final String unit;
  final DateTime? priceDate;

  VegetablePrice({
    required this.id,
    required this.market,
    required this.vegetableEn,
    required this.vegetableTa,
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.variance,
    required this.unit,
    required this.priceDate,
  });

  factory VegetablePrice.fromJson(Map<String, dynamic> json) {
    return VegetablePrice(
      id: json['id'] ?? 0,
      market: json['market'] ?? '',
      vegetableEn: json['vegetable_en'] ?? '',
      vegetableTa: json['vegetable_ta'] ?? '',
      minPrice: double.tryParse(json['min_price']?.toString() ?? '0') ?? 0,
      maxPrice: double.tryParse(json['max_price']?.toString() ?? '0') ?? 0,
      avgPrice: double.tryParse(json['avg_price']?.toString() ?? '0') ?? 0,
      variance: double.tryParse(json['variance']?.toString() ?? '0') ?? 0,
      unit: json['unit'] ?? '',
      priceDate: json['price_date'] != null
          ? DateTime.tryParse(json['price_date'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "market": market,
      "vegetable_en": vegetableEn,
      "vegetable_ta": vegetableTa,
      "min_price": minPrice,
      "max_price": maxPrice,
      "avg_price": avgPrice,
      "variance": variance,
      "unit": unit,
      "price_date": priceDate?.toIso8601String(),
    };
  }
}
