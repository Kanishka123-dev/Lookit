import 'package:makkalcalendar/models/ResultCategories.dart';
import 'package:makkalcalendar/models/news/ResultCommon.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart' as html_style;
import 'package:flutter_html/flutter_html.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../Core/res/AppColor.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';

class KaatturaiViewScreen extends StatefulWidget {
  final int newsId;

  const KaatturaiViewScreen({Key? key, required this.newsId}) : super(key: key);

  @override
  _KaatturaiViewScreenState createState() => _KaatturaiViewScreenState();
}

class _KaatturaiViewScreenState extends State<KaatturaiViewScreen> {
  late ResPost newsDetail = ResPost(
      submasteruser: Submasteruser(), category: ResContentSubCategory());
  bool userLike = false;
  bool isAPILoading = false;

  bool isLoading = true;
  bool hasError = false;

  String usertoken = '';

  String userlike = '';
  List<Map<String, dynamic>> commentsdata = [];
  List<Map<String, dynamic>> relatedNews = [];

  String errorMessage = '';

  // Define font size
  double _fontSize = 12.0;
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;
  String username = '';

  late String userType;
  late int isDeleted;

  @override
  void initState() {
    super.initState();
    apiAccessPost(widget.newsId.toString());
  }

  @override
  void dispose() {
    super.dispose();
  }

  apiAccessPost(String strPostId) async {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getPostById(strPostId).then((response) {
      newsDetail = response;
      setState(() {
        isAPILoading = false;
      });
    });
  }

  String extractTextFromHtml(String htmlString) {
    dom.Document document = parse(htmlString);
    return document.body?.text ?? '';
  }

  void _increaseFontSize() {
    setState(() {
      if (_fontSize < _maxFontSize) {
        _fontSize += 2.0;
        if (_fontSize > _maxFontSize) {
          _fontSize = _maxFontSize;
        }
      }
    });
  }

  String formatDate(String dateStr) {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize > _minFontSize) {
        _fontSize -= 2.0;
        if (_fontSize < _minFontSize) {
          _fontSize = _minFontSize;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (hasError) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: Center(
          child: Text('Error: $errorMessage'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.colorPrimary,
        title: Text(isLoading ? 'Loading...' : ''),
        actions: [
          TextButton(
            onPressed: _increaseFontSize,
            child: const Text(
              'A+',
              style: TextStyle(color: Colors.black, fontSize: 18),
            ),
          ),
          TextButton(
            onPressed: _decreaseFontSize,
            child: const Text(
              'A-',
              style: TextStyle(color: Colors.black, fontSize: 18),
            ),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // image
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  newsDetail.fullImgPath.toString(),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      AppImage.login,
                      width: double.infinity,
                      height: 250.0,
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                                color: AppColor.colorPrimary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 15),
                            child: Text(
                              newsDetail.category.name ?? 'No Title',
                              style: TextStyle(
                                  fontSize: _fontSize + 2,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          if ((newsDetail.isActive ?? "") == "yes") ...[
                            IconButton(
                              icon: const Icon(Icons.share,
                                  color: AppColor.colorPrimary),
                              onPressed: () {
                                String title =
                                    newsDetail.title.toString() ?? '';
                                String slug =
                                    newsDetail.blogUrl.toString() ?? '';
                                if (!slug.contains("https://www")) {
                                  slug = slug.replaceAll(
                                      "https://", "https://www.");
                                }
                                Share.share(title + "\n\n" + slug);
                              },
                            ),
                          ]
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (newsDetail.title != '')
                      Text(
                        newsDetail.title ?? 'No Title',
                        style: TextStyle(
                          fontSize: _fontSize + 5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              if (newsDetail.description != '')
                Container(
                  width: double.infinity,
                  child: html_style.Html(
                    data: newsDetail.description ?? 'No description',
                    style: {
                      "p": html_style.Style(fontSize: FontSize(_fontSize)),
                    },
                  ),
                ),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
