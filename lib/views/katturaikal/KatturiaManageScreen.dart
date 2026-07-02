import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/ResultCategories.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:intl/intl.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../models/news/ResultNews.dart';
import 'KaatturaiViewScreen.dart';
import 'KatturaiAddScreen.dart';
import 'KatturaiEditScreen.dart';

class KatturiaManageScreen extends StatefulWidget {
  const KatturiaManageScreen({super.key});

  @override
  _KatturiaManageScreenState createState() => _KatturiaManageScreenState();
}

class _KatturiaManageScreenState extends State<KatturiaManageScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  Map<int, List<ResPost>> _tabViewsData = {};
  List<ResContentCategory> listSubCategories = [];
  int page = 0;
  int? _totalPages;
  bool _isCategoryLoading = false;
  bool _isNewsLoading = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessContentSubCategoryList(context);
    });
  }

  apiAccessContentSubCategoryList(BuildContext context) {
    setState(() {
      _isCategoryLoading = true;
    });
    APIServices().getAccessCalendarCategory().then((response) async {
      listSubCategories = response;
      _tabController =
          TabController(length: listSubCategories.length, vsync: this);

      _tabController.addListener(() {
        if (_tabController.indexIsChanging) {
          _onTabChanged(_tabController.index);
        }
      });
      setState(() {
        _isCategoryLoading = false;
      });
      for (int i = 0; i < listSubCategories.length; i++) {
        if (!_tabViewsData.containsKey(i)) {
          await apiAccessFetchNews(
              context, listSubCategories[i].id.toString(), i);
        }
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (_totalPages == null || page < _totalPages!) {
        _loadMoreData();
      }
    }
  }

  apiAccessFetchNews(BuildContext context, String subCategoryId, int tabIndex) {
    setState(() {
      _isNewsLoading = true;
    });
    APIServices()
        .getAccessPostList(Constants.strUserId, subCategoryId)
        .then((response) {
      final List<ResPost> newsList = response.data;

      setState(() {
        _isNewsLoading = false;
        if (_tabViewsData.containsKey(tabIndex)) {
          if (page == 0) {
            _tabViewsData[tabIndex]!.clear();
          }
          _tabViewsData[tabIndex]!.addAll(newsList);
        } else {
          _tabViewsData[tabIndex] = newsList;
        }
        _totalPages = response.lastPage;
      });
    });
  }

  void _loadMoreData() {
    page++;
    apiAccessFetchNews(
        context,
        listSubCategories[_tabController.index].id.toString(),
        _tabController.index);
  }

  void _onTabChanged(int index) {
    setState(() {
      page = 0;
      _totalPages = null;
    });
    if (!_tabViewsData.containsKey(index)) {
      apiAccessFetchNews(
          context, listSubCategories[index].id.toString(), index);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            "செய்திகள்",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: Colors.black, size: 28),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => KatturaiAddScreen()));
                },
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: _isCategoryLoading
              ? Center(child: const CircularProgressIndicator())
              : Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    TabBar(
                        tabAlignment: TabAlignment.start,
                        controller: _tabController,
                        isScrollable: true,
                        labelColor: Colors.black,
                        unselectedLabelColor: Colors.black,
                        indicatorColor: Colors.green[300],
                        tabs: listSubCategories
                            .map((data) => Tab(text: data.name))
                            .toList()),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children:
                            List.generate(listSubCategories.length, (index) {
                          final newsList = _tabViewsData[index] ?? [];
                          return newsList.isNotEmpty
                              ? ListView.builder(
                                  controller: _scrollController,
                                  itemCount: newsList.length,
                                  itemBuilder: (context, idx) {
                                    final news = newsList[idx];
                                    return NewsCard(news: news, userrole: "");
                                  },
                                )
                              : _isNewsLoading
                                  ? const Center(
                                      child: CircularProgressIndicator())
                                  : const Center(
                                      child: Text(
                                        'தரவை எதுவும் காணக்கூடியது இல்லை',
                                        style: TextStyle(
                                            color: Colors.black, fontSize: 16),
                                      ),
                                    );
                        }),
                      ),
                    ),
                  ],
                ),
        ));
  }
}

class NewsCard extends StatefulWidget {
  final ResPost news;
  final String userrole;

  const NewsCard({Key? key, required this.news, required this.userrole})
      : super(key: key);

