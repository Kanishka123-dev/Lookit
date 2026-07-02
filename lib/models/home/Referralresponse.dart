import 'package:makkalcalendar/core/utils/Support.dart';

class ReferralResponse {
  final String? code;
  final List<ReferralUser>? data;
  final String? totalcounts;
  final String? user;
  final String? todaycounts;
  final List<ReferralUser>? todayreferrals;

  ReferralResponse({
    this.code,
    this.data,
    this.totalcounts,
    this.user,
    this.todaycounts,
    this.todayreferrals,
  });

  factory ReferralResponse.fromJson(Map<String, dynamic> json) {
    return ReferralResponse(
      code: formatResponseData(json['code'].toString()),
      data: (json['data'] as List? ?? [])
          .map((e) => ReferralUser.fromJson(e))
          .toList(),
      totalcounts: formatResponseData(json['totalcounts'].toString()),
      user: formatResponseData(json['user'].toString()),
      todaycounts: formatResponseData(json['todaycounts'].toString()),
      todayreferrals: (json['todayreferrals'] as List? ?? [])
          .map((e) => ReferralUser.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'data': data!.map((e) => e.toJson()).toList(),
      'totalcounts': totalcounts,
      'user': user,
      'todaycounts': todaycounts,
      'todayreferrals': todayreferrals!.map((e) => e.toJson()).toList(),
    };
  }
}

class ReferralUser {
  String? id;
  String? name;
  String? createdAt;
  String? fullImgPath;

  ReferralUser({
    this.id,
    this.name,
    this.createdAt,
    this.fullImgPath,
  });

  factory ReferralUser.fromJson(Map<String, dynamic> json) {
    return ReferralUser(
      id: formatResponseData(json['id'].toString()),
      name: formatResponseData(json['name']),
      createdAt: formatResponseData(json['created_at'].toString()),
      fullImgPath: formatResponseData(json['FullImgPath'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt,
      'FullImgPath': fullImgPath,
    };
  }
}
