class TaskHistory {
  final int? id;
  final int taskId;
  final DateTime date;
  final int completionPercentage;
  final bool isCompleted;

  TaskHistory({
    this.id,
    required this.taskId,
    required this.date,
    this.completionPercentage = 0,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'task_id': taskId,
      'date': _dateToString(date),
      'completion_percentage': completionPercentage,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory TaskHistory.fromMap(Map<String, dynamic> map) {
    return TaskHistory(
      id: map['id'],
      taskId: map['task_id'],
      date: _stringToDate(map['date']),
      completionPercentage: map['completion_percentage'] ?? 0,
      isCompleted: map['is_completed'] == 1,
    );
  }

  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static DateTime _stringToDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  TaskHistory copyWith({
    int? id,
    int? taskId,
    DateTime? date,
    int? completionPercentage,
    bool? isCompleted,
  }) {
    return TaskHistory(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      date: date ?? this.date,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}