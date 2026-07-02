import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';
import 'package:makkalcalendar/views/lookit/informationsection.dart';
import 'package:path/path.dart';

class OuterBannerSlider extends StatefulWidget {
  final List<BannerItem> outerStyleImages;
  final CarouselController outerCarouselController;
  final int radio;
  final VoidCallback? Function(BuildContext context) okCallBack;

  const OuterBannerSlider(
      {Key? key,
      required this.outerStyleImages,
      required this.outerCarouselController,
      required this.radio,
      required this.okCallBack})
      : super(key: key);

  @override
  State<OuterBannerSlider> createState() => _OuterBannerSliderState();
}

class _OuterBannerSliderState extends State<OuterBannerSlider> {
  int outerCurrentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.outerStyleImages.length,
          // carouselController: widget.outerCarouselController,
          itemBuilder: (context, index, realIndex) {
            final imagePath = widget.outerStyleImages[index];
            return GestureDetector(
              onTap: () {
                final url = Uri.parse(imagePath.urlLink!);
                launchInBrowser(url);
              },
              child: CustomImageViewer.show(
                context: context,
                url: imagePath.bannerLink!,
                fit: BoxFit.fill,
                radius: 5,
              ),
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            enlargeCenterPage: true,
            enableInfiniteScroll: true,
            aspectRatio: 16 / widget.radio,
            viewportFraction: 1,
            onPageChanged: (index, reason) {
              setState(() {
                outerCurrentPage = index;
              });
            },
          ),
        ),
        const SizedBox(height: 10),

        /// Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.outerStyleImages.length, (index) {
            double size = 8;
            Color color = Colors.grey.shade400;

            if (index == outerCurrentPage) {
              size = 20;
              color = Colors.deepPurpleAccent;
            } else if ((index - outerCurrentPage).abs() == 1) {
              size = 10;
              color = Colors.deepPurpleAccent.withOpacity(0.6);
            }

            bool isSelected = outerCurrentPage == index;

            return AnimatedContainer(
              width: size,
              height: 8,
              margin: EdgeInsets.symmetric(horizontal: isSelected ? 6 : 3),
              decoration: BoxDecoration(
                color:
                    isSelected ? Colors.deepPurpleAccent : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(40),
              ),
              duration: const Duration(milliseconds: 200),
              curve: Curves.ease,
            );
          }),
        ),
      ],
    );
  }
}

class OuterBannercategorySlider extends StatefulWidget {
  final List<Bannersliders> outerStyleImages;
  final CarouselController outerCarouselController;
  final int radio;
  final VoidCallback? Function(BuildContext context) okCallBack;

  const OuterBannercategorySlider(
      {Key? key,
      required this.outerStyleImages,
      required this.outerCarouselController,
      required this.radio,
      required this.okCallBack})
      : super(key: key);

  @override
  State<OuterBannercategorySlider> createState() =>
      _OuterBannercategorySliderState();
}

class _OuterBannercategorySliderState extends State<OuterBannercategorySlider> {
  int outerCurrentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.outerStyleImages.length,
          // carouselController: widget.outerCarouselController,
          itemBuilder: (context, index, realIndex) {
            final imagePath = widget.outerStyleImages[index];
            return GestureDetector(
              onTap: () {
                final url = Uri.parse(imagePath.urlLink!);
                launchInBrowser(url);
              },
              child: CustomImageViewer.show(
                context: context,
                url: imagePath.bannerUrl,
                fit: BoxFit.fitWidth,
                radius: 0,
              ),
            );
          },
          options: CarouselOptions(
            autoPlay: true,
            enlargeCenterPage: true,
            enableInfiniteScroll: true,
            aspectRatio: 16 / widget.radio,
            viewportFraction: 1,
            onPageChanged: (index, reason) {
              setState(() {
                outerCurrentPage = index;
              });
            },
          ),
        ),
        const SizedBox(height: 10),

        /// Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.outerStyleImages.length, (index) {
            double size = 8;
            Color color = Colors.grey.shade400;

            if (index == outerCurrentPage) {
              size = 20;
              color = Colors.deepPurpleAccent;
            } else if ((index - outerCurrentPage).abs() == 1) {
              size = 10;
              color = Colors.deepPurpleAccent.withOpacity(0.6);
            }

            bool isSelected = outerCurrentPage == index;

            return AnimatedContainer(
              width: size,
              height: 8,
              margin: EdgeInsets.symmetric(horizontal: isSelected ? 6 : 3),
              decoration: BoxDecoration(
                color:
                    isSelected ? Colors.deepPurpleAccent : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(40),
              ),
              duration: const Duration(milliseconds: 200),
              curve: Curves.ease,
            );
          }),
        ),
      ],
    );
  }
}

