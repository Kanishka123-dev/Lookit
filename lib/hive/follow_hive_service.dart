// services/follow_hive_service.dart

import 'package:get/utils.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/hive/follow_hive_model.dart';
import 'package:makkalcalendar/views/Followsection/follow_api_service.dart';

class FollowHiveService {
  static Box<FollowedChannel>? _box;

  /// Call once in main() after Hive.initFlutter()
  /// e.g.: await FollowHiveService.init();
  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(FollowedChannelAdapter());
    }
    _box = await Hive.openBox<FollowedChannel>(FollowBoxKeys.boxName);
  }

  static Box<FollowedChannel> get box {
    assert(
      _box != null,
    );
    return _box!;
  }

  // ─── Read ──────────────────────────────────────────────────────────────────

  /// Returns true if the user currently follows [channelId]
  static bool isFollowing(String channelId) {
    return box.containsKey(channelId);
  }

  /// All channel IDs the user follows
  static Set<String> getAllFollowedIds() {
    return box.keys.cast<String>().toSet();
  }

  /// All FollowedChannel objects
  static List<FollowedChannel> getAllFollowed() {
    return box.values.toList();
  }

  // ─── Write ─────────────────────────────────────────────────────────────────

  /// Add a channel to followed list
  static Future<void> follow(FollowedChannel channel) async {
    await box.put(channel.channelId, channel);
  }

  /// Remove a channel from followed list
  static Future<void> unfollow(String channelId) async {
    await box.delete(channelId);
  }

  /// Toggle follow state — returns new state (true = now following)
  static Future<bool> toggle({
    required String channelId,
    required String channelName,
    String? channelImageUrl,
  }) async {
    if (isFollowing(channelId)) {
      await unfollow(channelId);
      return false;
    } else {
      await follow(FollowedChannel(
        channelId: channelId,
        channelName: channelName,
        channelImageUrl: channelImageUrl,
        followedAt: DateTime.now().toString(),
      ));
      return true;
    }
  }

  // ─── Sync helpers ──────────────────────────────────────────────────────────

  /// Called at app open: merges API list into Hive.
  /// - New channel IDs from API → added to Hive
  /// - Existing channel IDs in Hive → kept as-is (no removal)
  /// This preserves any offline follow actions done before next sync.
  static Future<void> mergeFromApi(List<Followers> apiChannels) async {
    final existingIds = getAllFollowedIds();

    for (final ch in apiChannels) {
      final id = ch.channelId;
      if (!existingIds.contains(id)) {
        // New channel from API that isn't in Hive yet → add it
        await follow(FollowedChannel(
          channelId: ch.channelId!,
          channelName: ch.channelName!,
          channelImageUrl: ch.profileImage,
          followedAt: ch.followedAt!,
        ));
      }
      // If already exists in Hive → skip (Hive is source of truth)
    }
  }
}
