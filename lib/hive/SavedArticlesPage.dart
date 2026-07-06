import 'dart:io';
import 'package:hive/hive.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';

class SaveposterHiveService {
  static const String boxName = "Savedposter";

  static Future<Box> _box() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box(boxName);
    }
    return await Hive.openBox(boxName);
  }

  /// Check whether a poster is saved
  static Future<bool> isPosterSaved(String id) async {
    final box = await _box();
    return box.containsKey(id);
  }

  /// Remove a saved poster
  static Future<void> removeSavedPoster(String id) async {
    final box = await _box();

    if (box.containsKey(id)) {
      await box.delete(id);
    }
  }

  /// Save once. If already viewed, update viewedAt only.
  static Future<void> savesuffleposter(Sufflenews news, String type) async {
    final box = await _box();

    final id = news.id ?? "";
    if (id.isEmpty) return;

    final now = DateTime.now().toIso8601String();

    final data = {
      "id": id,
      "type": type,
      "title": news.title ?? "",
      "user_id": news.userId ?? "",
      "description": news.description ?? "",
      "channel_image": news.profile_image ?? "",
      "channel_id": news.channelId ?? "",
      "channel_name": news.channelName ?? "",
      "image": type == "update" ? news.image : news.webThumbnail,
      "categoryName": news.categoryName ?? "",
      "createdAt": news.createdAt ?? "",
      "viewedAt": now,
    };

    if (box.containsKey(id)) {
      final old = Map<String, dynamic>.from(box.get(id));
      old["viewedAt"] = now;
      await box.put(id, old);
    } else {
      await box.put(id, data);
    }
  }

  static Future<void> saverespostposter(ResPost news, String type) async {
    final box = await _box();

    final id = news.id ?? "";
    if (id.isEmpty) return;

    final now = DateTime.now().toIso8601String();

    final data = {
      "id": id,
      "type": type, // article / news / post
      "title": news.title ?? "",
      "user_id": news.userId ?? "",
      "description": news.description ?? "",
      "channel_image": news.profile_image ?? "",
      "channel_id": news.channel_id ?? "",
      "channel_name": news.channel_name ?? "",
      "image": news.webThumbnail,
      "categoryName": news.categoryName ?? "",
      "createdAt": news.createdAt ?? "",
      "viewedAt": now,
    };

    if (box.containsKey(id)) {
      final old = Map<String, dynamic>.from(box.get(id));
      old["viewedAt"] = now;
      await box.put(id, old);
    } else {
      await box.put(id, data);
    }

    print("saved Article");
  }

  /// Fetch last 30 days history
  static Future<List<Map<String, dynamic>>> getLast30dayssavedposter() async {
    final box = await _box();

    final cutoff = DateTime.now().subtract(const Duration(days: 30));

    final list = box.values.map((e) {
      return Map<String, dynamic>.from(e);
    }).where((item) {
      final viewedAt = DateTime.tryParse(item["viewedAt"] ?? "");
      return viewedAt != null && viewedAt.isAfter(cutoff);
    }).toList();

    list.sort((a, b) {
      final aDate = DateTime.tryParse(a["viewedAt"] ?? "") ?? DateTime(2000);
      final bDate = DateTime.tryParse(b["viewedAt"] ?? "") ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    return list;
  }

  static Future<Map<String, dynamic>> getSavedPosterSummary() async {
    final box = await _box();

    final posters =
        box.values.map((e) => Map<String, dynamic>.from(e)).toList();

    posters.sort((a, b) {
      final aDate = DateTime.tryParse(a["viewedAt"] ?? "") ?? DateTime(2000);
      final bDate = DateTime.tryParse(b["viewedAt"] ?? "") ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    return {
      "count": posters.length,
      "list": posters,
    };
  }

  static Future<int> getTotalSavedPosterCount() async {
    final box = await _box();
    return box.length;
  }

  static Future<List<Map<String, dynamic>>> getAllSavedPosters() async {
    final box = await _box();

    final posters =
        box.values.map((e) => Map<String, dynamic>.from(e)).toList();

    posters.sort((a, b) {
      final aDate = DateTime.tryParse(a["viewedAt"] ?? "") ?? DateTime(2000);
      final bDate = DateTime.tryParse(b["viewedAt"] ?? "") ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    return posters;
  }

  /// Clear only reading history
  static Future<void> clearsavedposter() async {
    final box = await _box();
    await box.clear();
  }

  /// Get Hive box storage size
  static Future<String> getPostersavedSize() async {
    final box = await _box();

    final path = box.path;
    if (path == null) return "0 KB";

    final file = File(path);
    if (!await file.exists()) return "0 KB";

    final bytes = await file.length();

    if (bytes < 1024) return "$bytes B";

    final kb = bytes / 1024;
    if (kb < 1024) return "${kb.toStringAsFixed(2)} KB";

    final mb = kb / 1024;
    return "${mb.toStringAsFixed(2)} MB";
  }
}
