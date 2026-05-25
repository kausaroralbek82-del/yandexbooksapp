import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class TaskStatsBar extends StatelessWidget {
  const TaskStatsBar({super.key, required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final active = total - done;
    final progress = total == 0 ? 0.0 : done / total;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withValues(alpha: 0.06),
        border: Border(
          bottom: BorderSide(
            color: AppConstants.primaryColor.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(label: 'Total', value: '$total'),
              const _Divider(),
              _Stat(label: 'Active', value: '$active'),
              const _Divider(),
              _Stat(label: 'Done', value: '$done'),
              const _Divider(),
              _Stat(label: 'Progress', value: '${(progress * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: AppConstants.primaryColor,
              backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppConstants.primaryColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: VerticalDivider(
        color: AppConstants.primaryColor.withValues(alpha: 0.2),
      ),
    );
  }
}
