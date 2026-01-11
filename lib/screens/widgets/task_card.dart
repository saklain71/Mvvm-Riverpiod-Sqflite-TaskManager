// lib/ui/widgets/task_card.dart
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../models/task.dart';
// import '../theme.dart';

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task/core/theme.dart';
import 'package:task/models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onComplete,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat('MMMM d, y').format(task.endDate);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textLight, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 3),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textLight),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dateText,
                      style: const TextStyle(color: AppColors.textLight, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(status: task.status),
                ],
              ),
              if (onComplete != null || onDelete != null) ...[
                // const SizedBox(height: 12),
                Wrap(
                  // spacing: 8,
                  children: [
                    if (onComplete != null)
                      TextButton.icon(
                        onPressed: onComplete,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Complete'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                      ),
                    if (onDelete != null)
                      TextButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Delete'),
                        style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDone = status == 'complete';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? const Color(0xFFEFFAF1) : const Color(0xFFF0ECFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? const Color(0xFFCCF3D6) : const Color(0xFFE0DAFF)),
      ),
      child: Text(
        isDone ? 'Complete' : 'Todo',
        style: TextStyle(
          color: isDone ? const Color(0xFF1B8F46) : AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

