class Goal {
  final String id;
  final String task;
  final int points;
  final String sdg;
  final bool completed;

  Goal({required this.id, required this.task, required this.points, required this.sdg, this.completed = false});

  factory Goal.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Goal(
      id: doc.id,
      task: data['task'],
      points: data['points'],
      sdg: data['sdg'],
      completed: data['completed'] ?? false,
    );
  }
}