// import 'dart:convert';
// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:http/http.dart' as http;
// import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
// import 'package:intl/intl.dart';
// import 'package:makkalcalendar/core/res/AppColor.dart';
// import 'package:makkalcalendar/core/res/AppImage.dart';
// import 'package:share_plus/share_plus.dart';

// import '../../core/widgets/app_loader.dart';
// import 'NewsDetailsScreen.dart';

// class Articlelist extends StatefulWidget {
//   bool? isHomeShow;
//   int? selectedTabIndex;

//   Articlelist({super.key, this.isHomeShow, this.selectedTabIndex});

//   @override
//   State<Articlelist> createState() => _ArticlelistState();
// }

// class _ArticlelistState extends State<Articlelist>
//     with TickerProviderStateMixin {
//   String currentyear = '';
//   late TabController _tabController;
//   final int _pageSize = 20;

//   final PageController _pageController = PageController();
//   int _selectedIndex = 2;

//   final PagingController<int, dynamic> _pagingController =
//       PagingController(firstPageKey: 1);
//   final PagingController<int, dynamic> _pagingController2 =
//       PagingController(firstPageKey: 1);
//   final PagingController<int, dynamic> _pagingController3 =
//       PagingController(firstPageKey: 1);
//   final PagingController<int, dynamic> _pagingController4 =
//       PagingController(firstPageKey: 1);

//   @override
//   void initState() {
//     if (widget.selectedTabIndex == null || widget.selectedTabIndex == "") {
//     } else {
//       log("New Screen Dynamic Tab index -----> " +
//           widget.selectedTabIndex.toString());

//       setState(() {
//         widget.selectedTabIndex = _selectedIndex;
//       });
//     }
//     currentyear = DateFormat('yyyy').format(DateTime.now());
//     _tabController = TabController(length: 4, vsync: this);

//     _pagingController.addPageRequestListener((pageKey) {
//       _fetchPage(pageKey);
//     });
//     _pagingController2.addPageRequestListener((pageKey) {
//       _fetchPageForCategoryId(pageKey);
//     });
//     _pagingController3.addPageRequestListener((pageKey) {
//       _fetchPageForCategorythree(pageKey);
//     });
//     _pagingController4.addPageRequestListener((pageKey) {
//       _fetchPageForCategoryfour(pageKey);
//     });
//     super.initState();
//   }

//   Future<void> _fetchPage(int pageKey) async {
//     try {
//       final newItems = await RemoteApi.getBeerList(pageKey, _pageSize);
//       final isLastPage = newItems!.length < _pageSize;
//       if (isLastPage) {
//         _pagingController.appendLastPage(newItems);
//       } else {
//         final nextPageKey = pageKey + 1;
//         _pagingController.appendPage(newItems, nextPageKey);
//       }
//     } catch (error) {
//       print(_pagingController.error);
//       _pagingController.error = error;
//     }
//   }

//   Future<void> _fetchPageForCategoryId(int pageKey) async {
//     try {
//       final newItems = await Categorytwoapi.getBeerList(pageKey, _pageSize);

//       final isLastPage = newItems!.length < _pageSize;

//       if (isLastPage) {
//         _pagingController2.appendLastPage(newItems);
//       } else {
//         final nextPageKey = pageKey + 1;
//         _pagingController2.appendPage(newItems, nextPageKey);
//       }
//     } catch (error) {
//       print(_pagingController2.error);
//       _pagingController2.error = error;
//     }
//   }

//   Future<void> _fetchPageForCategorythree(int pageKey) async {
//     try {
//       final newItems = await Categorythreeoapi.getBeerList(pageKey, _pageSize);

//       final isLastPage = newItems!.length < _pageSize;

//       if (isLastPage) {
//         _pagingController3.appendLastPage(newItems);
//       } else {
//         final nextPageKey = pageKey + 1;
//         _pagingController3.appendPage(newItems, nextPageKey);
//       }
//     } catch (error) {
//       print(_pagingController3.error);
//       _pagingController3.error = error;
//     }
//   }

//   Future<void> _fetchPageForCategoryfour(int pageKey) async {
//     try {
//       final newItems = await Categoryfourapi.getBeerList(pageKey, _pageSize);

//       final isLastPage = newItems!.length < _pageSize;

