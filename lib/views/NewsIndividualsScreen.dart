import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';

import '../../core/widgets/app_loader.dart';
import '../Core/res/AppStyle.dart';
import '../core/utils/AppNavigator.dart';
import 'NewsDetailsScreen.dart';

class NewsIndividualsScreen extends StatefulWidget {
  bool? isHomeShow;
  int? selectedTabIndex;

  NewsIndividualsScreen({super.key, this.isHomeShow, this.selectedTabIndex});

  @override
  State<NewsIndividualsScreen> createState() => _NewsIndividualsScreenState();
}

class _NewsIndividualsScreenState extends State<NewsIndividualsScreen>
    with TickerProviderStateMixin {
  final int _pageSize = 20;
  late final PagingController<int, dynamic> _pagingController4;

  @override
  void initState() {
    super.initState();
    _pagingController4 = PagingController<int, dynamic>(
      getNextPageKey: (state) {
        if (state.pages!.isEmpty) return state.nextIntPageKey;
        final lastPage = state.pages!.last;
        if (lastPage.length < _pageSize) return null;
        return state.nextIntPageKey;
      },
      fetchPage: (pageKey) async {
        final newItems = await Categoryfourapi.getBeerList(pageKey, _pageSize);
        return newItems ?? <dynamic>[];
      },
    );
  }

  @override
  void dispose() {
    _pagingController4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => Future.sync(() => _pagingController4.refresh()),
        child: PagingListener(
          controller: _pagingController4,
          builder: (context, state, fetchNextPage) {
            return PagedListView<int, dynamic>.separated(
              state: state,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<dynamic>(
                itemBuilder: (_, item, index) {
                  final String title = item['title'] ?? 'No title';
                  final String blogurl = item['BlogURL'];
                  return ListTile(
                    title: Text(title),
                    trailing: IconButton(
                      onPressed: () => Share.share(blogurl),
                      icon: const Icon(Icons.share),
                    ),
                  );
                },
              ),
              separatorBuilder: (_, __) => const Divider(),
            );
          },
        ),
      ),
    );
  }
}

// class _NewsIndividualsScreenState extends State<NewsIndividualsScreen>
//     with TickerProviderStateMixin {
//   String currentyear = '';
//   late TabController _tabController;
//   final int _pageSize = 20;

//   final PageController _pageController = PageController();
//   int _selectedIndex = 2;

//   final PagingController<int, dynamic> _pagingController4 =
//       PagingController(firstPageKey: 1);

//   @override
//   void initState() {
//     _pagingController4.addPageRequestListener((pageKey) {
//       _fetchPageForCategoryfour(pageKey);
//     });
//     super.initState();

//     // Call For Drawe Data
//     // _loadProfileData();
//     // final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
//     // fetchhomedata(
//     //   formattedDate: formattedDate,
//     //   flag: "start",
//     // );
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

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   var scaffoldKey = GlobalKey<ScaffoldState>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColor.colorWhite,
//         shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
//         surfaceTintColor: AppColor.colorWhite,
//         elevation: 3,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
//           onPressed: () {
//             navigatePop(context);
//           },
//         ),
//         title: Text(
//           "மக்கள் நாட்காட்டி",
//           style: AppStyle.txtTitle
//               .copyWith(fontSize: 20, color: AppColor.colorPrimary),
//         ),
//       ),
//       body: RefreshIndicator(
//         onRefresh: () => Future.sync(
//           () => _pagingController4.refresh(),
//         ),
//         color: AppColor.colorPrimary,
//         child: Scaffold(
//           body: PagedListView<int, dynamic>.separated(
//             pagingController: _pagingController4,
//             builderDelegate: PagedChildBuilderDelegate<dynamic>(
//               animateTransitions: true,
//               itemBuilder: (_, item, index) {
//                 if (item == null) {
//                   return const SizedBox.shrink();
//                 }
//                 final String title = item['title'] ?? 'No title';
//                 final String description = item['sub_title'] ?? 'No sub_title';
//                 final String? imageUrl = item['FullImgPath'];
//                 print(imageUrl);
//                 final int postId = item['id'];
//                 final String username = item['user_name'];
//                 final String created_at = item['created_at'];
//                 final String blogurl = item['BlogURL'];
//                 final String category_name = item['category_name'];

