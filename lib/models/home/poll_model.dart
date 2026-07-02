class PollOption {
  final String key;
  final String value;
  int count;

  PollOption({
    required this.key,
    required this.value,
    required this.count,
  });

  factory PollOption.fromJson(Map<String, dynamic> j) => PollOption(
        key: j['key'],
        value: j['value'],
        count: j['count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
        'count': count,
      };

  PollOption copyWith({int? count}) =>
      PollOption(key: key, value: value, count: count ?? this.count);
}

class PollModel {
  final int id;
  final int userId;
  final int channelId;
  final String channelName;
  final String question;
  final List<PollOption> options;
  int totalCount;
  final String startDate;
  final String endDate;
  final int status;

  PollModel({
    required this.id,
    required this.userId,
    required this.channelId,
    required this.channelName,
    required this.question,
    required this.options,
    required this.totalCount,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory PollModel.fromJson(Map<String, dynamic> j) => PollModel(
        id: j['id'],
        userId: j['user_id'],
        channelId: j['channel_id'],
        channelName: j['channel_name'],
        question: j['question'],
        options: (j['options'] as List)
            .map((e) => PollOption.fromJson(e))
            .toList(),
        totalCount: j['total_count'] ?? 0,
        startDate: j['start_date'],
        endDate: j['end_date'],
        status: j['status'],
      );
}
