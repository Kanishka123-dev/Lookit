import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:makkalcalendar/Providers/BaseProvider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/views/lookit/ArticleSwipePage.dart';
import 'package:makkalcalendar/views/lookit/Explore/Postviewpage.dart';
import 'package:makkalcalendar/views/lookit/informationsection.dart';
import 'package:provider/provider.dart';

class FormatLayoutCarouselArticle extends StatefulWidget {
  final List<ResPost> articles;
  final String title;
  final String section;
  final String categoryId;

  const FormatLayoutCarouselArticle({
    Key? key,
    required this.articles,
    required this.title,
    required this.section,
    required this.categoryId,
  }) : super(key: key);

  @override
  State<FormatLayoutCarouselArticle> createState() =>
      _FormatLayoutCarouselArticleState();
}

class _FormatLayoutCarouselArticleState
    extends State<FormatLayoutCarouselArticle> {
  /// currently selected article index (0 .. articles.length-1)
  int outerCurrentPage = 0;

  // Native Ad
  NativeAd? _nativeAd;
  bool _adLoaded = false;
  final String _nativeAdUnitId = "ca-app-pub-3446887832160511/5069136721";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNativeAd(); // Load native ad after frame is built
    });
  }

  void _loadNativeAd() {
    _nativeAd = NativeAd(
      adUnitId: _nativeAdUnitId,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('✅ Native Ad Loaded');
          setState(() {
            _adLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('❌ Native Ad Failed: $error');
          ad.dispose();
        },
      ),
    );

    _nativeAd!.load(); // 🔥 REQUIRED
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  Widget _nativeAdWithLabel() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mandatory Ad label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              "Ad",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 6),

          Expanded(
            child: _adLoaded && _nativeAd != null
                ? AdWidget(ad: _nativeAd!)
                : _adPlaceholder(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BaseProvider>(context);

    final int adPosition = (widget.articles.length ~/ 2);

    final List<Widget> carouselItems = [];
    final List<int> carouselToArticleIndex = [];

    for (int i = 0; i < widget.articles.length + 1; i++) {
      if (i == adPosition) {
        carouselItems.add(_nativeAdWithLabel());
        carouselToArticleIndex.add(-1);
      } else {
        final int articleIndex = i > adPosition ? i - 1 : i;
        final ResPost article = widget.articles[articleIndex];

        carouselItems.add(
          Builder(
            builder: (BuildContext context) {
              return GestureDetector(
                onTap: () {
                  provider.updateScreen("Trending");

                  // open ArticleSwipePage at the tapped article index
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) => Postviewpage(
                  //       articles: widget.articles,
                  //       initialIndex: articleIndex,
                  //       categoryname: widget.section,
                  //     ),
                  //   ),
                  // );
                },
                child: formatcaresoulbox(article, articleIndex),
              );
            },
          ),
        );

        carouselToArticleIndex.add(articleIndex);
      }
    }

    return Container(
      height: 300,
      // color: Color(0xFFF6F6F6),
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: formatoptitle(
              context: context,
              title: widget.title,
              subtitle: "",
              callback: () {
                navigatePush(
                  context,
                  Informationsection(
                    object: widget.section,
                    categoryId: widget.categoryId.toString(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 7),
          Expanded(
            child: Stack(
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: double.infinity,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    viewportFraction: 0.95,
                    enableInfiniteScroll: true,
                    onPageChanged: (index, reason) {
                      final int mapped = carouselToArticleIndex[index];
                      // if user lands on ad (mapped == -1) keep previous selection
                      if (mapped != -1) {
                        setState(() {
                          outerCurrentPage = mapped;
                        });
                      }
                    },
                  ),
                  items: carouselItems,
                ),

                // bottom-centered indicators (one dot per real article)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(widget.articles.length, (index) {
                        final bool isSelected = index == outerCurrentPage;
                        final double width = isSelected ? 20 : 8;
                        return AnimatedContainer(
                          width: width,
                          height: 8,
                          margin: EdgeInsets.symmetric(
                              horizontal: isSelected ? 6 : 3),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.deepPurpleAccent
                                : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.ease,
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Simple ad placeholder while native ad loads (keeps layout stable)
  Widget _adPlaceholder() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Center(
        child: Text('Sponsored', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  formatcaresoulbox(ResPost _postDetails, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Color(0xFFF6F6F6),
        border:
            Border.all(width: 0.5, color: AppColor.colorBlack.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              // boxShadow: [
              //   BoxShadow(
              //     blurRadius: 4,
              //     spreadRadius: 0,
              //     offset: const Offset(0, 4),
              //     color: Colors.black.withOpacity(0.25),
              //   )
              // ],
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: CustomCachednewImage(
                      _postDetails.webThumbnail ?? '',
                      180,
                      double.infinity,
                      BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            child: Text(
              _postDetails.title ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GoogleFonts.anekTamil(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColor.colorBlack,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              // open ArticleSwipePage using the currently selected article index
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Postviewpage(
                    articles: widget.articles,
                    initialIndex: index,
                    categoryname: widget.section,
                  ),
                ),
              );
            },
            child: Container(
              height: 20,
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Swipe",
                    style: GoogleFonts.poppins(
                      color: AppColor.colorBlack.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  ),
                  Icon(Icons.arrow_right_alt_outlined)
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
