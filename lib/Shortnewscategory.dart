import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import '../core/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'Submenus.dart';

class Shortnewscategory extends StatefulWidget {
  const Shortnewscategory({super.key});

  @override
  _ShortnewscategorysState createState() => _ShortnewscategorysState();
}

class _ShortnewscategorysState extends State<Shortnewscategory> {
  bool _showImage = false;
  bool _isLoading = true;
  String usertoken = '';
  List<Map<String, dynamic>> jobs = [];

  @override
  void initState() {
    super.initState();
    fetchjobs();
  }

  Future<void> fetchjobs() async {
    setState(() {
      _isLoading = true;
    });
    try {
      const uri =
          'https://tnreaders.in/api/user/pagination-content?currentPage=0&postsPerPage=50&type=shortnews&app_name=makkalcalendar';
      final response = await http.get(Uri.parse(uri));
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final List<dynamic> relationsData = responseData['data'] ?? [];
        setState(() {
          jobs = List<Map<String, dynamic>>.from(relationsData);
          print(jobs);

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

  void _startDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _showImage = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: const Text(
          'குறுகிய செய்தி வகைகள்',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        // centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(builder: (context) => const Submenus()),
            // );

            Get.back();
          },
        ),
      ),
      body: jobs.isNotEmpty
          ? Container(
              child: _isLoading
                  ? const Center(child: AppLoader())
                  : GridView.builder(
                      padding: const EdgeInsets.all(15),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 8.0,
                        mainAxisSpacing: 8.0,
                      ),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) {
                        // log("Jobs Length Images ------------->" +
                        //     _images[index]);
                        final job = jobs[index];
                        final job_idpass = jobs[index]['id'];
                        return GestureDetector(
                          onTap: () {

                          },
                          child: Stack(
                            children: [
                              // ClipRRect(
                              //   borderRadius: BorderRadius.circular(10),
                              //   child: Image.asset(
                              //     _images[index],
                              //     height: 200,
                              //     width: 200,
                              //     fit: BoxFit.fill,
                              //   ),
                              // ),

                              //Updated
                              jobs[index]['FullImgPath'] == "" ||
                                      jobs[index]['FullImgPath'] == null
                                  ? Container(
                                      height: 200,
                                      width: 200,
                                      decoration: const BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                            bottomRight: Radius.circular(10),
                                            bottomLeft: Radius.circular(10)),
                                        image: DecorationImage(
                                          image: AssetImage(
                                            "assets/images/png/no_image_found.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      height: 200,
                                      width: 200,
                                      imageUrl: jobs[index]['FullImgPath'],
                                      fit: BoxFit.fill,
                                      errorWidget: (context, url, error) {
                                        return Image.asset(
                                          fit: BoxFit.fitWidth,
                                          'assets/images/png/no_image_found.png',
                                          height: 60,
                                        );
                                      },
                                    ),
                              Align(
                                alignment: Alignment.bottomLeft,
                                child: Container(
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.only(
                                            bottomRight: Radius.circular(10),
                                            bottomLeft: Radius.circular(10)),
                                        color: Colors.black.withOpacity(0.5)),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 10),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              maxLines: 2,
                                              job['name'] ?? '',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                  fontSize: 15),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward_ios,
                                            color: Colors.white,
                                            size: 20,
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
            )
          : _isLoading
              ? const Center(child: AppLoader())
              : Center(
                  child: _showImage
                      ? Image.asset(
                          'assets/nodata.png',
                          width: 250,
                          height: 250,
                        )
                      : const AppLoader(),
                ),
    );
  }
}
