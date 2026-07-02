import 'package:hive/hive.dart';

class PollVoteHiveService {
  static const String boxName = "pollVoteBox";

  static Box get _box => Hive.box(boxName);

  static String? getVotedOption(String pollId) {
    return _box.get(pollId);
  }

  static bool hasVoted(String pollId) {
    return _box.containsKey(pollId);
  }

  static Future<void> saveVote({
    required String pollId,
    required String optionKey,
  }) async {
    await _box.put(pollId, optionKey);
  }

  static Future<void> removeVote(String pollId) async {
    await _box.delete(pollId);
  }
}
