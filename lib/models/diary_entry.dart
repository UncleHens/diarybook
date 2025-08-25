import 'package:cloud_firestore/cloud_firestore.dart';

class DiaryEntry {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String? mood;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.mood,
    required this.createdAt,
    this.updatedAt,
  });

  factory DiaryEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Helper function untuk safely convert Timestamp ke DateTime
    DateTime? timestampToDateTime(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      // Jika value adalah int/double (milliseconds), convert ke DateTime
      if (value is num)
        return DateTime.fromMillisecondsSinceEpoch(value.toInt());
      return null;
    }

    // Safe conversion dengan fallback values
    final dateValue = timestampToDateTime(data['date']);
    final createdAtValue = timestampToDateTime(data['createdAt']);

    return DiaryEntry(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      // Jika date null, gunakan current time sebagai fallback
      date: dateValue ?? DateTime.now(),
      mood: data['mood'],
      // Jika createdAt null, gunakan current time sebagai fallback
      createdAt: createdAtValue ?? DateTime.now(),
      updatedAt: timestampToDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'content': content,
      'date': Timestamp.fromDate(date),
      'mood': mood,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  DiaryEntry copy({
    String? id,
    String? title,
    String? content,
    DateTime? date,
    String? mood,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'DiaryEntry(id: $id, title: $title, date: $date, mood: $mood)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiaryEntry &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.date == date &&
        other.mood == mood;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, content, date, mood);
  }
}