//       if (isLastPage) {
//         _pagingController4.appendLastPage(newItems);
//       } else {
//         final nextPageKey = pageKey + 1;
//         _pagingController4.appendPage(newItems, nextPageKey);
//       }
//     } catch (error) {
//       print(_pagingController4.error);
//       _pagingController4.error = error;
//     }
//   }

//   //Get Drawer Data
//   //For Get Drawer Data

//   String hometamilMonth = '';
//   String hometamilDay = '';
//   String hometamilWeek = '';
//   String humanFormat = '';
//   bool _isLoading = true;
//   bool _isLoadingDateChanges = true;

//   bool isShareLoading = false;

//   //changed
//   String tmonth = '';
//   String tyear = '';
//   int tdate = 0;
//   String nneram_mrg = '';
//   String nneram_eve = '';

//   String day_auspicious = '';
//   String gneram_mrg = '';
//   String gnearm_eve = '';
//   String festival_info = '';

//   String rahuTime = '';
//   String yamaTime = '';
//   String kuligaiTime = '';
//   String star = '';
//   String nakshatraTime = '';
//   String tithi = '';
//   String tithiTime = '';
//   String yogam = '';
//   String chandrastram = '';
//   int rasi_id = 0;
//   String info = '';
//   String imagesList = '';
//   String thithiimages = '';
//   String muhurtham = '';

//   String ragu_m = '';
//   String ragu_e = '';
//   String yama_m = '';
//   String yama_e = '';
//   String kuligai_m = '';
//   String kuligai_e = '';
//   final selectedDate = DateTime.now();
//   String day_inauspicioustime = '';
//   String TamilEngInfo = '';

//   int tamilDate = 0;
//   String tamilMonth = '';
//   String tamilYear = '';
//   String engDate = '';
//   String tamilWeekDay = '';
//   String coupon_image = '';
//   String coupon_offer = '';
//   String coupon_brand = '';
//   String coupon_title = '';
//   String vality_date = '';
//   late int stop_getcoupon;
//   List<dynamic> articleList = [];
//   List<dynamic> specialDaysdata = [];
//   int _currentPage = 0;
//   String engMonth = '';
//   String chandrastamam_details = '';

//   String usertoken = '';
//   late int coupon_exist;

//   //New Add
//   List<dynamic> chandrastamamList = [];
//   List<dynamic> chandrastamamRasiList = [];
//   List<dynamic> sunmoonList = [];