//                 return Padding(
//                   padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
//                   child: InkWell(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => NewsDetailsPage(postId: postId),
//                         ),
//                       );
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(8.0),
//                       decoration: BoxDecoration(
//                           border: Border.all(color: AppColor.silverLight),
//                           borderRadius: BorderRadius.circular(8.0)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   title,
//                                   maxLines: 4,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                               Container(
//                                 alignment: Alignment.centerRight,
//                                 child: IconButton(
//                                   onPressed: () {
//                                     Share.share(blogurl);
//                                   },
//                                   icon: SvgPicture.asset(
//                                     AppImage.ic_share_post,
//                                     height: 30,
//                                     color: AppColor.colorPrimary,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Container(
//                                 decoration: BoxDecoration(
//                                   border: Border.all(
//                                       color: const Color(0xFF60439A)),
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 3, vertical: 2),
//                                   child: Row(children: [
//                                     SvgPicture.asset(
//                                         color: const Color(0xFF60439A),
//                                         AppImage.ic_author,
//                                         height: 15),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       '${item['user_name'] ?? 'Unknown'}',
//                                       style: const TextStyle(
//                                         fontSize: 10.0,
//                                         color: Color(0xFF60439A),
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     const SizedBox(
//                                       width: 5,
//                                     ),
//                                   ]),
//                                 ),
//                               ),
//                               const Spacer(),
//                               Text(
//                                 item['created_at'] != null
//                                     ? DateFormat.yMMMd().format(
//                                         DateTime.parse(item['created_at']))
//                                     : 'Unknown date',
//                                 style: const TextStyle(
//                                     fontSize: 12.0,
//                                     color: AppColor.colorGrayDark),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//               firstPageProgressIndicatorBuilder: (_) => const Center(
//                 child: AppLoader(),
//               ),
//               newPageProgressIndicatorBuilder: (_) => const Center(
//                 child: CircularProgressIndicator(color: Colors.orange),
//               ),
//             ),
//             separatorBuilder: (_, index) => const SizedBox(
//               height: 5,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class Categoryfourapi {
  static Future<List<dynamic>?> getBeerList(int page, int limit) async {
    try {
      String url =
          'https://tnreaders.in/api/user/pagenationPostsBK?category=ஜோதிடம்&currentPage=$page&postsPerPage=$limit';
      final response = await http.get(Uri.parse(url));
      print(url);
      if (response.statusCode == 200) {
        final mybody = jsonDecode(response.body);
        final List<dynamic>? dataList = mybody['data'];
        List<Map<String, dynamic>> items = [];
        if (dataList != null) {
          for (var item in dataList) {
            items.add({
              'title': item['title'],
              'sub_title': item['sub_title'],
              'FullImgPath': item['FullImgPath'] ?? '',
              'id': item['id'],
              'user_name': item['user_name'],
              'created_at': item['created_at'],
              'BlogURL': item['BlogURL'],
              'category_name': item['category_name'],
            });
          }
        }
        return items;
      } else {
        print('Request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print("Error $e");
    }
    return null;
  }
}




  // //Get Drawer Data
  // //For Get Drawer Data

  // String hometamilMonth = '';
  // String hometamilDay = '';
  // String hometamilWeek = '';
  // String humanFormat = '';
  // bool _isLoading = true;
  // bool _isLoadingDateChanges = true;

  // bool isShareLoading = false;

  // //changed
  // String tmonth = '';
  // String tyear = '';
  // int tdate = 0;
  // String nneram_mrg = '';
  // String nneram_eve = '';

  // String day_auspicious = '';
  // String gneram_mrg = '';
  // String gnearm_eve = '';
  // String festival_info = '';

  // String rahuTime = '';
  // String yamaTime = '';
  // String kuligaiTime = '';
  // String star = '';
  // String nakshatraTime = '';
  // String tithi = '';
  // String tithiTime = '';
  // String yogam = '';
  // String chandrastram = '';
  // int rasi_id = 0;
  // String info = '';
  // String imagesList = '';
  // String thithiimages = '';
  // String muhurtham = '';

  // String ragu_m = '';
  // String ragu_e = '';
  // String yama_m = '';
  // String yama_e = '';
  // String kuligai_m = '';
  // String kuligai_e = '';
  // final selectedDate = DateTime.now();
  // String day_inauspicioustime = '';
  // String TamilEngInfo = '';

  // int tamilDate = 0;
  // String tamilMonth = '';
  // String tamilYear = '';
  // String engDate = '';
  // String tamilWeekDay = '';
  // String coupon_image = '';
  // String coupon_offer = '';
  // String coupon_brand = '';
  // String coupon_title = '';
  // String vality_date = '';
  // late int stop_getcoupon;
  // List<dynamic> articleList = [];
  // List<dynamic> specialDaysdata = [];
  // int _currentPage = 0;
  // String engMonth = '';
  // String chandrastamam_details = '';

  // String usertoken = '';
  // late int coupon_exist;

  // //New Add
  // List<dynamic> chandrastamamList = [];
  // List<dynamic> chandrastamamRasiList = [];
  // List<dynamic> sunmoonList = [];

  // String? username = "";