import 'package:flutter/foundation.dart';

import '../models/mood_log.dart';
import '../core/errors/friendly_error.dart';
import '../services/supabase_service.dart';

class MoodProvider extends ChangeNotifier {
  MoodProvider({SupabaseService? supabaseService})
      : _supabase = supabaseService ?? const SupabaseService();

  final SupabaseService _supabase;
  final List<MoodLog> _history = [
    MoodLog(
        mood: 'Okay',
        createdAt: DateTime.now().subtract(const Duration(days: 1))),
    MoodLog(
        mood: 'Good',
        createdAt: DateTime.now().subtract(const Duration(days: 2))),
  ];

  String? _selectedMood;
  bool _loading = false;
  String? _error;

  String? get selectedMood => _selectedMood;
  List<MoodLog> get history => List.unmodifiable(_history);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadHistory() async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    _loading = true;
    notifyListeners();
    try {
      final logs = await _supabase.listMoodLogs();
      _history
        ..clear()
        ..addAll(logs);
    } catch (error) {
      _error = friendlyError(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> selectMood(String mood) async {
    _selectedMood = mood;
    final localLog = MoodLog(mood: mood, createdAt: DateTime.now());
    _history.insert(0, localLog);
    notifyListeners();
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    try {
      final saved = await _supabase.saveMood(mood);
      final index = _history.indexOf(localLog);
      if (index != -1) _history[index] = saved;
      _error = null;
    } catch (error) {
      _error = friendlyError(error);
    }
    notifyListeners();
  }
}