//   String? username = "";

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   var scaffoldKey = GlobalKey<ScaffoldState>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         body: TabBarView(
//       controller: _tabController,
//       children: [
//         DefaultTabController(
//           length: 4,
//           child: Scaffold(
//             body: Column(
//               children: <Widget>[
//                 SingleChildScrollView(
//                   child: Container(
//                     constraints: BoxConstraints(
//                         minWidth: MediaQuery.of(context).size.width),
//                     child: TabBar(
//                       tabAlignment: TabAlignment.start,
//                       isScrollable: true,
//                       labelColor: AppColor.colorPrimary,
//                       unselectedLabelColor: Colors.black,
//                       indicatorColor: Colors.orange,
//                       tabs: const [
//                         Tab(text: "ஆன்மீகச் செய்திகள்"),
//                         Tab(text: "ஆன்மீகக் குறிப்புகள்"),
//                         Tab(text: "ஆன்மீகத் தலங்கள்"),
//                         Tab(text: "ஜோதிடம்"),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   child: TabBarView(
//                     physics: const NeverScrollableScrollPhysics(),
//                     children: [
//                       // Tab 1
//                       RefreshIndicator(
//                         onRefresh: () => Future.sync(
//                           () => _pagingController.refresh(),
//                         ),
//                         color: AppColor.colorPrimary,
//                         child: Scaffold(
//                           body:
//                           PagedListView<int, dynamic>.separated(
//                             pagingController: _pagingController,
//                             builderDelegate: PagedChildBuilderDelegate<dynamic>(
//                               animateTransitions: true,
//                               itemBuilder: (_, item, index) {
//                                 if (item == null) {
//                                   return const SizedBox.shrink();
//                                 }
//                                 final String title =
//                                     item['title'] ?? 'No title';
//                                 final String description =
//                                     item['sub_title'] ?? 'No sub_title';
//                                 final String? imageUrl = item['FullImgPath'];

//                                 final int postId = item['id'];
//                                 final String username = item['user_name'];
//                                 final String created_at = item['created_at'];
//                                 final String blogurl = item['BlogURL'];
//                                 final String category_name =
//                                     item['category_name'];

//                                 return Padding(
//                                   padding: const EdgeInsets.only(
//                                       top: 10, left: 10, right: 10),
//                                   child: InkWell(
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               NewsDetailsPage(postId: postId),
//                                         ),
//                                       );
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.all(8.0),
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: AppColor.silverLight),
//                                           borderRadius:
//                                               BorderRadius.circular(8.0)),
//                                       child: Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.start,
//                                         children: [
//                                           Expanded(
//                                             child: Column(
//                                               spacing: 10,
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Row(
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.start,
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.start,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         title,
//                                                         maxLines: 4,
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                         style: const TextStyle(
//                                                           fontSize: 13,
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     Container(
//                                                       alignment:
//                                                           Alignment.centerRight,
//                                                       child: IconButton(
//                                                         padding:
//                                                             EdgeInsets.all(0),
//                                                         onPressed: () {
//                                                           String slug = blogurl;
//                                                           if (!slug.contains(
//                                                               "https://www")) {
//                                                             slug = slug.replaceAll(
//                                                                 "https://",
//                                                                 "https://www.");
//                                                           }
//                                                           Share.share(title +
//                                                               "\n\n" +
//                                                               slug);
//                                                         },
//                                                         icon: SvgPicture.asset(
//                                                           AppImage
//                                                               .ic_share_post,
//                                                           height: 30,
//                                                           color: AppColor
//                                                               .colorPrimary,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 Row(
//                                                   children: [
//                                                     Container(
//                                                       decoration: BoxDecoration(
//                                                         // border: Border.all(color: Colors.orange),
//                                                         border: Border.all(
//                                                             color: const Color(
//                                                                 0xFF60439A)),

//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(20),
//                                                       ),
//                                                       child: Padding(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 3,
//                                                                 vertical: 2),
//                                                         child: Row(children: [
//                                                           SvgPicture.asset(
//                                                               colorFilter:
//                                                                   ColorFilter.mode(
//                                                                       Color(
//                                                                           0xFF60439A),
//                                                                       BlendMode
//                                                                           .srcIn),
//                                                               AppImage
//                                                                   .ic_author,
//                                                               height: 15),
//                                                           const SizedBox(
//                                                               width: 6),
//                                                           Text(
//                                                             '${item['user_name'] ?? 'Unknown'}',
//                                                             style:
//                                                                 const TextStyle(
//                                                               fontSize: 10.0,
//                                                               color: Color(
//                                                                   0xFF60439A),
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .bold,
//                                                             ),
//                                                           ),
//                                                         ]),
//                                                       ),
//                                                     ),
//                                                     Spacer(),
//                                                     Text(
//                                                       item['created_at'] != null
//                                                           ? DateFormat.yMMMd()
//                                                               .format(DateTime
//                                                                   .parse(item[
//                                                                       'created_at']))
//                                                           : 'Unknown date',
//                                                       style: const TextStyle(
//                                                         fontSize: 12.0,
//                                                         color: AppColor
//                                                             .colorGrayDark,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                               firstPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: AppLoader(),
//                               ),
//                               newPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Colors.orange),
//                               ),
//                             ),
//                             // separatorBuilder: (_, index) => const Divider(),
//                             separatorBuilder: (_, index) => const SizedBox(
//                               height: 5,
//                             ),
//                           ),
//                         ),
//                       ),

//                       //Tab 2
//                       RefreshIndicator(
//                         onRefresh: () => Future.sync(
//                           () => _pagingController2.refresh(),
//                         ),
//                         color: AppColor.colorPrimary,
//                         child: Scaffold(
//                           body: PagedListView<int, dynamic>.separated(
//                             pagingController: _pagingController2,
//                             builderDelegate: PagedChildBuilderDelegate<dynamic>(
//                               animateTransitions: true,
//                               itemBuilder: (_, item, index) {
//                                 if (item == null) {
//                                   return const SizedBox.shrink();
//                                 }
//                                 final String title =
//                                     item['title'] ?? 'No title';
//                                 final String description =
//                                     item['sub_title'] ?? 'No sub_title';
//                                 final String? imageUrl = item['FullImgPath'];
//                                 print(imageUrl);
//                                 final int postId = item['id'];
//                                 final String username = item['user_name'];
//                                 final String created_at = item['created_at'];
//                                 final String blogurl = item['BlogURL'];
//                                 final String category_name =
//                                     item['category_name'];

//                                 return Padding(
//                                   padding: const EdgeInsets.only(
//                                       top: 10, left: 10, right: 10),
//                                   child: InkWell(
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               NewsDetailsPage(postId: postId),
//                                         ),
//                                       );
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.all(8.0),
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: AppColor.silverLight),
//                                           borderRadius:
//                                               BorderRadius.circular(8.0)),
//                                       child: Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.start,
//                                         children: [
//                                           Expanded(
//                                             child: Padding(
//                                               padding: const EdgeInsets.only(
//                                                   top: 10),
//                                               child: Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .start,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment.start,
//                                                     children: [
//                                                       Expanded(
//                                                         child: Text(
//                                                           title,
//                                                           maxLines: 4,
//                                                           overflow: TextOverflow
//                                                               .ellipsis,
//                                                           style:
//                                                               const TextStyle(
//                                                             fontSize: 13,
//                                                             fontWeight:
//                                                                 FontWeight.bold,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                       IconButton(
//                                                         onPressed: () {
//                                                           Share.share(blogurl);
//                                                         },
//                                                         icon: SvgPicture.asset(
//                                                           AppImage
//                                                               .ic_share_post,
//                                                           height: 30,
//                                                           color: AppColor
//                                                               .colorPrimary,
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                   SizedBox(height: 10),
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .center,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .spaceBetween,
//                                                     children: [
//                                                       Container(
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           border: Border.all(
//                                                               color: const Color(
//                                                                   0xFF60439A)),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(20),
//                                                         ),
//                                                         child: Padding(
//                                                           padding:
//                                                               const EdgeInsets
//                                                                   .symmetric(
//                                                                   horizontal: 3,
//                                                                   vertical: 2),
//                                                           child: Row(children: [
//                                                             SvgPicture.asset(
//                                                                 color: const Color(
//                                                                     0xFF60439A),
//                                                                 AppImage
//                                                                     .ic_author,
//                                                                 height: 15),
//                                                             const SizedBox(
//                                                                 width: 6),
//                                                             Text(
//                                                               '${item['user_name'] ?? 'Unknown'}',
//                                                               style:
//                                                                   const TextStyle(
//                                                                 fontSize: 10.0,
//                                                                 color: Color(
//                                                                     0xFF60439A),
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                               ),
//                                                             ),
//                                                             const SizedBox(
//                                                               width: 5,
//                                                             ),
//                                                           ]),
//                                                         ),
//                                                       ),
//                                                       Spacer(),
//                                                       Text(
//                                                         item['created_at'] !=
//                                                                 null
//                                                             ? DateFormat.yMMMd()
//                                                                 .format(DateTime
//                                                                     .parse(item[
//                                                                         'created_at']))
//                                                             : 'Unknown date',
//                                                         style: const TextStyle(
//                                                           fontSize: 12.0,
//                                                           color: AppColor
//                                                               .colorGrayDark,
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                               firstPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: AppLoader(),
//                               ),
//                               newPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Colors.orange),
//                               ),
//                             ),
//                             separatorBuilder: (_, index) => const SizedBox(
//                               height: 5,
//                             ),
//                           ),
//                         ),
//                       ),

//                       //Tab 3
//                       RefreshIndicator(
//                         onRefresh: () => Future.sync(
//                           () => _pagingController3.refresh(),
//                         ),
//                         color: AppColor.colorPrimary,
//                         child: Scaffold(
//                           body: PagedListView<int, dynamic>.separated(
//                             pagingController: _pagingController3,
//                             builderDelegate: PagedChildBuilderDelegate<dynamic>(
//                               animateTransitions: true,
//                               itemBuilder: (_, item, index) {
//                                 if (item == null) {
//                                   return const SizedBox.shrink();
//                                 }
//                                 final String title =
//                                     item['title'] ?? 'No title';
//                                 final String description =
//                                     item['sub_title'] ?? 'No sub_title';
//                                 final String? imageUrl = item['FullImgPath'];
//                                 print(imageUrl);
//                                 final int postId = item['id'];
//                                 final String username = item['user_name'];
//                                 final String created_at = item['created_at'];
//                                 final String blogurl = item['BlogURL'];
//                                 final String category_name =
//                                     item['category_name'];

//                                 return Padding(
//                                   padding: const EdgeInsets.only(
//                                       top: 10, left: 10, right: 10),
//                                   child: InkWell(
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               NewsDetailsPage(postId: postId),
//                                         ),
//                                       );
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.all(8.0),
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: AppColor.silverLight),
//                                           borderRadius:
//                                               BorderRadius.circular(8.0)),
//                                       child: Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.start,
//                                         children: [
//                                           Expanded(
//                                             child: Padding(
//                                               padding: const EdgeInsets.only(
//                                                   top: 10),
//                                               child: Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .start,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment.start,
//                                                     children: [
//                                                       Expanded(
//                                                         child: Text(
//                                                           title,
//                                                           maxLines: 4,
//                                                           overflow: TextOverflow
//                                                               .ellipsis,
//                                                           style:
//                                                               const TextStyle(
//                                                             fontSize: 13,
//                                                             fontWeight:
//                                                                 FontWeight.bold,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                       Container(
//                                                         alignment: Alignment
//                                                             .centerRight,
//                                                         child: IconButton(
//                                                           onPressed: () {
//                                                             Share.share(
//                                                                 blogurl);
//                                                           },
//                                                           icon:
//                                                               SvgPicture.asset(
//                                                             AppImage
//                                                                 .ic_share_post,
//                                                             height: 30,
//                                                             color: AppColor
//                                                                 .colorPrimary,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                   const SizedBox(height: 10),
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .center,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .spaceBetween,
//                                                     children: [
//                                                       Container(
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           border: Border.all(
//                                                               color: const Color(
//                                                                   0xFF60439A)),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(20),
//                                                         ),
//                                                         child: Padding(
//                                                           padding:
//                                                               const EdgeInsets
//                                                                   .symmetric(
//                                                                   horizontal: 3,
//                                                                   vertical: 2),
//                                                           child: Row(children: [
//                                                             SvgPicture.asset(
//                                                                 color: const Color(
//                                                                     0xFF60439A),
//                                                                 AppImage
//                                                                     .ic_author,
//                                                                 height: 15),
//                                                             const SizedBox(
//                                                                 width: 6),
//                                                             Text(
//                                                               '${item['user_name'] ?? 'Unknown'}',
//                                                               style:
//                                                                   const TextStyle(
//                                                                 fontSize: 10.0,
//                                                                 color: Color(
//                                                                     0xFF60439A),
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                               ),
//                                                             ),
//                                                             const SizedBox(
//                                                               width: 5,
//                                                             ),
//                                                           ]),
//                                                         ),
//                                                       ),
//                                                       const Spacer(),
//                                                       Text(
//                                                         item['created_at'] !=
//                                                                 null
//                                                             ? DateFormat.yMMMd()
//                                                                 .format(DateTime
//                                                                     .parse(item[
//                                                                         'created_at']))
//                                                             : 'Unknown date',
//                                                         style: const TextStyle(
//                                                             fontSize: 12.0,
//                                                             color: AppColor
//                                                                 .colorGrayDark),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                               firstPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: AppLoader(),
//                               ),
//                               newPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Colors.orange),
//                               ),
//                             ),
//                             separatorBuilder: (_, index) => const SizedBox(
//                               height: 5,
//                             ),
//                           ),
//                         ),
//                       ),

//                       //Tab 4
//                       RefreshIndicator(
//                         onRefresh: () => Future.sync(
//                           () => _pagingController4.refresh(),
//                         ),
//                         color: AppColor.colorPrimary,
//                         child: Scaffold(
//                           body: PagedListView<int, dynamic>.separated(
//                             pagingController: _pagingController4,
//                             builderDelegate: PagedChildBuilderDelegate<dynamic>(
//                               animateTransitions: true,
//                               itemBuilder: (_, item, index) {
//                                 if (item == null) {
//                                   return const SizedBox.shrink();
//                                 }
//                                 final String title =
//                                     item['title'] ?? 'No title';
//                                 final String description =
//                                     item['sub_title'] ?? 'No sub_title';
//                                 final String? imageUrl = item['FullImgPath'];
//                                 print(imageUrl);
//                                 final int postId = item['id'];
//                                 final String username = item['user_name'];
//                                 final String created_at = item['created_at'];
//                                 final String blogurl = item['BlogURL'];
//                                 final String category_name =
//                                     item['category_name'];

//                                 return Padding(
//                                   padding: const EdgeInsets.only(
//                                       top: 10, left: 10, right: 10),
//                                   child: InkWell(
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               NewsDetailsPage(postId: postId),
//                                         ),
//                                       );
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.all(8.0),
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: AppColor.silverLight),
//                                           borderRadius:
//                                               BorderRadius.circular(8.0)),
//                                       child: Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.start,
//                                         children: [
//                                           Expanded(
//                                             child: Padding(
//                                               padding: const EdgeInsets.only(
//                                                   top: 10),
//                                               child: Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .start,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment.start,
//                                                     children: [
//                                                       Expanded(
//                                                         child: Text(
//                                                           title,
//                                                           maxLines: 4,
//                                                           overflow: TextOverflow
//                                                               .ellipsis,
//                                                           style:
//                                                               const TextStyle(
//                                                             fontSize: 13,
//                                                             fontWeight:
//                                                                 FontWeight.bold,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                       Container(
//                                                         alignment: Alignment
//                                                             .centerRight,
//                                                         child: IconButton(
//                                                           onPressed: () {
//                                                             Share.share(
//                                                                 blogurl);
//                                                           },
//                                                           icon:
//                                                               SvgPicture.asset(
//                                                             AppImage
//                                                                 .ic_share_post,
//                                                             height: 30,
//                                                             color: AppColor
//                                                                 .colorPrimary,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                   const SizedBox(height: 10),
//                                                   Row(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .center,
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .spaceBetween,
//                                                     children: [
//                                                       Container(
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           border: Border.all(
//                                                               color: const Color(
//                                                                   0xFF60439A)),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(20),
//                                                         ),
//                                                         child: Padding(
//                                                           padding:
//                                                               const EdgeInsets
//                                                                   .symmetric(
//                                                                   horizontal: 3,
//                                                                   vertical: 2),
//                                                           child: Row(children: [
//                                                             SvgPicture.asset(
//                                                                 color: const Color(
//                                                                     0xFF60439A),
//                                                                 AppImage
//                                                                     .ic_author,
//                                                                 height: 15),
//                                                             const SizedBox(
//                                                                 width: 6),
//                                                             Text(
//                                                               '${item['user_name'] ?? 'Unknown'}',
//                                                               style:
//                                                                   const TextStyle(
//                                                                 fontSize: 10.0,
//                                                                 color: Color(
//                                                                     0xFF60439A),
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                               ),
//                                                             ),
//                                                             const SizedBox(
//                                                               width: 5,
//                                                             ),
//                                                           ]),
//                                                         ),
//                                                       ),
//                                                       const Spacer(),
//                                                       Text(
//                                                         item['created_at'] !=
//                                                                 null
//                                                             ? DateFormat.yMMMd()
//                                                                 .format(DateTime
//                                                                     .parse(item[
//                                                                         'created_at']))
//                                                             : 'Unknown date',
//                                                         style: const TextStyle(
//                                                             fontSize: 12.0,
//                                                             color: AppColor
//                                                                 .colorGrayDark),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                               firstPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: AppLoader(),
//                               ),
//                               newPageProgressIndicatorBuilder: (_) =>
//                                   const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Colors.orange),
//                               ),
//                             ),
//                             separatorBuilder: (_, index) => const SizedBox(
//                               height: 5,
//                             ),
//                           ),
//                         ),
//                       )
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     ));
//   }
// }

