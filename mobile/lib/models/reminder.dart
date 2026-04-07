class Reminder {
  final String id;
  final String title;
  final String? description;
  final DateTime dateTime;
  final bool isCompleted;

  // Lokal maydonlar (backend'ga yuborilmaydi, SharedPreferences'da saqlanadi)
  final String soundId;
  final String? soundPath;
  final String repeatType; // 'once', 'daily', 'weekly'
  final String categoryId;

  Reminder({
    required this.id,
    required this.title,
    this.description,
    required this.dateTime,
    this.isCompleted = false,
    this.soundId = 'system_alarm',
    this.soundPath,
    this.repeatType = 'once',
    this.categoryId = 'general',
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      description: json['description'],
      dateTime: DateTime.parse(json['dateTime']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  Reminder copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    bool? isCompleted,
    String? soundId,
    String? soundPath,
    String? repeatType,
    String? categoryId,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      soundId: soundId ?? this.soundId,
      soundPath: soundPath ?? this.soundPath,
      repeatType: repeatType ?? this.repeatType,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  Map<String, dynamic> toLocalExtras() {
    return {
      'soundId': soundId,
      'soundPath': soundPath,
      'repeatType': repeatType,
      'categoryId': categoryId,
    };
  }

  Reminder withLocalExtras(Map<String, dynamic> extras) {
    return copyWith(
      soundId: extras['soundId'] as String? ?? soundId,
      soundPath: extras['soundPath'] as String?,
      repeatType: extras['repeatType'] as String? ?? repeatType,
      categoryId: extras['categoryId'] as String? ?? categoryId,
    );
  }
}
