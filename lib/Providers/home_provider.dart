import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Pollvotehiveservice.dart';
import 'package:makkalcalendar/hive/Readinghistory.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/models/home/Feeditemmodal.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';
import 'package:makkalcalendar/services/Appnotifcationservice.dart';
import 'package:vibration/vibration.dart';
import '../api_services/APIServices.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';

class HomeProvider extends ChangeNotifier {
  HomePagearticle _data = HomePagearticle.empty();
  bool _loading = false;
  bool _loadedOnce = false;
  String _error = "";

  HomePagearticle get data => _data;
  bool get isLoading => _loading;
  String get error => _error;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  Future<void> loadNotifications() async {
    if (_loading) return; // prevent duplicate calls

    _loading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('https://tnreaders.in/mobile/listNotifications'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        if (body is Map<String, dynamic> && body['success'] == true) {
          await AppNotificationService.saveFromApi(body['data']);
        }
      }

      // ✅ Always update unread count from local storage
      _unreadCount = AppNotificationService.unreadCount();
    } catch (e) {
      debugPrint("Notification error: $e");
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> loadHome() async {
    // 🔒 GUARANTEE: only once
    if (_loadedOnce || _loading) return;

    _loading = true;
    notifyListeners();

    try {
      _data = await APIServices().getAccessmainhomeposts();
      _loadedOnce = true;
      _error = "";
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  // Optional pull-to-refresh
  Future<void> refresh() async {
    _loadedOnce = false;
    await loadHome();
  }

  /// =====================================================
  /// TRENDING POSTER  — unchanged, keep as-is
  /// =====================================================

  List<Sufflenews> trendingNewsList = [];

  bool isTrendingNewsLoading = false;
  bool isTrendingNewsLoadMore = false;

  int trendingNewsPage = 1;
  int trendingNewstrigger = 1;
  int trendingNewsLimit = 10;
  bool trendingNewsHasMore = true;
  String trendingNewsCategory = '224';

  List<Map<String, String>> trendingNewsCategories = [
    {'label': 'All', 'value': 'all'},
  ];

  Future<void> fetchTrendingNews() async {
    if (isTrendingNewsLoading ||
        isTrendingNewsLoadMore ||
        !trendingNewsHasMore) {
      return;
    }

    if (trendingNewsPage == 1) {
      isTrendingNewsLoading = true;
    } else {
      isTrendingNewsLoadMore = true;
    }

    notifyListeners();

    try {
      final response = await APIServices().getAccessmainhomenews(
          trendingNewsCategory,
          trendingNewsLimit.toString(),
          trendingNewsPage.toString());

      List<Sufflenews> newData = response.data!;
      print(newData.length);

      if (newData.isEmpty) {
        trendingNewsHasMore = false;
      } else {
        trendingNewsList.addAll(newData);
        trendingNewsPage++;
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    isTrendingNewsLoading = false;
    isTrendingNewsLoadMore = false;

    notifyListeners();
  }

  Future<void> refreshTrendingNews() async {
    trendingNewsPage = 1;
    // trendingNewstrigger++;
    trendingNewsHasMore = true;
    trendingNewsList.clear();
    notifyListeners();
    print(trendingNewstrigger);
    await fetchTrendingNews();
  }

  Future<void> changeTrendingnewsCategory(String categoryValue) async {
    if (trendingNewsCategory == categoryValue) return;
    trendingNewsCategory = categoryValue;
    trendingNewstrigger = 1;
    trendingNewsPage = 1;
    trendingNewsHasMore = true;
    trendingNewsList.clear();
    notifyListeners();
    await fetchTrendingNews();
  }

  // void updateLikeDislikeCount(
  //     String articleId, String likeCount, String dislikeCount) {
  //   print(articleId);
  //   final index = trendingNewsList.indexWhere((a) => a.id == articleId);
  //   print(trendingNewsList[index].title);

  //   if (index != -1) {
  //     trendingNewsList[index] = trendingNewsList[index].copyWith(
  //       likesCount: likeCount,
  //       dislikeCount: dislikeCount,
  //     );
  //     print(trendingNewsList[index].title);

  //     notifyListeners();
  //   }
  // }

  // void updateLikepostlikeCount(
  //     String articleId, String likeCount, String dislikeCount) {
  //   print(articleId);
  //   print("postupdated");
  //   final index = posterList.indexWhere((a) => a.id == articleId);
  //   print(posterList[index].title);

  //   if (index != -1) {
  //     posterList[index] = posterList[index].copyWith(
  //       likesCount: likeCount,
  //       dislikeCount: dislikeCount,
  //     );
  //     print(posterList[index].title);

  //     notifyListeners();
  //   }
  // }

  void updateLikeDislikeCount(
    String articleId,
    String likeCount,
    String dislikeCount,
  ) {
    print(articleId);
    if (articlebyid?.id == articleId) {
      print("Updating articlebyid");
      articlebyid = articlebyid!.copyWith(
        likesCount: likeCount,
        dislikeCount: dislikeCount,
      );
    }
    final index = trendingNewsList.indexWhere((a) => a.id == articleId);

    if (index != -1) {
      print(trendingNewsList[index].title);

      trendingNewsList[index] = trendingNewsList[index].copyWith(
        likesCount: likeCount,
        dislikeCount: dislikeCount,
      );

      print("Updated: ${trendingNewsList[index].title}");
    }

    notifyListeners();
  }

  // void updateLikepostlikeCount(
  //     String articleId, String likeCount, String dislikeCount) {
  //   print(articleId);
  //   print("postupdated");
  //   print(articleId);
  //   if (Updatesbyid!.id == articleId) {
  //     print("Updating postbyid");
  //     Updatesbyid = Updatesbyid!.copyWith(
  //       likesCount: likeCount,
  //       dislikeCount: dislikeCount,
  //     );
  //   }

  //   final index = posterList.indexWhere((a) => a.id == articleId);
  //   print(posterList[index].title);
  //   print("postupdated");
  //   if (index != -1) {
  //     posterList[index] = posterList[index].copyWith(
  //       likesCount: likeCount,
  //       dislikeCount: dislikeCount,
  //     );
  //     print(posterList[index].title);

  //     notifyListeners();
  //   }
  // }

  void updateLikepostlikeCount(
    String articleId,
    String likeCount,
    String dislikeCount,
  ) {
    bool updated = false;

    // Update detail page model
    if (Updatesbyid?.id == articleId) {
      Updatesbyid = Updatesbyid!.copyWith(
        likesCount: likeCount,
        dislikeCount: dislikeCount,
      );
      updated = true;
    }

    final index = posterList.indexWhere((a) => a.id == articleId);

    if (index != -1) {
      posterList[index] = posterList[index].copyWith(
        likesCount: likeCount,
        dislikeCount: dislikeCount,
      );
      updated = true;
    }

    if (updated) {
      notifyListeners();
    }
  }

  void updateCommentCount(String articleId, String commentCount) {
    bool updated = false;
    print(commentCount);
    print(articleId);

    if (articlebyid != null && articlebyid!.id == articleId) {
      print("Articlecommentcount");
      articlebyid = articlebyid!.copyWith(commentCount: commentCount);
      updated = true;
    }

    if (Updatesbyid != null && Updatesbyid!.id == articleId) {
      print("updatecommentcount");
      Updatesbyid = Updatesbyid!.copyWith(commentCount: commentCount);
      updated = true;
    }

    print(articleId);
    final index = trendingNewsList.indexWhere((a) => a.id == articleId);
    if (index != -1) {
      trendingNewsList[index] = trendingNewsList[index].copyWith(
        commentCount: commentCount,
      );
      updated = true;
    }

    final updateindex = posterList.indexWhere((a) => a.id == articleId);

    if (updateindex != -1) {
      posterList[updateindex] = posterList[updateindex].copyWith(
        commentCount: commentCount,
      );
      updated = true;
    }

    if (updated) {
      notifyListeners();
    }
  }

  /// =====================================================
  /// TRENDING ARTICLE  — UPDATED with category support
  /// =====================================================

  List<Sufflenews> trendingArticleList = [];

  bool isTrendingArticleLoading = false;
  bool isTrendingArticleLoadMore = false;

  int trendingArticlePage = 1;
  int trendingArticleLimit = 10;

  bool trendingArticleHasMore = true;

  String trendingArticleCategory = 'all';

  List<Map<String, String>> trendingArticleCategories = [
    {'label': 'All', 'value': 'all'},
  ];

  Future<void> fetchTrendingArticle() async {
    if (isTrendingArticleLoading ||
        isTrendingArticleLoadMore ||
        !trendingArticleHasMore) {
      return;
    }

    if (trendingArticlePage == 1) {
      isTrendingArticleLoading = true;
    } else {
      isTrendingArticleLoadMore = true;
    }

    notifyListeners();

    try {
      final response = await APIServices().getAccessmainhomearticle(
        trendingArticleCategory, // ← was hardcoded "all", now dynamic
        trendingArticleLimit.toString(),
        trendingArticlePage.toString(),
      );

      List<Sufflenews> newData = response.posts!;
      print(newData.length);

      if (newData.isEmpty) {
        trendingArticleHasMore = false;
      } else {
        trendingArticleList.addAll(newData);
        trendingArticlePage++;
        print(trendingArticlePage);
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    isTrendingArticleLoading = false;
    isTrendingArticleLoadMore = false;

    notifyListeners();
  }

  Future<void> refreshTrendingArticle() async {
    trendingArticlePage = 1;
    trendingArticleHasMore = true;
    trendingArticleList.clear();
    notifyListeners();
    await fetchTrendingArticle();
  }

  void updateArticleDislikeCount(
    String articleId,
    String likeCount,
    String dislikeCount,
  ) {
    if (articlebyid != null && articlebyid!.id == articleId) {
      print("feedlikecount");
      articlebyid = articlebyid!.copyWith(likesCount: likeCount);
    }

    void updateList(List<Sufflenews> list) {
      final index = list.indexWhere((a) => a.id == articleId);

      if (index != -1) {
        list[index] = list[index].copyWith(
          likesCount: likeCount,
          dislikeCount: dislikeCount,
        );
      }
    }

    updateList(trendingArticleList);
    updateList(EntertainmentArticleList);
    updateList(SpotlightArticleList);
    updateList(BreakingnewsList);
    updateList(posterList);

    notifyListeners();
  }

  void updateArticlecommentCount(
    String articleId,
    String commentcount,
  ) {
    void updateList(List<Sufflenews> list) {
      final index = list.indexWhere((a) => a.id == articleId);

      if (index != -1) {
        list[index] = list[index].copyWith(
          commentCount: commentcount,
        );
      }
    }

    if (articlebyid != null && articlebyid!.id == articleId) {
      print("feedlikecount");
      articlebyid = articlebyid!.copyWith(commentCount: commentcount);
    }

    updateList(trendingArticleList);
    updateList(EntertainmentArticleList);
    updateList(SpotlightArticleList);
    updateList(BreakingnewsList);
    updateList(posterList);

    notifyListeners();
  }

// ── NEW: call this when user taps a category chip ────
  Future<void> changeTrendingArticleCategory(String categoryValue) async {
    if (trendingArticleCategory == categoryValue) return; // no-op if same
    trendingArticleCategory = categoryValue;
    trendingArticlePage = 1;
    trendingArticleHasMore = true;
    trendingArticleList.clear();
    notifyListeners();
    await fetchTrendingArticle();
  }

  /// =====================================================
  /// TRENDING POSTER  — unchanged, keep as-is
  /// =====================================================

  List<Sufflenews> posterList = [];

  bool isPosterLoading = false;
  bool isPosterLoadMore = false;

  int posterPage = 1;
  int posterLimit = 10;

  bool posterHasMore = true;

  Future<void> fetchPoster() async {
    if (isPosterLoading || isPosterLoadMore || !posterHasMore) {
      return;
    }

    if (posterPage == 1) {
      isPosterLoading = true;
    } else {
      isPosterLoadMore = true;
    }

    notifyListeners();

    try {
      final response = await APIServices().getAccessmainhomeupdates(
        posterLimit.toString(),
        posterPage.toString(),
      );

      List<Sufflenews> newData = response.data!;
      print(newData.length);

      if (newData.isEmpty) {
        posterHasMore = false;
      } else {
        posterList.addAll(newData);
        posterPage++;
        print(posterPage);
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    isPosterLoading = false;
    isPosterLoadMore = false;

    notifyListeners();
  }

  void update2CommentCount(String articleId, String commentCount) {
    bool updated = false;

    print(articleId);
    final index = trendingNewsList.indexWhere((a) => a.id == articleId);
    if (index != -1) {
      trendingNewsList[index] = trendingNewsList[index].copyWith(
        commentCount: commentCount,
      );
      notifyListeners();
    }
  }

  Future<void> refreshPoster() async {
    posterPage = 1;
    posterHasMore = true;
    posterList.clear();
    notifyListeners();
    await fetchPoster();
  }

  /// =====================================================
  /// TOP ENTERTAINMENT
  /// =====================================================

  List<Sufflenews> EntertainmentArticleList = [];

  bool isEntertainmentArticleLoading = false;

  int EntertainmentArticleLimit = 6;

  int EntertainmentArticlepage = 1;

  Future<void> fetchEntertainmentArticle() async {
    if (isEntertainmentArticleLoading) return;

    isEntertainmentArticleLoading = true;
    notifyListeners();

    try {
      final response = await APIServices().getAccessEntertainmentartilce(
          EntertainmentArticleLimit.toString(),
          EntertainmentArticlepage.toString());

      EntertainmentArticleList = response.posts ?? [];
      print("entertaiment length ${EntertainmentArticleList.length}");
    } catch (e) {
      debugPrint(e.toString());
    }

    isEntertainmentArticleLoading = false;
    notifyListeners();
  }

  Future<void> refreshEntertainmentArticle() async {
    await fetchEntertainmentArticle();
  }

  /// =====================================================
  /// TOP Spotlight
  /// =====================================================

  List<Sufflenews> SpotlightArticleList = [];

  bool isSpotlightArticleLoading = false;

  int SpotlightArticleLimit = 6;

  int SpotlightPerpage = 1;

  Future<void> fetchSpotlightArticle() async {
    if (isSpotlightArticleLoading) return;

    isSpotlightArticleLoading = true;
    notifyListeners();

    try {
      final response = await APIServices().getAccessSpotlightartilce(
          SpotlightArticleLimit.toString(), SpotlightPerpage.toString());

      SpotlightArticleList = response.posts ?? [];
    } catch (e) {
      debugPrint(e.toString());
    }

    isEntertainmentArticleLoading = false;
    notifyListeners();
  }

  Future<void> refreshSpotlightArticle() async {
    await fetchSpotlightArticle();
  }

  /// =====================================================
  /// TRENDING   — unchanged, keep as-is
  /// =====================================================

  List<Sufflenews> BreakingnewsList = [];

  bool BreakingnewsLoading = false;

  int BreakingnewsLimit = 6;
  int Breakingnewspage = 1;

  Future<void> fetchBreakingnews() async {
    if (BreakingnewsLoading) return;

    BreakingnewsLoading = true;
    notifyListeners();

    try {
      final response = await APIServices().getAccessBreakingNews(
          BreakingnewsLimit.toString(), Breakingnewspage.toString());

      BreakingnewsList = response.data ?? [];

      print("breaking news${BreakingnewsList.length}");
    } catch (e) {
      debugPrint(e.toString());
    }

    BreakingnewsLoading = false;
    notifyListeners();
  }

  Future<void> refreshBreakingnews() async {
    await fetchBreakingnews();
  }

  /// =====================================================
  /// Related posts
  /// =====================================================

  List<Sufflenews> relatedarticles = [];

  bool isrelatedarticlesLoading = false;

  String relatedarticleid = "";

  int relatedarticlespage = 1;

  Future<void> fetchrelatedarticles() async {
    if (isrelatedarticlesLoading) return;

    isrelatedarticlesLoading = true;
    relatedarticles.clear();
    notifyListeners();

    try {
      final response =
          await APIServices().getAccessrelatedarticles(relatedarticleid);

      relatedarticles = response ?? [];
      print("relatedarticles length ${relatedarticles.length}");
    } catch (e) {
      debugPrint(e.toString());
    }

    isrelatedarticlesLoading = false;
    notifyListeners();
  }

  Future<void> updatearticleid(String articleid) async {
    print("knfjf");
    print(articleid);
    print(relatedarticleid);
    if (relatedarticleid == articleid) return;
    print("knfjf");
    relatedarticleid = articleid;
    print(relatedarticleid);
    await fetcharticlebyid(articleid);

    //  Future.delayed(const Duration(seconds: 2), () {

    // });

    notifyListeners();
    await fetchrelatedarticles();
  }

  void replaceTrendingItemByIndex(int index, Sufflenews item) {
    if (index < 0 || index >= trendingNewsList.length) return;

    trendingNewsList[index] = item;
    notifyListeners();
  }

  // /// =====================================================
  // /// POLL QUESTIONS   — unchanged, keep as-is
  // /// =====================================================

  // List<Pollquestions> pollList = [];

  // bool PollquestionLoading = false;

  // int PollquestionLimit = 2;
  // int Pollquestionpage = 1;

  // Future<void> fetchPollquestion() async {
  //   print("poll question");
  //   if (PollquestionLoading) return;

  //   print("poll question");
  //   PollquestionLoading = true;
  //   notifyListeners();

  //   try {
  //     final response = await APIServices().getAccesspollquestion(
  //         PollquestionLimit.toString(), Pollquestionpage.toString());

  //     pollList = response.data ?? [];

  //     print("POLL QUESTIONS${pollList.length}");
  //   } catch (e) {
  //     debugPrint(e.toString());
  //   }

  //   PollquestionLoading = false;
  //   notifyListeners();
  // }

  // Future<void> refreshgetpollquestion() async {
  //   await fetchPollquestion();
  // }

  List<PollModel> pollList = [];

  bool pollQuestionsLoading = false;

  int pollQuestionLimit = 2;
  int pollQuestionPage = 1;

  Future<void> fetchPollquestion() async {
    if (pollQuestionsLoading) return;

    pollQuestionsLoading = true;
    notifyListeners();

    try {
      debugPrint("poll question API calling...");

      final response = await APIServices().getAccesspollquestion(
        pollQuestionLimit.toString(),
        pollQuestionPage.toString(),
      );

      pollList = response;

      debugPrint("POLL QUESTIONS LENGTH: ${pollList.length}");
    } catch (e) {
      debugPrint("Poll Question Error: $e");
    } finally {
      pollQuestionsLoading = false;
      notifyListeners();
    }
  }

  bool pollvotionguoption = false;

  Future<void> votePoll({
    required String pollId,
    required String optionKey,
    required String typeof,
  }) async {
    final response = await APIServices()
        .castVote({"id": pollId, "option": optionKey, "type": typeof});

    print(response!.totalCount);
    print(response.optionCount);

    if (response != null && response.success) {
      updatePollCount(
        pollId: pollId,
        optionKey: optionKey,
        totalCount: response.totalCount.toString(),
        optionCount: response.optionCount.toString(),
      );

      if (typeof == "increment") {
        await PollVoteHiveService.saveVote(
          pollId: pollId,
          optionKey: optionKey,
        );
      } else {
        await PollVoteHiveService.removeVote(pollId);
      }
    }
  }

  Future<void> votechange({
    required String pollId,
    required String oldKey,
    required String newKey,
  }) async {
    print("votechange");
    print(pollId);
    print(oldKey);
    print(newKey);

    final response = await APIServices().castchangeVote(
        {"id": pollId, "old_option": oldKey, "new_option": newKey});

    print(response!.totalCount);
    print(response.oldoptionCount);
    print(response.newoptionCount);

    if (response != null && response.success) {
      changePollCount(
        pollId: pollId,
        oldoptionKey: oldKey,
        newoptionKey: newKey,
        totalCount: response.totalCount.toString(),
        oldoptionCount: response.oldoptionCount.toString(),
        newoptionCount: response.newoptionCount.toString(),
      );

      await PollVoteHiveService.saveVote(
        pollId: pollId,
        optionKey: newKey,
      );
      notifyListeners();
    }
  }

  // void updatePollCount({
  //   required String pollId,
  //   required String optionKey,
  //   required String totalCount,
  //   required String optionCount,
  // }) {
  //   final pollIndex = pollList.indexWhere((poll) => poll.id == pollId);

  //   if (pollIndex == -1) return;

  //   final poll = pollList[pollIndex];
  //   final options = List<PollOption>.from(poll.options ?? []);

  //   final optionIndex = options.indexWhere((option) => option.key == optionKey);

  //   if (optionIndex == -1) return;

  //   options[optionIndex] = options[optionIndex].copyWith(
  //     count: optionCount,
  //   );

  //   pollList[pollIndex] = poll.copyWith(
  //     totalCount: totalCount,
  //     options: options,
  //   );

  //   notifyListeners();
  // }

  // void changePollCount({
  //   required String pollId,
  //   required String oldoptionKey,
  //   required String newoptionKey,
  //   required String totalCount,
  //   required String oldoptionCount,
  //   required String newoptionCount,
  // }) {
  //   final pollIndex = pollList.indexWhere((poll) => poll.id == pollId);

  //   if (pollIndex == -1) return;

  //   final poll = pollList[pollIndex];
  //   final options = List<PollOption>.from(poll.options ?? []);
  //   final oldoptionIndex =
  //       options.indexWhere((option) => option.key == oldoptionKey);
  //   final newoptionindex =
  //       options.indexWhere((option) => option.key == newoptionKey);

  //   if (oldoptionIndex != -1) {
  //     options[oldoptionIndex] = options[oldoptionIndex].copyWith(
  //       count: oldoptionCount,
  //     );
  //   }

  //   if (newoptionindex != -1) {
  //     options[newoptionindex] = options[newoptionindex].copyWith(
  //       count: newoptionCount,
  //     );
  //   }

  //   pollList[pollIndex] = poll.copyWith(
  //     totalCount: totalCount,
  //     options: options,
  //   );

  //   notifyListeners();
  // }

  PollModel _changeOnePollCount({
    required PollModel poll,
    required String oldoptionKey,
    required String newoptionKey,
    required String totalCount,
    required String oldoptionCount,
    required String newoptionCount,
  }) {
    final options = List<PollOption>.from(poll.options ?? []);

    final oldIndex = options.indexWhere((option) => option.key == oldoptionKey);
    final newIndex = options.indexWhere((option) => option.key == newoptionKey);

    if (oldIndex != -1) {
      options[oldIndex] = options[oldIndex].copyWith(
        count: oldoptionCount,
      );
    }

    if (newIndex != -1) {
      options[newIndex] = options[newIndex].copyWith(
        count: newoptionCount,
      );
    }

    return poll.copyWith(
      totalCount: totalCount,
      options: options,
    );
  }

  void changePollCount({
    required String pollId,
    required String oldoptionKey,
    required String newoptionKey,
    required String totalCount,
    required String oldoptionCount,
    required String newoptionCount,
  }) {
    final pollIndex = pollList.indexWhere((poll) => poll.id == pollId);

    if (pollIndex != -1) {
      pollList[pollIndex] = _changeOnePollCount(
        poll: pollList[pollIndex],
        oldoptionKey: oldoptionKey,
        newoptionKey: newoptionKey,
        totalCount: totalCount,
        oldoptionCount: oldoptionCount,
        newoptionCount: newoptionCount,
      );
    }

    if (pollbyid?.id == pollId) {
      pollbyid = _changeOnePollCount(
        poll: pollbyid!,
        oldoptionKey: oldoptionKey,
        newoptionKey: newoptionKey,
        totalCount: totalCount,
        oldoptionCount: oldoptionCount,
        newoptionCount: newoptionCount,
      );
    }

    if (pollbyslug?.id == pollId) {
      pollbyslug = _changeOnePollCount(
        poll: pollbyslug!,
        oldoptionKey: oldoptionKey,
        newoptionKey: newoptionKey,
        totalCount: totalCount,
        oldoptionCount: oldoptionCount,
        newoptionCount: newoptionCount,
      );
    }

    notifyListeners();
  }

  PollModel _updateOnePollCount({
    required PollModel poll,
    required String optionKey,
    required String totalCount,
    required String optionCount,
  }) {
    final options = List<PollOption>.from(poll.options ?? []);

    final optionIndex = options.indexWhere((option) => option.key == optionKey);

    if (optionIndex == -1) return poll;

    options[optionIndex] = options[optionIndex].copyWith(
      count: optionCount,
    );

    return poll.copyWith(
      totalCount: totalCount,
      options: options,
    );
  }

  void updatePollCount({
    required String pollId,
    required String optionKey,
    required String totalCount,
    required String optionCount,
  }) {
    final pollIndex = pollList.indexWhere((poll) => poll.id == pollId);

    if (pollIndex != -1) {
      pollList[pollIndex] = _updateOnePollCount(
        poll: pollList[pollIndex],
        optionKey: optionKey,
        totalCount: totalCount,
        optionCount: optionCount,
      );
    }

    if (pollbyid?.id == pollId) {
      pollbyid = _updateOnePollCount(
        poll: pollbyid!,
        optionKey: optionKey,
        totalCount: totalCount,
        optionCount: optionCount,
      );
    }

    if (pollbyslug?.id == pollId) {
      pollbyslug = _updateOnePollCount(
        poll: pollbyslug!,
        optionKey: optionKey,
        totalCount: totalCount,
        optionCount: optionCount,
      );
    }

    notifyListeners();
  }

  Future<void> refreshgetpollquestion() async {
    await fetchPollquestion();
  }

  // ================================================
  // =============  DeepLink Poll ===================
  // ================================================

  PollModel? pollbyslug;

  bool pollbyslugLoading = false;

  Future<void> fetchpollbyslug(String Slug) async {
    if (pollbyslugLoading) return;

    pollbyslugLoading = true;
    notifyListeners();

    try {
      debugPrint("poll question API calling...");

      final response = await APIServices().getAccesspollbyslug(Slug);

      pollbyslug = response;

      debugPrint("POLL QUESTIONS LENGTH: ${pollbyslug!.question}");
    } catch (e) {
      debugPrint("Poll Question Error: $e");
    } finally {
      pollbyslugLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  DeepLink article ===================
  // ================================================

  Sufflenews? articlebyslug;

  bool articlebyslugLoading = false;

  Future<void> fetcharticlebyslug(String slug) async {
    if (articlebyslugLoading) return;

    articlebyslugLoading = true;
    notifyListeners();

    try {
      debugPrint("Article by slug API calling...");

      final response = await APIServices().getAccessarticlebyslug(slug);

      articlebyslug = response;

      // if (articlebyslug != null) {
      //   trendingNewsList.removeWhere(
      //     (item) => item.id == articlebyslug!.id,
      //   );

      //   trendingNewsList.insert(0, articlebyslug!);
      // }

      debugPrint("ARTICLE TITLE: ${articlebyslug?.title}");
    } catch (e) {
      debugPrint("Article by slug Error: $e");
    } finally {
      articlebyslugLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  DeepLink Updates ===================
  // ================================================

  Sufflenews? Updatesbyslug;

  bool UpdatesbyslugLoading = false;

  Future<void> fetchupdatesbyslug(String slug) async {
    if (UpdatesbyslugLoading) return;

    UpdatesbyslugLoading = true;
    notifyListeners();

    try {
      debugPrint("Update by slug API calling...");

      final response = await APIServices().getAccesspostbyslug(slug);

      Updatesbyslug = response;

      if (Updatesbyslug != null) {
        trendingNewsList.removeWhere(
          (item) => item.id == Updatesbyslug!.id,
        );

        trendingNewsList.insert(0, Updatesbyslug!);
      }

      debugPrint("Update TITLE: ${Updatesbyslug?.title}");
    } catch (e) {
      debugPrint("Update by slug Error: $e");
    } finally {
      UpdatesbyslugLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  Notification Poll ===================
  // ================================================

  PollModel? pollbyid;

  bool pollbyidLoading = false;

  Future<void> fetchpollbyid(String pollid) async {
    if (pollbyidLoading) return;

    pollbyidLoading = true;
    notifyListeners();

    try {
      debugPrint("poll question by id  API calling...");

      final response = await APIServices().getAccesspollbyid(pollid);

      pollbyslug = response;

      debugPrint("poll question by id: ${pollbyslug!.question}");
    } catch (e) {
      debugPrint("Poll Question BY Id: $e");
    } finally {
      pollbyidLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  Notification article ===================
  // ================================================

  Sufflenews? articlebyid;

  bool articlebyidLoading = false;

  Future<void> fetcharticlebyid(String getarticleid) async {
    if (articlebyidLoading) return;
    print("knfjf");
    articlebyidLoading = true;
    notifyListeners();

    try {
      debugPrint("Article by id API calling...");

      final response = await APIServices().getAccessarticlebyid(getarticleid);

      articlebyid = response;

      if (articlebyid != null) {
        trendingArticleList.removeWhere(
          (item) => item.id == articlebyid!.id,
        );

        trendingArticleList.insert(0, articlebyid!);
      }

      ReadingHistoryHiveService.saveHistory(articlebyid!, "article");
      APIServices().updateviewsarticeviews(articlebyid!.id!);

      debugPrint("ARTICLE TITLE: ${articlebyid?.title}");
    } catch (e) {
      debugPrint("Article by slug Error: $e");
    } finally {
      articlebyidLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  Notification Updates ===================
  // ================================================

  Sufflenews? Updatesbyid;

  bool UpdatesbyidLoading = false;

  Future<void> fetchupdatesbyid(String updateid) async {
    if (UpdatesbyidLoading) return;

    UpdatesbyidLoading = true;
    notifyListeners();

    try {
      debugPrint("Update by id API calling...");

      final response = await APIServices().getAccesspostbyid(updateid);

      Updatesbyid = response;

      if (Updatesbyid != null) {
        trendingNewsList.removeWhere(
          (item) => item.id == Updatesbyid!.id,
        );

        trendingNewsList.insert(0, Updatesbyid!);
      }

      debugPrint("Update TITLE: ${Updatesbyid?.title}");
    } catch (e) {
      debugPrint("Update by slug Error: $e");
    } finally {
      UpdatesbyidLoading = false;
      notifyListeners();
    }
  }

  // ================================================
  // =============  Notification News ===============
  // ================================================

  Sufflenews? Newsbyid;

  bool newsbyidLoading = false;

  Future<void> fetchnewsbyid(String newsid) async {
    if (newsbyidLoading) return;

    newsbyidLoading = true;
    notifyListeners();

    try {
      debugPrint("Update by slug API calling...");

      final response = await APIServices().getAccessarticlebyid(newsid);

      Newsbyid = response;

      if (Newsbyid != null) {
        trendingNewsList.removeWhere(
          (item) => item.id == Newsbyid!.id,
        );

        trendingNewsList.insert(0, Newsbyid!);
      }

      debugPrint("Update TITLE: ${Newsbyid?.title}");
    } catch (e) {
      debugPrint("Update by slug Error: $e");
    } finally {
      newsbyidLoading = false;
      notifyListeners();
    }
  }
}
