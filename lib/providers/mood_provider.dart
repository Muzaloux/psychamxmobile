import 'package:flutter/foundation.dart';

import '../models/mood_log.dart';

class MoodProvider extends ChangeNotifier {
  final List<MoodLog> _history = [
    MoodLog(mood: 'Okay', createdAt: DateTime.now().subtract(const Duration(days: 1))),
    MoodLog(mood: 'Good', createdAt: DateTime.now().subtract(const Duration(days: 2))),
  ];

  String? _selectedMood;

  String? get selectedMood => _selectedMood;
  List<MoodLog> get history => List.unmodifiable(_history);

  void selectMood(String mood) {
    _selectedMood = mood;
    _history.insert(0, MoodLog(mood: mood, createdAt: DateTime.now()));
    notifyListeners();
  }
}
