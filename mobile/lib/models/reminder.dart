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
  final String priority; // 'low', 'medium', 'high'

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
    this.priority = 'medium',
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      description: json['message'] ?? json['description'],
      dateTime: DateTime.parse(json['remindAt'] ?? json['dateTime']),
      isCompleted: json['isCompleted'] ?? false,
      categoryId: json['category'] ?? 'other',
      priority: json['priority'] ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'message': description ?? '',
      'remindAt': dateTime.toIso8601String(),
      'category': categoryId == 'general' ? 'other' : categoryId,
      'priority': priority,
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
    String? priority,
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
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toLocalExtras() {
    return {
      'soundId': soundId,
      'soundPath': soundPath,
      'repeatType': repeatType,
      'categoryId': categoryId,
      'priority': priority,
    };
  }

  Reminder withLocalExtras(Map<String, dynamic> extras) {
    return copyWith(
      soundId: extras['soundId'] as String? ?? soundId,
      soundPath: extras['soundPath'] as String?,
      repeatType: extras['repeatType'] as String? ?? repeatType,
      categoryId: extras['categoryId'] as String? ?? categoryId,
      priority: extras['priority'] as String? ?? priority,
    );
  }

  /// Eslatma vaqtigacha qolgan vaqt matni
  String get countdownText {
    if (isCompleted) return 'Bajarildi';
    final now = DateTime.now();
    final diff = dateTime.difference(now);
    if (diff.isNegative) return "O'tib ketdi";
    if (diff.inDays >= 7) return '${diff.inDays} kun qoldi';
    if (diff.inDays >= 1) return '${diff.inDays} kun ${diff.inHours % 24} soat qoldi';
    if (diff.inHours >= 1) return '${diff.inHours} soat ${diff.inMinutes % 60} daqiqa qoldi';
    if (diff.inMinutes >= 1) return '${diff.inMinutes} daqiqa qoldi';
    return '1 daqiqadan kam';
  }
}