// class RemoteApi {
//   static Future<List<dynamic>?> getBeerList(int page, int limit) async {
//     const String baseImagePath = 'https://tnreaders.in/images/';
//     try {
//       String url =
//           'https://tnreaders.in/api/user/pagenationPostsBK?category=ஆன்மீகம்&currentPage=$page&postsPerPage=$limit';
//       final response = await http.get(
//         Uri.parse(url),
//       );
//       print(url);
//       if (response.statusCode == 200) {
//         final mybody = jsonDecode(response.body);
//         final List<dynamic>? dataList = mybody['data'];
//         List<Map<String, dynamic>> items = [];
//         if (dataList != null) {
//           for (var item in dataList) {
//             items.add({
//               'title': item['title'],
//               'sub_title': item['sub_title'],
//               'FullImgPath': item['FullImgPath'] ?? '',
//               'id': item['id'],
//               'user_name': item['user_name'],
//               'created_at': item['created_at'],
//               'BlogURL': item['BlogURL'],
//               'category_name': item['category_name']
//             });
//           }
//         }
//         return items;
//       } else {
//         print('Request failed with status: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("Error $e");
//     }
//     return null;
//   }
// }

// class Categorytwoapi {
//   static Future<List<dynamic>?> getBeerList(int page, int limit) async {
//     const String baseImagePath = 'https://tnreaders.in/images/';
//     try {
//       String url =
//           'https://tnreaders.in/api/user/pagenationPostsBK?category=ஆன்மீகக் குறிப்புகள்&currentPage=$page&postsPerPage=$limit';
//       final response = await http.get(
//         Uri.parse(url),
//       );
//       print(url);
//       if (response.statusCode == 200) {
//         final mybody = jsonDecode(response.body);
//         final List<dynamic>? dataList = mybody['data'];
//         List<Map<String, dynamic>> items = [];
//         if (dataList != null) {
//           for (var item in dataList) {
//             items.add({
//               'title': item['title'],
//               'sub_title': item['sub_title'],
//               'FullImgPath': item['FullImgPath'] ?? '',
//               'id': item['id'],
//               'user_name': item['user_name'],
//               'created_at': item['created_at'],
//               'BlogURL': item['BlogURL'],
//               'category_name': item['category_name']
//             });
//           }
//         }
//         return items;
//       } else {
//         print('Request failed with status: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("Error $e");
//     }
//     return null;
//   }
// }

