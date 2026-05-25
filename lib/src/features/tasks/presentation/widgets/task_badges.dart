import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      'High' => Colors.red,
      'Medium' => Colors.orange,
      _ => Colors.green,
    };

    return _Badge(
      label: priority,
      color: color,
      icon: switch (priority) {
        'High' => Icons.keyboard_arrow_up_rounded,
        'Low' => Icons.keyboard_arrow_down_rounded,
        _ => Icons.remove_rounded,
      },
    );
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key});

  final String category;

  @override
  Widget build(BuildContext context) {
    return _Badge(
      label: category,
      color: AppConstants.primaryColor,
      icon: switch (category) {
        'Study' => Icons.menu_book_rounded,
        'Personal' => Icons.person_rounded,
        'Work' => Icons.work_rounded,
        'College' => Icons.school_rounded,
        _ => Icons.label_rounded,
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
