import 'package:makkalcalendar/models/news/ResultNews.dart';

class Categoryvideomodal {
  final int current_page;
  final List<ResPost> data;

  Categoryvideomodal({
    required this.current_page,
    required this.data,
  });

  factory Categoryvideomodal.fromJson(Map<String, dynamic> json) {
    return Categoryvideomodal(
      current_page: json['current_page'] ?? 0,
      data: (json['data'] as List).map((e) => ResPost.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': current_page,
        'data': data.map((e) => e.toJson()).toList(),
      };
}
