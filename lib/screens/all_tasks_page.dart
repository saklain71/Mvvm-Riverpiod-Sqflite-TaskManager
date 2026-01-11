
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task/core/theme.dart';
import 'package:task/screens/rootshell.dart';
import 'package:task/screens/widgets/task_card.dart';
import 'package:task/viewmodels/task_list_vm.dart';

final selectedAllDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// All Task

class AllTasksPage extends ConsumerWidget {
  const AllTasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListVMProvider);
    final selectedDate = ref.watch(selectedAllDateProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text('All Task', style: TextStyle(color: Colors.black87,fontSize: 20, fontWeight: FontWeight.w600)),
                const  Spacer(),
                TextButton.icon(
                  onPressed: () => ref.read(navIndexProvider.notifier).state = 1,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text('Create New'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ]),
              const SizedBox(height: 10),
              _WeekStrip(
                selected: selectedDate,
                onSelect: (d) => ref.read(selectedAllDateProvider.notifier).state = d,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: tasksAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (list) {
                    bool sameDay(DateTime a, DateTime b) => a.year==b.year && a.month==b.month && a.day==b.day;
                    final filtered = list.where((t) => sameDay(t.endDate, selectedDate) || sameDay(t.startDate, selectedDate)).toList();
                    if (filtered.isEmpty) return const Center(child: Text('No tasks on this day'));
                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final t = filtered[i];
                        return TaskCard(
                          task: t,
                          onComplete: t.status=='complete' ? null : () => ref.read(taskListVMProvider.notifier).markComplete(t),
                          onDelete: () => ref.read(taskListVMProvider.notifier).deleteTask(t),
                        );
                      },
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
// The method 'TaskCard' isn't defined for the type 'AllTasksPage'

class _WeekStrip extends StatelessWidget {
  final DateTime selected; final ValueChanged<DateTime> onSelect;
  const _WeekStrip({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final start = selected.subtract(Duration(days: selected.weekday % 7 + 1)).add(const Duration(days: 1));
    // Create 7 days centered around the week with Monday emphasis like mock
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    final fmtDay = DateFormat('E');
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) {
          final d = days[i];
          final active = d.year==selected.year && d.month==selected.month && d.day==selected.day;
          return GestureDetector(
            onTap: () => onSelect(DateTime(d.year, d.month, d.day)),
            child: Container(
              width: 64,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(fmtDay.format(d), style: TextStyle(fontSize: 12, color: active ? Colors.white70 : AppColors.textLight)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? Colors.white : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${d.day}', style: TextStyle(fontWeight: FontWeight.w600, color: active ? AppColors.primary : AppColors.textDark)),
                  )
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: days.length,
      ),
    );
  }
}