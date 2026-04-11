import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class ReminderProvider extends ChangeNotifier {
  List<Reminder> _reminders = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<Reminder> get reminders => _searchQuery.isEmpty
      ? _reminders
      : _reminders.where((r) =>
          r.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (r.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false),
        ).toList();

  String? _lastError;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get lastError => _lastError;
  String get searchQuery => _searchQuery;

  // Statistics
  int get totalCount => _reminders.length;
  int get completedCount => _reminders.where((r) => r.isCompleted).length;
  int get pendingCount => _reminders.where((r) => !r.isCompleted).length;
  int get overdueCount => _reminders.where((r) => !r.isCompleted && r.dateTime.isBefore(DateTime.now())).length;
  int get todayCount {
    final now = DateTime.now();
    return _reminders.where((r) =>
        !r.isCompleted &&
        r.dateTime.year == now.year &&
        r.dateTime.month == now.month &&
        r.dateTime.day == now.day).length;
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  static String _extrasKey(String id) => 'reminder_extras_$id';

  Future<void> _saveExtras(Reminder r) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_extrasKey(r.id), jsonEncode(r.toLocalExtras()));
  }

  Future<Map<String, dynamic>> _loadExtras(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_extrasKey(id));
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _removeExtras(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_extrasKey(id));
  }

  Future<void> fetchReminders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.getReminders();
      final list = data.map((e) => Reminder.fromJson(e)).toList();

      final withExtras = <Reminder>[];
      for (final r in list) {
        final extras = await _loadExtras(r.id);
        withExtras.add(extras.isEmpty ? r : r.withLocalExtras(extras));
      }

      _reminders = withExtras;
      _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    } catch (e) {
      _error = "Eslatmalarni yuklab bo'lmadi: $e";
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addReminder(
    String title,
    String? description,
    DateTime dateTime, {
    String soundId = 'system_alarm',
    String? soundPath,
    String repeatType = 'once',
    String categoryId = 'other',
    String priority = 'medium',
  }) async {
    try {
      final tempReminder = Reminder(
        id: '',
        title: title,
        description: description,
        dateTime: dateTime,
        soundId: soundId,
        soundPath: soundPath,
        repeatType: repeatType,
        categoryId: categoryId,
        priority: priority,
      );
      final data = await ApiService.createReminder(tempReminder.toJson());
      final newReminder = Reminder.fromJson(data['reminder'] ?? data).copyWith(
        soundId: soundId,
        soundPath: soundPath,
        repeatType: repeatType,
        categoryId: categoryId,
        priority: priority,
      );

      await _saveExtras(newReminder);
      _reminders.add(newReminder);
      _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));

      await NotificationService.schedule(
        newReminder.hashCode,
        newReminder.title,
        newReminder.description,
        newReminder.dateTime,
        soundId: soundId,
        soundPath: soundPath,
        repeatType: repeatType,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString().replaceFirst('Exception: ', '');
      return false;
    }
  }

  Future<bool> updateReminder(
    String id,
    String title,
    String? description,
    DateTime dateTime, {
    String soundId = 'system_alarm',
    String? soundPath,
    String repeatType = 'once',
    String categoryId = 'other',
    String priority = 'medium',
  }) async {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index == -1) return false;
    try {
      final updated = Reminder(
        id: id,
        title: title,
        description: description,
        dateTime: dateTime,
        isCompleted: _reminders[index].isCompleted,
        soundId: soundId,
        soundPath: soundPath,
        repeatType: repeatType,
        categoryId: categoryId,
        priority: priority,
      );
      await ApiService.updateReminder(id, updated.toJson());
      await _saveExtras(updated);
      _reminders[index] = updated;
      _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));

      await NotificationService.cancel(_reminders[index].hashCode);
      await NotificationService.schedule(
        updated.hashCode,
        updated.title,
        updated.description,
        updated.dateTime,
        soundId: soundId,
        soundPath: soundPath,
        repeatType: repeatType,
      );

      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> toggleComplete(String id) async {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final reminder = _reminders[index];
    final newVal = !reminder.isCompleted;
    try {
      await ApiService.toggleComplete(id, newVal);
      _reminders[index] = reminder.copyWith(isCompleted: newVal);
      if (newVal) {
        await NotificationService.cancel(reminder.hashCode);
      } else {
        await NotificationService.schedule(
          reminder.hashCode,
          reminder.title,
          reminder.description,
          reminder.dateTime,
          soundId: reminder.soundId,
          soundPath: reminder.soundPath,
          repeatType: reminder.repeatType,
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteReminder(String id) async {
    try {
      await ApiService.deleteReminder(id);
      final removed = _reminders.firstWhere((r) => r.id == id);
      await NotificationService.cancel(removed.hashCode);
      await _removeExtras(id);
      _reminders.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (_) {}
  }

  /// Mavjud eslatmani nusxalash (+1 kun keyingi vaqtga)
  Future<bool> duplicateReminder(String id) async {
    final original = _reminders.firstWhere((r) => r.id == id);
    final newDateTime = original.dateTime.add(const Duration(days: 1));
    return addReminder(
      '${original.title} (nusxa)',
      original.description,
      newDateTime,
      soundId: original.soundId,
      soundPath: original.soundPath,
      repeatType: original.repeatType,
      categoryId: original.categoryId,
      priority: original.priority,
    );
  }

  /// Ko'p eslatmani birdan o'chirish
  Future<void> deleteMultiple(List<String> ids) async {
    for (final id in ids) {
      await deleteReminder(id);
    }
  }

  /// Statistika: kategoriya bo'yicha
  Map<String, Map<String, int>> get statsByCategory {
    final result = <String, Map<String, int>>{};
    for (final r in _reminders) {
      result.putIfAbsent(r.categoryId, () => {'total': 0, 'completed': 0});
      result[r.categoryId]!['total'] = result[r.categoryId]!['total']! + 1;
      if (r.isCompleted) {
        result[r.categoryId]!['completed'] = result[r.categoryId]!['completed']! + 1;
      }
    }
    return result;
  }
}
