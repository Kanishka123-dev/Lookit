import 'dart:convert';
import 'package:makkalcalendar/Coupons.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'views/Screen2025/ViradhamFestivalsScreen.dart';
import 'MyHomePage.dart';
import 'monthlydata.dart';
import 'views/NewsScreen.dart';
import 'package:url_launcher/url_launcher.dart';

class Couponsdetails extends StatefulWidget {
  final int id;

  const Couponsdetails({super.key, required this.id});

  @override
  _CouponsdetailsState createState() => _CouponsdetailsState();
}

class _CouponsdetailsState extends State<Couponsdetails> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  Map<String, dynamic>? coupondetails;

  @override
  void initState() {
    super.initState();
    _fetchcouponsDetails(widget.id);
  }

  Future<void> _fetchcouponsDetails(int id) async {
    setState(() {
      _isLoading = true;
    });
    const String apiUrl = 'https://${APIConfig.appURL}/api/coupons-detailpage';
    print('');
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'couponid': id,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['code'] == 200) {
          final Map<String, dynamic> couponData = data['data'];
          setState(() {
            coupondetails = couponData;
            _isLoading = false;
            print(coupondetails);
          });
        } else {
          print('Failed to load data. Error code: ${data['code']}');
          setState(() {
            _isLoading = true;
          });
        }
      } else {
        // ignore: avoid_print
        print('Failed to load data. Status code: ${response.statusCode}');
        setState(() {
          _isLoading = true;
        });
      }
    } catch (e) {
      print('Exception during API call: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainHomeScreen()),
        );
        break;
      case 1:
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => Articlelist()),
        // );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const ViradhamFestivalsScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Panjangamscreen(title: '')),
        );
        break;
      case 4:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Monthlydays()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'Coupon',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Coupons()),
            );
          },
        ),
      ),
      body: Container(
          color: AppColor.colorWhite,
          child: _isLoading
              ? const Center(child: AppLoaderWidget())
              : Center(
                  child: Container(
                    padding: const EdgeInsets.all(35),
                    child: DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        color: AppColor.colorBlack, // Border color
                        strokeWidth: 1.8, // Border thickness
                        dashPattern: [
                          8,
                          3
                        ], // 8px dash, 4px gap = dashed effect
                        radius: const Radius.circular(10),
                      ),
                      // dashPattern: const [4],
                      // strokeCap: StrokeCap.butt,
                      // borderPadding: const EdgeInsets.all(1),
                      // borderType: BorderType.RRect,
                      // radius: const Radius.circular(10),
                      // color: AppColor.colorPrimary,
                      // strokeWidth: 1.8,
                      // stackFit: StackFit.passthrough,
                      child: Container(
                        child: Padding(
                          padding: const EdgeInsets.all(23),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(5),
                                      child: SizedBox(
                                        width: 75.0,
                                        height: 75.0,
                                        child: coupondetails?['coupon_image'] !=
                                                    null &&
                                                coupondetails?['coupon_image']!
                                                    .isNotEmpty
                                            ? Image.network(
                                                coupondetails?['coupon_image']!,
                                                fit: BoxFit.fill,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Image.asset(
                                                      'assets/default-brand.png',
                                                      fit: BoxFit.fill);
                                                },
                                              )
                                            : Image.asset(
                                                'assets/default-brand.png',
                                                fit: BoxFit.fill),
                                      ),
                                    ),
                                    const SizedBox(width: 16.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            coupondetails?['coupon_offer'] ??
                                                'No Offer Available',
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 20.0,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4.0),
                                          Text(
                                            coupondetails?['coupon_brand'] ??
                                                'No Brand Available',
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 20.0,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10.0),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      coupondetails?['coupon_title'] ??
                                          'No Title Available',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      coupondetails?['coupon_description'] ??
                                          'No Description Available',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                    const SizedBox(height: 20.0),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                          onTap: () async {
                                            final url =
                                                coupondetails?['links'] ?? '';

                                            if (url.isNotEmpty) {
                                              // ignore: deprecated_member_use
                                              if (await canLaunch(url)) {
                                                await launch(url);
                                              } else {
                                                print('Could not launch $url');
                                              }
                                            } else {
                                              print('No URL provided');
                                            }
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  color: AppColor.colorPrimary,
                                                  borderRadius:
                                                      BorderRadius.circular(5)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                              child: const Text(
                                                "Redeem",
                                                style: TextStyle(
                                                    color: AppColor.colorWhite),
                                              )),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            child: Text(
                                              'Validity until: ${coupondetails?['vality_date'] ?? 'No vality date Available'}',
                                              style: const TextStyle(
                                                color: AppColor.colorBlack,
                                                fontSize: 12.0,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.help_center,
                                          color: AppColor.colorPrimary,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: _selectedIndex == 0
                ? const Icon(Icons.home, size: 20, color: Colors.white)
                : const Icon(Icons.home, size: 20, color: Colors.white70),
            label: 'முகப்பு',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 1
                ? Image.asset(
                    AppImage.ic_yoga,
                    height: 20,
                  )
                : Image.asset(
                    AppImage.ic_yoga,
                    height: 20,
                  ),
            label: 'ஆன்மீகம்',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 2
                ? const Icon(Icons.calendar_month_rounded,
                    size: 20, color: Colors.white)
                : const Icon(Icons.calendar_month_rounded,
                    size: 20, color: Colors.white70),
            label: 'நாட்கள்',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 3
                ? const Icon(Icons.timelapse, size: 20, color: Colors.white)
                : const Icon(Icons.timelapse, size: 20, color: Colors.white70),
            label: 'நாட்காட்டி',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 4
                ? const Icon(Icons.access_time, size: 20, color: Colors.white)
                : const Icon(Icons.access_time,
                    size: 20, color: Colors.white70),
            label: 'மாத நாட்காட்டி',
          ),
        ],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        onTap: _onItemTapped,
        backgroundColor: AppColor.colorPrimary,
      ),
    );
  }
}
