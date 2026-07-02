// ignore_for_file: prefer_interpolation_to_compose_strings

import 'dart:convert';
import 'package:makkalcalendar/Couponsdetailpage.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:makkalcalendar/Submenus.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import '../core/widgets/app_loader.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'views/NewsScreen.dart';
import 'onboard/ProfileScreen.dart';

class Coupons extends StatefulWidget {
  const Coupons({super.key});

  @override
  _CouponsState createState() => _CouponsState();
}

class _CouponsState extends State<Coupons> {
  int _selectedIndex = 4;
  bool _isLoading = true;
  List<Map<String, dynamic>> coupons = [];

  @override
  void initState() {
    super.initState();
    fetchCoupons();
  }

  Future<void> fetchCoupons() async {
    setState(() {
      _isLoading = true;
    });

    const String apiUrl = 'https://${APIConfig.appURL}/api/all-coupons';
    print(apiUrl);
  
    try {
      final response = await http.post(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        final List<dynamic> couponsData = responseData['data'];

        setState(() {
          coupons = List<Map<String, dynamic>>.from(couponsData);
          print(coupons);
          _isLoading = false;
        });
      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
        setState(() {
          _isLoading = false;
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
          MaterialPageRoute(builder: (context) => const Submenus()),
        );
        break;

      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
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
          'கூப்பன்கள்',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: coupons.isNotEmpty
          ? _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(top: 20.0),
                  child: Center(
                    child: AppLoader(),
                  ),
                )
              : Container(
                  color: AppColor.colorWhite,
                  child: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.only(top: 20.0),
                          child: Center(
                            child: AppLoader(),
                          ),
                        )
                      : ListView.builder(
                          itemCount: coupons.length,
                          itemBuilder: (context, index) {
                            final coupon = coupons[index];
                            return InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        Couponsdetails(id: coupon['id']),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(10)),
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 5.0, horizontal: 16.0),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(1),
                                        child: DottedBorder(
                                          options:
                                              RoundedRectDottedBorderOptions(
                                            radius: Radius.circular(10),
                                            color: AppColor
                                                .colorGray, // Border color
                                            strokeWidth: 1, // Border thickness
                                            dashPattern: [
                                              8,
                                              3
                                            ], // 8px dash, 4px gap = dashed effect
                                          ),
                                          child: Container(
                                            decoration: BoxDecoration(
                                                color: AppColor.colorWhite,
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(16.0),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      // border: Border.all(
                                                      //   color: AppColor
                                                      //       .colorGray
                                                      //       .withOpacity(0.5),
                                                      // ),
                                                    ),
                                                    width: 75.0,
                                                    height: 75.0,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      child: Image.network(
                                                        coupon['coupon_image'],
                                                        fit: BoxFit.fill,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 16.0),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          coupon[
                                                              'coupon_offer'],
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 20.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Text(
                                                          coupon[
                                                              'coupon_brand'],
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 16.0,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8.0),
                                                        // Text(
                                                        //   'Valid until: ${coupon['vality_date']}',
                                                        //   style:
                                                        //       const TextStyle(
                                                        //     color: Colors.black,
                                                        //     fontSize: 12.0,
                                                        //   ),
                                                        // ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            child: Text(
                                              "Valid until : " +
                                                  coupon['vality_date'],
                                              style: const TextStyle(
                                                  color: AppColor.colorPrimary),
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                )
          : _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(top: 20.0),
                  child: Center(
                    child: AppLoader(),
                  ),
                )
              : Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'தற்போது கிடைக்கக்கூடிய கூப்பன்கள் இல்லை. புதிய சலுகைகளை விரைவில் வழங்க முயற்சிக்கிறோம். தயவுசெய்து பின்னர் மீண்டும் பார்வையிடுங்கள்.',
                        style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Bamini,Sans-serif',
                            color: AppColor.colorPrimary,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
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
                ? SvgPicture.asset(
                    AppImage.ic_summary,
                    height: 20,
                  )
                : SvgPicture.asset(
                    AppImage.ic_summary,
                    height: 20,
                  ),
            label: 'சுருக்கம்',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 3
                ? SvgPicture.asset(
                    AppImage.svg_reel,
                    height: 20,
                  )
                : SvgPicture.asset(
                    AppImage.svg_reel,
                    height: 20,
                  ),
            label: 'ரீல்கள்',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 5
                ? Image.asset(
                    AppImage.ic_user_2,
                    height: 20,
                  )
                : Image.asset(
                    AppImage.ic_user_2,
                    height: 20,
                  ),
            label: 'சுயவிவரம்',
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
