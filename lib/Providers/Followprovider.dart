import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/hive/Hiveboxes.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/hive/follow_hive_service.dart';
import 'package:makkalcalendar/views/Followsection/follow_api_service.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';

class FollowStore extends ChangeNotifier {
  Set<String> _followedIds = {};
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;
  Future<void> initFollowingFromApi() async {
    _isSyncing = true;
    notifyListeners();
    try {
      _followedIds = FollowHiveService.getAllFollowedIds();
      List<Followers> apiChannels = await FollowApiService.fetchFollowingList();
      await FollowHiveService.mergeFromApi(apiChannels);

      _followedIds = FollowHiveService.getAllFollowedIds();
      print(_followedIds);
      print("Succcessfully stored");
    } catch (e) {
      _followedIds = FollowHiveService.getAllFollowedIds();
      print('[FollowStore] initFollowingFromApi error: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  bool isFollowing(String channelId) {
    return _followedIds.contains(channelId);
  }

  Future<void> toggleFollow({
    required String channelId,
    required String channelName,
    String? channelImageUrl,
    required String authToken,
  }) async {
    final wasFollowing = _followedIds.contains(channelId);

    print("was following $wasFollowing");

    if (wasFollowing) {
      print("unfollowchannel");
      _followedIds.remove(channelId);
    } else {
      print("followchannel");
      _followedIds.add(channelId);
    }
    notifyListeners();

    final newState = await FollowHiveService.toggle(
      channelId: channelId,
      channelName: channelName,
      channelImageUrl: channelImageUrl,
    );

    print(newState);

    if (newState) {
      print("followapi");
      FollowApiService.followChannel(
        channelId: channelId,
      ).then((success) {
        if (!success) {
          print(
              '[FollowStore] API follow failed for $channelId — Hive is still updated');
        }
      });
    } else {
      print("unfollowapi");
      FollowApiService.unfollowChannel(
        channelId: channelId,
      ).then((success) {
        if (!success) {
          print(
              '[FollowStore] API unfollow failed for $channelId — Hive is still updated');
        }
      });
    }
  }

  /// Full list of followed channels (from Hive)
  List<FollowedChannel> get followedChannels =>
      FollowHiveService.getAllFollowed();

  int get followingCount => _followedIds.length;

  // ==========================================
  // Like iniated from server
  // ==========================================

  bool _likeisSyncing = false;
  bool get likeisSyncing => _likeisSyncing;
  Future<void> initarticleLikeFromApi() async {
    _likeisSyncing = true;
    notifyListeners();

    final box = Hive.box('articlereaction');

    try {
      final List<dynamic> apiLikes =
          await FollowApiService.fetcharticlelikeList();

      for (final postId in apiLikes) {
        final key = postId.toString();

        if (!box.containsKey(key)) {
          await box.put(key, "like");
          print("Successfully like stored $key");
        } else {
          print("Already stored $key");
        }
      }
    } catch (e) {
      print('[LikeStore] initarticleLikeFromApi error: $e');
    } finally {
      _likeisSyncing = false;
      notifyListeners();
    }
  }

  Future<void> initpostLikeFromApi() async {
    _likeisSyncing = true;
    notifyListeners();

    final box = Hive.box('updatereaction');

    try {
      final List<dynamic> apiLikes = await FollowApiService.fetchpostlikeList();

      for (final postId in apiLikes) {
        final key = postId.toString();

        if (!box.containsKey(key)) {
          await box.put(key, "like");
          print("Successfully post like stored $key");
        }
      }
    } catch (e) {
      print('[LikeStore] initpostLikeFromApi error: $e');
    } finally {
      _likeisSyncing = false;
      notifyListeners();
    }
  }



 

 
}