// class Categorythreeoapi {
//   static Future<List<dynamic>?> getBeerList(int page, int limit) async {
//     const String baseImagePath = 'https://tnreaders.in/images/';
//     try {
//       String url =
//           'https://tnreaders.in/api/user/pagenationPostsBK?category=ஆன்மீகத் தளங்கள்&currentPage=$page&postsPerPage=$limit';
//       final response = await http.get(
//         Uri.parse(url),
//       );
//       print(url);
//       if (response.statusCode == 200) {
//         final mybody = jsonDecode(response.body);
//         final List<dynamic>? dataList = mybody['data'];
//         List<Map<String, dynamic>> items = [];
//         if (dataList != null) {
//           for (var item in dataList) {
//             items.add({
//               'title': item['title'],
//               'sub_title': item['sub_title'],
//               'FullImgPath': item['FullImgPath'] ?? '',
//               'id': item['id'],
//               'user_name': item['user_name'],
//               'created_at': item['created_at'],
//               'BlogURL': item['BlogURL'],
//               'category_name': item['category_name']
//             });
//           }
//         }
//         return items;
//       } else {
//         print('Request failed with status: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("Error $e");
//     }
//     return null;
//   }
// }

// class Categoryfourapi {
//   static Future<List<dynamic>?> getBeerList(int page, int limit) async {
//     const String baseImagePath = 'https://tnreaders.in/images/';
//     try {
//       String url =
//           'https://tnreaders.in/api/user/pagenationPostsBK?category=ஜோதிடம்&currentPage=$page&postsPerPage=$limit';
//       final response = await http.get(
//         Uri.parse(url),
//       );
//       print(url);
//       if (response.statusCode == 200) {
//         final mybody = jsonDecode(response.body);
//         final List<dynamic>? dataList = mybody['data'];
//         List<Map<String, dynamic>> items = [];
//         if (dataList != null) {
//           for (var item in dataList) {
//             items.add({
//               'title': item['title'],
//               'sub_title': item['sub_title'],
//               'FullImgPath': item['FullImgPath'] ?? '',
//               'id': item['id'],
//               'user_name': item['user_name'],
//               'created_at': item['created_at'],
//               'BlogURL': item['BlogURL'],
//               'category_name': item['category_name']
//             });
//           }
//         }
//         return items;
//       } else {
//         print('Request failed with status: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("Error $e");
//     }
//     return null;
//   }
// }
