enum StoryType { image, video }

class StoryModel {
  final String url;
  final StoryType type;
  bool isSeen;

  StoryModel({
    required this.url,
    required this.type,
    this.isSeen = false,
  });
}
