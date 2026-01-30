import 'package:flutter/material.dart';
import 'package:edusmart/data/models/user_model.dart';

class LevelSelector extends StatelessWidget {
  final SchoolLevel selectedLevel;
  final ValueChanged<SchoolLevel> onLevelChanged;

  const LevelSelector({
    Key? key,
    required this.selectedLevel,
    required this.onLevelChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Niveau scolaire', style: TextStyle(fontSize: 16)),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _LevelButton(
                label: 'Primaire',
                level: SchoolLevel.primary,
                selected: selectedLevel == SchoolLevel.primary,
                onPressed: () => onLevelChanged(SchoolLevel.primary),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _LevelButton(
                label: 'Collège',
                level: SchoolLevel.middle,
                selected: selectedLevel == SchoolLevel.middle,
                onPressed: () => onLevelChanged(SchoolLevel.middle),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _LevelButton(
                label: 'Lycée',
                level: SchoolLevel.high,
                selected: selectedLevel == SchoolLevel.high,
                onPressed: () => onLevelChanged(SchoolLevel.high),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LevelButton extends StatelessWidget {
  final String label;
  final SchoolLevel level;
  final bool selected;
  final VoidCallback onPressed;

  const _LevelButton({
    required this.label,
    required this.level,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? Theme.of(context).primaryColor : null,
        foregroundColor: selected ? Colors.white : null,
        side: BorderSide(
          color: selected 
              ? Theme.of(context).primaryColor 
              : Colors.grey,
        ),
      ),
      child: Text(label),
    );
  }
}