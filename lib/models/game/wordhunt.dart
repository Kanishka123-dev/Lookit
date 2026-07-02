class Question {
  final String question;
  final String answer;
  final List<String> letters;

  Question(
      {required this.question, required this.answer, required this.letters});

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'],
      answer: json['answer'],
      letters: List<String>.from(json['letters']),
    );
  }
}


class DailyReward {
  final int day;
  final String type; // "coins" or "gems"
  final int amount;

  DailyReward({required this.day, required this.type, required this.amount});
}