/// Custom Image Viewer using CachedNetworkImage
class CustomImageViewer {
  CustomImageViewer._();

  static Widget show({
    required BuildContext context,
    required String url,
    BoxFit? fit,
    double? radius,
  }) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit ?? BoxFit.cover,
      imageBuilder: (context, imageProvider) => Container(
        height: 80,
        decoration: BoxDecoration(
          color: Theme.of(context).dialogBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          // borderRadius: BorderRadius.circular(radius ?? 15),
          image: DecorationImage(
            image: imageProvider,
            fit: fit ?? BoxFit.cover,
          ),
        ),
      ),
      placeholder: (context, url) => Container(),
      errorWidget: (context, url, error) => const Icon(Icons.error_outline),
    );
  }
}

//  Widget _outerBannerSlider(List<String> outerStyleImages,
//       CarouselController outerCarouselController) {
//     return Column(
//       children: [

//       ],
//     );
//   }

class OutersmallBannerSlider extends StatefulWidget {
  final List<String> outerStyleImages;
  final CarouselController outerCarouselController;
  final int radio;

  const OutersmallBannerSlider(
      {Key? key,
      required this.outerStyleImages,
      required this.outerCarouselController,
      required this.radio})
      : super(key: key);

  @override
  State<OutersmallBannerSlider> createState() => _OutersmallBannerSliderState();
}

class _OutersmallBannerSliderState extends State<OutersmallBannerSlider> {
  int outerCurrentPage = 0;
  // Native Ad
  NativeAd? _nativeAd;
  bool _adLoaded = false;
  final String _nativeAdUnitId = Platform.isAndroid
      ? 'ca-app-pub-3446887832160511/5069136721' // Your Android ad unit
      : 'ca-app-pub-3940256099942544/3986624511'; // iOS test ID

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            autoPlay: true,
            enlargeCenterPage: true,
            enableInfiniteScroll: true,
            aspectRatio: 16 / 3,
            viewportFraction: .95,
            onPageChanged: (index, reason) {
              setState(() {
                outerCurrentPage = index;
              });
            },
          ),
          items: widget.outerStyleImages.map((imagePath) {
            return Builder(
              builder: (BuildContext context) {
                return CustomImageViewer.show(
                    context: context,
                    url: imagePath,
                    fit: BoxFit.fill,
                    radius: 0);
              },
            );
          }).toList(),
        ),
        const SizedBox(
          height: 10,
        ),

        /// Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.outerStyleImages.length,
            (index) {
              double size = 8;
              Color color = Colors.grey.shade400;

              if (index == outerCurrentPage) {
                size = 20;
                color = Colors.deepPurpleAccent;
              } else if ((index - outerCurrentPage).abs() == 1) {
                size = 10;
                color = Colors.deepPurpleAccent.withOpacity(0.6);
              }
              bool isSelected = outerCurrentPage == index;
              return GestureDetector(
                onTap: () {
                  // outerCarouselController.animateToPage(index);
                },
                child: AnimatedContainer(
                  width: size,
                  height: 8,
                  margin: EdgeInsets.symmetric(horizontal: isSelected ? 6 : 3),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.deepPurpleAccent
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(
                      40,
                    ),
                  ),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.ease,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