  @override
  _NewsCardState createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  bool _isActive = false;
  bool _isLoading = false;
  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _isActive = widget.news.status == 'yes';
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(widget.news.description.toString());
  }

  String extractTextFromHtml(String htmlString) {
    dom.Document document = parse(htmlString);
    return document.body?.text ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 0),
                color: Colors.black.withOpacity(0.1))
          ]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: SizedBox(
              width: 100, // Adjust width as needed
              height: 100, // Adjust height as needed
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  widget.news.fullImgPath.toString(),
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object error,
                      StackTrace? stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(child: Image.asset(AppImage.login)),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                          DateFormat.yMMMd().format(
                              DateTime.parse(widget.news.createdAt.toString())),
                          style: AppStyle.txtFieldHeader.copyWith(
                              fontSize: 10, color: AppColor.colorGray)),
                    ),
                    GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Center(
                                  child: Text(
                                    widget.news.title.toString(),
                                    // overflow: TextOverflow.ellipsis,
                                    // maxLines: 2,
                                    style: GoogleFonts.poppins(
                                      color: Colors.black,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                content: Image.network(
                                  widget.news.fullImgPath.toString(),
                                  // width: double.infinity,
                                  height: 250,
                                  fit: BoxFit.cover,
                                  errorBuilder: (BuildContext context,
                                      Object error, StackTrace? stackTrace) {
                                    return Container(
                                      height: 150,
                                      color: Colors.grey[200],
                                      child: Image.asset(AppImage.login,
                                          fit: BoxFit.cover),
                                    );
                                  },
                                ),
                                actions: [
                                  IconButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    icon: const Icon(
                                      Icons.cancel,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Icon(
                            Icons.photo,
                            color: AppColor.colorPrimary,
                            size: 18,
                          ),
                        )),
                    GestureDetector(
                      child: Padding(
                        padding: EdgeInsets.all(5.0),
                        child: Icon(
                          Icons.remove_red_eye,
                          color: AppColor.colorPrimary,
                          size: 18,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          final postid =
                              convertToInteger(widget.news.id.toString());
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    KaatturaiViewScreen(newsId: postid)),
                          );
                        });
                      },
                    ),
                    if (widget.news.status == 'no') ...[
                      GestureDetector(
                          onTap: () {
                            final postid =
                                convertToInteger(widget.news.id.toString());
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        KatturaiEditScreen(postid: postid)));
                          },
                          child: Padding(
                            padding: EdgeInsets.all(5.0),
                            child: Icon(
                              Icons.edit,
                              color: AppColor.colorPrimary,
                              size: 18,
                            ),
                          )),
                    ]
                  ],
                ),
                appText(
                  text: widget.news.title,
                  style: AppStyle.txtFieldValue
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 3,
                ),
                Spacer(),
                if (widget.news.status == 'no') ...[
                  Row(
                    children: [
                      Spacer(),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15)),
                            color: Colors.red),
                        padding: const EdgeInsets.only(
                            left: 10.0, right: 10, top: 5, bottom: 5),
                        child: Text('Not Approved',
                            textAlign: TextAlign.end,
                            style: AppStyle.textAppStyle.copyWith(
                                color: AppColor.colorWhite, fontSize: 10)),
                      ),
                    ],
                  ),
                ],
                if (widget.news.status == 'yes') ...[
                  Row(
                    children: [
                      Spacer(),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15)),
                            color: Colors.green),
                        padding: const EdgeInsets.only(
                            left: 10.0, right: 10, top: 5, bottom: 5),
                        child: Text('Approved',
                            textAlign: TextAlign.end,
                            style: AppStyle.textAppStyle.copyWith(
                                color: AppColor.colorWhite, fontSize: 10)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class News {
  final int id;
  final String title;
  final String status;
  final String description;
  final String fullImgPath;
  final String blogURL;
  final String category_name;
  final String created_at;
  final String username;

  News({
    required this.id,
    required this.title,
    required this.status,
    required this.description,
    required this.fullImgPath,
    required this.blogURL,
    required this.category_name,
    required this.created_at,
    required this.username,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      status: json['isActive'] ?? '',
      fullImgPath: json['FullImgPath'] ?? '',
      blogURL: json['BlogURL'] ?? '',
      category_name: json['category_name'] ?? '',
      created_at: json['created_at'] ?? '',
      description: json['description'] ?? '',
      username: json['submasteruser']['name'] ?? '',
    );
  }
}
