import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'GalleryCategories.dart';
import 'Reelscategories.dart';

class Submenus extends StatefulWidget {
  const Submenus({super.key});

  @override
  _SubmenusState createState() => _SubmenusState();
}

class _SubmenusState extends State<Submenus> {
  final _signupFormKey = GlobalKey<FormState>();
  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'உங்களுக்காக',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        // centerTitle: true,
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
      body: Container(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                    child: InkWell(
                  onTap: () {},
                  child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 39),
                      decoration: BoxDecoration(
                          color: AppColor.colorPrimary,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            AppImage.svg_document,
                            height: 63,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          const Text(
                            "சுருக்கம்",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      )),
                )),
                const SizedBox(
                  width: 15,
                ),
                Expanded(
                    child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const Reelscategories()),
                    );
                  },
                  child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 39),
                      decoration: BoxDecoration(
                          color: AppColor.colorPrimary,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            AppImage.svg_reel,
                            height: 63,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          const Text(
                            "ரீல்கள்",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      )),
                )),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                    child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const Gallerycategories()),
                    );
                  },
                  child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 39),
                      decoration: BoxDecoration(
                          color: AppColor.colorPrimary,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            AppImage.svg_image,
                            height: 63,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          const Text(
                            "கேலரி",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      )),
                )),
                const SizedBox(width: 15),
                const Expanded(child: SizedBox.shrink())
              ],
            ),
          ],
        ),
      ),
    );
  }
}
