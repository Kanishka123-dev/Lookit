// services/follow_api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/utils/Support.dart';

class FollowApiService {
  static Future<List<Followers>> fetchFollowingList() async {
    try {
      final response = await http.get(
        Uri.parse('${APIConfig.appURL}user-follower'),
        headers: {
          'Authorization': APIConfig.authToken,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final List<Followers> list = (data['data'] as List<dynamic>)
            .map((e) => Followers.fromJson(e as Map<String, dynamic>))
            .toList();

        print(list);
        return list;
      } else {
        print('[FollowApi] fetchFollowingList error: ${response.statusCode}');
        return <Followers>[];
      }
    } catch (e) {
      print('[FollowApi] fetchFollowingList exception: $e');
      return <Followers>[];
    }
  }

  static Future<List<dynamic>> fetcharticlelikeList() async {
    try {
      final response = await http.get(
        Uri.parse('${APIConfig.appURL}user-liked-post'),
        headers: {
          'Authorization': APIConfig.authToken,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> ids = data['date'];
        return ids;
      } else {
        print('[FollowApi] fetchFollowingList error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('[FollowApi] fetchFollowingList exception: $e');
      return [];
    }
  }

  static Future<List<dynamic>> fetchpostlikeList() async {
    try {
      final response = await http.get(
        Uri.parse('${APIConfig.appURL}user-liked-updates'),
        headers: {
          'Authorization': APIConfig.authToken,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> ids = data['date'];
        return ids;
      } else {
        print('[FollowApi] fetchFollowingList error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('[FollowApi] fetchFollowingList exception: $e');
      return [];
    }
  }

  /// Tell the API the user followed a channel
  static Future<bool> followChannel({
    required String channelId,
  }) async {
    try {
      print(APIConfig.authToken);
      final response = await http.post(
        Uri.parse('${APIConfig.appURL}channel/follow'),
        headers: {
          'Authorization': APIConfig.authToken,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'channel_id': channelId}),
      );
      print(response.statusCode);
      print(response.body);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('[FollowApi] followChannel exception: $e');
      return false;
    }
  }

  /// Tell the API the user unfollowed a channel
  static Future<bool> unfollowChannel({
    required String channelId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${APIConfig.appURL}channel/unfollow'),
        headers: {
          'Authorization': APIConfig.authToken,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'channel_id': channelId}),
      );
      print(response.statusCode);
      print(response.body);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('[FollowApi] unfollowChannel exception: $e');
      return false;
    }
  }
}

class Followersmodel {
  bool? success;
  String? followingCount;
  List<Followers>? data;

  Followersmodel({
    this.success,
    this.followingCount,
    this.data,
  });

  factory Followersmodel.fromJson(Map<String, dynamic> json) => Followersmodel(
        success: json["success"],
        followingCount: json["following_count"],
        data: List<Followers>.from(
            json["data"].map((x) => Followers.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "following_count": followingCount,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Followers {
  String? channelId;
  String? channelName;
  String? name;
  String? profileImage;
  String? bio;
  String? category;
  String? followedAt;

  Followers({
    this.channelId,
    this.channelName,
    this.name,
    this.profileImage,
    this.bio,
    this.category,
    this.followedAt,
  });

  factory Followers.fromJson(Map<String, dynamic> json) => Followers(
        channelId: formatResponseData(json["channel_id"].toString()),
        channelName: formatResponseData(json["channel_name"].toString()),
        name: formatResponseData(json["name"].toString()),
        profileImage: formatResponseData(json["profile_image"].toString()),
        bio: formatResponseData(json["bio"].toString()),
        category: formatResponseData(json["category"].toString()),
        followedAt: formatResponseData(json["followed_at"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "channel_id": channelId,
        "channel_name": channelName,
        "name": name,
        "profile_image": profileImage,
        "bio": bio,
        "category": category,
        "followed_at": followedAt,
      };
}
