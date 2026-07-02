import 'dart:convert';

import 'package:makkalcalendar/onboard/ProfileScreen.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'Core/res/AppColor.dart';
import 'Submenus.dart';
import 'views/NewsScreen.dart';

class Monthlydays extends StatefulWidget {
  const Monthlydays({super.key});

  @override
  State<Monthlydays> createState() => _MonthlydaysState();
}

class _MonthlydaysState extends State<Monthlydays>
    with TickerProviderStateMixin {
  final List<String> monthNamesEnglish = [
    "ஜனவரி",
    "பிப்ரவரி",
    "மார்ச்",
    "ஏப்ரல்",
    "மே",
    "ஜூன்",
    "ஜூலை",
    "ஆகஸ்ட்",
    "செப்டம்பர்",
    "அக்டோபர்",
    "நவம்பர்",
    "டிசம்பர்",
  ];

  String currentyear = '';
  List<dynamic> viratha_natkaldata_info = [];
  List<dynamic> mugurtha_natkal_info = [];
  List<dynamic> asthami_navami_info = [];
  List<dynamic> mathangal_info = [];
  List<dynamic> holiday_info = [];
  List<dynamic> special_day_info = [];
  bool _isLoading = true;
  String currentmonth = '';
  String currentYear = '';
  String nneramMrg = '';
  final PageController _pageController = PageController();
  int _selectedIndex = 0;

  late TabController _tabController;
  String selectedMonthName = (DateTime.now().month).toString();

  @override
  void initState() {
    _tabController = TabController(
      initialIndex: DateTime.now().month - 1,
      length: monthNamesEnglish.length,
      vsync: this,
    );
    currentyear = DateFormat('yyyy').format(DateTime.now());
    currentmonth = DateFormat('MMMM').format(DateTime.now());
    selectedMonthName = (DateTime.now().month).toString();
    currentyear = DateFormat('yyyy').format(DateTime.now());

    fetchmonthlydays(selectedMonthName, currentyear);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
      // break;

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

  Future<void> fetchmonthlydays(
      String selectedmonth, String selectedYear) async {
    setState(() {
      _isLoading = true;
    });
    final String apiUrl =
        'https://tnreaders.in/mobile/allinonebymonth?month=$selectedmonth&year=$selectedYear';
    print(apiUrl);
    print(selectedmonth);
    print(selectedYear);
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final viratha_natkaldata = jsonData['விரத நாட்கல்'];
        final mugurtha_natkal = jsonData['முகூர்த்த நாட்கள்'];
        final asthami_navami = jsonData['அஸ்தமி நவமி'];
        final mathangal = jsonData['மதங்கள்'];
        final holiday = jsonData['விடுமுறை'];
        final special_day = jsonData['சிறப்பு நாட்கள்'];

        setState(() {
          viratha_natkaldata_info = viratha_natkaldata ?? [];
          mugurtha_natkal_info = mugurtha_natkal ?? [];
          asthami_navami_info = asthami_navami ?? [];
          mathangal_info = mathangal ?? [];
          holiday_info = holiday ?? [];
          special_day_info = special_day ?? [];

          _isLoading = false;
        });
      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
        _isLoading = true;
      }
    } catch (e) {
      print('Exception during API call: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'மாதாந்திர நாட்காட்டி',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MainHomeScreen()),
            );
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DefaultTabController(
                length: monthNamesEnglish.length,
                child: Column(
                  children: <Widget>[
                    TabBar(
                      tabAlignment: TabAlignment.start,
                      isScrollable: true,
                      controller: _tabController,
                      labelColor: AppColor.colorPrimary,
                      unselectedLabelColor: Colors.black,
                      indicatorColor: Colors.orange,
                      tabs: monthNamesEnglish
                          .map((month) => Tab(text: month))
                          .toList(),
                      onTap: (index) {
                        selectedMonthName = (index + 1).toString();
                        fetchmonthlydays(
                            selectedMonthName, currentyear.toString());
                      },
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.8,
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: _tabController,
                        children: [
                          for (int i = 0; i < 12; i++)
                            SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 30.0),
                              child: Column(
                                children: [
                                  _isLoading
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.only(top: 20.0),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      AppColor.colorPrimary!),
                                            ),
                                          ),
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            //விரத நாட்கள்
                                            if (viratha_natkaldata_info
                                                .isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'விரத நாட்கள்',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (viratha_natkaldata_info
                                                .isNotEmpty)
                                              ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount:
                                                    viratha_natkaldata_info
                                                        .length,
                                                itemBuilder: (context, index) {
                                                  var day =
                                                      viratha_natkaldata_info[
                                                          index];
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 8.0),
                                                    child: Card(
                                                      color: Colors.white,
                                                      child: ListTile(
                                                        title: Text(
                                                          day['day_name'],
                                                          style: TextStyle(
                                                            fontSize: 16.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors
                                                                .orange[900],
                                                          ),
                                                        ),
                                                        subtitle: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  WidgetSpan(
                                                                    child: Row(
                                                                      children: [
                                                                        Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              right: 0),
                                                                          child:
                                                                              Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: const Color(0xFFFFE4E1),
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                                                            child:
                                                                                Text(
                                                                              "${day['TamilText']} ",
                                                                              style: const TextStyle(color: Color(0xFF8B00FF)),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              right: 0),
                                                                          child:
                                                                              Container(
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                                            child:
                                                                                Text(
                                                                              "${day['tamil_day']} ",
                                                                              style: const TextStyle(color: Colors.black),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  WidgetSpan(
                                                                    child:
                                                                        Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              6),
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              const Color(0xFFFFE4E1),
                                                                          borderRadius:
                                                                              BorderRadius.circular(4),
                                                                        ),
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                5,
                                                                            vertical:
                                                                                2),
                                                                        child:
                                                                            Text(
                                                                          "${day['EngText']} ",
                                                                          style:
                                                                              const TextStyle(color: Colors.pink),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                        trailing: Image.network(
                                                          day['ImgName'],
                                                          width: 30.0,
                                                          height: 30.0,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (BuildContext
                                                                      context,
                                                                  Object
                                                                      exception,
                                                                  StackTrace?
                                                                      stackTrace) {
                                                            return Image.asset(
                                                              'assets/default_image.png',
                                                              width: 30.0,
                                                              height: 30.0,
                                                              fit: BoxFit.cover,
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),

                                            //முகூர்த்த நாட்கள்
                                            if (mugurtha_natkal_info.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'முகூர்த்த நாட்கள்',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (mugurtha_natkal_info.isNotEmpty)
                                              ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount:
                                                    mugurtha_natkal_info.length,
                                                itemBuilder: (context, index) {
                                                  var event =
                                                      mugurtha_natkal_info[
                                                          index];
                                                  var tmonth = event['tmonth'];
                                                  var tyear = event['tyear'];
                                                  var tdate = event['tdate'];
                                                  var festival_info =
                                                      event['festival_info'];
                                                  var day_auspicious =
                                                      event['day_auspicious'];
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10.0),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child:
                                                              SingleChildScrollView(
                                                            child: Column(
                                                              children: [
                                                                if (mugurtha_natkal_info
                                                                    .isNotEmpty)
                                                                  for (var item
                                                                      in mugurtha_natkal_info)
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          .0),
                                                                      child:
                                                                          Column(
                                                                        children: [
                                                                          Row(
                                                                            children: [
                                                                              Expanded(
                                                                                flex: 1,
                                                                                child: Container(
                                                                                  height: 70,
                                                                                  color: AppColor.colorPrimary,
                                                                                  child: Column(
                                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                                    children: [
                                                                                      Text(
                                                                                        '${item['tmonth']}',
                                                                                        style: const TextStyle(
                                                                                          color: Colors.white,
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(height: 6),
                                                                                      Text(
                                                                                        '${item['tyear']}',
                                                                                        style: const TextStyle(
                                                                                          color: Colors.white,
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                              Expanded(
                                                                                flex: 1,
                                                                                child: Container(
                                                                                  height: 70,
                                                                                  color: AppColor.colorPrimary,
                                                                                  child: Center(
                                                                                    child: Text(
                                                                                      '${item['tdate']}',
                                                                                      style: const TextStyle(
                                                                                        color: Colors.white,
                                                                                        fontSize: 40,
                                                                                        fontWeight: FontWeight.bold,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Padding(
                                                                            padding:
                                                                                const EdgeInsets.only(
                                                                              top: 10,
                                                                              bottom: 30,
                                                                            ),
                                                                            child:
                                                                                Row(
                                                                              children: [
                                                                                if (item['thithiimages'].contains('theipirai'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/theipirai.png',
                                                                                          width: 40,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('ekadasi'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/eakathasi.png',
                                                                                          width: 40,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('karthigai'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/karthigai.png',
                                                                                          width: 40,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('chaturthi'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/sathurthi.png',
                                                                                          width: 50,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('downarrow'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/downarrow.png',
                                                                                          width: 50,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('valarpirai'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/valarpirai.png',
                                                                                          width: 50,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('shasti'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/shasti.png',
                                                                                          width: 50,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('uparrow'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/uparrow.png',
                                                                                          width: 40,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('pradosam_holo'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/prathosam.png',
                                                                                          width: 50,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('bothside_arrow'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/bothside.png',
                                                                                          width: 50,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('shivaratri'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/shivan.png',
                                                                                          width: 50,
                                                                                          height: 40,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (item['thithiimages'].contains('blackmoon'))
                                                                                  Expanded(
                                                                                    flex: 1,
                                                                                    child: Container(
                                                                                      height: 60,
                                                                                      color: AppColor.colorPrimary,
                                                                                      child: Center(
                                                                                        child: Image.asset(
                                                                                          'assets/panjangam/blackmoon.png',
                                                                                          width: 50,
                                                                                          height: 30,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                Expanded(
                                                                                  flex: 1,
                                                                                  child: Container(
                                                                                    height: 60,
                                                                                    color: AppColor.colorPrimary,
                                                                                    child: Center(
                                                                                      child: Image.asset(
                                                                                        'assets/panjangam/mangalyam.png',
                                                                                        width: 50,
                                                                                        height: 40,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    )
                                                                else
                                                                  Center(
                                                                    child: Text(
                                                                      'No data found',
                                                                      style:
                                                                          TextStyle(
                                                                        color: Colors
                                                                            .orange[900],
                                                                      ),
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),

                                            //அஸ்தமி நவமி
                                            if (asthami_navami_info.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'அஸ்தமி நவமி',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (asthami_navami_info.isNotEmpty)
                                              ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount:
                                                    asthami_navami_info.length,
                                                itemBuilder: (context, index) {
                                                  var day = asthami_navami_info[
                                                      index];
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 8.0),
                                                    child: Card(
                                                      color: Colors.white,
                                                      child: ListTile(
                                                        title: Text(
                                                          day['day_date'],
                                                          style: TextStyle(
                                                            fontSize: 16.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors
                                                                .orange[900],
                                                          ),
                                                        ),
                                                        subtitle: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  WidgetSpan(
                                                                    child: Row(
                                                                      children: [
                                                                        Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              top: 3),
                                                                          child:
                                                                              Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: const Color(0xFFFFE4E1),
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                                            child:
                                                                                Text(
                                                                              "${day['tamil_info']} ",
                                                                              style: const TextStyle(color: Color(0xFF8B00FF)),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  WidgetSpan(
                                                                    child:
                                                                        Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              3),
                                                                      child:
                                                                          Container(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                5,
                                                                            vertical:
                                                                                2),
                                                                        child:
                                                                            Text(
                                                                          "${day['tamil_week_day']} ",
                                                                          style:
                                                                              const TextStyle(color: Colors.black),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  WidgetSpan(
                                                                    child:
                                                                        Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              3),
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              const Color(0xFFFFE4E1),
                                                                          borderRadius:
                                                                              BorderRadius.circular(4),
                                                                        ),
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                5,
                                                                            vertical:
                                                                                2),
                                                                        child:
                                                                            Text(
                                                                          "${day['EngText']} ",
                                                                          style:
                                                                              const TextStyle(color: Colors.pink),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        trailing: Image.network(
                                                          day['ImgName'],
                                                          width: 40.0,
                                                          height: 40.0,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (BuildContext
                                                                      context,
                                                                  Object
                                                                      exception,
                                                                  StackTrace?
                                                                      stackTrace) {
                                                            return Image.asset(
                                                              'assets/default_image.png',
                                                              width: 40.0,
                                                              height: 40.0,
                                                              fit: BoxFit.cover,
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),

                                            // மதங்கள்
                                            if (mathangal_info.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'மதங்கள்',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (mathangal_info.isNotEmpty)
                                              ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount:
                                                    mathangal_info.length,
                                                itemBuilder: (context, index) {
                                                  var day =
                                                      mathangal_info[index];
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 8.0),
                                                    child: Card(
                                                      color: Colors.white,
                                                      child: ListTile(
                                                        title: Text(
                                                          day['day_name'],
                                                          style: TextStyle(
                                                            fontSize: 16.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors
                                                                .orange[900],
                                                          ),
                                                        ),
                                                        subtitle: Text.rich(
                                                          TextSpan(
                                                            children: [
                                                              WidgetSpan(
                                                                child: Row(
                                                                  children: [
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          right:
                                                                              0),
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              const Color(0xFFFFE4E1),
                                                                          borderRadius:
                                                                              BorderRadius.circular(4),
                                                                        ),
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                5,
                                                                            vertical:
                                                                                2),
                                                                        child:
                                                                            Text(
                                                                          "${day['TamilText']} ",
                                                                          style:
                                                                              const TextStyle(color: Color(0xFF8B00FF)),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          right:
                                                                              0),
                                                                      child:
                                                                          Container(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                5,
                                                                            vertical:
                                                                                2),
                                                                        child:
                                                                            Text(
                                                                          "${day['tamil_day']} ",
                                                                          style:
                                                                              const TextStyle(color: Colors.black),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              WidgetSpan(
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              6),
                                                                  child:
                                                                      Container(
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: const Color(
                                                                          0xFFFFE4E1),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              4),
                                                                    ),
                                                                    padding: const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            5,
                                                                        vertical:
                                                                            2),
                                                                    child: Text(
                                                                      "${day['EngText']} ",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.pink),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        trailing: Image.network(
                                                          day['ImgName'],
                                                          width: 40.0,
                                                          height: 40.0,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (BuildContext
                                                                      context,
                                                                  Object
                                                                      exception,
                                                                  StackTrace?
                                                                      stackTrace) {
                                                            return Image.asset(
                                                              'assets/default_image.png',
                                                              width: 40.0,
                                                              height: 40.0,
                                                              fit: BoxFit.cover,
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),

                                            //விடுமுறை
                                            if (holiday_info.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'அரசு விடுமுறைகள் நாட்கள்',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ListView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount: holiday_info.length,
                                              itemBuilder: (context, index) {
                                                var day = holiday_info[index];
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8.0),
                                                  child: Card(
                                                    color: Colors.white,
                                                    child: ListTile(
                                                      title: Text(
                                                        day['holiday_name'],
                                                        style: TextStyle(
                                                          fontSize: 16.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors
                                                              .orange[900],
                                                        ),
                                                      ),
                                                      subtitle: Text(
                                                        day['date_text'],
                                                        style: const TextStyle(
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                      trailing: Text(
                                                          day['holiday_date']),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),

                                            //சிறப்பு நாட்கள்
                                            if (special_day_info.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                color: AppColor.colorPrimary,
                                                child: const Center(
                                                  child: Text(
                                                    'சிறப்பு நாட்கள்',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ListView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount:
                                                  special_day_info.length,
                                              itemBuilder: (context, index) {
                                                var day =
                                                    special_day_info[index];
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8.0),
                                                  child: Card(
                                                    color: Colors.white,
                                                    child: ListTile(
                                                      title: Text(
                                                        day['LeaderName'],
                                                        style: TextStyle(
                                                          fontSize: 16.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors
                                                              .orange[900],
                                                        ),
                                                      ),
                                                      subtitle: Text.rich(
                                                        TextSpan(
                                                          children: [
                                                            WidgetSpan(
                                                              child: Row(
                                                                children: [
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        top: 6),
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: const Color(
                                                                            0xFFFFE4E1),
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                      ),
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              5,
                                                                          vertical:
                                                                              2),
                                                                      child:
                                                                          Text(
                                                                        "${day['TamilEngText']} ",
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Color(0xFF8B00FF)),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            if (day['LeaderRole']
                                                                .isNotEmpty)
                                                              WidgetSpan(
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              6),
                                                                  child:
                                                                      Container(
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: const Color(
                                                                          0xFFFFE4E1),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              4),
                                                                    ),
                                                                    padding: const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            5,
                                                                        vertical:
                                                                            2),
                                                                    child: Text(
                                                                      "${day['LeaderRole']} ",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.pink),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
                ? const Icon(Icons.article, size: 20, color: Colors.white)
                : const Icon(Icons.article, size: 20, color: Colors.white70),
            label: 'ஆன்மீகம்',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 2
                ? const Icon(Icons.category, size: 20, color: Colors.white)
                : const Icon(Icons.category, size: 20, color: Colors.white70),
            label: 'உங்களுக்காக',
          ),
          BottomNavigationBarItem(
            icon: _selectedIndex == 4
                ? const Icon(Icons.video_collection,
                    size: 20, color: Colors.white)
                : const Icon(Icons.video_collection,
                    size: 20, color: Colors.white70),
            label: 'சுயவிவரம்',
          ),
        ],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        onTap: _onItemTapped,
        backgroundColor: Colors.black,
      ),
    );
  }
}
