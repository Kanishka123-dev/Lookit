import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/models/CategoryModelList.dart';
import 'package:makkalcalendar/models/Createrdashmodel.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';

enum ContentType { news, article, poster, polls, video }

class Channelstore extends ChangeNotifier {
  DashboardData? Channeldasboarddata;
  bool news = false;
  bool article = false;
  bool poster = false;
  bool polls = false;
  bool video = false;

  bool ChanneldasboarddataLoading = false;

  List<ContentType> get visibleTabs => [
        if (news) ContentType.news,
        if (article) ContentType.article,
        if (poster) ContentType.poster,
        if (video) ContentType.video,
        if (polls) ContentType.polls,
      ];

  Future<void> fetchrelatedarticles() async {
    if (ChanneldasboarddataLoading) return;

    ChanneldasboarddataLoading = true;
    notifyListeners();

    try {
      final response = await APIServices().getAccessDashboardapi();

      Channeldasboarddata = response;
      news = Channeldasboarddata!.content_news == "yes" ? true : false;
      article = Channeldasboarddata!.content_articles == "yes" ? true : false;
      poster = Channeldasboarddata!.content_poster == "yes" ? true : false;
      polls = Channeldasboarddata!.content_poll == "yes" ? true : false;
      video = Channeldasboarddata!.content_video == "yes" ? true : false;

      print("relatedarticles length ${response.channelName} ");
    } catch (e) {
      debugPrint(e.toString());
    }

    ChanneldasboarddataLoading = false;
    notifyListeners();
  }

  // Future<void> updatearticleid(String categoryid) async {
  //   if (relatedarticleid == categoryid) return;
  //   relatedarticleid = categoryid;
  //   relatedarticles.clear();
  //   print(relatedarticleid);
  //   notifyListeners();
  //   await fetchrelatedarticles();
  // }

  /// =====================================================
  /// creater Content  — unchanged, keep as-is
  /// =====================================================

  List<Sufflenews> contentlist = [];

  bool iscontentlistLoading = false;
  bool iscontentlistLoadMore = false;

  int contentlistPage = 1;
  int trendingNewstrigger = 1;
  int contentlistLimit = 6;
  bool contentlistHasMore = true;
  String contentlistCategory = 'pending';

  List<Map<String, String>> trendingNewsCategories = [
    {'label': 'All', 'value': 'all'},
  ];

  Future<void> fetchcontentlist() async {
    if (iscontentlistLoading || iscontentlistLoadMore || !contentlistHasMore) {
      return;
    }

    if (contentlistPage == 1) {
      iscontentlistLoading = true;
    } else {
      iscontentlistLoadMore = true;
    }

    notifyListeners();

    try {
      final response = await APIServices().getAccesscreatercontent(
        contentlistCategory,
        contentlistLimit.toString(),
        contentlistPage.toString(),
      );

      final List<Sufflenews> newData = response.data ?? [];

      contentlist.addAll(newData);

      final int currentPage = response.currentPage ?? contentlistPage;
      final int lastPage = response.lastPage ?? 1;

      contentlistHasMore = currentPage < lastPage;

      if (contentlistHasMore) {
        contentlistPage = currentPage + 1;
      }

      trendingNewstrigger++;
    } catch (e) {
      debugPrint(e.toString());
    }

    iscontentlistLoading = false;
    iscontentlistLoadMore = false;

    notifyListeners();
  }

  Future<void> refreshfetchcontentlist() async {
    contentlistPage = 1;
    contentlistHasMore = true;
    contentlist.clear();

    await fetchcontentlist();
  }

  Future<void> changeTrendingnewsCategory(String categoryValue) async {
    if (contentlistCategory == categoryValue) return;
    contentlistCategory = categoryValue;
    contentlistPage = 1;
    contentlistHasMore = true;
    contentlist.clear();
    notifyListeners();
    await fetchcontentlist();
  }

  //  ================================================================
  //  ==========  form categories ====================================
  //  ================================================================

  List<Articlecategories> listmainCategories = [];
  List<Articlecategories> listSubCategories = [];
  List<Articlecategories> listnewscategories = [];
  bool loadingpostCategories = false;
  bool loadingmainCategories = false;
  bool loadingsubCategories = false;
  bool loadingnewsCategories = false;

  Future<void> fetchmainCategories() async {
    if (loadingmainCategories) {
      return;
    }

    loadingmainCategories = true;
    notifyListeners();

    try {
      final response = await APIServices().getnewmaincategory();
      listmainCategories = response;
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      loadingmainCategories = false;
      notifyListeners();
    }
  }

  Future<void> fetchsubcategories(String subcategory) async {
    if (loadingsubCategories) {
      return;
    }

    loadingsubCategories = true;
    notifyListeners();
    try {
      final response = await APIServices().getnewsubcategory(subcategory);
      listSubCategories = response;
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      loadingsubCategories = false;
      notifyListeners();
    }
  }

  Future<void> fetchnewscategories(String subcategory) async {
    if (loadingnewsCategories) {
      return;
    }

    loadingnewsCategories = true;
    notifyListeners();
    try {
      print("newsloading");
      final response = await APIServices().getnewsubcategory(subcategory);
      listnewscategories = response;
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      loadingnewsCategories = false;
      notifyListeners();
    }
  }

  //  ================================================================
  //  ==========  form categories ====================================
  //  ================================================================

  List<PollModel> listchannelpolls = [];
  bool loadinglistchannelpolls = false;

  Future<void> fetchlistchannelpolls() async {
    if (loadinglistchannelpolls) {
      return;
    }

    loadinglistchannelpolls = true;
    notifyListeners();

    try {
      final response = await APIServices().getchannelpollslist();
      listchannelpolls = response.data!;
      print(listchannelpolls.length);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      loadinglistchannelpolls = false;
      notifyListeners();
    }
  }
}
