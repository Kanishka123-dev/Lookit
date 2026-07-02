import 'dart:io';

import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:share_plus/share_plus.dart';

import '../core/res/AppColor.dart';
import '../core/res/AppStyle.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/Support.dart';

class WhatsappStatusViewerScreen extends StatefulWidget {
  int imageIndex;
  List<String> listImages;

  WhatsappStatusViewerScreen(
      {super.key, required this.imageIndex, required this.listImages});

  @override
  State<WhatsappStatusViewerScreen> createState() => _WhatsappStatusViewerScreenState();
}

class _WhatsappStatusViewerScreenState extends State<WhatsappStatusViewerScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    _currentIndex = widget.imageIndex;
    _pageController = PageController(initialPage: widget.imageIndex);
    super.initState();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }


  Future<void> _downloadImage(BuildContext context, String url) async {
    try {
      showProgress(context);
      // Step 1: Download the image
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Step 2: Get the local directory
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/downloaded_image.jpg';

        // Step 3: Save the image file locally
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        hideProgress(context);
        toast('Image downloaded to: $filePath');
      } else
        hideProgress(context);
        print('Failed to download image');
    } catch (e) {
      hideProgress(context);
      print('Error downloading image: $e');
    }
  }

  Future<void> _downloadAndShareImage(BuildContext context, String url) async {
    try {
      showProgress(context);
      // Step 1: Download the image
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Step 2: Save the image to the device's temporary directory
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/shared_image.jpg');
        await file.writeAsBytes(response.bodyBytes);

        hideProgress(context);
        // Step 3: Share the image
        String appName = 'மக்கள் நாட்காட்டி மூலம் பகிரப்பட்டது';
        String baseURL =
            'http://play.google.com/store/apps/details?id=com.makkal.calendar';

        await Share.shareXFiles([XFile(file.path)],
            text: '$appName\n$baseURL', subject: 'மக்கள் நாட்காட்டி');
      } else {
        hideProgress(context);
        print('Failed to download image');
      }
    } catch (e) {
      hideProgress(context);
      print('Error downloading or sharing image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        titleSpacing: 0,
        title: Text(
          "மக்கள் நாட்காட்டி",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            navigatePop(context);
          },
        ),
        actions: [
          GestureDetector(
            onTap: () {
              _downloadImage(context, widget.listImages[_currentIndex]);
            },
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: const Icon(Icons.save_alt, color: AppColor.colorPrimary),
            ),
          ),
          GestureDetector(
            onTap: () {
              _downloadAndShareImage(context, widget.listImages[_currentIndex]);
            },
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: const Icon(Icons.share, color: AppColor.colorPrimary),
            ),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            itemCount: widget.listImages.length,
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: NetworkImage(widget.listImages[index]),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
              );
            },
            scrollPhysics: BouncingScrollPhysics(),
            backgroundDecoration: BoxDecoration(
              color: Colors.black,
            ),
            pageController: _pageController,
            onPageChanged: _onPageChanged,
          ),
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.listImages.length, (index) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.0),
                    width: screenWidth/widget.listImages.length,
                    height: 3.0,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: _currentIndex == index
                          ? AppColor.colorPrimary
                          : Colors.grey,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
