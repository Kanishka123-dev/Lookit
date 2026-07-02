import 'dart:convert';

import 'package:makkalcalendar/core/res/AppImage.dart';
import '../core/widgets/app_loader.dart';
import 'package:makkalcalendar/videos_reel_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'Core/res/AppColor.dart';
import 'Submenus.dart';

class Reelscategories extends StatefulWidget {
  const Reelscategories({super.key});

  @override
  _ReelscategoriesState createState() => _ReelscategoriesState();
}

class _ReelscategoriesState extends State<Reelscategories> {
  bool _showImage = false;
  bool _isLoading = true;
  String usertoken = '';
  List<Map<String, dynamic>> jobs = [];
  final List _images = [
    AppImage.ic_reels_thumb,
    AppImage.ic_reels_thumb1,
  ];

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
          'https://tnreaders.in/api/user/pagination-content?currentPage=0&postsPerPage=50&type=reels&app_name=makkalcalendar';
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColor.colorPrimary,
          title: const Text(
            'ரீல்ஸ் வகைகள்',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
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
                        padding: const EdgeInsets.all(8.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8.0,
                          mainAxisSpacing: 8.0,
                        ),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) {
                          final job = jobs[index];
                          final job_id = job['id'];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VideosReelScreen(tab_id: job_id),
                                  // Reelscreen(tab_id: job_id),
                                ),
                              );
                            },
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    _images[index],
                                    height: 200,
                                    width: 200,
                                    fit: BoxFit.fill,
                                  ),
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
                            // child: Card(
                            //   color: Colors.white,
                            //   elevation: 6,
                            //   shape: RoundedRectangleBorder(
                            //     borderRadius: BorderRadius.circular(15),
                            //     side: const BorderSide(
                            //       color: Colors.grey,
                            //       width: 1,
                            //     ),
                            //   ),
                            //   child: Padding(
                            //     padding: const EdgeInsets.only(
                            //       top: 10,
                            //     ),
                            //     child: Column(
                            //       crossAxisAlignment: CrossAxisAlignment.start,
                            //       children: [
                            //         Center(
                            //           child: Image.asset(
                            //             'assets/reels-two.png',
                            //             width: 100,
                            //             height: 80,
                            //           ),
                            //         ),
                            //         const SizedBox(
                            //           height: 10,
                            //         ),
                            //         Center(
                            //           child: Text(
                            //             job['name'] ?? '',
                            //             style: const TextStyle(
                            //                 fontWeight: FontWeight.bold,
                            //                 fontSize: 13),
                            //             overflow: TextOverflow.ellipsis,
                            //             maxLines: 1,
                            //           ),
                            //         ),
                            //         const Divider(),
                            //         Center(
                            //           child: Row(
                            //             mainAxisSize: MainAxisSize.min,
                            //             children: [
                            //               Icon(
                            //                 Icons.arrow_forward,
                            //                 size: 20.0,
                            //                 color: AppColor.colorPrimary,
                            //               ),
                            //             ],
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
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
                  ));
  }
}
