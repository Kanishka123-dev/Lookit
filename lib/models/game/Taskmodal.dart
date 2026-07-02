class Task {
  final int id;
  final String name;
  final int coins;
  bool completed;

  Task({
    required this.id,
    required this.name,
    required this.coins,
    this.completed = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      name: json['name'],
      coins: json['coins'],
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "coins": coins,
      "completed": completed,
    };
  }
}
