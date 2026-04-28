class MoodLog {
  const MoodLog({
    this.id,
    required this.mood,
    required this.createdAt,
    this.note,
  });

  final String? id;
  final String mood;
  final DateTime createdAt;
  final String? note;

  factory MoodLog.fromMap(Map<String, dynamic> map) {
    return MoodLog(
      id: map['id'] as String?,
      mood: (map['mood'] as String?) ?? 'Okay',
      note: map['note'] as String?,
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'] as String),
    );
  }
}
