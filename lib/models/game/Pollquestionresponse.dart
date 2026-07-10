import 'package:makkalcalendar/core/utils/Support.dart';

// class PollOption {
//   String? key;
//   String? value;
//   String? count;

//   PollOption({
//     this.key,
//     this.value,
//     this.count,
//   });

//   PollOption copyWith({
//     String? key,
//     String? value,
//     String? count,
//   }) {
//     return PollOption(
//       key: key ?? this.key,
//       value: value ?? this.value,
//       count: count ?? this.count,
//     );
//   }

//   factory PollOption.fromJson(Map<String, dynamic> j) => PollOption(
//         key: formatResponseData(j['key'].toString()),
//         value: formatResponseData(j['value'].toString()),
//         count: formatResponseData(j['count'].toString()),
//       );

//   Map<String, dynamic> toJson() => {
//         'key': key,
//         'value': value,
//         'count': count,
//       };

//   double percentOf(int total) {
//     final c = double.tryParse(count ?? '') ?? 0;
//     if (total <= 0 || c <= 0) return 0;

//     final pct = (c / total) * 100;
//     if (pct.isNaN || pct.isInfinite) return 0;

//     return pct.clamp(0, 100).toDouble();
//   }
// }

import 'package:makkalcalendar/core/utils/Support.dart';

class PollOption {
  String? key;
  String? value;
  String? count;

  PollOption({
    this.key,
    this.value,
    this.count,
  });

  PollOption copyWith({
    String? key,
    String? value,
    String? count,
  }) {
    return PollOption(
      key: key ?? this.key,
      value: value ?? this.value,
      count: count ?? this.count,
    );
  }

  factory PollOption.fromJson(Map<String, dynamic> j) => PollOption(
        key: formatResponseData(j['key'].toString()),
        value: formatResponseData(j['value'].toString()),
        count: formatResponseData(j['count'].toString()),
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
        'count': count,
      };

  /// Percentage this option's votes make up of [total].
  /// Safe against: null count, unparsable count, total <= 0,
  /// and NaN/Infinity from a 0/0 or x/0 division.
  double percentOf(int total) {
    final c = double.tryParse(count ?? '') ?? 0;
    if (total <= 0 || c <= 0) return 0;

    final pct = (c / total) * 100;
    if (pct.isNaN || pct.isInfinite) return 0;

    return pct.clamp(0, 100).toDouble();
  }
}

class PollModel {
  String? id;
  String? userId;
  String? channelId;
  String? channelName;
  String? profileImage;
  String? question;
  List<PollOption>? options;
  String? totalCount;
  String? blog_url;
  String? share_count;
  String? startDate;
  String? endDate;
  String? status;

  PollModel({
    this.id,
    this.userId,
    this.channelId,
    this.channelName,
    this.profileImage,
    this.question,
    this.options,
    this.blog_url,
    this.share_count,
    this.totalCount,
    this.startDate,
    this.endDate,
    this.status,
  });

  PollModel copyWith({
    String? id,
    String? userId,
    String? channelId,
    String? channelName,
    String? profileImage,
    String? question,
    String? blog_url,
    String? share_count,
    List<PollOption>? options,
    String? totalCount,
    String? startDate,
    String? endDate,
    String? status,
  }) {
    return PollModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      profileImage: profileImage ?? this.profileImage,
      question: question ?? this.question,
      blog_url: blog_url ?? this.blog_url,
      share_count: share_count ?? this.share_count,
      options: options ?? this.options,
      totalCount: totalCount ?? this.totalCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }

  factory PollModel.fromJson(Map<String, dynamic> j) => PollModel(
        id: formatResponseData(j['id'].toString()),
        userId: formatResponseData(j['user_id'].toString()),
        channelId: formatResponseData(j['channel_id'].toString()),
        channelName: formatResponseData(j['channel_name'].toString()),
        profileImage: formatResponseData(j['profile_image'].toString()),
        question: formatResponseData(j['question'].toString()),
        blog_url: formatResponseData(j['blog_url'].toString()),
        share_count: formatResponseData(j['share_count'].toString()),
        options: (j['options'] as List? ?? [])
            .map((e) => PollOption.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        totalCount: formatResponseData(j['total_count'].toString()),
        startDate: formatResponseData(j['start_date'].toString()),
        endDate: formatResponseData(j['end_date'].toString()),
        status: formatResponseData(j['status'].toString()),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'channel_id': channelId,
        'channel_name': channelName,
        'profileImage': profileImage,
        'question': question,
        'blog_url': blog_url,
        'share_count': share_count,
        'options': options?.map((e) => e.toJson()).toList(),
        'total_count': totalCount,
        'start_date': startDate,
        'end_date': endDate,
        'status': status,
      };
}

class PollVoteResponse {
  final bool success;
  final String message;
  final int totalCount;
  final int optionCount;

  PollVoteResponse({
    required this.success,
    required this.message,
    required this.totalCount,
    required this.optionCount,
  });

  factory PollVoteResponse.fromJson(Map<String, dynamic> json) {
    return PollVoteResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      totalCount: int.tryParse(json['total_count'].toString()) ?? 0,
      optionCount: int.tryParse(json['option_count'].toString()) ?? 0,
    );
  }
}

class PollVotechangeResponse {
  final bool success;
  final String message;
  final int totalCount;
  final int oldoptionCount;
  final int newoptionCount;

  PollVotechangeResponse(
      {required this.success,
      required this.message,
      required this.totalCount,
      required this.oldoptionCount,
      required this.newoptionCount});

  factory PollVotechangeResponse.fromJson(Map<String, dynamic> json) {
    return PollVotechangeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      totalCount: int.tryParse(json['total_count'].toString()) ?? 0,
      oldoptionCount: int.tryParse(json['old_option_count'].toString()) ?? 0,
      newoptionCount: int.tryParse(json['new_option_count'].toString()) ?? 0,
    );
  }
}

class PollListModel {
  bool? success;
  List<PollModel>? data;
  Pagination? pagination;

  PollListModel({
    this.success,
    this.data,
    this.pagination,
  });

  factory PollListModel.fromJson(Map<String, dynamic> json) => PollListModel(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<PollModel>.from(
                json["data"].map((x) => PollModel.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class Pagination {
  int? currentPage;
  int? perpage;
  int? total;
  int? lastPage;
  int? from;
  int? to;

  Pagination({
    this.currentPage,
    this.perpage,
    this.total,
    this.lastPage,
    this.from,
    this.to,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        currentPage: json["current_page"],
        perpage: json["perpage"],
        total: json["total"],
        lastPage: json["last_page"],
        from: json["from"],
        to: json["to"],
      );

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "perpage": perpage,
        "total": total,
        "last_page": lastPage,
        "from": from,
        "to": to,
      };
}
