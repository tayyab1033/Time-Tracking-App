class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double duration; // In hours
  final DateTime date;
  final String notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.duration,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'taskId': taskId,
      'duration': duration,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'],
      projectId: json['projectId'],
      taskId: json['taskId'],
      duration: json['duration'].toDouble(),
      date: DateTime.parse(json['date']),
      notes: json['notes'],
    );
  }
}
