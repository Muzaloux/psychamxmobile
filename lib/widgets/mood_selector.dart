import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import 'mood_chip.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onSelected,
  });

  final String? selectedMood;
  final ValueChanged<String> onSelected;

  static const moods = ['Good', 'Okay', 'Low', 'Stressed'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: moods.map((mood) {
        final selected = selectedMood == mood;
        return MoodChip(
          label: mood,
          icon: _iconFor(mood),
          selected: selected,
          onTap: () => onSelected(mood),
        );
      }).toList(),
    );
  }

  IconData _iconFor(String mood) {
    switch (mood) {
      case 'Good':
        return AppIcons.goodMood;
      case 'Okay':
        return AppIcons.calm;
      case 'Low':
        return AppIcons.heavy;
      default:
        return AppIcons.breathe;
    }
  }
}
