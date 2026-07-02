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
}

class PollModel {
  String? id;
  String? userId;
  String? channelId;
  String? channelName;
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
        id: j['id']?.toString(),
        userId: j['user_id']?.toString(),
        channelId: j['channel_id']?.toString(),
        channelName: j['channel_name']?.toString(),
        question: j['question']?.toString(),
        blog_url: j['blog_url']?.toString(),
        share_count: j['share_count']?.toString(),
        options: (j['options'] as List? ?? [])
            .map((e) => PollOption.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        totalCount: j['total_count']?.toString(),
        startDate: j['start_date']?.toString(),
        endDate: j['end_date']?.toString(),
        status: j['status']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'channel_id': channelId,
        'channel_name': channelName,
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
