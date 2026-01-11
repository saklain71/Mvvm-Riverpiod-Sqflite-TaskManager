// Toggle for All vs Completed
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task/core/theme.dart';
import 'package:task/screens/task_detail_page.dart';
import 'package:task/viewmodels/task_list_vm.dart';

import 'widgets/task_card.dart';

final homeCompletedOnlyProvider = StateProvider<bool>((ref) => false);

class HomePage extends ConsumerWidget {
   HomePage({super.key});

  // final homeCompletedOnlyProvider = StateProvider<bool>((ref) => false);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayStr = DateFormat('d MMM, y').format(DateTime.now());
    final counts = ref.watch(summaryProvider);
    final onlyCompleted = ref.watch(homeCompletedOnlyProvider);
    final tasksAsync = ref.watch(taskListVMProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Good morning!',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      Text(
                        todayStr,
                        style: const TextStyle(color: Colors.black87,fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Summary', style: TextStyle(color: AppColors.textLight,fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),

              Row(
                children: [
                  _SummaryCard(
                    title: 'Assigned tasks',
                    value: counts.assigned,
                    color: const Color(0xFF2689D3),
                  ),
                  const SizedBox(width: 12),
                  _SummaryCard(
                    title: 'Completed tasks',
                    value: counts.completed,
                    color: const Color(0xFF2689A0),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Row(
                children: const [
                  Text('Today tasks', style: TextStyle(color: AppColors.textLight,fontSize: 18, fontWeight: FontWeight.w600)),
                  Spacer(),
                ],
              ),
              const SizedBox(height: 10),

              // Segmented control (All / Completed)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    _seg(ref, false, 'All tasks'),
                    _seg(ref, true, 'Completed'),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Task list (Column to avoid nested scroll issues)
              tasksAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text('Error: $e'),
                ),
                data: (list) {
                  final selectedDate = DateTime.now();
                  bool sameDay(DateTime a, DateTime b) =>
                      a.year == b.year && a.month == b.month && a.day == b.day;

                  // Today’s tasks (fallback to all if none)
                  final todayList = list.where((t) =>
                  sameDay(t.endDate, selectedDate) || sameDay(t.startDate, selectedDate)).toList();
                  final base = todayList.isEmpty ? list : todayList;
                  final display = onlyCompleted
                      ? base.where((t) => t.status == 'complete').toList()
                      : base;

                  if (display.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: Center(child: Text('No tasks for today.',style: TextStyle(color: Colors.green),)),
                    );
                  }

                  return Column(
                    children: display.map((t) {
                      return TaskCard(
                        task: t,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => TaskDetailPage(task: t)),
                          );
                        },
                        onComplete: t.status == 'complete'
                            ? null
                            : () async {
                          await ref.read(taskListVMProvider.notifier).markComplete(t);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Task marked complete')),
                            );
                          }
                        },
                        onDelete: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete task?'),
                              content: const Text('This cannot be undone.', style: TextStyle(color: Colors.grey)),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel', style: TextStyle(color: Colors.green)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          ) ?? false;

                          if (confirmed) {
                            await ref.read(taskListVMProvider.notifier).deleteTask(t);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Task deleted',style: TextStyle(color: Colors.red))),
                              );
                            }
                          }
                        },
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _seg(WidgetRef ref, bool value, String label) {
  final current = ref.watch(homeCompletedOnlyProvider);
  final selected = current == value;
  return Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => ref.read(homeCompletedOnlyProvider.notifier).state = value,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    ),
  );
}



class _SummaryCard extends StatelessWidget {
  final String title;
  final int value;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 86,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: title == 'Assigned tasks' ? Colors.blue[100] : Colors.green[200],
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, 8)),
          ],
          border: Border.all(color: const Color(0xFFECECEC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
            const Spacer(),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                  child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
