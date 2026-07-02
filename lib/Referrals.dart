import 'dart:convert';

import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'MyHomePage.dart';
import 'core/APIConfig.dart';
import 'core/utils/AppNavigator.dart';
import 'core/utils/Constants.dart';

class Referrals extends StatefulWidget {
  const Referrals({super.key});

  @override
  _ReferralsState createState() => _ReferralsState();
}

class _ReferralsState extends State<Referrals> {
  int _selectedIndex = 4;
  bool _isLoading = true;
  String usertoken = '';
  int weekcounts = 0;
  int totalcounts = 0;
  List<Map<String, dynamic>> referrals = [];
  List<Map<String, dynamic>> todayreferrals = [];

  @override
  void initState() {
    super.initState();
    fetchreferrals();
  }

  Future<void> fetchreferrals() async {
    setState(() {
      _isLoading = true;
    });
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      Constants.isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      usertoken = prefs.getString('token') ?? '';
    });
    print('User token: ${APIConfig.authToken}');

    try {
      final uri = Uri.parse('https://${APIConfig.appURL}/api/referrals');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': APIConfig.authToken,
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print(responseData);

        final List<dynamic> referralsData = responseData['data'] ?? [];
        final List<dynamic> todayreferralsData =
            responseData['todayreferrals'] ?? [];
        final total = responseData['totalcounts'] ?? 0;
        final week = responseData['todaycounts'] ?? 0;

        setState(() {
          referrals = List<Map<String, dynamic>>.from(referralsData);
          todayreferrals = List<Map<String, dynamic>>.from(todayreferralsData);
          weekcounts = week;
          totalcounts = total;

          print(referrals);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'பரிந்துரைகள்',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        // centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              Container(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10 - .0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          decoration: BoxDecoration(
                            color: AppColor.colorPrimary,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                '$totalcounts',
                                style: const TextStyle(
                                  color: AppColor.colorWhite,
                                  fontSize: 30.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'அனைத்து பரிந்துரைகள்',
                                style: TextStyle(
                                  fontFamily: 'Bamini,Sans-serif',
                                  color: AppColor.colorWhite,
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.start,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 5.0),
                      // Expanded(
                      //   child: Container(
                      //     padding: const EdgeInsets.all(16.0),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white,
                      //       borderRadius: BorderRadius.circular(30.0),
                      //     ),
                      //     child: Column(
                      //       children: [
                      //         Text(
                      //           '$weekcounts',
                      //           style: const TextStyle(
                      //             color: Color(0xFF8341d7),
                      //             fontSize: 50.0,
                      //             fontWeight: FontWeight.bold,
                      //           ),
                      //         ),
                      //         const Text(
                      //           'இன்று பரிந்துரைகள்',
                      //           style: TextStyle(
                      //             fontFamily: 'Bamini,Sans-serif',
                      //             color: Colors.black,
                      //             fontSize: 12.0,
                      //             fontWeight: FontWeight.bold,
                      //           ),
                      //           textAlign: TextAlign.center,
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),

                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          decoration: BoxDecoration(
                            color: AppColor.colorPrimary,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$weekcounts',
                                style: const TextStyle(
                                  color: AppColor.colorWhite,
                                  fontSize: 30.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text('இன்று பரிந்துரைகள்',
                                  style: TextStyle(
                                    fontFamily: 'Bamini,Sans-serif',
                                    color: AppColor.colorWhite,
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.start),
                              // const SizedBox(height: 13)
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              _isLoading
                  ? Container(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).size.height * 0.2,
                          bottom: 10),
                      child: const Center(
                        child: AppLoaderWidget(),
                      ),
                    )
                  : Container(
                      child: Column(
                        children: [
                          if (todayreferrals.isNotEmpty)
                            Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFFFEEFD3),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(30.0),
                                  topRight: Radius.circular(30.0),
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              child: const Text(
                                'இன்று பரிந்துரைகள்',
                                style: TextStyle(
                                  fontFamily: 'Bamini,Sans-serif',
                                  color: Color(0xFF8341d7),
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (todayreferrals.isNotEmpty)
                            Container(
                              color: const Color(0xFFFEEFD3),
                              child: _isLoading
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 20.0),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  AppColor.colorPrimary!),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: todayreferrals.length,
                                      itemBuilder: (context, index) {
                                        final referral = todayreferrals[index];
                                        final DateTime createdAt =
                                            DateTime.parse(
                                                referral['created_at']);
                                        String formattedDate =
                                            DateFormat('dd MMM yyyy hh:mm a')
                                                .format(createdAt);
                                        return InkWell(
                                          onTap: () {},
                                          child: Card(
                                            color: Colors.white,
                                            margin: const EdgeInsets.symmetric(
                                                vertical: 5.0,
                                                horizontal: 10.0),
                                            child: Padding(
                                              padding: const EdgeInsets.all(0),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12.0),
                                                    width: 65.0,
                                                    height: 65.0,
                                                    child: Image.asset(
                                                      'assets/profile.png',
                                                      fit: BoxFit.cover,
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
                                                          referral['name'],
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 16.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Text(
                                                          formattedDate,
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 12.0,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  PopupMenuButton<String>(
                                                    icon: const Icon(
                                                        Icons.more_vert),
                                                    onSelected:
                                                        (String result) {
                                                      print(result);
                                                    },
                                                    itemBuilder: (BuildContext
                                                            context) =>
                                                        <PopupMenuEntry<
                                                            String>>[
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Add Notes',
                                                        child:
                                                            Text('Add Notes'),
                                                      ),
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Your Text',
                                                        child:
                                                            Text('Your Text'),
                                                      ),
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Block',
                                                        child: Text('Block'),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          if (referrals.isNotEmpty)
                            Container(
                              color: const Color(0xFFFEEFD3),
                              padding: const EdgeInsets.all(16.0),
                              alignment: Alignment.center,
                              child: const Text(
                                'அனைத்து பரிந்துரைகள்',
                                style: TextStyle(
                                  fontFamily: 'Bamini,Sans-serif',
                                  color: Color(0xFF8341d7),
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (referrals.isNotEmpty)
                            Container(
                              color: const Color(0xFFFEEFD3),
                              child: _isLoading
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 20.0),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  AppColor.colorPrimary!),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: referrals.length,
                                      itemBuilder: (context, index) {
                                        final referral = referrals[index];
                                        final DateTime createdAt =
                                            DateTime.parse(
                                                referral['created_at']);
                                        String formattedDate =
                                            DateFormat('dd MMM yyyy hh:mm a')
                                                .format(createdAt);
                                        return InkWell(
                                          onTap: () {
                                            // Handle tap
                                          },
                                          child: Card(
                                            color: Colors.white,
                                            margin: const EdgeInsets.symmetric(
                                                vertical: 8.0,
                                                horizontal: 16.0),
                                            child: Padding(
                                              padding: const EdgeInsets.all(0),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12.0),
                                                    width: 65.0,
                                                    height: 65.0,
                                                    child: Image.asset(
                                                      'assets/profile.png',
                                                      fit: BoxFit.cover,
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
                                                          referral['name'],
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 16.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Text(
                                                          formattedDate,
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 12.0,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  PopupMenuButton<String>(
                                                    icon: const Icon(
                                                        Icons.more_vert),
                                                    onSelected:
                                                        (String result) {
                                                      print(result);
                                                    },
                                                    itemBuilder: (BuildContext
                                                            context) =>
                                                        <PopupMenuEntry<
                                                            String>>[
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Add Notes',
                                                        child:
                                                            Text('Add Notes'),
                                                      ),
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Your Text',
                                                        child:
                                                            Text('Your Text'),
                                                      ),
                                                      const PopupMenuItem<
                                                          String>(
                                                        value: 'Block',
                                                        child: Text('Block'),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                        ],
                      ),
                    ),
              if (todayreferrals.isEmpty && referrals.isEmpty && !_isLoading)
                Container(
                    padding: const EdgeInsets.only(
                        top: 20, bottom: 10, left: 20, right: 15),
                    child: const Center(
                      child: Text(
                        'தற்போது உங்கள் பரிந்துரை எதுவும் இல்லை. எங்கள் செயலியை உங்கள் நண்பர்களுடன் பகிர்ந்து, அவர்கள் எங்களுடன் இணைந்தால், உங்களுக்கு மற்றும் அவர்களுக்கு சிறந்த சலுகைகள் கிடைக்கும். உங்கள் பரிந்துரை குறியீட்டை பயன்படுத்துங்கள், மேலும் பலருக்கு உதவுங்கள்!',
                        style: TextStyle(
                          color: AppColor.colorBlack,
                          fontSize: 14.0,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
